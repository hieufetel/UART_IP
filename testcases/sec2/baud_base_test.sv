class baud_base_test extends uart_base_test;
	`uvm_component_utils(baud_base_test)

	function new(string name="uart_base_test", uvm_component parent);
		super.new(name, parent);
	endfunction 

	int unsigned BAUD_RATE	 = 9600;
	bit 	     OSM_SEL	 = 0;

	 virtual function void set_uart_vip_cfg();
 		uart_cfg.baud_rate	= BAUD_RATE;
		uart_cfg.data_bits	= uart_configuration::SIZE_8BIT;
		uart_cfg.parity_en	= 0;
		uart_cfg.parity_mode	= uart_configuration::ODD;
		uart_cfg.stop_bit	= uart_configuration::STOP_1;
		uart_cfg.is_error_parity_tx = 0;
		uart_cfg.is_error_parity_rx = 0;
	 endfunction
	
	virtual task run_baud_test();
		configure_uart(.baud(BAUD_RATE), .osm(OSM_SEL), .wls(2'b11), .pen(0), .bge(1));
		send_tx_byte(8'hA5);
		send_tx_byte(8'h5A);
		send_tx_byte(8'hFF);
		send_tx_byte(8'hB3);
		send_tx_byte(8'h00);
	endtask
	
	virtual task run_phase(uvm_phase phase); 
		phase.raise_objection(this);
		wait( ahb_vif.hresetn == 1);
		#300;
		run_baud_test();
		phase.drop_objection(this);
	endtask
endclass
