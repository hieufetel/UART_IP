class ff_rx_overflow_test extends uart_base_test;
	`uvm_component_utils(ff_rx_overflow_test)

	function new(string name="ff_rx_overflow_test", uvm_component parent);
		super.new(name, parent);
	endfunction

	// DUT correctly drops 4 overflow frames. Tell the scoreboard to expect exactly
	// 4 RX drops - it still verifies the 16 stored frames (no muting). The test's
	// own rx_data loop below double-checks the stored data is intact and in order.
	virtual function void build_phase(uvm_phase phase);
		uvm_config_db#(int unsigned)::set(this, "env.scb", "rx_drop_expected", 4);
		super.build_phase(phase);
	endfunction

	virtual task run_phase(uvm_phase phase);
		uvm_status_e status;
		uvm_reg_data_t fsr_val;
		uart_vip_tx_seq vip_seq;
		uart_rx_read_seq rx_seq;

		phase.raise_objection(this);
		wait( ahb_vif.hresetn == 1);
		#300;
		configure_uart(.baud(9600), .osm(0), .wls(2'b11), .pen(0), .bge(1));
		for(int i = 0; i < 20; i++) begin
			vip_seq = uart_vip_tx_seq::type_id::create("vip_seq");
			vip_seq.tx_data = 8'(i);
			vip_seq.start(env.uart_agent_n.sequencer);
			#100;
		end
		regmodel.FSR.read(status, fsr_val, UVM_FRONTDOOR);
		if(!fsr_val[2])
			`uvm_error(get_type_name(), $sformatf("[FF_RX_OVF] rx full status not set after 20 transaction FSR=%0x08h ", fsr_val))
		else
			`uvm_info(get_type_name(), "[FF_RX_FULL] rx_full_status asserted set", UVM_LOW)


		// Only the first 16 frames are stored; the 4 overflow frames are correctly
		// dropped, so drain exactly 16 and verify they are intact.
		for(int i = 0; i < 16; i++) begin
			rx_seq = uart_rx_read_seq::type_id::create("rx_seq");
			rx_seq.regmodel = regmodel;
			rx_seq.start(env.ahb_agent_n.sequencer);
			if(rx_seq.rx_data !== 8'(i))
				`uvm_error(get_type_name(), $sformatf("[FF_RX_OVF] Exp: 0x%02h Act: 0x%02h", 8'(i), rx_seq.rx_data))
		end
		regmodel.FSR.read(status, fsr_val, UVM_FRONTDOOR);
		if(!fsr_val[3])
			`uvm_error(get_type_name(), "[FF_RX_OVF] rx_empty_status should be 1 after full transaction")
		else
			`uvm_info(get_type_name(), "[FF_RX_OVF] rx_empty_status correctly 1 after full transaction", UVM_LOW)

		phase.drop_objection(this);
	endtask
endclass
	
