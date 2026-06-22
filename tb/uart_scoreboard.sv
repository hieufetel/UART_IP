`uvm_analysis_imp_decl(_ahb)
`uvm_analysis_imp_decl(_uart_dut_tx)
`uvm_analysis_imp_decl(_uart_dut_rx)

class uart_scoreboard extends uvm_scoreboard;
	`uvm_component_utils(uart_scoreboard);

	ahb_transaction exp_tx_q[$];
	uart_transaction act_tx_q[$];

	uart_transaction exp_rx_q[$];
	ahb_transaction  act_rx_q[$];

	uvm_analysis_imp_ahb#(ahb_transaction, uart_scoreboard) ahb_export;
	uvm_analysis_imp_uart_dut_tx#(uart_transaction, uart_scoreboard) uart_dut_tx_export;
	uvm_analysis_imp_uart_dut_rx#(uart_transaction, uart_scoreboard) uart_dut_rx_export;

	int tx_pass, tx_fail, rx_pass, rx_fail;

	uart_configuration uart_cfg;
	localparam TBR_ADDR = 10'h018;
	localparam RBR_ADDR = 10'h01C;
	function new(string name="uart_scoreboard", uvm_component parent);
		super.new(name, parent);
	endfunction: new

	bit reg_scan_mode = 0;
	// # of bytes a test expects the DUT to legitimately drop (e.g. FIFO overflow).
	// The scoreboard still verifies every byte that IS transmitted/received; it
	// only tolerates exactly this many unmatched "expected" entries at the end.
	int unsigned tx_drop_expected = 0;
	int unsigned rx_drop_expected = 0;
	virtual function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		ahb_export = new("ahb_export", this);
		uart_dut_tx_export = new("uart_dut_tx_export", this);
		uart_dut_rx_export = new("uart_dut_rx_export", this);
		tx_pass = 0; tx_fail=0; rx_pass=0; rx_fail=0;
		void'(uvm_config_db#(bit)::get(this,"","reg_scan_mode", reg_scan_mode));
		void'(uvm_config_db#(int unsigned)::get(this,"","tx_drop_expected", tx_drop_expected));
		void'(uvm_config_db#(int unsigned)::get(this,"","rx_drop_expected", rx_drop_expected));
	endfunction: build_phase

	virtual function void write_ahb(ahb_transaction tr);
		`uvm_info(get_type_name(), $sformatf("[Scoreboard_AHB] %s", tr.convert2string()), UVM_HIGH)
		if(tr.trans_type == ahb_transaction::WRITE && tr.addr == TBR_ADDR) begin 
			exp_tx_q.push_back(tr);
			`uvm_info(get_type_name(), $sformatf("[Scoreboard] TX expected queued: data=0x%02h", tr.data[7:0]), UVM_LOW)
			check_tx();
		end

		if(tr.trans_type == ahb_transaction::READ && tr.addr == RBR_ADDR && !reg_scan_mode) begin
			act_rx_q.push_back(tr);
			`uvm_info(get_type_name(), $sformatf("[Scoreboard] RX actual queued: rdata=0x%02h", tr.rdata[7:0]), UVM_LOW)
			check_rx();
		end
	endfunction 

	virtual function void write_uart_dut_tx(uart_transaction tr);
		`uvm_info(get_type_name(), $sformatf("[Scoreboard UART TX] DUT sent: data=0x%02h", tr.data[7:0]), UVM_LOW)
		act_tx_q.push_back(tr);
		check_tx();
	endfunction

	virtual function void write_uart_dut_rx(uart_transaction tr);
		`uvm_info(get_type_name(), $sformatf("[Scoreboard UART RX] VIP sent to DUT: data=0x%02h", tr.data[7:0]), UVM_LOW)
		exp_rx_q.push_back(tr);
		check_rx();
	endfunction

	function void check_tx();
		bit[7:0] mask;
		int num_bits;
		while(exp_tx_q.size() > 0 && act_tx_q.size() > 0) begin
			ahb_transaction exp = exp_tx_q.pop_front();
			uart_transaction act = act_tx_q.pop_front();
			num_bits = (uart_cfg != null) ? uart_cfg.data_size() : 8;
			if(num_bits > 8) num_bits = 8;
			mask = num_bits >= 8 ? 8'hFF : ((8'h1 << num_bits) - 8'h1);
			if((exp.data[7:0] & mask) === (act.data[7:0] & mask)) begin
				tx_pass++;
				`uvm_info(get_type_name(), $sformatf("[TEST_PASSED][TX] Expected=0x%02h  Actual=0x%02h  Mask=0x%02h", exp.data[7:0] & mask, act.data[7:0] & mask, mask), UVM_LOW)
			end else begin
				tx_fail++;
				`uvm_error(get_type_name(), $sformatf("[TEST_FAILED][TX] Expected=0x%02h  Actual=0x%02h  Mask=0x%02h", exp.data[7:0] & mask, act.data[7:0] & mask, mask))
			end
		end
	endfunction 	


	function void check_rx();
		bit[7:0] mask;
		int num_bits;
		while(exp_rx_q.size() > 0 && act_rx_q.size() > 0) begin
			uart_transaction  exp = exp_rx_q.pop_front();
			ahb_transaction    act = act_rx_q.pop_front();
			num_bits = (uart_cfg != null) ? uart_cfg.data_size() : 8;
			if(num_bits > 8) num_bits = 8;
			mask = num_bits >= 8 ? 8'hFF : ((8'h1 << num_bits) - 8'h1);
			if((exp.data[7:0] & mask) === (act.rdata[7:0] & mask)) begin
				rx_pass++;
				`uvm_info(get_type_name(), $sformatf("[TEST_PASSED][RX] Expected=0x%02h  Actual=0x%02h  Mask=0x%02h", exp.data[7:0] & mask, act.rdata[7:0] & mask, mask), UVM_LOW)
			end else begin
				rx_fail++;
				`uvm_error(get_type_name(), $sformatf("[TEST_FAILED][RX] Expected=0x%02h  Actual=0x%02h  Mask=0x%02h", exp.data[7:0] & mask, act.rdata[7:0] & mask, mask))
			end
		end
	endfunction

	virtual function void check_phase(uvm_phase phase);
		super.check_phase(phase);
		if(exp_tx_q.size() != tx_drop_expected)
			`uvm_error(get_type_name(), $sformatf("[TX]: %0d expected unmatched, but %0d overflow drops expected", exp_tx_q.size(), tx_drop_expected))
		else if(tx_drop_expected != 0)
			`uvm_info(get_type_name(), $sformatf("[TX]: %0d expected overflow drops confirmed - DUT dropped exactly the excess", tx_drop_expected), UVM_LOW)
		if(act_tx_q.size() != 0)
			`uvm_error(get_type_name(), $sformatf("[TX]: %0d actual transaction not compare", act_tx_q.size()))
		if(exp_rx_q.size() != rx_drop_expected)
			`uvm_error(get_type_name(), $sformatf("[RX]: %0d expected unmatched, but %0d overflow drops expected", exp_rx_q.size(), rx_drop_expected))
		else if(rx_drop_expected != 0)
			`uvm_info(get_type_name(), $sformatf("[RX]: %0d expected overflow drops confirmed - DUT dropped exactly the excess", rx_drop_expected), UVM_LOW)
		if(act_rx_q.size() != 0)
			`uvm_error(get_type_name(), $sformatf("[RX]: %0d actual transaction not compare", act_rx_q.size()))
		`uvm_info(get_type_name(), $sformatf("========= SCOREBOARD SUMMARY: TX[PASS: %0d, FAIL: %0d] - RX[PASS: %0d, FAIL: %0d]", tx_pass, tx_fail, rx_pass, rx_fail), UVM_NONE)
	endfunction


endclass: uart_scoreboard

