class ahb_wrap16_align_seq extends ahb_base_seq;
  	`uvm_object_utils(ahb_wrap16_align_seq)
  	bit[31:0] addr_queue[$];
	bit[2:0] size_queue[$];
	bit [31:0] addr_h;
	bit [2:0]  size_h;

  function new(string name = "ahb_wrap16_align_seq");
    super.new(name);
  endfunction

  	virtual task body();
    	ahb_seq_item req;

		// ---------------- WRAP16, ALIGNED start (0x8000 is a clean 0x40 boundary) ----------------
    	req = ahb_seq_item::type_id::create("req");
    	start_item(req);
    	if(!req.randomize() with {
      		req.hburst == WRAP16;
			req.hwrite == 1'b1;
			req.hsize  == 2'h2;
			req.haddr  == 32'h0000_8000;
		}) `uvm_fatal("SEQ", "WRAP16 aligned write failed!")
		addr_queue.push_back(req.haddr);
		size_queue.push_back(req.hsize);
    	finish_item(req);

		req = ahb_seq_item::type_id::create("req");
    	start_item(req);
		addr_h = addr_queue.pop_front();
		size_h = size_queue.pop_front();
		if(!req.randomize() with {
     		req.hburst == WRAP16;
			req.hwrite == 1'b0;
			req.haddr  == addr_h;
			req.hsize  == size_h;
		}) `uvm_fatal("SEQ", "WRAP16 aligned read failed!")
    	finish_item(req);

		// ---------------- WRAP16, UNALIGNED start (0x8010 -- 16 bytes into the 0x40 window) ----------------
    	req = ahb_seq_item::type_id::create("req");
    	start_item(req);
    	if(!req.randomize() with {
      		req.hburst == WRAP16;
			req.hwrite == 1'b1;
			req.hsize  == 2'h2;
			req.haddr  == 32'h0000_8010;
		}) `uvm_fatal("SEQ", "WRAP16 unaligned write failed!")
		addr_queue.push_back(req.haddr);
		size_queue.push_back(req.hsize);
    	finish_item(req);

		req = ahb_seq_item::type_id::create("req");
    	start_item(req);
		addr_h = addr_queue.pop_front();
		size_h = size_queue.pop_front();
		if(!req.randomize() with {
     		req.hburst == WRAP16;
			req.hwrite == 1'b0;
			req.haddr  == addr_h;
			req.hsize  == size_h;
		}) `uvm_fatal("SEQ", "WRAP16 unaligned read failed!")
    	finish_item(req);
  	endtask
endclass
