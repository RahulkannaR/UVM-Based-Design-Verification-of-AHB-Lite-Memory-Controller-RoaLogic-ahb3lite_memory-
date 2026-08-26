class ahb_reset_read_seq extends ahb_base_seq;
  	`uvm_object_utils(ahb_reset_read_seq)
  	bit[31:0] addr_queue[$];
	bit[2:0] size_queue[$];
	bit [31:0] addr_h;
	bit [2:0]  size_h;

  function new(string name = "ahb_reset_read_seq");
    super.new(name);
  endfunction

  	virtual task body();
    	ahb_seq_item req;

		// ---------------- Write full INCR4 burst first (completes normally) ----------------
    	req = ahb_seq_item::type_id::create("req");
    	start_item(req);
    	if(!req.randomize() with {
      		req.hburst == INCR4;
			req.hwrite == 1'b1;
			req.hsize  == 2'h2;
			req.haddr  == 32'h0000_A000;
		}) `uvm_fatal("SEQ", "Reset-read write failed!")
		addr_queue.push_back(req.haddr);
		size_queue.push_back(req.hsize);
    	finish_item(req);

		// ---------------- Read back the same burst -- reset will interrupt THIS one ----------------
    	req = ahb_seq_item::type_id::create("req");
    	start_item(req);
		addr_h = addr_queue.pop_front();
		size_h = size_queue.pop_front();
		if(!req.randomize() with {
     		req.hburst == INCR4;
			req.hwrite == 1'b0;
			req.haddr  == addr_h;
			req.hsize  == size_h;
		}) `uvm_fatal("SEQ", "Reset-read read failed!")
    	finish_item(req);

		// ---------------- Post-reset sanity write+read ----------------
    	req = ahb_seq_item::type_id::create("req");
    	start_item(req);
    	if(!req.randomize() with {
      		req.hburst == SINGLE;
			req.hwrite == 1'b1;
			req.hsize  == 2'h2;
			req.haddr  == 32'h0000_B000;
		}) `uvm_fatal("SEQ", "Post-reset-read write failed!")
    	finish_item(req);

    	req = ahb_seq_item::type_id::create("req");
    	start_item(req);
    	if(!req.randomize() with {
      		req.hburst == SINGLE;
			req.hwrite == 1'b0;
			req.haddr  == 32'h0000_B000;
			req.hsize  == 2'h2;
		}) `uvm_fatal("SEQ", "Post-reset-read read failed!")
    	finish_item(req);
  	endtask
endclass
