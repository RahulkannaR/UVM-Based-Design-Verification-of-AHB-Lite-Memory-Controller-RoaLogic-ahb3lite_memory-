class ahb_unaligned_word_test extends ahb_base_test;
  	`uvm_component_utils(ahb_unaligned_word_test)

  function new(string name = "ahb_unaligned_word_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  	virtual task run_phase(uvm_phase phase);
    	ahb_unaligned_word_seq seq;
    	phase.raise_objection(this);
    	seq = ahb_unaligned_word_seq::type_id::create("seq");
    	seq.start(env.agt.sqr);
    	phase.drop_objection(this);
  	endtask
endclass
