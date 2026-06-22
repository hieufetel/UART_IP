class register_tbr_test extends uart_base_test;
	`uvm_component_utils(register_tbr_test)

	function new(string name="register_tbr_test", uvm_component parent);
		super.new(name, parent);
	endfunction

	virtual task run_phase(uvm_phase phase);
		phase.raise_objection(this);
		wait( ahb_vif.hresetn == 1);
		#300;
		@(posedge ahb_vif.hclk);
		configure_uart(.baud(9600), .osm(0), .wls(2'b11), .pen(0), .bge(1));
		send_tx_byte(8'hA5);
		phase.drop_objection(this);
	endtask
endclass: register_tbr_test
