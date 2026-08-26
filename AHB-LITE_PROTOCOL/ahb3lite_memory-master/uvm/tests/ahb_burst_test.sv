class ahb_burst_test extends ahb_base_test;
  	`uvm_component_utils(ahb_burst_test)

	ahb_single_seq single_seq;
	ahb_incr4_seq  incr4_seq;
	ahb_wrap4_seq  wrap4_seq;

  	function new(string name = "ahb_burst_test", uvm_component parent = null);
    	super.new(name, parent);
  	endfunction

  	virtual function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		
		single_seq = ahb_single_seq::type_id::create("single_seq");
		incr4_seq = ahb_incr4_seq::type_id::create("incr4_seq");
		wrap4_seq = ahb_wrap4_seq::type_id::create("wrap4_seq");
	
  	endfunction

  	virtual task run_phase(uvm_phase phase);
    
		// Drain time is used for multiple raise & drop objection are used.
		phase.phase_done.set_drain_time(this, 500ns);

		// 1. Run a Single Transfer
    	phase.raise_objection(this); // 1st
    	single_seq.start(env.agt.sqr);
		phase.drop_objection(this);
	
		// 2. Run an INCR4 Burst
		phase.raise_objection(this); // 2nd 
	    incr4_seq.start(env.agt.sqr);
		phase.drop_objection(this);
	
		// 3. Run a WRAP4 Burst	
    	phase.raise_objection(this); // 3rd
    	wrap4_seq.start(env.agt.sqr);
    	phase.drop_objection(this);
  	endtask
endclass
