class register_rbr_test extends uart_base_test;
	`uvm_component_utils(register_rbr_test)

	function new(string name="register_rbr_test", uvm_component parent);
		super.new(name, parent);
	endfunction

	virtual function void build_phase(uvm_phase phase);
		uvm_config_db#(bit)::set(this,"env.scb", "reg_scan_mode", 1'b1);
		super.build_phase(phase);
	endfunction

	virtual task run_phase(uvm_phase phase);
		ahb_write_seq wr;
		ahb_read_seq  rd;
		phase.raise_objection(this);
		wait(ahb_vif.hresetn == 1);
		#300;
		
		wr = ahb_write_seq::type_id::create("wr_rbr");
		wr.addr = 10'h01C;
		wr.data = 32'hFF;
		wr.start(env.ahb_agent_n.sequencer);
		`uvm_info(get_type_name(), $sformatf("[RBR] Write to RO reg hresp=%0b", wr.req.hresp), UVM_LOW)

		rd = ahb_read_seq::type_id::create("rd_rbr");
		rd.addr = 10'h01C;
		rd.start(env.ahb_agent_n.sequencer);
		`uvm_info(get_type_name(), $sformatf("[RBR] Rdata=%h", rd.rdata), UVM_LOW)

		if(rd.rdata === 32'hFF) begin
			`uvm_error(get_type_name, "[RBR] Write to RO registe return changed valued - must have no effect")
		end else begin
			`uvm_info(get_type_name, "[RBR] RO reg write has no effect", UVM_LOW)
		end

		phase.drop_objection(this);
	endtask
endclass



		
		
