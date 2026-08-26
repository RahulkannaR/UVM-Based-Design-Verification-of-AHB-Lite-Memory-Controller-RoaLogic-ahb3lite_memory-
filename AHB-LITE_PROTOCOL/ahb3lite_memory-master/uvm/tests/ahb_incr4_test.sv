class ahb_incr4_test extends ahb_base_test;
  	`uvm_component_utils(ahb_incr4_test)

	ahb_incr4_seq seq;

  	function new(string name = "ahb_incr4_test", uvm_component parent = null);
    	super.new(name, parent);

    	seq = ahb_incr4_seq::type_id::create("seq");
	endfunction

  	virtual task run_phase(uvm_phase phase);
    	phase.raise_objection(this);

    	seq.start(env.agt.sqr);

    	phase.drop_objection(this);
  	endtask
endclass
