class ahb_driver extends uvm_driver#(ahb_transaction);
	`uvm_component_utils(ahb_driver)

	virtual ahb_if ahb_vif;

	function new(string name="ahb_driver", uvm_component parent);
		super.new(name, parent);
	endfunction

	virtual function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		if(!uvm_config_db#(virtual ahb_if)::get(this,"", "ahb_vif", ahb_vif))
			`uvm_fatal(get_type_name(), $sformatf("Failed to get ahb_vif from uvm_config_db. Please check!"))
	endfunction

	virtual task run_phase(uvm_phase phase);
		ahb_vif.hsel = 1'b0;
		ahb_vif.htrans = 2'b00;
		ahb_vif.hwrite = 1'b0;
		ahb_vif.haddr = 10'h0;
		ahb_vif.hwdata = 32'h0;
		ahb_vif.hburst = 3'b0;
		ahb_vif.hsize  = 3'b010;
		ahb_vif.hprot  = 4'b0011;
		@(posedge ahb_vif.hresetn);
		@(posedge ahb_vif.hclk);

		forever begin
		seq_item_port.get_next_item(req);
		ahb_drive(req);
		seq_item_port.item_done();
		end
	endtask: run_phase

	task ahb_drive(ahb_transaction tr);
		@(posedge ahb_vif.hclk);
		ahb_vif.hsel    <= 1'b1;
		ahb_vif.htrans  <= 2'b10;
		ahb_vif.haddr   <= tr.addr;
		ahb_vif.hwrite  <= (tr.trans_type == ahb_transaction::WRITE);
		ahb_vif.hburst  <= 3'b000;
		ahb_vif.hsize   <= 3'b010;
		@(posedge ahb_vif.hclk);
		ahb_vif.htrans  <= 2'b00;
		if(tr.trans_type == ahb_transaction::WRITE)
			ahb_vif.hwdata <= tr.data;
		@(posedge ahb_vif.hclk);
		while(!ahb_vif.hreadyout) @(posedge ahb_vif.hclk);
		tr.hresp = ahb_vif.hresp;
		if(tr.trans_type == ahb_transaction::READ) begin
			tr.rdata = ahb_vif.hrdata;
		end
		ahb_vif.hsel <= 0;
		`uvm_info(get_type_name(), $sformatf("[AHB_DRV] %s", tr.convert2string()), UVM_LOW)
	endtask
endclass: ahb_driver

		
