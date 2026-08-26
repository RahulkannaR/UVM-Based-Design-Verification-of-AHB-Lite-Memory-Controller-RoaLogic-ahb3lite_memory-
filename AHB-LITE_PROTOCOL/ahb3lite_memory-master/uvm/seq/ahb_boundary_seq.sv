class ahb_boundary_seq extends ahb_base_seq;
  	`uvm_object_utils(ahb_boundary_seq)
  	bit[31:0] addr_queue[$];
	bit[2:0] size_queue[$];
	bit [31:0] addr_h;
	bit [2:0]  size_h;

  function new(string name = "ahb_boundary_seq");
    super.new(name);
  endfunction

  	virtual task body();
    	ahb_seq_item req;

		// ---------------- First-address SINGLE write/read ----------------
    	req = ahb_seq_item::type_id::create("req");
    	start_item(req);
    	if(!req.randomize() with {
      		req.hburst == SINGLE;
			req.hwrite == 1'b1;
			req.hsize  == 2'h2;
			req.haddr  == 32'h0000_0000;
		}) `uvm_fatal("SEQ", "Boundary first-addr write failed!")
		addr_queue.push_back(req.haddr);
		size_queue.push_back(req.hsize);
    	finish_item(req);

		req = ahb_seq_item::type_id::create("req");
    	start_item(req);
		addr_h = addr_queue.pop_front();
		size_h = size_queue.pop_front();
		if(!req.randomize() with {
     		req.hburst == SINGLE;
			req.hwrite == 1'b0;
			req.haddr  == addr_h;
			req.hsize  == size_h;
		}) `uvm_fatal("SEQ", "Boundary first-addr read failed!")
    	finish_item(req);

		// ---------------- Last valid word SINGLE write/read ----------------
    	req = ahb_seq_item::type_id::create("req");
    	start_item(req);
    	if(!req.randomize() with {
      		req.hburst == SINGLE;
			req.hwrite == 1'b1;
			req.hsize  == 2'h2;
			req.haddr  == 32'h0000_0FFC;   // last valid word: (1024*4)-4
		}) `uvm_fatal("SEQ", "Boundary last-addr write failed!")
		addr_queue.push_back(req.haddr);
		size_queue.push_back(req.hsize);
    	finish_item(req);

		req = ahb_seq_item::type_id::create("req");
    	start_item(req);
		addr_h = addr_queue.pop_front();
		size_h = size_queue.pop_front();
		if(!req.randomize() with {
     		req.hburst == SINGLE;
			req.hwrite == 1'b0;
			req.haddr  == addr_h;
			req.hsize  == size_h;
		}) `uvm_fatal("SEQ", "Boundary last-addr read failed!")
    	finish_item(req);

		// ---------------- INCR4 write/read ending exactly at last valid word ----------------
    	req = ahb_seq_item::type_id::create("req");
    	start_item(req);
    	if(!req.randomize() with {
      		req.hburst == INCR4;
			req.hwrite == 1'b1;
			req.hsize  == 2'h2;
			req.haddr  == 32'h0000_0FF0;   // FF0,FF4,FF8,FFC -- lands exactly on last word
		}) `uvm_fatal("SEQ", "Boundary INCR4-to-edge write failed!")
		addr_queue.push_back(req.haddr);
		size_queue.push_back(req.hsize);
    	finish_item(req);

		req = ahb_seq_item::type_id::create("req");
    	start_item(req);
		addr_h = addr_queue.pop_front();
		size_h = size_queue.pop_front();
		if(!req.randomize() with {
     		req.hburst == INCR4;
			req.hwrite == 1'b0;
			req.haddr  == addr_h;
			req.hsize  == size_h;
		}) `uvm_fatal("SEQ", "Boundary INCR4-to-edge read failed!")
    	finish_item(req);
  	endtask
endclass
