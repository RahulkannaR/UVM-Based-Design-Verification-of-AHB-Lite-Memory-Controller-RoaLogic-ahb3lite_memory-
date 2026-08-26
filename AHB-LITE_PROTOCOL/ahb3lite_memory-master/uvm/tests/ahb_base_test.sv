class ahb_base_test extends uvm_test;
	`uvm_component_utils(ahb_base_test)

	ahb_agent_config m_cfg;
	ahb_env env;
	
	function new(string name = "ahb_base_test", uvm_component parent = null);
		super.new(name,parent);
	endfunction

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);

		// 1. Create the config object
	    m_cfg = ahb_agent_config::type_id::create("m_cfg");

    	// 2. Get the virtual interface from top
	    if (!uvm_config_db#(virtual ahb_if)::get(this, "", "ahb_vif", m_cfg.vif)) begin
    	  `uvm_fatal("NO_VIF", "Could not get virtual interface from config_db")
	    end

	    // 3. Set the config object in config_db for the agent to pick up
    	uvm_config_db#(ahb_agent_config)::set(this, "env.agt", "ahb_agent_cfg", m_cfg);

	    // 4. Build the environment
	    env = ahb_env::type_id::create("env", this);
	endfunction
endclass
