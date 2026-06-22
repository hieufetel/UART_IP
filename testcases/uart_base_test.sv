class uart_base_test extends uvm_test;
  `uvm_component_utils(uart_base_test)

  uvm_report_server  svr;
  uart_environment  env;

  uart_reg_block   regmodel;
  uart_configuration uart_cfg;
  virtual ahb_if    ahb_vif;

  function new(string name="uart_base_test", uvm_component parent);
    super.new(name,parent);
  endfunction: new

 virtual function void set_uart_vip_cfg();
 	uart_cfg.baud_rate	= 9600;
	uart_cfg.data_bits	= uart_configuration::SIZE_8BIT;
	uart_cfg.parity_en	= 0;
	uart_cfg.parity_mode	= uart_configuration::ODD;
	uart_cfg.stop_bit	= uart_configuration::STOP_1;
	uart_cfg.is_error_parity_tx = 0;
	uart_cfg.is_error_parity_rx = 0;
 endfunction


  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if(!uvm_config_db#(virtual ahb_if)::get(this,"","ahb_vif",ahb_vif))
      `uvm_fatal(get_type_name(),$sformatf("Failed to get ahb_vif from uvm_config_db"))

    uart_cfg = uart_configuration::type_id::create("uart_cfg");
    uart_cfg.is_active = UVM_ACTIVE;
    set_uart_vip_cfg();
    uvm_config_db#(uart_configuration)::set(this, "env.uart_agent_n", "uart_cfg", uart_cfg);

    env     = uart_environment::type_id::create("env",this);
    
    uvm_config_db#(virtual ahb_if)::set(this,"env","ahb_vif",ahb_vif);

  endfunction: build_phase

  virtual function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    this.regmodel = env.regmodel;
  endfunction: connect_phase

  virtual function void end_of_elaboration_phase(uvm_phase phase);
    super.end_of_elaboration_phase(phase);
    uvm_top.print_topology();
  endfunction: end_of_elaboration_phase
  
  virtual function void final_phase(uvm_phase phase);
    super.final_phase(phase);
    `uvm_info("final_phase","Entered...",UVM_HIGH)
    svr = uvm_report_server::get_server();
    if(svr.get_severity_count(UVM_FATAL)+
       svr.get_severity_count(UVM_ERROR)) begin
     `uvm_info(get_type_name(), "---------------------------------------", UVM_NONE)
     `uvm_info(get_type_name(), "----           TEST FAILED         ----", UVM_NONE)
     `uvm_info(get_type_name(), "---------------------------------------", UVM_NONE)
    end
    else begin
     `uvm_info(get_type_name(), "---------------------------------------", UVM_NONE)
     `uvm_info(get_type_name(), "----           TEST PASSED         ----", UVM_NONE)
     `uvm_info(get_type_name(), "---------------------------------------", UVM_NONE)
    end
    `uvm_info("final_phase","Exiting...",UVM_HIGH)
  endfunction: final_phase

 virtual task configure_uart(
	 input int	baud = 9600,
  	 input bit	osm  = 0,
	 input bit[1:0] wls  = 2'b11,
 	 input bit 	pen  = 0,
	 input bit	eps  = 0,
	 input bit	stb  = 0,
	 input bit	bge  = 1
 );
	uart_cfg_seq cfg_seq;
	cfg_seq = uart_cfg_seq::type_id::create("cfg_seq");
	cfg_seq.baud_rate	= baud;
	cfg_seq.osm_sel		= osm;
	cfg_seq.wls		= wls;
	cfg_seq.pen		= pen;
	cfg_seq.eps		= eps;
	cfg_seq.stb		= stb;
	cfg_seq.bge		= bge;
	cfg_seq.regmodel	= regmodel;
	cfg_seq.start(env.ahb_agent_n.sequencer);
 endtask

 virtual task wait_tx_done(int timeout_us = 10000);
	uvm_status_e status;
	uvm_reg_data_t fsr_val;
	int cnt=0;

	do begin
		regmodel.FSR.read(status, fsr_val, UVM_FRONTDOOR);
		cnt++;
		if(cnt >= timeout_us) begin
			`uvm_error(get_type_name(), "[wait_tx_done] Timeout: TX FIFO never became empty")
			return;
		end
	end while(fsr_val[1] == 1'b0);
 endtask

 virtual task wait_rx_empty(int timeout_us = 10000);
	uvm_status_e status;
	uvm_reg_data_t fsr_val;
	int cnt=0;
	do begin
		regmodel.FSR.read(status, fsr_val, UVM_FRONTDOOR);
		cnt++;
		if(cnt >= timeout_us) begin
			`uvm_error(get_type_name(), "[wait_rx_ready] Timeout: RX FIFO never received data")
			return;
		end
	end while(fsr_val[3] == 1'b1);
 endtask

 virtual task send_tx_byte(bit[7:0] data);
 	uart_tx_seq tx_seq;
	tx_seq		= uart_tx_seq::type_id::create("tx_seq");
	tx_seq.tx_data	= data;
	tx_seq.regmodel	= regmodel;
	tx_seq.start(env.ahb_agent_n.sequencer);
	wait_tx_done();
	#(uart_cfg.baud_rate_switch * 13);
 endtask

 virtual task recv_vip_byte(bit[7:0] data);
 	uart_vip_tx_seq vip_seq;
	uart_rx_read_seq rx_seq;
	vip_seq 	= uart_vip_tx_seq::type_id::create("vip_seq");
	vip_seq.tx_data	= data;
	vip_seq.start(env.uart_agent_n.sequencer);
	wait_rx_empty();
	rx_seq		= uart_rx_read_seq::type_id::create("rx_seq");
	rx_seq.regmodel = regmodel;
	rx_seq.start(env.ahb_agent_n.sequencer);
 endtask


 virtual task run_phase(uvm_phase phase);
 	phase.raise_objection(this);
	wait( ahb_vif.hresetn == 1);
	#300;
	`uvm_info(get_type_name(), "[BASE_TEST] Reset complete. Test ready.", UVM_LOW)
	phase.drop_objection(this);
 endtask
 	

endclass: uart_base_test
