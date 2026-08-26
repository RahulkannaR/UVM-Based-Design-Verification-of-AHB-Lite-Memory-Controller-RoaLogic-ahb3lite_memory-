class ahb_wrap8_test extends ahb_base_test;
	`uvm_component_utils(ahb_wrap8_test)

	ahb_wrap8_seq wrap8_seq;

	function new(string name = "ahb_wrap8_test",uvm_component parent = null);
		super.new(name, parent);
	endfunction

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);

		wrap8_seq = ahb_wrap8_seq::type_id::create("wrap8_seq");
	endfunction

	task run_phase(uvm_phase phase);
		phase.raise_objection(this);

		wrap8_seq.start(env.agt.sqr);

		phase.drop_objection(this);
	endtask
endclass
