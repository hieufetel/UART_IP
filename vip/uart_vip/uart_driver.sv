class uart_driver extends uvm_driver #(uart_transaction);
	`uvm_component_utils(uart_driver);

	virtual uart_if uart_vif;
	uart_configuration cfg;

	function new(string name="uart_driver", uvm_component parent);
		super.new(name, parent);
	endfunction: new

	virtual function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		if(!uvm_config_db#(virtual uart_if)::get(this,"","uart_vif", uart_vif))
			`uvm_fatal(get_type_name(), $sformatf("Failed to get uart_vif from uvm_config_db. Please check!"))
		if(!uvm_config_db#(uart_configuration)::get(this,"","uart_cfg", cfg))
			`uvm_fatal(get_type_name(), $sformatf("Failed to get uart_configuration from config_db. Please check!"))
	endfunction: build_phase

	virtual task run_phase(uvm_phase phase);
		forever begin
		`uvm_info(get_type_name(), $sformatf("Entered..."), UVM_LOW)
		seq_item_port.get_next_item(req);
		uart_trans(req);
		seq_item_port.item_done();
		`uvm_info(get_type_name(), $sformatf("Exit..."), UVM_LOW)
		end
	endtask: run_phase


	task uart_trans(uart_transaction uart_tr);
	begin
		time period = cfg.baud_rate_switch();
		int data    = cfg.data_size();
		//int parity_bit;	
		`uvm_info(get_type_name(), $sformatf("[DRIVER]: Starting sending data: 8'h%0h", uart_tr.data), UVM_LOW)  
			uart_vif.tx = 1'b0;
			#(period);
			for(int i = 0; i < data; i++) begin
			uart_vif.tx = uart_tr.data[i];
			#(period);
			end
			if(cfg.parity_en) begin
				bit [7:0] mask = (data >= 8) ? 8'hFF : ((8'h1 << data) - 8'h1);
				bit p  	       = ^(uart_tr.data & mask);
				bit parity     = (cfg.parity_mode == uart_configuration::ODD) ? ~p : p;
				uart_vif.tx = cfg.is_error_parity_rx ? ~parity : parity;
				#(period);
			end
			repeat((cfg.stop_bit == uart_configuration::STOP_2) ? 2 : 1) begin
				uart_vif.tx = 1'b1;
				#(period);
			end
	end
	endtask
endclass: uart_driver




