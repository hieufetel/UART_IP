class baud_16_2400_test extends baud_base_test;
	`uvm_component_utils(baud_16_2400_test)

	function new(string name="baud_16_2400_test", uvm_component parent);
		super.new(name, parent);
		BAUD_RATE = 2400;
		OSM_SEL = 0;
	endfunction
endclass
