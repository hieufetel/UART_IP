class uart_RBR_reg extends uvm_reg;
	`uvm_object_utils(uart_RBR_reg)

	uvm_reg_field rsvd;
 	uvm_reg_field rx_data;

	function new(string name="uart_RBR_reg");
		super.new(name, 32, UVM_NO_COVERAGE);
	endfunction

	virtual function void build();
		rsvd    = uvm_reg_field::type_id::create("rsvd");
		rx_data = uvm_reg_field::type_id::create("rx_data");

		rx_data.configure(this, 8,  0, "RO", 1, 0, 1, 0, 0);
		rsvd.configure(this   , 24, 8, "RO", 0, 0, 1, 0, 0);
	endfunction
endclass
