class baud_16_4800_test extends baud_base_test;
	`uvm_component_utils(baud_16_4800_test)

	function new(string name="baud_16_4800_test", uvm_component parent);
		super.new(name, parent);
		BAUD_RATE = 4800;
		OSM_SEL = 0;
	endfunction
endclass
