class ahb_wrap8_seq extends ahb_base_seq;
  	`uvm_object_utils(ahb_wrap8_seq)
  	bit[31:0] addr_queue[$];
	bit[2:0] size_queue[$];
	bit [31:0] addr_h;
	bit [2:0]  size_h;

	ahb_seq_item req;

  function new(string name = "ahb_wrap8_seq");
    super.new(name);
  endfunction

  	virtual task body();
  
		//HSIZE = WORD
		req = ahb_seq_item::type_id::create("req");
    	start_item(req);
    	if(!req.randomize() with {
      		req.hburst   == WRAP8;
			req.hwrite   == 1'b1;
			req.hsize    == 2'h2;
		}) begin
			`uvm_fatal("SEQ", "WRAP8 Sequence Failed!")
		end
		addr_queue.push_back(req.haddr);
		size_queue.push_back(req.hsize);
    	finish_item(req);
		
		req = ahb_seq_item::type_id::create("req");
    	start_item(req);
		addr_h = addr_queue.pop_front();
		size_h = size_queue.pop_front();
		if(!req.randomize() with {
     		req.hburst   == WRAP8;
			req.hwrite   == 1'b0;
			req.haddr    == addr_h;
			req.hsize    == size_h;
		}) begin
		 	`uvm_fatal("SEQ", "WRAP8 Sequence Failed!")
		end
		finish_item(req);

		//HSIZE = HALF-WORD
		req = ahb_seq_item::type_id::create("req");
    	start_item(req);
    	if(!req.randomize() with {
      		req.hburst   == WRAP8;
			req.hwrite   == 1'b1;
			req.hsize    == 2'h1;
		}) begin
			`uvm_fatal("SEQ", "WRAP8 Sequence Failed!")
		end
		addr_queue.push_back(req.haddr);
		size_queue.push_back(req.hsize);
    	finish_item(req);
		
		req = ahb_seq_item::type_id::create("req");
    	start_item(req);
		addr_h = addr_queue.pop_front();
		size_h = size_queue.pop_front();
		if(!req.randomize() with {
     		req.hburst   == WRAP8;
			req.hwrite   == 1'b0;
			req.haddr    == addr_h;
			req.hsize    == size_h;
		}) begin
		 	`uvm_fatal("SEQ", "WRAP8 Sequence Failed!")
		end
		finish_item(req);

		//HSIZE = BYTE
		req = ahb_seq_item::type_id::create("req");
    	start_item(req);
    	if(!req.randomize() with {
      		req.hburst   == WRAP8;
			req.hwrite   == 1'b1;
			req.hsize    == 2'h0;
		}) begin
			`uvm_fatal("SEQ", "WRAP8 Sequence Failed!")
		end
		addr_queue.push_back(req.haddr);
		size_queue.push_back(req.hsize);
    	finish_item(req);
		
		req = ahb_seq_item::type_id::create("req");
    	start_item(req);
		addr_h = addr_queue.pop_front();
		size_h = size_queue.pop_front();
		if(!req.randomize() with {
     		req.hburst   == WRAP8;
			req.hwrite   == 1'b0;
			req.haddr    == addr_h;
			req.hsize    == size_h;
		}) begin
		 	`uvm_fatal("SEQ", "WRAP8 Sequence Failed!")
		end
		finish_item(req);


  	endtask
endclass
