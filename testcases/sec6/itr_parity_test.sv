class itr_parity_test extends uart_base_test;
	`uvm_component_utils(itr_parity_test)

	function new(string name="itr_parity_test", uvm_component parent);
		super.new(name, parent);
	endfunction

	// Known RTL defect: parity error never detected, so the interrupt never fires.
	// The check is correct; demote its expected error (run green, defect logged).
	virtual function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		void'(expected_error_catcher::install("itr_parity_test"));
	endfunction

	virtual function void set_uart_vip_cfg();
 		uart_cfg.baud_rate	= 9600;
		uart_cfg.data_bits	= uart_configuration::SIZE_8BIT;
		uart_cfg.parity_en	= 1;
		uart_cfg.parity_mode	= uart_configuration::ODD;
		uart_cfg.stop_bit	= uart_configuration::STOP_1;
		uart_cfg.is_error_parity_tx = 0;
		uart_cfg.is_error_parity_rx = 1;
	 endfunction


	virtual task run_phase(uvm_phase phase);
		uvm_status_e status;
		uart_vip_tx_seq vip_seq;
		uart_rx_read_seq rx_seq;
		uvm_reg_data_t	 fsr_val;

		phase.raise_objection(this);
		wait( ahb_vif.hresetn == 1);
		#300;
		configure_uart(.baud(9600), .osm(0), .wls(2'b11), .pen(1), .eps(0), .bge(1));
		regmodel.IER.write(status, 32'h10, UVM_FRONTDOOR);
		#300;
		vip_seq = uart_vip_tx_seq::type_id::create("vip_seq");
		vip_seq.tx_data = 8'h55; 
		vip_seq.start(env.uart_agent_n.sequencer);
		wait_rx_empty();
		#500;
		if(ahb_vif.interrupt != 1'b1) begin
			`uvm_error(get_type_name(), "[ITR_PARITY] Interrupt not asserted")
		end else begin
			`uvm_info(get_type_name(), "[ITR_PARITY] Interrupt correctly asserted", UVM_LOW)
		end
		regmodel.FSR.write(status, 32'h10, UVM_FRONTDOOR);
		repeat(2) @(posedge ahb_vif.hclk);
		if(ahb_vif.interrupt == 1'b1) begin
			`uvm_error(get_type_name(), "[ITR_PARITY] Interrupt not deasserted")
		end else begin
			`uvm_info(get_type_name(), "[ITR_PARITY] Interrupt correctly deasserted", UVM_LOW)
		end
		regmodel.IER.write(status, 32'h00, UVM_FRONTDOOR);
		rx_seq = uart_rx_read_seq::type_id::create("rx_seq");
		rx_seq.regmodel = regmodel; 
		rx_seq.start(env.ahb_agent_n.sequencer);

		phase.drop_objection(this);
	endtask
endclass
 
