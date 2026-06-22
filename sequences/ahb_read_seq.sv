class ahb_read_seq extends uvm_sequence #(ahb_transaction);
	`uvm_object_utils(ahb_read_seq)

	bit[9:0] addr;
	bit[31:0] rdata;

	function new(string name ="ahb_read_seq");
		super.new(name);
	endfunction

	virtual task body();
		req = ahb_transaction::type_id::create("req");
		start_item(req);
		req.trans_type = ahb_transaction::READ;
		req.addr = addr;
		finish_item(req);
		rdata =req.rdata;
		`uvm_info(get_type_name(), $sformatf("[Seq] AHB Read addr=0x%03h rdata=0x%08h hresp=%b", addr, rdata, req.hresp), UVM_LOW)
	endtask
endclass



