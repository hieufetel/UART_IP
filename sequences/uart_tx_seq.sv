class uart_tx_seq extends uvm_sequence;
	`uvm_object_utils(uart_tx_seq)

	rand bit[7:0] tx_data;
	uart_reg_block regmodel;

	function new(string name="uart_tx_seq");
		super.new(name);
	endfunction

	virtual task body();
		uvm_status_e status;
		if(regmodel == null) begin
			`uvm_fatal(get_type_name(), "regmodel handle is null.")
		end
		regmodel.TBR.write(status, {24'h0, tx_data}, UVM_FRONTDOOR);
		`uvm_info(get_type_name(), $sformatf("[TX_Sequence] Write to TBR: 0x%02h", tx_data), UVM_LOW)
	endtask
endclass


