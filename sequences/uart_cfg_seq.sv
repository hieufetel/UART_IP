class uart_cfg_seq extends uvm_sequence;
	`uvm_object_utils(uart_cfg_seq)

	int unsigned baud_rate  = 9600;
	bit osm_sel 		= 1'b0;
        bit[1:0] 	wls	= 2'b11;
	bit		pen	= 1'b0;
	bit		eps	= 1'b0;
	bit		stb	= 1'b0;
	bit		bge	= 1'b1;

	uart_reg_block regmodel;

	function new(string name="uart_cfg_seq");
		super.new(name);
	endfunction

	virtual task body();
		uvm_status_e status;
		int unsigned divisor;
		bit[7:0] dll_val, dlh_val;
		bit[31:0] lcr_val;

		if(regmodel == null) 
			`uvm_fatal(get_type_name(), "regmodel handle is null. Set before starting seq.")
		
		if(osm_sel == 1'b0)
			divisor = 100_000_000 / (baud_rate * 16);
		else
			divisor = 100_000_000 / (baud_rate * 13);
		
		dll_val = divisor[7:0];
		dlh_val = divisor[15:8];
		lcr_val = {26'h0, bge, eps, pen, stb, wls};

		`uvm_info(get_type_name(), $sformatf("[CONFIG] baud=%0d divisor=%0d DLL=0x%02h DLH=0x%02h LCR=0x%08h", baud_rate, divisor, dll_val, dlh_val, lcr_val), UVM_LOW)

		regmodel.MDR.write(status, {31'h0, osm_sel}, UVM_FRONTDOOR);
		regmodel.DLL.write(status, {24'h0, dll_val}, UVM_FRONTDOOR);
		regmodel.DLH.write(status, {24'h0, dlh_val}, UVM_FRONTDOOR);
		regmodel.LCR.write(status, lcr_val, UVM_FRONTDOOR);

		`uvm_info(get_type_name(), "[CONFIG] UART IP configuration complete", UVM_LOW)
	endtask
endclass

			
