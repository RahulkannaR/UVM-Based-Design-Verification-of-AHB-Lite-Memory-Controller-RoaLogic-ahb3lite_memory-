class ahb_scoreboard extends uvm_scoreboard;
  `uvm_component_utils(ahb_scoreboard)
  uvm_analysis_imp #(ahb_seq_item, ahb_scoreboard) ap_imp;

  // Reference memory model, keyed by byte address.
  bit [31:0] mem[bit [31:0]];
  bit        mem_valid[bit [31:0]]; // has this address ever been written?

  int num_beats_checked;
  int num_errors;

  function new(string name, uvm_component parent);
    super.new(name, parent);
    ap_imp = new("ap_imp", this);
  endfunction

  // --------------------------------------------------------------------
  // Helper function: Calculate byte lane mask based on HSIZE and HADDR
  // --------------------------------------------------------------------
  function bit [31:0] get_lane_mask(bit [2:0] hsize, bit [31:0] addr);
    case (hsize)
      0: return 32'h0000_00FF << ((addr & 2'b11) * 8); // 8-bit
      1: return 32'h0000_FFFF << ((addr & 2'b10) * 8); // 16-bit
      default: return 32'hFFFF_FFFF;                   // 32-bit
    endcase
  endfunction

  // Called by the monitor's analysis port for every completed burst.
  function void write(ahb_seq_item txn);
    ahb_seq_item exp;
    bit [31:0]   mask;
    bit [31:0]   masked_exp_data;
    bit [31:0]   masked_got_data;

    // ---- 1. Independently re-derive the expected address sequence.
    //         Catches wrap/incr address-generation bugs in the DUT,
    //         separate from whatever the monitor happened to sample.
    exp = ahb_seq_item::type_id::create("exp_check");
    exp.haddr    = txn.addr_q[0];
    exp.hwrite   = txn.hwrite;
    exp.hsize    = txn.hsize;
    exp.hburst   = txn.hburst;
    exp.incr_len = txn.addr_q.size(); // only used for plain INCR
    exp.build_beats();

    if (exp.addr_q.size() != txn.addr_q.size()) begin
      num_errors++;
      `uvm_error("SB", $sformatf("Beat count mismatch: exp=%0d got=%0d (%s)",
                 exp.addr_q.size(), txn.addr_q.size(), txn.convert2string()))
    end

    foreach (txn.addr_q[i]) begin
      if (i < exp.addr_q.size() && txn.addr_q[i] !== exp.addr_q[i]) begin
        num_errors++;
        `uvm_error("SB", $sformatf("Beat %0d addr mismatch: exp=0x%0h got=0x%0h (burst=%s)",
                   i, exp.addr_q[i], txn.addr_q[i], txn.hburst.name()))
      end
    end

    // ---- 2. Data + response checking.
    if (txn.hwrite) begin
      foreach (txn.addr_q[i]) begin
        num_beats_checked++;
        
        // Generate mask and store ONLY the valid bytes into memory
        mask = get_lane_mask(txn.hsize, txn.addr_q[i]);
        mem[txn.addr_q[i]]       = txn.wdata_q[i] & mask;
        mem_valid[txn.addr_q[i]] = 1'b1;
        
        if (txn.hresp_q[i] !== 1'b0) begin
          num_errors++;
          `uvm_error("SB", $sformatf("Unexpected HRESP=ERROR on write to 0x%0h", txn.addr_q[i]))
        end
      end
    end else begin
      foreach (txn.addr_q[i]) begin
        num_beats_checked++;
        if (!mem_valid.exists(txn.addr_q[i])) begin
          `uvm_warning("SB", $sformatf(
            "Read from 0x%0h before any observed write -- skipping data check", txn.addr_q[i]))
        end else begin
          
          // Generate mask and apply it to BOTH expected memory and read data
          mask = get_lane_mask(txn.hsize, txn.addr_q[i]);
          masked_exp_data = mem[txn.addr_q[i]] & mask;
          masked_got_data = txn.rdata_q[i] & mask;

          if (masked_got_data !== masked_exp_data) begin
            num_errors++;
            // Enhanced error message to show exactly what went wrong
            `uvm_error("SB", $sformatf("Data mismatch @0x%0h: exp=0x%0h got=0x%0h (Raw Exp: 0x%0h, Raw Got: 0x%0h, Mask: 0x%0h)",
                       txn.addr_q[i], masked_exp_data, masked_got_data, mem[txn.addr_q[i]], txn.rdata_q[i], mask))
          end
        end
        
        if (txn.hresp_q[i] !== 1'b0) begin
          num_errors++;
          `uvm_error("SB", $sformatf("Unexpected HRESP=ERROR on read from 0x%0h", txn.addr_q[i]))
        end
      end
    end
  endfunction

  function void report_phase(uvm_phase phase);
    `uvm_info("SB", $sformatf("Scoreboard summary: %0d beats checked, %0d errors",
               num_beats_checked, num_errors), UVM_LOW)
    if (num_errors == 0)
      `uvm_info("SB", "*** TEST PASSED ***", UVM_LOW)
    else
      `uvm_error("SB", $sformatf("*** TEST FAILED: %0d error(s) ***", num_errors))
  endfunction
endclass
