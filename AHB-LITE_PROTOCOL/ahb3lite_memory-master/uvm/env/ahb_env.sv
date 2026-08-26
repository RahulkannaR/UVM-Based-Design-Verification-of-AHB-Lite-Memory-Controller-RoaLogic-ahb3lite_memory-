class ahb_env extends uvm_env;
	`uvm_component_utils(ahb_env)

	ahb_agent      agt;
	ahb_scoreboard sbd;
	ahb_coverage   cov;

	function new(string name = "ahb_env",uvm_component parent = null);
		super.new(name,parent);
	endfunction

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);

		agt = ahb_agent::type_id::create("agt",this);
		sbd = ahb_scoreboard::type_id::create("sbd",this);
		cov = ahb_coverage::type_id::create("cov",this);
	endfunction

	function void connect_phase(uvm_phase phase);
		super.connect_phase(phase);

		agt.mon.ap.connect(sbd.ap_imp);
		agt.mon.ap.connect(cov.analysis_export);
	endfunction
endclass
