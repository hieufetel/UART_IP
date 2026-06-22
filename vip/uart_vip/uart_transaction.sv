class uart_transaction extends uvm_sequence_item;

	typedef enum bit {
	        TX_DIRECTION = 0,
		RX_DIRECTION = 1
	} direction_enum;

	rand bit [7:0] 		data;
	rand bit		parity_mode;
	rand direction_enum 	dir;
	bit 			parity_error;
	bit			stop_error;
	bit 			captured_parity;
	bit		        captured_stop;
	bit			parity_bit;
	int			num_bits = 8;
	`uvm_object_utils_begin (uart_transaction)	
		`uvm_field_int  (data, 		 	 UVM_ALL_ON|UVM_HEX)
		`uvm_field_enum (direction_enum, dir,    UVM_ALL_ON|UVM_HEX)
		`uvm_field_int  (parity_error,		 UVM_ALL_ON|UVM_HEX)
		`uvm_field_int  (stop_error,		 UVM_ALL_ON|UVM_HEX)
		`uvm_field_int  (parity_mode,		 UVM_ALL_ON|UVM_HEX)
		`uvm_field_int  (captured_parity,	 UVM_ALL_ON|UVM_HEX)
		`uvm_field_int  (captured_stop	,	 UVM_ALL_ON|UVM_HEX)
		`uvm_field_int  (parity_bit,		 UVM_ALL_ON|UVM_HEX) 
		`uvm_field_int  (num_bits,		 UVM_ALL_ON|UVM_DEC)
	`uvm_object_utils_end
	
	function new(string name="uart_transaction");
		super.new(name);
	endfunction: new

	function void post_randomize();
		bit [7:0] mask = (num_bits >= 8) ? 8'hFF : ((8'h1 << num_bits) - 8'h1);
		bit [7:0] d    = data & mask;
		parity_bit = parity_mode ? ~(^d) : (^d);
	endfunction

	virtual function string packet();
		string dir_pkt = (dir) ? "RX" : "TX";
		string parity_er = (parity_error) ? "[PARITY_BIT_ERROR]" : "NONE";
		string stop_er   = (stop_error)   ? "[STOP_BIT_ERROR]"   : "NONE";
		return $sformatf("Uart transaction mode: Role: %s; Data: 8'h%h", dir_pkt, data);
	endfunction

	virtual function string check();
		string parity_er  = (parity_error) ? "1" : "0";
		string stop_er	  = (stop_error) ? "1" : "0"; 
		return $sformatf("Receive packet check: parity_error: %s, stop_bit_error: %s", parity_er, stop_er);
	endfunction
endclass: uart_transaction


