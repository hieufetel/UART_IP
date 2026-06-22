class fd_6bit_test extends fd_base_test;
	`uvm_component_utils(fd_6bit_test)

	function new(string name="fd_6bit_test", uvm_component parent);
		super.new(name, parent);
		fd_wls = 2'b01;
	endfunction

	 virtual function void set_uart_vip_cfg();
 		uart_cfg.baud_rate	= 9600;
		uart_cfg.data_bits	= uart_configuration::SIZE_6BIT;
		uart_cfg.parity_en	= 0;
		uart_cfg.parity_mode	= uart_configuration::ODD;
		uart_cfg.stop_bit	= uart_configuration::STOP_1;
		uart_cfg.is_error_parity_tx = 0;
		uart_cfg.is_error_parity_rx = 0;
	 endfunction
 endclass
	
