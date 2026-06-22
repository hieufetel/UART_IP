class itr_tx_empty_test extends uart_base_test;
	`uvm_component_utils(itr_tx_empty_test)

	function new(string name="itr_tx_empty_test", uvm_component parent);
		super.new(name, parent);
	endfunction

	virtual task run_phase(uvm_phase phase);
		uvm_status_e status;
		uart_tx_seq tx_seq;
		phase.raise_objection(this);
		wait( ahb_vif.hresetn == 1);
		#300;
		configure_uart(.baud(9600), .osm(0), .wls(2'b11), .pen(0), .bge(1));
		regmodel.IER.write(status, 32'h02, UVM_FRONTDOOR);
		#300;
		if(ahb_vif.interrupt != 1'b1) begin
			`uvm_error(get_type_name(), "[ITR_TX_EMPTY] Interrupt not asserted when TX FIFO empty and IER[1] = 1")
		end else begin
			`uvm_info(get_type_name(), "[ITR_TX_EMPTY] Interrupt correctly asserted", UVM_LOW)
		end
		
		tx_seq = uart_tx_seq::type_id::create("tx_seq");
		tx_seq.tx_data = 8'hBC; 
		tx_seq.regmodel = regmodel;
		tx_seq.start(env.ahb_agent_n.sequencer);
		regmodel.IER.write(status, 32'h0, UVM_FRONTDOOR);
		#300;
		if(ahb_vif.interrupt != 1'b0) begin
			`uvm_error(get_type_name(), "[ITR_TX_EMPTY] Interrupt still asserted after cleared")
		end else begin
			`uvm_info(get_type_name(), "[ITR_TX_EMPTY] Interrupt correctly deasserted", UVM_LOW)
		end
		wait_tx_done();
		#(uart_cfg.baud_rate_switch * 13);   // let the final frame finish shifting out so the monitor captures it
		phase.drop_objection(this);
	endtask
endclass
 
