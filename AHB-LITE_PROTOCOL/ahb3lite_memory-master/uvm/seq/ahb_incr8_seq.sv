class ahb_incr8_seq extends ahb_base_seq;
  	`uvm_object_utils(ahb_incr8_seq)
  	bit[31:0] addr_queue[$];
	bit[2:0] size_queue[$];
	bit [31:0] addr_h;
	bit [2:0]  size_h;

  function new(string name = "ahb_incr8_seq");
    super.new(name);
  endfunction

  	virtual task body();
    	ahb_seq_item req;

		//HSIZE = WORD
    	req = ahb_seq_item::type_id::create("req");

    	start_item(req);
    	if(!req.randomize() with {
      		req.hburst   == INCR8;
			req.hwrite   == 1'b1;
			req.hsize    == 2'h2;
		}) begin
			`uvm_fatal("SEQ", "INCR8 Sequence Failed!")
		end
		addr_queue.push_back(req.haddr);
		size_queue.push_back(req.hsize);
    	finish_item(req);
		req = ahb_seq_item::type_id::create("req");
    
    	start_item(req);
		addr_h = addr_queue.pop_front();
		size_h = size_queue.pop_front();
		if(!req.randomize() with {
     		req.hburst   == INCR8;
			req.hwrite   == 1'b0;
			req.haddr    == addr_h;
			req.hsize    == size_h;
		}) begin
		 	`uvm_fatal("SEQ", "INCR8 Sequence Failed!")
		end
		finish_item(req);

		//HSIZE = HALF-WORD
			req = ahb_seq_item::type_id::create("req");

    	start_item(req);
    	if(!req.randomize() with {
      		req.hburst   == INCR8;
			req.hwrite   == 1'b1;
			req.hsize    == 2'h1;
		}) begin
			`uvm_fatal("SEQ", "INCR8 Sequence Failed!")
		end
		addr_queue.push_back(req.haddr);
		size_queue.push_back(req.hsize);
    	finish_item(req);
		req = ahb_seq_item::type_id::create("req");
    
    	start_item(req);
		addr_h = addr_queue.pop_front();
		size_h = size_queue.pop_front();
		if(!req.randomize() with {
     		req.hburst   == INCR8;
			req.hwrite   == 1'b0;
			req.haddr    == addr_h;
			req.hsize    == size_h;
		}) begin
		 	`uvm_fatal("SEQ", "INCR8 Sequence Failed!")
		end
		finish_item(req);

		//HSIZE = BYTE
			req = ahb_seq_item::type_id::create("req");

    	start_item(req);
    	if(!req.randomize() with {
      		req.hburst   == INCR8;
			req.hwrite   == 1'b1;
			req.hsize    == 2'h0;
		}) begin
			`uvm_fatal("SEQ", "INCR8 Sequence Failed!")
		end
		addr_queue.push_back(req.haddr);
		size_queue.push_back(req.hsize);
    	finish_item(req);
		req = ahb_seq_item::type_id::create("req");
    
    	start_item(req);
		addr_h = addr_queue.pop_front();
		size_h = size_queue.pop_front();
		if(!req.randomize() with {
     		req.hburst   == INCR8;
			req.hwrite   == 1'b0;
			req.haddr    == addr_h;
			req.hsize    == size_h;
		}) begin
		 	`uvm_fatal("SEQ", "INCR8 Sequence Failed!")
		end
		finish_item(req);

  	endtask
endclass
