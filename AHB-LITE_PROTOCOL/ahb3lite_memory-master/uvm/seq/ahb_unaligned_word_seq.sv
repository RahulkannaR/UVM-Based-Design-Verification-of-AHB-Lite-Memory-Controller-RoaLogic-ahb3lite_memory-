class ahb_unaligned_word_seq extends ahb_base_seq;
  	`uvm_object_utils(ahb_unaligned_word_seq)
  	bit[31:0] addr_queue[$];
	bit[2:0] size_queue[$];
	bit [31:0] addr_h;
	bit [2:0]  size_h;

  function new(string name = "ahb_unaligned_word_seq");
    super.new(name);
  endfunction

  	virtual task body();
    	ahb_seq_item req;

		// Word-size (HSIZE=2, 4 bytes) transfer at a NON-4-byte-aligned address.
		// This is illegal per strict AHB master behavior -- exploring DUT
		// response only, not asserting a "correct" expected value.
    	req = ahb_seq_item::type_id::create("req");
    	start_item(req);
		req.hsize.rand_mode(0);
		req.haddr.rand_mode(0);
    	if(!req.randomize() with {
      		req.hburst == SINGLE;
			req.hwrite == 1'b1;
		}) `uvm_fatal("SEQ", "Unaligned word write failed!")
		req.hsize = 2'h2;
		req.haddr = 32'h0000_D001;
		addr_queue.push_back(req.haddr);
		size_queue.push_back(req.hsize);
    	finish_item(req);

		req = ahb_seq_item::type_id::create("req");
    	start_item(req);
		req.hsize.rand_mode(0);
		req.haddr.rand_mode(0);
		if(!req.randomize() with {
     		req.hburst == SINGLE;
			req.hwrite == 1'b0;
		}) `uvm_fatal("SEQ", "Unaligned word read failed!")
		req.haddr = addr_queue.pop_front();
		req.hsize = size_queue.pop_front();
    	finish_item(req);
  	endtask
endclass
