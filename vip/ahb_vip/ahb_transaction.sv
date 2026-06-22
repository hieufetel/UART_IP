class ahb_transaction extends uvm_sequence_item;
  typedef enum bit {
       READ  = 0
      ,WRITE = 1
  } trans_type_enum;
  
  rand trans_type_enum trans_type;
  rand bit [`AHB_ADDR_WIDTH-1:0] addr;
  rand bit [`AHB_DATA_WIDTH-1:0] data;
  bit [`AHB_DATA_WIDTH-1:0] rdata;
  bit hresp;
 
  `uvm_object_utils_begin (ahb_transaction)
  	`uvm_field_enum	  (trans_type_enum, trans_type, UVM_ALL_ON |UVM_HEX)
	`uvm_field_int    (addr,			UVM_ALL_ON |UVM_HEX)
	`uvm_field_int	  (data, 			UVM_ALL_ON |UVM_HEX)
	`uvm_field_int    (rdata,			UVM_ALL_ON |UVM_HEX)
	`uvm_field_int	  (hresp,			UVM_ALL_ON |UVM_BIN)
  `uvm_object_utils_end


  function new(string name="ahb_transaction");
    super.new(name);
  endfunction: new

  virtual function string convert2string();
  	return $sformatf("AHB %s addr=0x%03h data=0x%08h rdata=0x%08h hresp=%b", trans_type.name(),addr,data,rdata,hresp);
  endfunction


endclass: ahb_transaction
