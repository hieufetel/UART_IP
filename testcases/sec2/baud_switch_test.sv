class baud_switch_test extends uart_base_test;
	`uvm_component_utils(baud_switch_test)

	function new(string name="baud_switch_test", uvm_component parent);
		super.new(name, parent);
	endfunction

	virtual function void set_uart_vip_cfg();
 		uart_cfg.baud_rate	= 9600;
		uart_cfg.data_bits	= uart_configuration::SIZE_8BIT;
		uart_cfg.parity_en	= 0;
		uart_cfg.parity_mode	= uart_configuration::ODD;
		uart_cfg.stop_bit	= uart_configuration::STOP_1;
		uart_cfg.is_error_parity_tx = 0;
		uart_cfg.is_error_parity_rx = 0;
	 endfunction


	virtual task switch_baud(int unsigned baud, bit osm);
	 	uart_cfg.baud_rate = baud;
		configure_uart(.baud(baud), .osm(osm), .wls(2'b11), .pen(0), .bge(1));
		`uvm_info(get_type_name(), $sformatf("[BAUD_SWITCH] Switches to baud = %0d osm =%0d", baud, osm), UVM_LOW)
	endtask

	virtual task run_phase(uvm_phase phase);
	bit[7:0] pattern[30] = {8'hA5, 8'h5A, 8'hC3, 8'h3C, 8'hFF, 8'h00, 8'hFF, 8'h81, 8'h18, 8'h7E, 8'hE7, 8'h69, 8'h7E, 8'hE7, 8'h69,
				8'hA5, 8'h5A, 8'hC3, 8'h3C, 8'hFF, 8'h00, 8'hFF, 8'h81, 8'h18, 8'h7E, 8'hE7, 8'h69, 8'h7E, 8'hE7, 8'h69};
		phase.raise_objection(this);
		wait( ahb_vif.hresetn == 1);
		#300;

		//Default FD for 12 transactions from TX and 3 transactions
		//from RX
		configure_uart(.baud(9600), .osm(0), .wls(2'b11), .pen(0), .bge(1));
		foreach(pattern[i])
			send_tx_byte(pattern[i]);
		recv_vip_byte(8'h11);
		recv_vip_byte(8'h22);
		recv_vip_byte(8'h33);
		
		//Change baud rate	
		switch_baud(115200, 0);
		for(int i = 0; i < 7; i++)
			send_tx_byte(8'(8'h10 + i));
		recv_vip_byte(8'h44);
		recv_vip_byte(8'h55);

		//Change baud rate and mode
		switch_baud(2400, 1);	
		send_tx_byte(8'hDE);
		send_tx_byte(8'hAD);
		recv_vip_byte(8'h66);

		//Switch back to default
		switch_baud(9600, 0);
		send_tx_byte(8'hBE);
		send_tx_byte(8'hEC);
		recv_vip_byte(8'h77);

		phase.drop_objection(this);
	endtask
endclass: baud_switch_test













