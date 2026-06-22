class uart_agent extends uvm_agent;
	`uvm_component_utils(uart_agent);

	virtual uart_if uart_vif;
	uart_configuration uart_cfg;

	uart_monitor monitor;
	uart_driver  driver;
	uart_sequencer sequencer;
	uvm_analysis_port #(uart_transaction) tx_observed_port;
	uvm_analysis_port #(uart_transaction) rx_observed_port; 

	function new(string name="uart_agent", uvm_component parent);
		super.new(name, parent);
		tx_observed_port = new("tx_observed_port", this);
	        rx_observed_port = new("rx_observed_port", this);
	endfunction: new

	virtual function void build_phase(uvm_phase phase);
		super.build_phase(phase);

		if(!uvm_config_db#(virtual uart_if)::get(this,"", "uart_vif", uart_vif))
			`uvm_fatal(get_type_name(), $sformatf("Failed to get uart_vif from uvm_config_db. Please check!"))
		if(!uvm_config_db#(uart_configuration)::get(this,"", "uart_cfg", uart_cfg))
			`uvm_fatal(get_type_name(), $sformatf("Failed to get uart_configuration from uvm_config_db. Please check!"))


		if(uart_cfg.is_active == UVM_ACTIVE) begin
			`uvm_info(get_type_name(), $sformatf("Active agent is configured"), UVM_LOW)
			driver    = uart_driver::type_id::create("driver", this);
			sequencer = uart_sequencer::type_id::create("sequencer", this);
			monitor   = uart_monitor::type_id::create("monitor", this);

			uvm_config_db#(virtual uart_if)::set(this, "driver", "uart_vif", uart_vif);
			uvm_config_db#(virtual uart_if)::set(this, "monitor", "uart_vif", uart_vif);
		
			uvm_config_db#(uart_configuration)::set(this, "driver", "uart_cfg", uart_cfg);
			uvm_config_db#(uart_configuration)::set(this, "monitor", "uart_cfg", uart_cfg);


		end 
		else begin
			`uvm_info(get_type_name(), $sformatf("Passive agent is configured"), UVM_LOW)
			monitor = uart_monitor::type_id::create("monitor", this);
			uvm_config_db#(virtual uart_if)::set(this, "monitor", "uart_vif", uart_vif);
			uvm_config_db#(uart_configuration)::set(this, "monitor", "uart_cfg", uart_cfg);
		end
	endfunction: build_phase

	virtual function void connect_phase(uvm_phase phase);
		super.connect_phase(phase);
		monitor.tx_observed_port.connect(tx_observed_port);
		monitor.rx_observed_port.connect(rx_observed_port);
		if(uart_cfg.is_active == UVM_ACTIVE) begin
			driver.seq_item_port.connect(sequencer.seq_item_export);
		end
	endfunction: connect_phase

endclass: uart_agent



		
