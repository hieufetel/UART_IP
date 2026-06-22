class uart_environment extends uvm_env;
	`uvm_component_utils(uart_environment)

	virtual ahb_if ahb_vif;
	virtual uart_if uart_vif;

	ahb_agent ahb_agent_n;
	uart_agent uart_agent_n;
	uart_scoreboard scb;
	uart_coverage cov;

	uart_reg_block regmodel;
	uart_reg2ahb_adapter ahb_adapter;
	uvm_reg_predictor #(ahb_transaction) ahb_predictor;

	function new(string name="uart_environment", uvm_component parent);
		super.new(name, parent);
	endfunction

	virtual function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		if(!uvm_config_db#(virtual ahb_if)::get(this, "", "ahb_vif", ahb_vif))
			`uvm_fatal(get_type_name(), "Failed to get ahb_vif from uvm_config_db. Please check!")
		if(!uvm_config_db#(virtual uart_if)::get(this,"", "uart_vif", uart_vif))
			`uvm_fatal(get_type_name(), "Failed to get uart_vif from uvm_config_db. Please check!")
		ahb_agent_n  = ahb_agent::type_id::create("ahb_agent_n", this);
		uart_agent_n = uart_agent::type_id::create("uart_agent_n", this);
		scb 	   = uart_scoreboard::type_id::create("scb", this);
		cov	   = uart_coverage::type_id::create("cov", this);

		ahb_adapter = uart_reg2ahb_adapter::type_id::create("ahb_adapter");
		regmodel   = uart_reg_block::type_id::create("regmodel", this);
		regmodel.build;

		ahb_predictor = uvm_reg_predictor#(ahb_transaction)::type_id::create("ahb_predictor", this);

		uvm_config_db#(uvm_active_passive_enum)::set(this,"ahb_agent_n",  "is_active", UVM_ACTIVE);
		uvm_config_db#(uvm_active_passive_enum)::set(this,"uart_agent_n", "is_active", UVM_ACTIVE);

		uvm_config_db#(virtual ahb_if)::set(this,"ahb_agent_n", "ahb_vif", ahb_vif);
		uvm_config_db#(virtual uart_if)::set(this,"uart_agent_n", "uart_vif", uart_vif);
	endfunction

	virtual function void connect_phase(uvm_phase phase);
		uart_configuration uart_cfg;
		super.connect_phase(phase);
		
		//if(regmodel.get_parent() == null) begin
			regmodel.ahb_map.set_sequencer(ahb_agent_n.sequencer, ahb_adapter);
		//end
			ahb_predictor.map = regmodel.ahb_map;
			ahb_predictor.adapter = ahb_adapter;

			ahb_agent_n.mon_port.connect(ahb_predictor.bus_in);
			ahb_agent_n.mon_port.connect(scb.ahb_export);
			uart_agent_n.rx_observed_port.connect(scb.uart_dut_tx_export);
			uart_agent_n.tx_observed_port.connect(scb.uart_dut_rx_export);

			ahb_agent_n.mon_port.connect(cov.cov_ahb);
			cov.ahb_vif = ahb_vif;

			if(!uvm_config_db#(uart_configuration)::get(this,"uart_agent_n", "uart_cfg", uart_cfg))
				`uvm_warning(get_type_name(), "Could not get the uart config for scoreboard mask - default using is 8bit")
			else 
				scb.uart_cfg = uart_cfg;
	endfunction

endclass
