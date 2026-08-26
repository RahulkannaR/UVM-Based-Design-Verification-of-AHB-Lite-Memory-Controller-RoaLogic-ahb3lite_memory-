class ahb_reset_read_test extends ahb_base_test;
  	`uvm_component_utils(ahb_reset_read_test)

  function new(string name = "ahb_reset_read_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  	virtual task run_phase(uvm_phase phase);
    	ahb_reset_read_seq seq;
    	phase.raise_objection(this);

		seq = ahb_reset_read_seq::type_id::create("seq");
		fork
			seq.start(env.agt.sqr);
		join_none

		// Let the WRITE burst complete fully (4 beats, ~40ns from your prior
		// timing), then land inside the READ burst this time.
		#195ns;   // adjust if your write burst's actual completion time differs

		`uvm_info("TEST", "Triggering mid-READ-burst reset pulse", UVM_LOW)
		env.agt.drv.vif.assert_reset_pulse(2);
		`uvm_info("TEST", "Reset pulse complete", UVM_LOW)

    	#200ns;
    	phase.drop_objection(this);
  	endtask
endclass
