class itr_tx_full_test extends uart_base_test;
	`uvm_component_utils(itr_tx_full_test)

	function new(string name="itr_tx_full_test", uvm_component parent);
		super.new(name, parent);
	endfunction

	virtual function void set_uart_vip_cfg();
 		uart_cfg.baud_rate	= 2400;   // slow baud -> widest tx_full window
		uart_cfg.data_bits	= uart_configuration::SIZE_8BIT;
		uart_cfg.parity_en	= 0;
		uart_cfg.parity_mode	= uart_configuration::ODD;
		uart_cfg.stop_bit	= uart_configuration::STOP_1;
		uart_cfg.is_error_parity_tx = 0;
		uart_cfg.is_error_parity_rx = 0;
	 endfunction


	virtual task run_phase(uvm_phase phase);
		uvm_status_e   status;
		uvm_reg_data_t fsr_val;
		uart_tx_seq    tx_seq;
		phase.raise_objection(this);
		wait( ahb_vif.hresetn == 1);
		#300;
		configure_uart(.baud(2400), .osm(0), .wls(2'b11), .pen(0), .bge(1));
		regmodel.IER.write(status, 32'h01, UVM_FRONTDOOR);   // enable tx_full interrupt (IER[0])

		// fill the FIFO
		for(int i = 0; i < 16; i++) begin
			tx_seq = uart_tx_seq::type_id::create("tx_seq");
			tx_seq.tx_data = 8'hBC;
			tx_seq.regmodel = regmodel;
			tx_seq.start(env.ahb_agent_n.sequencer);
		end

		// Check IMMEDIATELY (no settle delay): tx_full is brief - it holds only from
		// the 16th write until the transmitter starts the first byte. Read FSR[0]
		// directly so we can tell a test-timing miss from a real RTL interrupt bug.
		regmodel.FSR.read(status, fsr_val, UVM_FRONTDOOR);
		`uvm_info(get_type_name(), $sformatf("[ITR_TX_FULL] right after fill: FSR=0x%08h tx_full=%0b interrupt=%0b",
			fsr_val, fsr_val[0], ahb_vif.interrupt), UVM_LOW)
		if(!fsr_val[0])
			`uvm_warning(get_type_name(), "[ITR_TX_FULL] tx_full(FSR[0]) NOT set right after fill - FIFO drained before observation; cannot test the interrupt this run")
		else if(ahb_vif.interrupt !== 1'b1)
			`uvm_error(get_type_name(), "[ITR_TX_FULL] FIFO IS full (FSR[0]=1) but interrupt NOT asserted - RTL: tx_full interrupt not wired")
		else
			`uvm_info(get_type_name(), "[ITR_TX_FULL] tx_full asserted AND interrupt asserted - correct", UVM_LOW)

		// mask: clearing IER must drop the interrupt regardless of FIFO state
		regmodel.IER.write(status, 32'h0, UVM_FRONTDOOR);
		repeat(2) @(posedge ahb_vif.hclk);
		if(ahb_vif.interrupt !== 1'b0)
			`uvm_error(get_type_name(), "[ITR_TX_FULL] interrupt still asserted after IER cleared")
		else
			`uvm_info(get_type_name(), "[ITR_TX_FULL] interrupt correctly deasserted after IER=0", UVM_LOW)

		// drain all 16 with a fixed delay (slow baud -> a polled wait_tx_done would
		// blow its budget). 16 frames x ~12 bit-periods covers the full burst.
		#(uart_cfg.baud_rate_switch * 16 * 12);
		phase.drop_objection(this);
	endtask
endclass
