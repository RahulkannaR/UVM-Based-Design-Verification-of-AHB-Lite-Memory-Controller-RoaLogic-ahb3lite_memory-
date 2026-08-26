class ahb_incr_short_seq extends ahb_base_seq;
  	`uvm_object_utils(ahb_incr_short_seq)
  	bit[31:0] addr_queue[$];
	bit[2:0] size_queue[$];
	bit [31:0] addr_h;
	bit [2:0]  size_h;

  function new(string name = "ahb_incr_short_seq");
    super.new(name);
  endfunction

  	virtual task body();
    	ahb_seq_item req;

		// ---------------- INCR, incr_len=1 (single-beat unknown-length burst) ----------------
    	req = ahb_seq_item::type_id::create("req");
    	start_item(req);
    	if(!req.randomize() with {
      		req.hburst   == INCR;
      		req.incr_len == 1;
			req.hwrite   == 1'b1;
			req.hsize    == 2'h2;
			req.haddr    == 32'h0000_9000;
		}) `uvm_fatal("SEQ", "INCR incr_len=1 write failed!")
		addr_queue.push_back(req.haddr);
		size_queue.push_back(req.hsize);
    	finish_item(req);

		req = ahb_seq_item::type_id::create("req");
    	start_item(req);
		addr_h = addr_queue.pop_front();
		size_h = size_queue.pop_front();
		if(!req.randomize() with {
     		req.hburst   == INCR;
			req.hwrite   == 1'b0;
			req.incr_len == 1;
			req.haddr    == addr_h;
			req.hsize    == size_h;
		}) `uvm_fatal("SEQ", "INCR incr_len=1 read failed!")
    	finish_item(req);

		// ---------------- INCR, incr_len=2 (smallest burst with a real SEQ beat) ----------------
    	req = ahb_seq_item::type_id::create("req");
    	start_item(req);
    	if(!req.randomize() with {
      		req.hburst   == INCR;
      		req.incr_len == 2;
			req.hwrite   == 1'b1;
			req.hsize    == 2'h2;
			req.haddr    == 32'h0000_9100;
		}) `uvm_fatal("SEQ", "INCR incr_len=2 write failed!")
		addr_queue.push_back(req.haddr);
		size_queue.push_back(req.hsize);
    	finish_item(req);

		req = ahb_seq_item::type_id::create("req");
    	start_item(req);
		addr_h = addr_queue.pop_front();
		size_h = size_queue.pop_front();
		if(!req.randomize() with {
     		req.hburst   == INCR;
			req.hwrite   == 1'b0;
			req.incr_len == 2;
			req.haddr    == addr_h;
			req.hsize    == size_h;
		}) `uvm_fatal("SEQ", "INCR incr_len=2 read failed!")
    	finish_item(req);
  	endtask
endclass
