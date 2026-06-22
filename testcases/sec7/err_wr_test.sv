class err_wr_test extends uart_base_test;
	`uvm_component_utils(err_wr_test)

	function new(string name="err_wr_test", uvm_component parent);
		super.new(name, parent);
	endfunction

	virtual function void build_phase(uvm_phase phase);
		uvm_config_db#(bit)::set(this, "env.scb", "reg_scan_mode", 1'b1);
		super.build_phase(phase);
	endfunction

	virtual task run_phase(uvm_phase phase);
		ahb_write_seq wr;
		uvm_status_e status;
		uvm_reg_data_t fsr_val;

		phase.raise_objection(this);
		wait( ahb_vif.hresetn == 1);
		#300;
		wr = ahb_write_seq::type_id::create("wr_rbr");
		wr.addr = 10'h01C;
		wr.data = 32'hDEAD_BEEF;
		wr.start(env.ahb_agent_n.sequencer);
		`uvm_info(get_type_name(), $sformatf("[ERR_WR] Write to RBR: hresp = %0b", wr.req.hresp), UVM_LOW)
		wr = ahb_write_seq::type_id::create("wr_oob");
		wr.addr = 10'h020;
		wr.data = 32'hCAFE_DEFA;
		wr.start(env.ahb_agent_n.sequencer);
		`uvm_info(get_type_name(), $sformatf("[ERR_WR] Write to OOB 0x020: hresp = %0b", wr.req.hresp), UVM_LOW)
		regmodel.FSR.read(status, fsr_val, UVM_FRONTDOOR);
		phase.drop_objection(this);
	endtask
endclass
