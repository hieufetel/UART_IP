package seq_pkg;
  import uvm_pkg::*;
  import ahb_pkg::*;
  import uart_pkg::*;
  import uart_regmodel_pkg::*;

  `include "ahb_write_seq.sv"
  `include "ahb_read_seq.sv"
  `include "uart_cfg_seq.sv"
  `include "uart_tx_seq.sv"
  `include "uart_rx_read_seq.sv"
  `include "uart_vip_tx_seq.sv"
endpackage
