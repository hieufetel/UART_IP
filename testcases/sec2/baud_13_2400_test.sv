class baud_13_2400_test extends baud_base_test;
	`uvm_component_utils(baud_13_2400_test)

	function new(string name="baud_13_2400_test", uvm_component parent);
		super.new(name, parent);
		BAUD_RATE = 2400;
		OSM_SEL = 1;
	endfunction
endclass
