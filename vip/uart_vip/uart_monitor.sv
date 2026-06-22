class uart_monitor extends uvm_monitor;
	`uvm_component_utils(uart_monitor);

	 uvm_analysis_port #(uart_transaction) tx_observed_port;
	 uvm_analysis_port #(uart_transaction) rx_observed_port; 
	 virtual uart_if uart_vif;
	 uart_configuration cfg;	

	 function new(string name="uart_monitor", uvm_component parent);
	    super.new(name,parent);
	    tx_observed_port = new("tx_observed_port", this);
	    rx_observed_port = new("rx_observed_port", this);
	 endfunction: new
	
	  virtual function void build_phase(uvm_phase phase);
	    super.build_phase(phase);
	    if(!uvm_config_db#(virtual uart_if)::get(this, "", "uart_vif", uart_vif))
		    `uvm_fatal(get_type_name(), $sformatf("Failed to get uart_vif from uvm_config_db. Please check!"))
	    if(!uvm_config_db#(uart_configuration)::get(this, "", "uart_cfg", cfg))
		    `uvm_fatal(get_type_name(), $sformatf("Failed to get config from uvm_config_db. Please check!"))
	  endfunction: build_phase
	
	  
	  virtual task run_phase(uvm_phase phase);
		#100ns;
		fork
			monitor_transfer();
			monitor_receive();
		join_none
	endtask

	task monitor_transfer();
		int period;
		int num_bits;
		uart_transaction uart_tr;

		forever begin
			@(negedge uart_vif.tx);
			period = cfg.baud_rate_switch();
			num_bits = cfg.data_size();
			uart_tr = uart_transaction::type_id::create("uart_tr");
			uart_tr.dir = uart_transaction::TX_DIRECTION;
			uart_tr.parity_mode = (cfg.parity_mode == uart_configuration::ODD) ? 1'b1 : 1'b0; 
			#(period /2);
			if(uart_vif.tx !== 1'b0) 
				`uvm_error(get_type_name(), $sformatf("[TX] Start bit not low enough"))

			for(int i = 0; i < num_bits; i++) begin
				#(period);
				uart_tr.data[i] = uart_vif.tx;
			end
			if(cfg.parity_en) begin
				#(period);
				uart_tr.captured_parity = uart_vif.tx;
				if(uart_tr.captured_parity !== calc(uart_tr.data)) begin
					uart_tr.parity_error = 1;
					if(cfg.is_error_parity_rx)
						`uvm_info("PARITY_CHECK", "[TX] Parity Mismatching(on purpose) ", UVM_LOW)
					else
						`uvm_error("PARITY_CHECK", $sformatf("[TX] Parity Mismatching"))	
				end
			end
			#(period);
			uart_tr.captured_stop = uart_vif.tx;
			if(uart_tr.captured_stop !== 1'b1) begin
				uart_tr.stop_error = 1;
				`uvm_error(get_type_name(), $sformatf("[TX] Stop bit is not high enough"))
			end
			if(cfg.stop_bit == uart_configuration::STOP_2) begin
				#(period);
				if(uart_vif.tx !== 1'b1) begin 
				uart_tr.stop_error = 1;
					`uvm_error(get_type_name(), $sformatf("[TX] Second Stop bit is not high enough"))
				end
			end
			tx_observed_port.write(uart_tr);
			end

		endtask

	task monitor_receive();
		int period;
		int num_bits;
		uart_transaction uart_tr;
		forever begin
			@(negedge uart_vif.rx);
			period = cfg.baud_rate_switch();
			num_bits = cfg.data_size();
			uart_tr = uart_transaction::type_id::create("uart_tr");
			uart_tr.dir = uart_transaction::RX_DIRECTION;
			uart_tr.parity_mode = (cfg.parity_mode == uart_configuration::ODD) ? 1'b1 : 1'b0; 
			#(period/2);
			if(uart_vif.rx !== 1'b0) 
				`uvm_error(get_type_name(), $sformatf("[RX] Start bit not low enough"))
			for(int i = 0; i < num_bits; i++) begin
				#(period);
				uart_tr.data[i] = uart_vif.rx;
			end
			if(cfg.parity_en) begin
				#(period);
				uart_tr.captured_parity = uart_vif.rx;
				if(uart_tr.captured_parity !== calc(uart_tr.data)) begin
					uart_tr.parity_error = 1;
					if(cfg.is_error_parity_tx)
						`uvm_info("PARITY_CHECK", "[RX] Parity Mismatching(on purpose", UVM_LOW)
					else
						`uvm_error("PARITY_CHECK", $sformatf("[RX] Parity Mismatching"))	
				end
			end
			#(period);
			uart_tr.captured_stop = uart_vif.rx;
			if(uart_tr.captured_stop !== 1'b1) begin
				uart_tr.stop_error = 1;
				`uvm_error(get_type_name(), $sformatf("[RX] Stop bit is not high enough"))
			end
			if(cfg.stop_bit == uart_configuration::STOP_2) begin
				#(period);
				if(uart_vif.rx !== 1'b1) begin 
				uart_tr.stop_error = 1;
					`uvm_error(get_type_name(), $sformatf("[RX] Second stop bit is not high enough"))
				end
			end
			rx_observed_port.write(uart_tr);
			end
		endtask

	function bit calc(bit[8:0] data);
		bit p;
		p = ^(data & ((1 << cfg.data_size()) - 1));

		if(cfg.parity_mode == uart_configuration::ODD)
			return ~p;
		else
			return p;
	endfunction

endclass


			

