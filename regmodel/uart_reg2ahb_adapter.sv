class uart_reg2ahb_adapter extends uvm_reg_adapter;
	`uvm_object_utils(uart_reg2ahb_adapter)

	function new(string name="uart_reg2ahb_adapter");
		super.new(name);
		supports_byte_enable = 0;
		provides_responses = 0;
	endfunction

	virtual function uvm_sequence_item reg2bus(const ref uvm_reg_bus_op rw);
		ahb_transaction tr = ahb_transaction::type_id::create("tr");
		tr.trans_type = (rw.kind == UVM_WRITE) ? ahb_transaction::WRITE : ahb_transaction::READ;
		tr.addr = rw.addr[9:0];
		tr.data = rw.data;
		`uvm_info(get_type_name(), $sformatf("reg2bus: addr=0x%0h data=0x%0h kind=%0s", tr.addr, tr.data, tr.trans_type.name()), UVM_HIGH)
		return tr;
	endfunction

	virtual function void bus2reg(uvm_sequence_item bus_item, ref uvm_reg_bus_op rw);
		ahb_transaction tr;
		if(!$cast(tr, bus_item))
			`uvm_fatal(get_type_name(), "Failed to cast bus_item to ahb_transaction")
		rw.kind = (tr.trans_type == ahb_transaction::WRITE) ? UVM_WRITE : UVM_READ;
		rw.addr = tr.addr;
		rw.data = (tr.trans_type == ahb_transaction::READ) ? tr.rdata : tr.data;
		rw.status = (tr.hresp == 1'b0) ? UVM_IS_OK : UVM_NOT_OK;
		`uvm_info(get_type_name(), $sformatf("bus2reg: addr=0x%0h data=0x%0h kind=%0s status=%0s", rw.addr, rw.data, rw.kind.name(), rw.status.name()), UVM_HIGH)
	endfunction
endclass






























