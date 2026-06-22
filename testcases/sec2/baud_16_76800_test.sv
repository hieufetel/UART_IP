class baud_16_76800_test extends baud_base_test;
	`uvm_component_utils(baud_16_76800_test)

	function new(string name="baud_16_76800_test", uvm_component parent);
		super.new(name, parent);
		BAUD_RATE = 76800;
		OSM_SEL = 0;
	endfunction
endclass
