class ahb_busy_seq extends ahb_base_seq;
  	`uvm_object_utils(ahb_busy_seq)
  	bit[31:0] addr_queue[$];
	bit[2:0] size_queue[$];
	bit [31:0] addr_h;
	bit [2:0]  size_h;

  function new(string name = "ahb_busy_seq");
    super.new(name);
  endfunction

  	virtual task body();
    	ahb_seq_item req;

		// ---------------- WRITE: INCR4, BUSY inserted before beat 2 (2 cycles) ----------------
    	req = ahb_seq_item::type_id::create("req");
    	start_item(req);
    	if(!req.randomize() with {
      		req.hburst   == INCR4;
			req.hwrite   == 1'b1;
			req.hsize    == 2'h2;
			req.haddr    == 32'h0000_4000;
		}) `uvm_fatal("SEQ", "BUSY Write Sequence Failed!")
		req.busy_q = '{0,2,0,0};   // 2 BUSY cycles before beat index 1
		$display("SEQ SIDE -- WRITE busy_q just set to: %0p", req.busy_q);
		addr_queue.push_back(req.haddr);
		size_queue.push_back(req.hsize);
    	finish_item(req);

		// ---------------- READ back, BUSY inserted before beat 3 (1 cycle) this time ----------------
		// Deliberately different beat/pattern than the write, to confirm
		// address/data alignment survives BUSY regardless of which beat it hits.
		req = ahb_seq_item::type_id::create("req");
    	start_item(req);
		addr_h = addr_queue.pop_front();
		size_h = size_queue.pop_front();
		if(!req.randomize() with {
     		req.hburst   == INCR4;
			req.hwrite   == 1'b0;
			req.haddr    == addr_h;
			req.hsize    == size_h;
		}) `uvm_fatal("SEQ", "BUSY Read Sequence Failed!")
		req.busy_q = '{0,0,1,0};   // 1 BUSY cycle before beat index 2
		$display("SEQ SIDE -- READ busy_q just set to: %0p", req.busy_q);
    	finish_item(req);
  	endtask
endclass
