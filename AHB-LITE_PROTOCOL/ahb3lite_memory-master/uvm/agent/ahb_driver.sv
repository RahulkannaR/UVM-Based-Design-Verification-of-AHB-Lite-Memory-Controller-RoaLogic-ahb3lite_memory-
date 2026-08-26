class ahb_driver extends uvm_driver #(ahb_seq_item);
  `uvm_component_utils(ahb_driver)
  virtual ahb_if vif;

  // one beat's worth of info handed from address-phase thread to data-phase thread
  typedef struct {
    bit          hwrite;
    bit  [31:0]  wdata;
    bit          is_last;
	bit	 [31:0]	 address;
    ahb_seq_item parent_req;
  } beat_s;

  mailbox #(beat_s) pipe_mbx;

  int initial_delay = 0;

  function new(string name = "ahb_driver", uvm_component parent = null);
    super.new(name, parent);
    pipe_mbx = new(1); // AHB-Lite single-slave pipeline depth = 1
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
  endfunction

  task run_phase(uvm_phase phase);
    vif.HSEL    <= 1'b0;
    vif.HTRANS  <= IDLE;
    vif.HWDATA  <= '0;
    vif.HADDR   <= '0;
    vif.HWRITE  <= 1'b0;

    @(posedge vif.HCLK iff vif.HRESETn);

	fork
    	address_phase_thread();
	    data_phase_thread();
	join
  endtask

  	// ---------------- Address phase: one thread, forever ----------------
  	task address_phase_thread_old();
		forever begin
			if(initial_delay > 0)
				wait(initial_delay == 0);

			seq_item_port.get_next_item(req);
			initial_delay++;

    	  	req.build_beats(); // expands hburst/haddr into addr_q/trans_q, handles WRAP math

			`uvm_info("DRV", $sformatf("Starting %s", req.convert2string()), UVM_MEDIUM)
			`uvm_info("SEQ",$sformatf("ADDR QUEUE SIZE = %0d",req.addr_q.size()),UVM_NONE)
      
			for (int i = 0; i < req.addr_q.size(); i++) begin
        		beat_s beat;
        		@(posedge vif.HCLK iff vif.HREADY === 1'b1);

	        	vif.HSEL   <= 1'b1;
    	    	vif.HTRANS <= req.trans_q[i];
        		vif.HADDR  <= req.addr_q[i];
        		vif.HWRITE <= req.hwrite;
	        	vif.HSIZE  <= req.hsize;
		        vif.HBURST <= req.hburst;
    		    vif.HPROT  <= req.hprot;

				@(posedge vif.HCLK);
				$display("POST-EDGE: HSEL=%b HWRITE=%b HSIZE=%0d at %0t", vif.HSEL, vif.HWRITE, vif.HSIZE, $time);

		        beat.hwrite     = req.hwrite;
    		    beat.wdata      = req.hwrite ? req.wdata_q[i] : '0;
        		beat.is_last    = (i == (req.addr_q.size() - 1)) ? 1'b1 : 1'b0;
	        	beat.parent_req = req;

	    	    pipe_mbx.put(beat); // blocks here if data thread hasn't drained the previous beat
    	  	end

			// Drop back to IDLE only once every beat of this item has cleared the pipe.
			$display("WAIT AREA ADDR_QUEUE {%0d} - HRESP_QUEUE {%0d} at %0t", req.addr_q.size(), req.hresp_q.size(), $time);
	      	wait (req.hresp_q.size() == req.addr_q.size());
    	  	vif.HSEL   <= 1'b0;
      		vif.HTRANS <= IDLE;
		end
	endtask

	// ---------------- Address phase: one thread, forever ----------------
  task address_phase_thread();
    forever begin
      if(initial_delay > 0)
        wait(initial_delay == 0);

      seq_item_port.get_next_item(req);
      initial_delay++;
      req.build_beats(); 

      `uvm_info("DRV", $sformatf("Starting %s", req.convert2string()), UVM_MEDIUM)
      `uvm_info("SEQ",$sformatf("ADDR QUEUE SIZE = %0d",req.addr_q.size()),UVM_NONE)
      
      begin
        beat_s prev_beat;
        bit has_prev_beat = 1'b0;
		bit reset_seen = 1'b0;

		//$display("%0s Transaction => BUSY_QUEUE : %0p",req.hwrite?"WRITE":"READ",req.busy_q);

        for (int i = 0; i < req.addr_q.size(); i++) begin
          beat_s curr_beat;

		  // ---- Race the normal wait against a mid-burst reset ----
          fork : reset_race_addr
            begin
              @(posedge vif.HCLK iff vif.HREADY === 1'b1);
            end
            begin
              @(negedge vif.HRESETn);
              reset_seen = 1'b1;
            end
          join_any
          disable reset_race_addr;

		  if (reset_seen) begin
            `uvm_info("DRV", "Reset detected mid-burst -- aborting current transaction", UVM_LOW)
            vif.HSEL   <= 1'b0;
            vif.HTRANS <= IDLE;
            has_prev_beat = 1'b0;
            initial_delay = 0;
            // Item is being abandoned mid-flight; don't call item_done() here --
            // the sequencer/seq side may need its own reset-aware handling,
            // flag this as a known integration point if it causes a hang.

			seq_item_port.item_done();
            break;   // exit the beat loop, fall through to outer forever
          end
          
          // Wait for the bus to be ready to accept a new address phase
          //@(posedge vif.HCLK iff vif.HREADY === 1'b1);

          // If there was a previous beat, its address phase just finished!
          // Hand it to the data thread NOW so it can start its data phase.
          if (has_prev_beat) begin
            pipe_mbx.put(prev_beat); 
          end

		  if (i > 0 && req.busy_q[i] > 0) begin
            for (int b = 0; b < req.busy_q[i]; b++) begin
              // BUSY: hold last driven address/control signals, only HTRANS changes.
              // HADDR/HWRITE/HSIZE/HBURST/HPROT are already sitting at beat i-1's
              // values from the previous iteration -- we only need to switch HTRANS.
              vif.HTRANS <= BUSY;
              @(posedge vif.HCLK iff vif.HREADY === 1'b1);
              `uvm_info("DRV", $sformatf("Inserting BUSY cycle %0d/%0d before beat %0d",
                         b+1, req.busy_q[i], i), UVM_HIGH)
            end
          end


          // Drive the address phase for the current beat
          vif.HSEL   <= 1'b1;
          vif.HTRANS <= req.trans_q[i];
          vif.HADDR  <= req.addr_q[i];
          vif.HWRITE <= req.hwrite;
          vif.HSIZE  <= req.hsize;
          vif.HBURST <= req.hburst;
          vif.HPROT  <= req.hprot;

          // Package the current beat for the data phase
          curr_beat.hwrite     = req.hwrite;
          //curr_beat.wdata      = req.hwrite ? req.wdata_q[i] : '0;
		  curr_beat.address    = req.addr_q[i];
          curr_beat.is_last    = (i == (req.addr_q.size() - 1)) ? 1'b1 : 1'b0;
          curr_beat.parent_req = req;

		  // --- NEW: align write data into the correct byte lane based on HSIZE + address ---
			if (req.hwrite) begin
  				bit [31:0] raw_data;
  				raw_data = req.wdata_q[i];
 	 			case (req.hsize)
    				0: curr_beat.wdata = (raw_data & 32'h0000_00FF) << ((req.addr_q[i][1:0]) * 8);   // byte
    				1: curr_beat.wdata = (raw_data & 32'h0000_FFFF) << ((req.addr_q[i][1])   * 16);  // halfword
    				default: curr_beat.wdata = raw_data;                                              // word
  				endcase
			end else begin
  				curr_beat.wdata = '0;
			end

          // Save it to be handed off at the start of the next cycle
          prev_beat = curr_beat;
          has_prev_beat = 1'b1;
        end

		if (reset_seen) begin
          // Skip the normal end-of-burst wait -- transaction was aborted.
          // Wait for reset to clear before looping back to get_next_item.
          @(posedge vif.HRESETn);
          continue;
        end

        // Wait for the very last address phase to complete
        @(posedge vif.HCLK iff vif.HREADY === 1'b1);
        pipe_mbx.put(prev_beat);

        // Drive IDLE during the final data phase so the bus doesn't falsely repeat the last address
        vif.HSEL   <= 1'b0;
        vif.HTRANS <= IDLE;

        // Now wait for all data phases to complete before finishing the item
        wait (req.hresp_q.size() == req.addr_q.size());
      end
    end
  endtask

  	// ---------------- Data phase: one thread, forever ----------------
  	task data_phase_thread();
    	beat_s beat;
	    
		forever begin
			pipe_mbx.get(beat);
    	  	//@(posedge vif.HCLK iff vif.HREADY === 1'b1);

			if (beat.hwrite) begin
        		vif.HWDATA <= beat.wdata;
				$display("WRITE OPERATION :- ADDRESS [%0h] => HWDATA [%0h]",beat.address,beat.wdata);
			end

			// ---- Race the data-phase completion wait against a reset ----
        	begin
            	bit reset_seen_dp = 1'b0;
	            fork : reset_race_data
    	            begin
        	            @(posedge vif.HCLK iff vif.HREADY === 1'b1);
            	    end
                	begin
                    	@(negedge vif.HRESETn);
	                    reset_seen_dp = 1'b1;
    	            end
        	    join_any
            	disable reset_race_data;

            	if (reset_seen_dp) begin
                	`uvm_info("DRV", "Reset detected during data phase -- discarding in-flight beat", UVM_LOW)
	                // Don't push hresp_q/rdata_q/wdata_q for this beat -- it never
    	            // completed. Also don't call item_done() here; the address-phase
        	        // thread's own abort path already handles that for the owning item.
            	    continue;
	            end	
    	    end

	      	/*@(posedge vif.HCLK iff vif.HREADY === 1'b1); // HRDATA/HRESP valid the cycle the data phase completes
			if (!beat.hwrite)
        		beat.parent_req.rdata_q.push_back(vif.HRDATA);*/

			// Inside data_phase_thread
			if (!beat.hwrite) begin
			    bit [31:0] mask;
			    bit [31:0] clean_data;
    
			    // Create a mask based on HSIZE and the 2 LSBs of HADDR
			    case (beat.parent_req.hsize)
    				0: mask = 32'h0000_00FF << ((beat.address & 2'b11) * 8);
    				1: mask = 32'h0000_FFFF << ((beat.address & 2'b10) * 8);
    				default: mask = 32'hFFFF_FFFF;
				endcase    
			    // Zero out the X's on the inactive lanes
			    clean_data = vif.HRDATA & mask;
				$display("HSIZE = [%0h] -> HADDR = [%0h] | MASK = [%0h] | DATA = [%0h]", beat.parent_req.hsize, beat.address, mask, clean_data);
			    beat.parent_req.rdata_q.push_back(clean_data);
			end
      			
			beat.parent_req.hresp_q.push_back(vif.HRESP);

    	  	`uvm_info("DRV", $sformatf("%s beat done data=0x%0h resp=%0b",
                 beat.hwrite ? "WR" : "RD",
                 beat.hwrite ? beat.wdata : beat.parent_req.rdata_q[$],
                 beat.parent_req.hresp_q[$]), UVM_HIGH)

			if (beat.is_last) begin
				initial_delay--;
        		seq_item_port.item_done();
			end
		end
  endtask
endclass

