class ahb_medium_incr_test extends ahb_base_test;
	`uvm_component_utils(ahb_medium_incr_test)

	ahb_medium_incr_seq incr_seq;

	function new(string name = "ahb_medium_incr_test",uvm_component parent = null);
		super.new(name, parent);
	endfunction

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);

		incr_seq = ahb_medium_incr_seq::type_id::create("incr_seq");
	endfunction

	task run_phase(uvm_phase phase);
		phase.raise_objection(this);

		incr_seq.start(env.agt.sqr);

		phase.drop_objection(this);
	endtask
endclass
