class fd_base_test extends uart_base_test;
	`uvm_component_utils(fd_base_test)

	bit[1:0] fd_wls = 2'b11;
	bit	 fd_pen = 0;
	bit	 fd_eps = 0;
	bit	 fd_stb = 0;

	function new(string name="fd_base_test", uvm_component parent);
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

	 virtual task run_fd_test();
	 	configure_uart(.baud(9600), .osm(0), .wls(fd_wls), .pen(fd_pen), .eps(fd_eps), .stb(fd_stb), .bge(1));
		send_tx_byte(8'hA5);
		send_tx_byte(8'h3C);
		send_tx_byte(8'hFF);
		send_tx_byte(8'h00);
	 endtask

	virtual task run_phase(uvm_phase phase); 
		phase.raise_objection(this);
		wait( ahb_vif.hresetn == 1);
		#300;
		run_fd_test();
		phase.drop_objection(this);
	endtask
endclass

	

