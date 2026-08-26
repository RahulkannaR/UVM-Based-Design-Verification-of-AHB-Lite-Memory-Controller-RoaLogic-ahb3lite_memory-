class ahb_monitor extends uvm_monitor;
  	`uvm_component_utils(ahb_monitor)
  	virtual ahb_if vif;
  	uvm_analysis_port #(ahb_seq_item) ap;

  	// one beat handed from address-phase sampling to data-phase sampling
  	typedef struct {
    	bit          hwrite;
    	bit [31:0]   address;   // NEW — per-beat address, snapshotted at address phase
    	bit [2:0]    hsize;     // NEW — per-beat hsize, snapshotted at address phase
    	ahb_seq_item txn;
	} beat_s;

  	mailbox #(beat_s) pipe_mbx;

  	function new(string name, uvm_component parent);
    	super.new(name, parent);
    	ap       = new("ap", this);
    	pipe_mbx = new(1); // mirrors the driver's pipeline depth of 1
  	endfunction

  	function void build_phase(uvm_phase phase);
    	super.build_phase(phase);
  	endfunction

  	task run_phase(uvm_phase phase);
    	@(posedge vif.HCLK iff vif.HRESETn);
    	fork
      		address_phase_monitor();
      		data_phase_monitor();
    	join
  	endtask

  	// ---------------- Address phase sampling ----------------
  	task address_phase_monitor();
    	ahb_seq_item cur_txn    = null;
    	int          exp_beats  = -1; // -1 == unknown length (plain INCR)

    	forever begin
      		bit reset_seen_ap = 1'b0;

        	fork : reset_race_ap
            	begin
                	@(posedge vif.HCLK iff vif.HREADY === 1'b1);
	            end
    	        begin
        	        @(negedge vif.HRESETn);
            	    reset_seen_ap = 1'b1;
	            end
    	    join_any
        	disable reset_race_ap;

	        if (reset_seen_ap) begin
    	        `uvm_info("MON", "Reset detected -- discarding any in-progress transaction", UVM_LOW)
        	    // Drop whatever burst was mid-flight; don't publish it via ap.write().
            	cur_txn   = null;
	            exp_beats = -1;
    	        @(posedge vif.HRESETn);   // wait for reset to clear before resuming normal sampling
        	    continue;
	        end

      		if (!vif.HSEL) begin
        		// deselected mid-stream -- treat like idle for burst-close purposes
        		if (cur_txn != null && exp_beats == -1) begin
          			fork 
			  			automatic ahb_seq_item t = cur_txn; 
			  			close_txn(t); 
		  			join_none
          			
					cur_txn = null;
        		end
        		continue;
      		end

      		case (vif.HTRANS)
        		NONSEQ: begin
          			// Starting a new burst. If a previous *unknown-length* burst
          			// was still open, it silently ends the cycle before this one.
          			if (cur_txn != null && exp_beats == -1) begin
            			fork 
							automatic ahb_seq_item t = cur_txn; 
							close_txn(t); 
						join_none
          			end

          			cur_txn = ahb_seq_item::type_id::create("cur_txn");
          			cur_txn.hwrite = vif.HWRITE;
		  			cur_txn.haddr  = vif.HADDR;
          			cur_txn.hsize  = vif.HSIZE;
          			cur_txn.hburst = hburst_e'(vif.HBURST);
          			case (cur_txn.hburst)
            			SINGLE         : exp_beats = 1;
            			WRAP4,  INCR4  : exp_beats = 4;
            			WRAP16, INCR16 : exp_beats = 16;
            			default        : exp_beats = -1; // plain INCR
          			endcase
          			push_beat(cur_txn, vif.HADDR, NONSEQ);
        		end

        		SEQ: begin
          			if (cur_txn == null)
            			`uvm_error("MON", "Got HTRANS=SEQ with no burst in progress")
          			else
            			push_beat(cur_txn, vif.HADDR, SEQ);
        		end

        		IDLE: begin
          			if (cur_txn != null && exp_beats == -1) begin
            			fork 
							automatic ahb_seq_item t = cur_txn; 
							close_txn(t); 
						join_none
            			cur_txn = null;
          			end
        		end

        		default: ; // BUSY: wait state mid-burst, nothing new to sample
      		endcase

      		// Fixed-length bursts: close the instant the known beat count is hit.
      		if (cur_txn != null && exp_beats != -1 && cur_txn.addr_q.size() == exp_beats) begin
        		fork 
					automatic ahb_seq_item t = cur_txn; 
					close_txn(t); 
				join_none
        		cur_txn   = null;
        		exp_beats = -1;
      		end
    	end
  	endtask

  	task push_beat(ahb_seq_item txn, bit [31:0] addr, htrans_e trans);
	    beat_s b;
	    txn.addr_q.push_back(addr);
	    txn.trans_q.push_back(trans);
	    b.hwrite  = txn.hwrite;
	    b.address = addr;        // NEW — snapshot this beat's own address
	    b.hsize   = txn.hsize;   // NEW — hsize is constant per burst, safe to copy
	    b.txn     = txn;
	    pipe_mbx.put(b);
	endtask

  	// Waits for the data-phase thread to finish recording the last beat
  	// (it always trails address phase by exactly one HREADY cycle), then
  	// publishes the completed transaction.
  	task close_txn(ahb_seq_item txn);
    	wait (txn.hresp_q.size() == txn.addr_q.size());
    	`uvm_info("MON", $sformatf("Completed %s", txn.convert2string()), UVM_MEDIUM)
    	ap.write(txn);
  	endtask

  	// ---------------- Data phase sampling ----------------
	task data_phase_monitor();
	    beat_s b;
	    forever begin
	        pipe_mbx.get(b);
    	    begin
            	bit reset_seen_dpm = 1'b0;
            	fork : reset_race_dpm
                	begin
                    	@(posedge vif.HCLK iff vif.HREADY === 1'b1);
                	end
                	begin
                    	@(negedge vif.HRESETn);
                    	reset_seen_dpm = 1'b1;
                	end
            	join_any
            	disable reset_race_dpm;

            	if (reset_seen_dpm) begin
                	`uvm_info("MON", "Reset detected during data phase -- discarding in-flight beat sample", UVM_LOW)
                	continue;
            	end
        	end

        	if (b.hwrite) begin
            	b.txn.wdata_q.push_back(vif.HWDATA);   // already correct — bus only carries this beat's lane
				$display("WRITE Data Monitor observed [%0h] on address [%0h]",b.txn.wdata_q[b.txn.wdata_q.size() - 1], b.address);
	        end else begin
    	        bit [31:0] mask;
        	    bit [31:0] clean_data;

            	case (b.hsize)
                	0: mask = 32'h0000_00FF << ((b.address & 2'b11) * 8);   // byte
	                1: mask = 32'h0000_FFFF << ((b.address[1]) * 16);       // halfword
    	            default: mask = 32'hFFFF_FFFF;                          // word
        	    endcase

            	clean_data = vif.HRDATA & mask;
				$display("READ Data Monitor observed [%0h] on Address [%0h] with HRDATA [%0h]",clean_data,b.address, vif.HRDATA);

	            b.txn.rdata_q.push_back(clean_data);
    	    end

        	b.txn.hresp_q.push_back(vif.HRESP);
	    end
	endtask
endclass

