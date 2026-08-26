class ahb_cross_boundary_seq extends ahb_base_seq;
  	`uvm_object_utils(ahb_cross_boundary_seq)
  	bit[31:0] addr_queue[$];
	bit[2:0] size_queue[$];
	bit [31:0] addr_h;
	bit [2:0]  size_h;

  function new(string name = "ahb_cross_boundary_seq");
    super.new(name);
  endfunction

  	virtual task body();
    	ahb_seq_item req;

		// Deliberately mid-word start (halfword-aligned, NOT word-aligned)
		// so a 4-beat halfword INCR burst straddles a word boundary.
		bit [31:0] start_addr = 32'h0000_1002;

		// ---------------- WRITE burst ----------------
    	req = ahb_seq_item::type_id::create("req");
    	start_item(req);
    	if(!req.randomize() with {
      		req.hburst   == INCR;
      		req.incr_len == 4;
			req.hwrite   == 1'b1;
			req.hsize    == 2'h1;   // halfword
			req.haddr    == start_addr;
		}) begin
			`uvm_fatal("SEQ", "CROSS_BOUNDARY Write Sequence Failed!")
		end
		addr_queue.push_back(req.haddr);
		size_queue.push_back(req.hsize);
    	finish_item(req);

		// ---------------- READ burst, same start address ----------------
		req = ahb_seq_item::type_id::create("req");
    	start_item(req);
		addr_h = addr_queue.pop_front();
		size_h = size_queue.pop_front();
		if(!req.randomize() with {
     		req.hburst   == INCR;
			req.hwrite   == 1'b0;
			req.incr_len == 4;
			req.haddr    == addr_h;
			req.hsize    == size_h;
		}) begin
		 	`uvm_fatal("SEQ", "CROSS_BOUNDARY Read Sequence Failed!")
		end
		finish_item(req);
  	endtask
endclass
