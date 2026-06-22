class uart_reg_scan_test extends uart_base_test;
  `uvm_component_utils(uart_reg_scan_test)

  function new(string name="uart_reg_scan_test", uvm_component parent);
    super.new(name,parent);
  endfunction: new

  virtual function void build_phase(uvm_phase phase);
  	uvm_config_db#(bit)::set(this,"env.scb", "reg_scan_mode", 1'b1);
	super.build_phase(phase);
  endfunction


  virtual task run_phase(uvm_phase phase); 
  	uvm_reg_hw_reset_seq default_register_seq = uvm_reg_hw_reset_seq::type_id::create("default_register_seq");
	uvm_reg_bit_bash_seq bit_bash_seq	= uvm_reg_bit_bash_seq::type_id::create("bit_bash_seq");
	uart_environment env_r;

	if(!$cast(env_r, env))
		`uvm_fatal(get_type_name(), "Cannot cast env to uart_environment")

    phase.raise_objection(this);
    	default_register_seq.model = regmodel;
	bit_bash_seq.model 	   = regmodel;

	default_register_seq.start(env_r.ahb_agent_n.sequencer);
	bit_bash_seq.start(env_r.ahb_agent_n.sequencer);
    phase.drop_objection(this);
  endtask

endclass
