class ahb_wrap4_test extends ahb_base_test;
	`uvm_component_utils(ahb_wrap4_test)

	ahb_wrap4_seq wrap4_seq;

	function new(string name = "ahb_wrap4_test",uvm_component parent = null);
		super.new(name, parent);
	endfunction

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);

		wrap4_seq = ahb_wrap4_seq::type_id::create("wrap4_seq");
	endfunction

	task run_phase(uvm_phase phase);
		phase.raise_objection(this);

		wrap4_seq.start(env.agt.sqr);

		phase.drop_objection(this);
	endtask
endclass
