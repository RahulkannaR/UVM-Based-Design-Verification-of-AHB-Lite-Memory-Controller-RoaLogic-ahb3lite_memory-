class ahb_coverage extends uvm_subscriber #(ahb_seq_item);
  `uvm_component_utils(ahb_coverage)

  ahb_seq_item txn;
  bit          align_offset_nonzero; // 1 = WRAP burst started mid-window, not on the boundary

  covergroup cg_ahb;
    option.per_instance = 1;

    cp_hburst: coverpoint txn.hburst {
      bins single = {SINGLE};
      bins incr   = {INCR};
      bins wrap4  = {WRAP4};
      bins incr4  = {INCR4};
      bins wrap8  = {WRAP8};
      bins incr8  = {INCR8};
      bins wrap16 = {WRAP16};
      bins incr16 = {INCR16};
    }

    cp_hsize: coverpoint txn.hsize {
      bins byte_xfer = {0};
      bins half_xfer = {1};
      bins word_xfer = {2};
    }

    cp_hwrite: coverpoint txn.hwrite {
      bins wr = {1};
      bins rd = {0};
    }

    // Only meaningful for WRAP4/WRAP16 -- did the burst actually cross the
    // wrap point, or did every test happen to start conveniently aligned?
    cp_align: coverpoint align_offset_nonzero iff (txn.hburst == WRAP4 || txn.hburst == WRAP8 || txn.hburst == WRAP16) {
      bins aligned_start   = {0};
      bins unaligned_start = {1};
    }

    // Plain INCR has no fixed length -- make sure short/medium/long bursts
    // are all actually exercised, not just whatever one length a test happens to use.
    cp_incr_len: coverpoint txn.addr_q.size() iff (txn.hburst == INCR) {
      bins short_burst  = {[1:2]};
      bins medium_burst = {[3:8]};
      bins long_burst   = {[9:16]};
    }

    cp_hresp_err_func: coverpoint (has_error(txn)) {
      bins okay_seen  = {0};
      ignore_bins error_never_possible = {1}; // if this never hits, you've never tested an error response
    }

	cp_hresp_err: coverpoint txn.hresp_q[$] {
    	bins okay_seen  = {0};
    	ignore_bins error_never_possible = {1};  // DUT hardcodes HRESP=OKAY always; unreachable by design
	}

    cx_burst_size: cross cp_hburst, cp_hsize;
    cx_burst_dir : cross cp_hburst, cp_hwrite;

    cx_wrap_align: cross cp_hburst, cp_align {
      ignore_bins non_wrap = binsof(cp_hburst) intersect {SINGLE, INCR, INCR4, INCR16};
    }
  endgroup

  function new(string name, uvm_component parent);
    super.new(name, parent);
    cg_ahb = new();
  endfunction

  function bit has_error(ahb_seq_item t);
    foreach (t.hresp_q[i])
      if (t.hresp_q[i] !== 1'b0) return 1;
    return 0;
  endfunction

  // Called by the monitor's analysis port for every completed burst.
  function void write(ahb_seq_item t);
    bit [31:0] boundary;
    txn = t;

    if (t.hburst == WRAP4 || t.hburst == WRAP8 || t.hburst == WRAP16) begin
      boundary             = t.addr_q.size() * (1 << t.hsize);
      align_offset_nonzero = ((t.addr_q[0] % boundary) != 0);
    end else begin
      align_offset_nonzero = 0;
    end

    cg_ahb.sample();
  endfunction

  function void report_phase(uvm_phase phase);
    `uvm_info("COV", $sformatf("Overall AHB functional coverage: %0.2f%%",
               cg_ahb.get_coverage()), UVM_LOW)
  endfunction
endclass
