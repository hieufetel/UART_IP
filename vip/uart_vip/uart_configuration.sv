class uart_configuration extends uvm_object;

	typedef enum bit[3:0] {
		SIZE_5BIT = 4'b0101,
		SIZE_6BIT = 4'b0110,
		SIZE_7BIT = 4'b0111,
		SIZE_8BIT = 4'b1000
	} data_bits_enum;

	typedef enum bit[1:0]{
		ODD  = 1,
		EVEN = 0,
		NO_PARITY = 2
  	} parity_mode_enum; 		
	
	typedef enum bit[1:0]{
		STOP_1 = 2'b01,
		STOP_2 = 2'b10
	} stop_bit_enum;

	rand parity_mode_enum parity_mode;
       	rand data_bits_enum   data_bits;
	rand stop_bit_enum    stop_bit;
	rand int baud_rate;
	rand bit parity_en;
	bit is_error_parity_tx = 0;
	bit is_error_parity_rx = 0;
	uvm_active_passive_enum is_active;

	constraint baud_rate_c{
		baud_rate inside {2400, 4800, 9600, 19200, 38400, 76800, 115200};
	}

	constraint data_bits_c {
		data_bits inside {SIZE_5BIT, SIZE_6BIT, SIZE_7BIT, SIZE_8BIT};
	}
	

	constraint parity_en_c {
		parity_en == 1 -> parity_mode inside {ODD, EVEN};
	}

	virtual function string configure_mode();
		string parity_mode_m = (parity_en) ? ((parity_mode == 0) ? "EVEN_PARITY" : "ODD_PARITY") : "NO_PARITY";
		string stop_m	     = (stop_bit	== 2'b10) ? "STOP_2 " : "STOP_1";
		string data;
		case(data_bits)
			SIZE_5BIT: data = "5BIT";
			SIZE_6BIT: data = "6BIT";
			SIZE_7BIT: data = "7BIT";
			SIZE_8BIT: data = "8BIT";
		default: data = "8BIT";
		endcase
		return $sformatf("Uart config mode: Baud Rate = %d, parity mode = %s, stop bits = %s, data = %s", baud_rate, parity_mode_m, stop_m, data);
	endfunction 

	virtual function time baud_rate_switch();
		return (1000000000 / baud_rate) * 1ns;
	endfunction
	
	virtual function int data_size();
		return int'(data_bits);
	endfunction

	`uvm_object_utils_begin (uart_configuration)
		`uvm_field_enum		(parity_mode_enum, parity_mode,		UVM_ALL_ON |UVM_HEX)
		`uvm_field_enum 	(data_bits_enum  , data_bits  ,		UVM_ALL_ON |UVM_HEX)
		`uvm_field_enum		(stop_bit_enum	 , stop_bit   , 	UVM_ALL_ON |UVM_HEX)
		`uvm_field_int		(baud_rate	 	      , 	UVM_ALL_ON |UVM_HEX)
		`uvm_field_int		(parity_en		      , 	UVM_ALL_ON |UVM_HEX)
		`uvm_field_enum		(uvm_active_passive_enum, is_active, 	UVM_ALL_ON |UVM_HEX)
		`uvm_field_int		(is_error_parity_tx,			UVM_ALL_ON |UVM_HEX)
		`uvm_field_int		(is_error_parity_rx,			UVM_ALL_ON |UVM_HEX)
	`uvm_object_utils_end

	function new(string name="uart_configuration");
		super.new(name);
	endfunction
endclass: uart_configuration	
 
