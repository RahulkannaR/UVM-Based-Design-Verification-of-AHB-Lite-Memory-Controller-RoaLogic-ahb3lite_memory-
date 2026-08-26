class ahb_reset_seq extends ahb_base_seq;
  	`uvm_object_utils(ahb_reset_seq)

  function new(string name = "ahb_reset_seq");
    super.new(name);
  endfunction

  	virtual task body();
    	ahb_seq_item req;

		// Start an INCR4 write burst -- we'll yank reset partway through
		// this from the TEST class (which has access to vif), not here.
    	req = ahb_seq_item::type_id::create("req");
    	start_item(req);
    	if(!req.randomize() with {
      		req.hburst == INCR4;
			req.hwrite == 1'b1;
			req.hsize  == 2'h2;
			req.haddr  == 32'h0000_5000;
		}) `uvm_fatal("SEQ", "Reset-mid-burst write failed to randomize!")
    	finish_item(req);

		// ---------------- Post-reset sanity transaction ----------------
		// A completely fresh SINGLE write+read, run AFTER reset has been
		// deasserted, to confirm normal operation resumes cleanly.
    	req = ahb_seq_item::type_id::create("req");
    	start_item(req);
    	if(!req.randomize() with {
      		req.hburst == SINGLE;
			req.hwrite == 1'b1;
			req.hsize  == 2'h2;
			req.haddr  == 32'h0000_6000;
		}) `uvm_fatal("SEQ", "Post-reset write failed!")
    	finish_item(req);

    	req = ahb_seq_item::type_id::create("req");
    	start_item(req);
    	if(!req.randomize() with {
      		req.hburst == SINGLE;
			req.hwrite == 1'b0;
			req.haddr  == 32'h0000_6000;
			req.hsize  == 2'h2;
		}) `uvm_fatal("SEQ", "Post-reset read failed!")
    	finish_item(req);
  	endtask
endclass
