class ahb_back_to_back_seq extends ahb_base_seq;
  	`uvm_object_utils(ahb_back_to_back_seq)
  	bit[31:0] addr_queue[$];
	bit[2:0] size_queue[$];
	bit [31:0] addr_h;
	bit [2:0]  size_h;

  function new(string name = "ahb_back_to_back_seq");
    super.new(name);
  endfunction

  	virtual task body();
    	ahb_seq_item req;

		// ---------------- BURST 1: WRAP4 write, no gap after ----------------
    	req = ahb_seq_item::type_id::create("req");
    	start_item(req);
    	if(!req.randomize() with {
      		req.hburst   == WRAP4;
			req.hwrite   == 1'b1;
			req.hsize    == 2'h2;
			req.haddr    == 32'h0000_3010;
		}) `uvm_fatal("SEQ", "B2B Burst1 Write Failed!")
    	finish_item(req);

		// ---------------- BURST 2: INCR4 write, immediately after Burst 1 ----------------
		// No delay/idle inserted between these two -- last beat of Burst 1's
		// address phase and first beat of Burst 2's address phase should
		// land on adjacent HCLK edges, same pipeline-boundary stress as
		// the WRAP4 bug you originally found.
    	req = ahb_seq_item::type_id::create("req");
    	start_item(req);
    	if(!req.randomize() with {
      		req.hburst   == INCR4;
			req.hwrite   == 1'b1;
			req.hsize    == 2'h2;
			req.haddr    == 32'h0000_3020;
		}) `uvm_fatal("SEQ", "B2B Burst2 Write Failed!")
		addr_queue.push_back(32'h0000_3010);
		size_queue.push_back(2'h2);
		addr_queue.push_back(req.haddr);
		size_queue.push_back(req.hsize);
    	finish_item(req);

		// ---------------- READ back Burst 1's data, immediately followed by Burst 2's ----------------
    	req = ahb_seq_item::type_id::create("req");
    	start_item(req);
		addr_h = addr_queue.pop_front();
		size_h = size_queue.pop_front();
		if(!req.randomize() with {
     		req.hburst   == WRAP4;
			req.hwrite   == 1'b0;
			req.haddr    == addr_h;
			req.hsize    == size_h;
		}) `uvm_fatal("SEQ", "B2B Burst1 Read Failed!")
    	finish_item(req);

    	req = ahb_seq_item::type_id::create("req");
    	start_item(req);
		addr_h = addr_queue.pop_front();
		size_h = size_queue.pop_front();
		if(!req.randomize() with {
     		req.hburst   == INCR4;
			req.hwrite   == 1'b0;
			req.haddr    == addr_h;
			req.hsize    == size_h;
		}) `uvm_fatal("SEQ", "B2B Burst2 Read Failed!")
    	finish_item(req);
  	endtask
endclass
