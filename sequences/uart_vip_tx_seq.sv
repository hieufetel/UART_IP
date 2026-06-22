class uart_vip_tx_seq extends uvm_sequence#(uart_transaction);
	`uvm_object_utils(uart_vip_tx_seq)

	rand bit[7:0] tx_data;

	function new(string name="uart_vip_tx_seq");
		super.new(name);
	endfunction

	virtual task body();
		req = uart_transaction::type_id::create("req");
		start_item(req);
		req.dir 	= uart_transaction::TX_DIRECTION;
		req.data	= tx_data;
		req.parity_bit	= ^req.data;
		finish_item(req);
		`uvm_info(get_type_name(), $sformatf("[VIP_TX_Sequence] Sent to DUT Rx: 0x%02h", tx_data), UVM_LOW)
	endtask
endclass
