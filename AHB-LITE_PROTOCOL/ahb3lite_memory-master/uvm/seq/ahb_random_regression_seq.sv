class ahb_random_regression_seq extends ahb_base_seq;
  	`uvm_object_utils(ahb_random_regression_seq)
  	bit[31:0] addr_queue[$];
	bit[2:0] size_queue[$];
	bit [31:0] addr_h;
	bit [2:0]  size_h;

  function new(string name = "ahb_random_regression_seq");
    super.new(name);
  endfunction

  	virtual task body();
    	ahb_seq_item req;
		hburst_e bursts[6] = '{SINGLE, INCR, INCR4, INCR16, WRAP4, WRAP16};
		int num_iterations = 10;   // 50 write+read pairs = 100 transactions total

		for (int i = 0; i < num_iterations; i++) begin
			hburst_e chosen_burst;
			bit [2:0] chosen_size;
			bit [31:0] chosen_addr;
			int chosen_incr_len;

			chosen_burst = bursts[$urandom_range(0, 5)];
			chosen_size  = $urandom_range(0, 2);
			chosen_incr_len = $urandom_range(1, 16);
			// keep addresses within your 0x0-0xFFC memory range, word-ish spaced
			// to avoid accidental overlap chaos across iterations
			chosen_addr  = (32'h0000_0000 + (i * 32'h20)) & 32'h0000_0FE0;

			// ---------------- WRITE ----------------
			req = ahb_seq_item::type_id::create("req");
			start_item(req);
			if (chosen_burst == INCR) begin
				if(!req.randomize() with {
					req.hburst   == INCR;
					req.incr_len == chosen_incr_len;
					req.hwrite   == 1'b1;
					req.hsize    == chosen_size;
					req.haddr    == chosen_addr;
				}) `uvm_fatal("SEQ", "Random regression INCR write failed!")
			end else begin
				if(!req.randomize() with {
					req.hburst == chosen_burst;
					req.hwrite == 1'b1;
					req.hsize  == chosen_size;
					req.haddr  == chosen_addr;
				}) `uvm_fatal("SEQ", "Random regression write failed!")
			end
			addr_queue.push_back(req.haddr);
			size_queue.push_back(req.hsize);
			finish_item(req);

			// ---------------- READ back same address ----------------
			req = ahb_seq_item::type_id::create("req");
			start_item(req);
			addr_h = addr_queue.pop_front();
			size_h = size_queue.pop_front();
			if (chosen_burst == INCR) begin
				if(!req.randomize() with {
					req.hburst   == INCR;
					req.incr_len == chosen_incr_len;
					req.hwrite   == 1'b0;
					req.haddr    == addr_h;
					req.hsize    == size_h;
				}) `uvm_fatal("SEQ", "Random regression INCR read failed!")
			end else begin
				if(!req.randomize() with {
					req.hburst == chosen_burst;
					req.hwrite == 1'b0;
					req.haddr  == addr_h;
					req.hsize  == size_h;
				}) `uvm_fatal("SEQ", "Random regression read failed!")
			end
			finish_item(req);
		end
  	endtask
endclass
