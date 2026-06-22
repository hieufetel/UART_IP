class baud_13_19200_test extends baud_base_test;
	`uvm_component_utils(baud_13_19200_test)

	function new(string name="baud_13_19200_test", uvm_component parent);
		super.new(name, parent);
		BAUD_RATE = 19200;
		OSM_SEL = 1;
	endfunction
endclass
