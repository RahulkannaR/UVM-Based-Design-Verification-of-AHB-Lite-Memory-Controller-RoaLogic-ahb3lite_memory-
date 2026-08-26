class ahb_single_wr_test extends ahb_base_test;
	`uvm_component_utils(ahb_single_wr_test)

	ahb_single_seq single_seq;

	function new(string name = "ahb_single_wr_test",uvm_component parent = null);
		super.new(name, parent);
	endfunction

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);

		single_seq = ahb_single_seq::type_id::create("single_seq");
	endfunction

	task run_phase(uvm_phase phase);
		phase.raise_objection(this);

		single_seq.start(env.agt.sqr);

		phase.drop_objection(this);
	endtask
endclass
