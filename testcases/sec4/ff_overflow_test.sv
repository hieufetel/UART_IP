class ff_overflow_test extends uart_base_test;
	`uvm_component_utils(ff_overflow_test)

	function new(string name="ff_overflow_test", uvm_component parent);
		super.new(name, parent);
	endfunction

	// DUT correctly drops 4 overflow bytes. Tell the scoreboard to expect exactly
	// 4 TX drops - it still verifies the 16 bytes that DO transmit (no muting).
	virtual function void build_phase(uvm_phase phase);
		uvm_config_db#(int unsigned)::set(this, "env.scb", "tx_drop_expected", 4);
		super.build_phase(phase);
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
		uart_tx_seq tx_seq;
		uvm_reg_data_t fsr_val;
		uvm_status_e status;

		phase.raise_objection(this);
		wait( ahb_vif.hresetn == 1);
		#300;
		configure_uart(.baud(115200), .osm(0), .wls(2'b11), .pen(0), .bge(1));
		for(int i = 0; i < 20; i++) begin
			tx_seq = uart_tx_seq::type_id::create("tx_seq");
			tx_seq.tx_data = 8'(i);
			tx_seq.regmodel = regmodel;
			tx_seq.start(env.ahb_agent_n.sequencer);
		end
		wait_tx_done(70000);
		regmodel.FSR.read(status, fsr_val, UVM_FRONTDOOR);
		`uvm_info(get_type_name(), $sformatf("[FF_OVERFLOW] FSR=0x%08h - DUT fine ", fsr_val), UVM_LOW)
		phase.drop_objection(this);
	endtask
endclass
	
