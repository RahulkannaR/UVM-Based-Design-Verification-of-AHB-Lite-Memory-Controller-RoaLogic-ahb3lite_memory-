class ahb_cross_boundary_test extends ahb_base_test;
  	`uvm_component_utils(ahb_cross_boundary_test)
    ahb_cross_boundary_seq cross_bdy_seq;

	function new(string name = "ahb_cross_boundary_test", uvm_component parent = null);
    	super.new(name, parent);

    	cross_bdy_seq = ahb_cross_boundary_seq::type_id::create("cross_bdy_seq");
  	endfunction

  	task run_phase(uvm_phase phase);

    	phase.raise_objection(this);

    	// Instantiate and execute the directed boundary-crossing sequence
    	cross_bdy_seq.start(env.agt.sqr);

    	phase.drop_objection(this);
  	endtask
endclass
