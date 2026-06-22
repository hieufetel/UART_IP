class fd_parity_none_test extends fd_base_test;
	`uvm_component_utils(fd_parity_none_test)

	function new(string name="fd_parity_none_test", uvm_component parent);
		super.new(name, parent);
		fd_wls = 2'b11;
		fd_pen = 0;
	endfunction
 endclass
	
