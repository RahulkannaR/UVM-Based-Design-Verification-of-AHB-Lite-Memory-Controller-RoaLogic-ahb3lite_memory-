class ahb_wrap16_align_test extends ahb_base_test;
  	`uvm_component_utils(ahb_wrap16_align_test)

  function new(string name = "ahb_wrap16_align_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  	virtual task run_phase(uvm_phase phase);
    	ahb_wrap16_align_seq seq;
    	phase.raise_objection(this);
    	seq = ahb_wrap16_align_seq::type_id::create("seq");
    	seq.start(env.agt.sqr);
    	phase.drop_objection(this);
  	endtask
endclass
