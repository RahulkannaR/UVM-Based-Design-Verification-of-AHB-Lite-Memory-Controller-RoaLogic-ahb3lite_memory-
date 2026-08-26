class ahb_reset_test extends ahb_base_test;
  	`uvm_component_utils(ahb_reset_test)

  	function new(string name = "ahb_reset_test", uvm_component parent = null);
    	super.new(name, parent);
  	endfunction

	virtual task run_phase(uvm_phase phase);
    	ahb_reset_seq seq;
	    phase.raise_objection(this);

	    seq = ahb_reset_seq::type_id::create("seq");
    	fork
        	seq.start(env.agt.sqr);
	    join_none

    	#125ns;   // land inside the INCR4 burst

	    `uvm_info("TEST", "Triggering mid-burst reset pulse", UVM_LOW)
    	env.agt.drv.vif.assert_reset_pulse(2);   // 2-cycle low pulse, then back high
	    `uvm_info("TEST", "Reset pulse complete", UVM_LOW)

    	#500ns;
	    phase.drop_objection(this);
	endtask	
endclass
