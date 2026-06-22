class ahb_write_seq extends uvm_sequence #(ahb_transaction);
	`uvm_object_utils(ahb_write_seq)

	bit[9:0] addr;
	bit[31:0] data;

	function new(string name ="ahb_write_seq");
		super.new(name);
	endfunction

	virtual task body();
		req = ahb_transaction::type_id::create("req");
		start_item(req);
		req.trans_type = ahb_transaction::WRITE;
		req.addr = addr;
		req.data = data;
		finish_item(req);
		`uvm_info(get_type_name(), $sformatf("[Seq] AHB Write addr=0x%03h data=0x%08h hresp=%b", addr, data, req.hresp), UVM_LOW)
	endtask
endclass



