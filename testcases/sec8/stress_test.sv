class stress_test extends uart_base_test;
	`uvm_component_utils(stress_test)

	function new(string name="stress_test", uvm_component parent);
		super.new(name, parent);
	endfunction


	 virtual function void set_uart_vip_cfg();
 		uart_cfg.baud_rate	= 115200;   // must match configure_uart() baud (two-modems rule)
		uart_cfg.data_bits	= uart_configuration::SIZE_8BIT;
		uart_cfg.parity_en	= 0;
		uart_cfg.parity_mode	= uart_configuration::ODD;
		uart_cfg.stop_bit	= uart_configuration::STOP_1;
		uart_cfg.is_error_parity_tx = 0;
		uart_cfg.is_error_parity_rx = 0;
 	endfunction


	virtual task run_phase(uvm_phase phase);
		uart_tx_seq 	tx_seq;
		uart_vip_tx_seq vip_rx_seq;
		ahb_read_seq 	rx_read_seq;

		phase.raise_objection(this);
		wait( ahb_vif.hresetn == 1);
		#300;
		// pen=0: parity-on stress would hit the known RTL parity bug and mask the
		// data-integrity intent of this test. Parity is covered by fd_parity_* tests.
		configure_uart(.baud(115200), .osm(0), .wls(2'b11), .pen(0), .eps(0), .stb(0), .bge(1));

		fork
		begin
			for(int i = 0; i < 100; i++) begin
				tx_seq = uart_tx_seq::type_id::create("tx_seq");
				tx_seq.tx_data = $urandom;
				tx_seq.regmodel = regmodel;
				tx_seq.start(env.ahb_agent_n.sequencer);
				#(uart_cfg.baud_rate_switch() * 13);   // one frame per write so the TX FIFO never overflows
			end
			wait_tx_done(500000);
			
			#(uart_cfg.baud_rate_switch() * 2);
		end

		begin
			for(int i = 0; i < 100; i++) begin
				vip_rx_seq = uart_vip_tx_seq::type_id::create("vip_rx_seq");
				vip_rx_seq.tx_data = $urandom();
				vip_rx_seq.start(env.uart_agent_n.sequencer);
				wait_rx_empty(500000);
				rx_read_seq = ahb_read_seq::type_id::create("rx_read_seq");
				rx_read_seq.addr = 10'h01C;
				rx_read_seq.start(env.ahb_agent_n.sequencer);
			end
		end
	join


		phase.drop_objection(this);
	endtask
endclass

