class ff_full_test extends uart_base_test;
	`uvm_component_utils(ff_full_test)

	function new(string name="ff_full_test", uvm_component parent);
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
		uvm_status_e status;
		uvm_reg_data_t fsr_val;
		uart_tx_seq tx_seq;
		phase.raise_objection(this);
		wait( ahb_vif.hresetn == 1);
		#300;
		configure_uart(.baud(115200), .osm(0), .wls(2'b11), .pen(0), .bge(1));
		for(int i = 0; i < 16; i++) begin
			tx_seq = uart_tx_seq::type_id::create("tx_seq");
			tx_seq.tx_data = 8'(i);
			tx_seq.regmodel = regmodel;
			tx_seq.start(env.ahb_agent_n.sequencer);
		end
		regmodel.FSR.read(status, fsr_val, UVM_FRONTDOOR);
		`uvm_info(get_type_name(), $sformatf("[FF_FULL] FSR=0x%08h after 16 writes", fsr_val), UVM_LOW)
		if(fsr_val[0]) 
			`uvm_info(get_type_name(), "[FF_FULL] tx_full_status asserted", UVM_LOW)
		else
			`uvm_warning(get_type_name(), "[FF_FULL] tx_full_status is not set - DUT FIFO depth wrong")
		
		wait_tx_done(50000);
		#(uart_cfg.baud_rate_switch * 13);   // let the final frame finish shifting out so the monitor captures it
		phase.drop_objection(this);
	endtask
endclass
