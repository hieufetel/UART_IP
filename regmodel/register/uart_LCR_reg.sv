class uart_LCR_reg extends uvm_reg;
	`uvm_object_utils(uart_LCR_reg)

	uvm_reg_field rsvd;
	rand uvm_reg_field wls;
	rand uvm_reg_field stb;
	rand uvm_reg_field pen;
	rand uvm_reg_field eps;
	rand uvm_reg_field bge;

	function new(string name="uart_LCR_reg"); 
		super.new(name, 32, UVM_NO_COVERAGE);
	endfunction

	virtual function void build();
		rsvd = uvm_reg_field::type_id::create("rsvd");
		wls  = uvm_reg_field::type_id::create("wls");
		stb  = uvm_reg_field::type_id::create("stb");
		pen  = uvm_reg_field::type_id::create("pen");
		eps  = uvm_reg_field::type_id::create("eps");
		bge  = uvm_reg_field::type_id::create("bge");
		
		wls.configure(this, 2, 0, "RW", 0, 2'b11, 1,1,1);
		stb.configure(this, 1, 2, "RW", 0, 0, 1, 1, 1);
		pen.configure(this, 1, 3, "RW", 0, 0, 1, 1, 1);
		eps.configure(this, 1, 4, "RW", 0, 0, 1, 1, 1);
		bge.configure(this, 1, 5, "RW", 0, 0, 1, 1, 1);
		rsvd.configure(this, 26, 6, "RO", 0, 0, 1, 0, 1);
	endfunction

endclass
