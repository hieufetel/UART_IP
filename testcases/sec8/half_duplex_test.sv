class half_duplex_test extends uart_base_test;
	`uvm_component_utils(half_duplex_test)

	function new(string name="half_duplex_test", uvm_component parent);
		super.new(name, parent);
	endfunction


	 virtual function void set_uart_vip_cfg();
 		uart_cfg.baud_rate	= 19200;   // must match configure_uart() baud (two-modems rule)
		uart_cfg.data_bits	= uart_configuration::SIZE_8BIT;
		uart_cfg.parity_en	= 0;
		uart_cfg.parity_mode	= uart_configuration::ODD;
		uart_cfg.stop_bit	= uart_configuration::STOP_1;
		uart_cfg.is_error_parity_tx = 0;
		uart_cfg.is_error_parity_rx = 0;
 	endfunction


	virtual task run_phase(uvm_phase phase);
		bit[7:0] tx_byte, rx_byte;
		phase.raise_objection(this);
		wait( ahb_vif.hresetn == 1);
		#300;
		configure_uart(.baud(19200), .osm(0), .wls(2'b11), .pen(0), .bge(1));

		for(int i = 0; i < 5; i++) begin
			tx_byte = 8'h11 * (i+1);
			rx_byte = 8'hEE - 8'(i);
			send_tx_byte(tx_byte);
			recv_vip_byte(rx_byte);
		end

		phase.drop_objection(this);
	endtask
endclass

