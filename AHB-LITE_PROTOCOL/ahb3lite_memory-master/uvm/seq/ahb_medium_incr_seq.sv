class ahb_medium_incr_seq extends ahb_base_seq;
  	`uvm_object_utils(ahb_medium_incr_seq)
  	int burst_length;

  	bit[31:0] addr_queue[$];
	bit[2:0] size_queue[$];
	bit [31:0] addr_h;
	bit [2:0]  size_h;

  function new(string name = "ahb_medium_incr_seq");
    super.new(name);
  endfunction

  	virtual task body();
    	ahb_seq_item req;
    	req = ahb_seq_item::type_id::create("req");

		burst_length = $urandom_range(3, 8);
	
    	start_item(req);
    	if(!req.randomize() with {
      		req.hburst   == INCR;
      		req.incr_len == burst_length;
			req.hwrite   == 1'b1;
			req.hsize    == 2'h1;
		}) begin
			`uvm_fatal("SEQ", "INCR Sequence Failed!")
		end

		addr_queue.push_back(req.haddr);
		size_queue.push_back(req.hsize);

    	finish_item(req);

		req = ahb_seq_item::type_id::create("req");
    
    	start_item(req);

		addr_h = addr_queue.pop_front();
		size_h = size_queue.pop_front();

		if(!req.randomize() with {
     		req.hburst   == INCR; // SINGLE
			req.hwrite   == 1'b0;
			req.incr_len == burst_length;
			req.haddr    == addr_h;
			req.hsize    == size_h;
		}) begin
		 	`uvm_fatal("SEQ", "INCR Sequence Failed!")
		end

		finish_item(req);

    	//`uvm_info("INCR_SEQ", $sformatf("Sent %0d-beat INCR %s burst starting at 0x%0h", req.addr_q.size(), req.hwrite ? "WRITE" : "READ", req.haddr), UVM_LOW)
  	endtask
endclass
