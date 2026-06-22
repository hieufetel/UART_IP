class ff_empty_test extends uart_base_test;
	`uvm_component_utils(ff_empty_test)

	function new(string name="ff_empty_test", uvm_component parent);
		super.new(name, parent);
	endfunction

	 virtual function void set_uart_vip_cfg();
 		uart_cfg.baud_rate	= 115200;
		uart_cfg.data_bits	= uart_configuration::SIZE_8BIT;
		uart_cfg.parity_en	= 0;
		uart_cfg.parity_mode	= uart_configuration::ODD;
		uart_cfg.stop_bit	= uart_configuration::STOP_1;
		uart_cfg.is_error_parity_tx = 0;
		uart_cfg.is_error_parity_rx = 0;
	 endfunction

	virtual task run_phase(uvm_phase phase);
		uart_tx_seq tx_seq;
		phase.raise_objection(this);
		wait( ahb_vif.hresetn == 1);
		#300;
		configure_uart(.baud(115200), .osm(0), .wls(2'b11), .pen(0), .bge(1));
		for(int i = 0; i < 8; i++) begin
			tx_seq = uart_tx_seq::type_id::create("tx_seq");
			tx_seq.tx_data = 8'(8'hF0 | i);
			tx_seq.regmodel = regmodel;
			tx_seq.start(env.ahb_agent_n.sequencer);
		end
		wait_tx_done(50000);
		#(uart_cfg.baud_rate_switch * 13);   // let the final frame finish shifting out so the monitor captures it
		`uvm_info(get_type_name(), "[FF_EMPTY] TX FIFO empty: all bytes transmitted", UVM_LOW)
		phase.drop_objection(this);
	endtask
endclass
		
