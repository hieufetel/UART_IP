class fd_stop2_test extends fd_base_test;
	`uvm_component_utils(fd_stop2_test)

	function new(string name="fd_stop2_test", uvm_component parent);
		super.new(name, parent);
		fd_wls = 2'b11;
		fd_pen = 0;
		fd_stb = 1;
	endfunction

	 virtual function void set_uart_vip_cfg();
 		uart_cfg.baud_rate	= 9600;
		uart_cfg.data_bits	= uart_configuration::SIZE_8BIT;
		uart_cfg.parity_en	= 0;
		uart_cfg.parity_mode	= uart_configuration::ODD;
		uart_cfg.stop_bit	= uart_configuration::STOP_2;
		uart_cfg.is_error_parity_tx = 0;
		uart_cfg.is_error_parity_rx = 0;
	 endfunction
 endclass
	
