class uart_rx_read_seq extends uvm_sequence;
	`uvm_object_utils(uart_rx_read_seq)

	bit[7:0] rx_data;
	uart_reg_block regmodel;
	int time_out = 5000;

	function new(string name ="uart_rx_read_seq");
		super.new(name);
	endfunction

	virtual task body();
		uvm_status_e status;
		uvm_reg_data_t fsr_val, rbr_val;
		int cnt = 0;

		if(regmodel == null)
			`uvm_fatal(get_type_name(), "regmodel handle is null")

		do begin
			regmodel.FSR.read(status,fsr_val, UVM_FRONTDOOR);
			cnt++;
			if(cnt >= time_out) begin
				`uvm_error(get_type_name(), "[RX_Sequence] Timeout waiting for RX FIFO")
				return;
			end
		end while(fsr_val[3] == 1'b1);

		regmodel.RBR.read(status, rbr_val, UVM_FRONTDOOR);
		rx_data = rbr_val[7:0];
		`uvm_info(get_type_name(), $sformatf("[RX_Sequence] Read RBR: 0x%02h", rx_data), UVM_LOW)
	endtask
endclass
