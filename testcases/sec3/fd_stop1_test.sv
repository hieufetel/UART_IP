class fd_stop1_test extends fd_base_test;
	`uvm_component_utils(fd_stop1_test)

	function new(string name="fd_stop1_test", uvm_component parent);
		super.new(name, parent);
		fd_wls = 2'b11;
		fd_pen = 0;
		fd_stb = 0;
	endfunction
 endclass
	
