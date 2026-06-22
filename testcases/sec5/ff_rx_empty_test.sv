class ff_rx_empty_test extends uart_base_test;
	`uvm_component_utils(ff_rx_empty_test)

	function new(string name="ff_rx_empty_test", uvm_component parent);
		super.new(name, parent);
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
		for(int i = 0; i < 4; i++) begin
			vip_seq = uart_vip_tx_seq::type_id::create("vip_seq");
			vip_seq.tx_data = 8'(8'hC0 | i);
			vip_seq.start(env.uart_agent_n.sequencer);
		end
		for(int i = 0; i < 4; i++) begin
			rx_seq = uart_rx_read_seq::type_id::create("rx_seq");
			rx_seq.regmodel = regmodel;
			rx_seq.start(env.ahb_agent_n.sequencer);
		end
		regmodel.FSR.read(status, fsr_val, UVM_FRONTDOOR);
		if(fsr_val[3] != 1)
			`uvm_error(get_type_name(), "[FF_RX_EMPTY] rx_empty_status should be 1 after full transaction")
		else
			`uvm_info(get_type_name(), "[FF_RX_EMPTY] rx_empty_status correctly 1 after full transaction", UVM_LOW)

		phase.drop_objection(this);
	endtask
endclass
		
