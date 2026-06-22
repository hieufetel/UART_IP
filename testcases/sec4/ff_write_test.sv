class ff_write_test extends uart_base_test;
	`uvm_component_utils(ff_write_test)

	function new(string name="ff_write_test", uvm_component parent);
		super.new(name, parent);
	endfunction

	virtual task run_phase(uvm_phase phase);
		phase.raise_objection(this);
		wait( ahb_vif.hresetn == 1);
		#300;
		configure_uart(.baud(9600), .osm(0), .wls(2'b11), .pen(0), .bge(1));
		send_tx_byte(8'hEF);
		phase.drop_objection(this);
	endtask
endclass
