class baud_16_9600_test extends baud_base_test;
	`uvm_component_utils(baud_16_9600_test)

	function new(string name="baud_16_9600_test", uvm_component parent);
		super.new(name, parent);
		BAUD_RATE = 9600;
		OSM_SEL = 0;
	endfunction
endclass
