class register_reserved_test extends uart_base_test;
	`uvm_component_utils(register_reserved_test)

	function new(string name="register_reserved_test", uvm_component parent);
		super.new(name, parent);
	endfunction

	virtual function void build_phase(uvm_phase phase);
		uvm_config_db#(bit)::set(this,"env.scb", "reg_scan_mode", 1'b1);
		super.build_phase(phase);
	endfunction

	task check_reserved(bit[9:0] addr);
		ahb_write_seq wr;
		ahb_read_seq  rd;

		wr = ahb_write_seq::type_id::create("wr");
		wr.addr = addr;
		wr.data = 32'hAB;
		wr.start(env.ahb_agent_n.sequencer);

		// reserved WRITE must also return HRESP error (closes x_access_hresp wr x error)
		if(wr.req.hresp !== 1'b1)
			`uvm_error(get_type_name(), $sformatf("[RSVD] reserved write addr=0x%03h expected HRESP=1, got %0b", addr, wr.req.hresp))

		rd = ahb_read_seq::type_id::create("rd");
		rd.addr = addr;
		rd.start(env.ahb_agent_n.sequencer);

		if(rd.rdata !== 32'hFFFF_FFFF)
			`uvm_error(get_type_name(), "[RSVD] Reserved read as 32'hFFFF_FFFF")

		if(rd.req.hresp !== 1'b1)
			`uvm_error(get_type_name(), "Access to the reserved register cause of return HRESP")
	endtask

	virtual task run_phase(uvm_phase phase);
		phase.raise_objection(this);
		wait(ahb_vif.hresetn == 1);
		#300;

		check_reserved(10'h020);
		check_reserved(10'hA30);
		check_reserved(10'hB40);
		check_reserved(10'hC50);
		check_reserved(10'hD60);
		phase.drop_objection(this);
	endtask
endclass


