class ahb_agent extends uvm_agent;
	`uvm_component_utils(ahb_agent)

	ahb_driver drv;
	ahb_monitor mon;
	ahb_sequencer sqr;

	ahb_agent_config m_cfg;

	function new(string name = "ahb_agent", uvm_component parent = null);
		super.new(name,parent);
	endfunction

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
	
		if (!uvm_config_db#(ahb_agent_config)::get(this, "", "ahb_agent_cfg", m_cfg)) begin
      		`uvm_fatal("NO_CFG", "Could not get ahb_agent_config from config_db")
    	end

		mon = ahb_monitor::type_id::create("mon",this);

		if(m_cfg.is_active == UVM_ACTIVE) begin
			drv = ahb_driver::type_id::create("drv",this);
			sqr = ahb_sequencer::type_id::create("sqr",this);
		end
	endfunction

	function void connect_phase(uvm_phase phase);
		super.connect_phase(phase);

		mon.vif = m_cfg.vif;

		if(m_cfg.is_active == UVM_ACTIVE) begin
			drv.seq_item_port.connect(sqr.seq_item_export);
			drv.vif = m_cfg.vif;
		end
	endfunction
endclass
