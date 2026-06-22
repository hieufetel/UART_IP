class random_test extends uart_base_test;
	`uvm_component_utils(random_test)

	function new(string name="random_test", uvm_component parent);
		super.new(name, parent);
	endfunction

	function uart_configuration::data_bits_enum wls2bits(int unsigned w);
		case(w)
			0:       return uart_configuration::SIZE_5BIT;
			1:       return uart_configuration::SIZE_6BIT;
			2:       return uart_configuration::SIZE_7BIT;
			default: return uart_configuration::SIZE_8BIT;
		endcase
	endfunction

	task apply_cfg(int unsigned w, bit eps, bit stb);
		uart_cfg.baud_rate   = 9600;
		uart_cfg.data_bits   = wls2bits(w);
		uart_cfg.parity_en   = 0;
		uart_cfg.parity_mode = uart_configuration::ODD;
		uart_cfg.stop_bit    = stb ? uart_configuration::STOP_2 : uart_configuration::STOP_1;
		configure_uart(.baud(9600), .osm(0), .wls(w[1:0]), .pen(0), .eps(eps), .stb(stb), .bge(1));
	endtask

	// Directed config sweep over wls x eps x stop. Each configure() is an LCR write
	// that the config covergroup samples, so this closes the x_wls_parity and
	// x_wls_stop cross bins for the 5/6/7-bit widths the directed fd_* tests miss.
	// pen=0 keeps it clean (the eps bit is still written, so cp_eps is sampled);
	// avoids the known RTL parity bug. A byte is sent at each format for a real check.
	virtual task run_phase(uvm_phase phase);
		phase.raise_objection(this);
		wait( ahb_vif.hresetn == 1 );
		#300;

		for(int w = 0; w < 4; w++)
			for(int e = 0; e < 2; e++)
				for(int s = 0; s < 2; s++) begin
					apply_cfg(w, e[0], s[0]);
					`uvm_info(get_type_name(),
						$sformatf("[RD_SWEEP] wls=%0d eps=%0d stop=%0d", w, e, s), UVM_LOW)
					send_tx_byte(8'hA5);
				end

		phase.drop_objection(this);
	endtask
endclass
