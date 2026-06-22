class ahb_monitor extends uvm_monitor;
	`uvm_component_utils(ahb_monitor)

	uvm_analysis_port #(ahb_transaction) mon_port;
	virtual ahb_if ahb_vif;

	function new(string name="ahb_monitor", uvm_component parent);
		super.new(name, parent);
		mon_port = new("mon_port", this);
	endfunction

	virtual function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		if(!uvm_config_db #(virtual ahb_if)::get(this, "", "ahb_vif", ahb_vif))
			`uvm_fatal(get_type_name(), $sformatf("Failed to get ahb_vif from uvm_config_db. Please check!"))
	endfunction

	virtual task run_phase(uvm_phase phase);
		ahb_transaction tr;
		@(posedge ahb_vif.hresetn);
		forever begin 
			@(posedge ahb_vif.hclk);
			#1ns;
			if(ahb_vif.hsel && (ahb_vif.htrans == 2'b10)) begin
				tr = ahb_transaction::type_id::create("tr");
				tr.addr = ahb_vif.haddr;
				tr.trans_type = ahb_vif.hwrite ? ahb_transaction::WRITE : ahb_transaction::READ;

				@(posedge ahb_vif.hclk);
				#1ns;
				if(tr.trans_type == ahb_transaction::WRITE) 
					tr.data = ahb_vif.hwdata;
				while(!ahb_vif.hreadyout) begin 
				@(posedge ahb_vif.hclk); #1ns;
				end
				tr.hresp = ahb_vif.hresp;
				if(tr.trans_type == ahb_transaction::READ)
					tr.rdata = ahb_vif.hrdata;
				`uvm_info(get_type_name(), $sformatf("[AHB_MON] %s", tr.convert2string()), UVM_LOW)
				mon_port.write(tr);
			end
		end
	endtask
endclass




