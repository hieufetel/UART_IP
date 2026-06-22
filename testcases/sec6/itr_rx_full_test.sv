class itr_rx_full_test extends uart_base_test;
	`uvm_component_utils(itr_rx_full_test)

	function new(string name="itr_rx_full_test", uvm_component parent);
		super.new(name, parent);
	endfunction

	virtual task run_phase(uvm_phase phase);
		uvm_status_e status;
		uart_vip_tx_seq vip_seq;
		uart_rx_read_seq rx_seq;
		phase.raise_objection(this);
		wait( ahb_vif.hresetn == 1);
		#300;
		configure_uart(.baud(9600), .osm(0), .wls(2'b11), .pen(0), .bge(1));
		regmodel.IER.write(status, 32'h04, UVM_FRONTDOOR);   // enable rx_full interrupt (IER[2])
		#300;
		for(int i = 0; i < 16; i++) begin
			vip_seq = uart_vip_tx_seq::type_id::create("vip_seq");
			vip_seq.tx_data = 8'(i);
			vip_seq.start(env.uart_agent_n.sequencer);
			#100;
		end
		wait_rx_empty();
		#500;
		if(ahb_vif.interrupt != 1'b1)
			`uvm_error(get_type_name(), "[ITR_RX_FULL] Interrupt not asserted when RX FIFO full and IER[2]=1")
		else
			`uvm_info(get_type_name(), "[ITR_RX_FULL] Interrupt correctly asserted", UVM_LOW)
		regmodel.IER.write(status, 32'h0, UVM_FRONTDOOR);
		for(int i = 0; i < 16; i++) begin
			rx_seq = uart_rx_read_seq::type_id::create("rx_seq");
			rx_seq.regmodel = regmodel;
			rx_seq.start(env.ahb_agent_n.sequencer);
		end
		phase.drop_objection(this);
	endtask
endclass
