class ahb_hresp_check_seq extends ahb_base_seq;
  	`uvm_object_utils(ahb_hresp_check_seq)
  	bit[31:0] addr_queue[$];
	bit[2:0] size_queue[$];
	bit [31:0] addr_h;
	bit [2:0]  size_h;

  function new(string name = "ahb_hresp_check_seq");
    super.new(name);
  endfunction

  	virtual task body();
    	ahb_seq_item req;

		// A handful of varied write/read pairs across burst types + sizes,
		// purely to exercise HRESP sampling across different transaction
		// shapes and confirm okay_seen registers consistently in coverage.
		hburst_e bursts[4] = '{SINGLE, INCR4, WRAP4, INCR16};
		bit [2:0] sizes[3]  = '{0, 1, 2};

		foreach (bursts[b]) begin
			foreach (sizes[s]) begin
				req = ahb_seq_item::type_id::create("req");
				start_item(req);
				if(!req.randomize() with {
					req.hburst == bursts[b];
					req.hwrite == 1'b1;
					req.hsize  == sizes[s];
					req.haddr  == (32'h0000_7000 + (b*32'h100) + (s*32'h40));
				}) `uvm_fatal("SEQ", "HRESP-check write failed!")
				addr_queue.push_back(req.haddr);
				size_queue.push_back(req.hsize);
				finish_item(req);

				req = ahb_seq_item::type_id::create("req");
				start_item(req);
				addr_h = addr_queue.pop_front();
				size_h = size_queue.pop_front();
				if(!req.randomize() with {
					req.hburst == bursts[b];
					req.hwrite == 1'b0;
					req.haddr  == addr_h;
					req.hsize  == size_h;
				}) `uvm_fatal("SEQ", "HRESP-check read failed!")
				finish_item(req);
			end
		end
  	endtask
endclass
