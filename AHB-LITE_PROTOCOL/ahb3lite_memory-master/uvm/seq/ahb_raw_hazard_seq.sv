class ahb_raw_hazard_seq extends ahb_base_seq;
  	`uvm_object_utils(ahb_raw_hazard_seq)
  	bit[31:0] addr_queue[$];
	bit[2:0] size_queue[$];
	bit [31:0] addr_h;
	bit [2:0]  size_h;
	bit [31:0] target_addr;

  function new(string name = "ahb_raw_hazard_seq");
    super.new(name);
  endfunction

  	virtual task body();
    	ahb_seq_item req;
		target_addr = 32'h0000_2000;   // fixed, word-aligned target for the hazard

		// ---------------- WRITE (SINGLE) to target_addr ----------------
    	req = ahb_seq_item::type_id::create("req");
    	start_item(req);
    	if(!req.randomize() with {
      		req.hburst   == SINGLE;
			req.hwrite   == 1'b1;
			req.hsize    == 2'h2;      // word, keeps this simple/unambiguous
			req.haddr    == target_addr;
		}) begin
			`uvm_fatal("SEQ", "RAW_HAZARD Write Sequence Failed!")
		end
		addr_queue.push_back(req.haddr);
		size_queue.push_back(req.hsize);
    	finish_item(req);

		// ---------------- READ (SINGLE) same target_addr, back-to-back ----------------
		// No delay inserted between write and read items -- the driver's
		// address_phase_thread will issue this read's address phase
		// immediately after the write's, exactly the same-cycle-adjacent
		// timing the RTL's contention/bypass logic is meant to handle.
		req = ahb_seq_item::type_id::create("req");
    	start_item(req);
		addr_h = addr_queue.pop_front();
		size_h = size_queue.pop_front();
		if(!req.randomize() with {
     		req.hburst   == SINGLE;
			req.hwrite   == 1'b0;
			req.haddr    == addr_h;
			req.hsize    == size_h;
		}) begin
		 	`uvm_fatal("SEQ", "RAW_HAZARD Read Sequence Failed!")
		end
		finish_item(req);

		// ---------------- Bonus: different-address read right after,  ----------------
		// confirms the bypass does NOT falsely trigger on a non-matching address
		req = ahb_seq_item::type_id::create("req");
    	start_item(req);
		if(!req.randomize() with {
     		req.hburst   == SINGLE;
			req.hwrite   == 1'b0;
			req.haddr    == (target_addr + 32'h100);   // clearly different word
			req.hsize    == 2'h2;
		}) begin
		 	`uvm_fatal("SEQ", "RAW_HAZARD Negative-Case Read Failed!")
		end
		finish_item(req);
  	endtask
endclass
