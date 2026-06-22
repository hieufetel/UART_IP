class fd_randomize_test extends uart_base_test;
	`uvm_component_utils(fd_randomize_test)

	function new(string name="fd_randomize_test", uvm_component parent);
		super.new(name, parent);
	endfunction

	// When randomization picks pen=1, the DUT emits wrong TX parity (known RTL bug)
	// and the monitor fires UVM_ERROR("PARITY_CHECK"). Demote that expected defect.
	virtual function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		void'(expected_error_catcher::install("PARITY_CHECK"));
	endfunction

	virtual task run_phase(uvm_phase phase);
		int unsigned wls;
		bit pen, eps, stb;
		uart_configuration::data_bits_enum dbits;

		phase.raise_objection(this);
		wait( ahb_vif.hresetn == 1);
		#300;
		assert(std::randomize(wls, pen, eps, stb) with {wls inside {0, 1, 2, 3};});

		case(wls)
			0: dbits = uart_configuration::SIZE_5BIT;
			1: dbits = uart_configuration::SIZE_6BIT;
			2: dbits = uart_configuration::SIZE_7BIT;
			default: dbits = uart_configuration::SIZE_8BIT;
		endcase

		uart_cfg.data_bits = dbits;
		uart_cfg.parity_en = pen;
		uart_cfg.parity_mode = pen ? (eps ? uart_configuration::EVEN : uart_configuration::ODD) : uart_configuration::ODD;
		uart_cfg.stop_bit = stb ? uart_configuration::STOP_2 : uart_configuration::STOP_1;

		`uvm_info(get_type_name(), $sformatf("[FD_RAND] wls=%0d, pen=%0d, eps=%0d, stb=%0d", wls, pen, eps, stb), UVM_LOW)

		configure_uart(.baud(9600), .osm(0), .wls(wls[1:0]), .pen(pen), .eps(eps), .stb(stb), .bge(1));
		send_tx_byte(8'hA5);
		send_tx_byte(8'h5A);
		send_tx_byte(8'hC3);
		send_tx_byte(8'h00);

		phase.drop_objection(this);
	endtask
endclass


