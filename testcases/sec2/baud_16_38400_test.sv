class baud_16_38400_test extends baud_base_test;
	`uvm_component_utils(baud_16_38400_test)

	function new(string name="baud_16_38400_test", uvm_component parent);
		super.new(name, parent);
		BAUD_RATE = 38400;
		OSM_SEL = 0;
	endfunction
endclass
