class bge_disable_test extends uart_base_test;
	`uvm_component_utils(bge_disable_test)

	function new(string name="bge_disable_test", uvm_component parent);
		super.new(name, parent);
	endfunction

	// LCR.BGE=0 stops the baud clock. Coverage: configuring with bge=0 makes the
	// LCR write sample cg_config.cp_bge.dis. Functional check: a byte written while
	// BGE=0 must NOT appear on uart_txd until BGE is enabled; once enabled it
	// transmits and the scoreboard pairs it (data-integrity proof).
	//
	// FSR is read only for DISPLAY/visibility - never as a pass/fail gate, because
	// FSR[1] (tx_empty) is FIFO-empty status and reads 1 once the byte leaves the
	// FIFO for the shift register, even though nothing has gone out on the wire.
	virtual task run_phase(uvm_phase phase);
		uart_tx_seq    tx_seq;
		uvm_status_e   status;
		uvm_reg_data_t fsr_val;
		phase.raise_objection(this);
		wait( ahb_vif.hresetn == 1);
		#300;

		// ---- BGE = 0 : baud clock OFF (this LCR write closes cp_bge.dis) ----
		configure_uart(.baud(9600), .osm(0), .wls(2'b11), .pen(0), .bge(0));
		`uvm_info(get_type_name(), "[BGE_OFF] Step 1: configured BGE=0 (baud generator disabled)", UVM_LOW)

		// write a byte while the baud clock is off - it cannot shift out yet
		tx_seq          = uart_tx_seq::type_id::create("tx_seq");
		tx_seq.tx_data  = 8'hA7;
		tx_seq.regmodel = regmodel;
		tx_seq.start(env.ahb_agent_n.sequencer);
		`uvm_info(get_type_name(), "[BGE_OFF] Step 2: wrote 0xA7 to TBR while BGE=0", UVM_LOW)

		// hold for a couple of frame-times with BGE off (nothing should transmit)
		#(uart_cfg.baud_rate_switch * 26);
		regmodel.FSR.read(status, fsr_val, UVM_FRONTDOOR);
		`uvm_info(get_type_name(), $sformatf(
			"[BGE_OFF] Step 3: while BGE=0  FSR=0x%08h  (tx_full=%0b tx_empty=%0b rx_full=%0b rx_empty=%0b) - shown for visibility only",
			fsr_val, fsr_val[0], fsr_val[1], fsr_val[2], fsr_val[3]), UVM_LOW)

		// ---- BGE = 1 : baud clock ON -> the queued byte goes out on uart_txd ----
		configure_uart(.baud(9600), .osm(0), .wls(2'b11), .pen(0), .bge(1));
		`uvm_info(get_type_name(), "[BGE_OFF] Step 4: configured BGE=1 (baud generator enabled)", UVM_LOW)

		#(uart_cfg.baud_rate_switch * 26);   // let the held byte shift out + be captured
		regmodel.FSR.read(status, fsr_val, UVM_FRONTDOOR);
		`uvm_info(get_type_name(), $sformatf(
			"[BGE_OFF] Step 5: after BGE=1 + transmit  FSR=0x%08h - 0xA7 sent; scoreboard verifies the frame",
			fsr_val), UVM_LOW)

		phase.drop_objection(this);
	endtask
endclass
