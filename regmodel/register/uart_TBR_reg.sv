class uart_TBR_reg extends uvm_reg;
	`uvm_object_utils(uart_TBR_reg)
	
	uvm_reg_field rsvd;
	rand uvm_reg_field tx_data;

	function new(string name="uart_TBR_reg");
		super.new(name, 32, UVM_NO_COVERAGE);
	endfunction

	virtual function void build();
		rsvd = uvm_reg_field::type_id::create("rsvd");
		tx_data = uvm_reg_field::type_id::create("tx_data");

		tx_data.configure(this, 8, 0, "WO", 0, 0, 1, 1, 1);
		rsvd.configure(this, 24, 8, "RO", 0, 0, 1, 0, 1);
	endfunction
endclass
