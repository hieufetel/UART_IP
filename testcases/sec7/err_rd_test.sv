class err_rd_test extends uart_base_test;
	`uvm_component_utils(err_rd_test)

	function new(string name="err_rd_test", uvm_component parent);
		super.new(name, parent);
	endfunction

	virtual function void build_phase(uvm_phase phase);
		uvm_config_db#(bit)::set(this, "env.scb", "reg_scan_mode", 1'b1);
		super.build_phase(phase);
	endfunction

	virtual task run_phase(uvm_phase phase);
		ahb_read_seq 	rd;
		uvm_status_e 	status;
		uvm_reg_data_t  fsr_val;
		phase.raise_objection(this);
		wait( ahb_vif.hresetn == 1);
		#300;
		rd = ahb_read_seq::type_id::create("rd_tbr");
		rd.addr = 10'h018;   // TBR (write-only) - was 0x020 (OOB), mismatched the "Read TBR" intent
		rd.start(env.ahb_agent_n.sequencer);
		`uvm_info(get_type_name(), $sformatf("[ERR_RD] Read TBR (WO): rdata = 0x%08h hresp=%0b", rd.rdata, rd.req.hresp), UVM_LOW)
		if(rd.rdata != 32'h0) 
			`uvm_warning(get_type_name(), "[ERR_RD] TBR read returned non-zero - spec says WO reads return 0")
		rd = ahb_read_seq::type_id::create("rd_oob");
		rd.addr = 10'h022;
		rd.start(env.ahb_agent_n.sequencer);
		`uvm_info(get_type_name(), $sformatf("[ERR_RD] Read OOB 0x022: rdata=0x%08h hresp=%0b", rd.rdata, rd.req.hresp), UVM_LOW)
		regmodel.FSR.read(status, fsr_val, UVM_FRONTDOOR);
		`uvm_info(get_type_name(), $sformatf("[ERR_RD] Post-error FSR=0x%08h - DUT still responsive", fsr_val), UVM_LOW)
		phase.drop_objection(this);
	endtask
endclass

