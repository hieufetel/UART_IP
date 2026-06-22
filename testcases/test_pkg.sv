package test_pkg;
  import uvm_pkg::*;
  import ahb_pkg::*;
  import uart_pkg::*;
  import env_pkg::*;
  import seq_pkg::*;
  import uart_regmodel_pkg::*;

  `include "uart_base_test.sv"
  `include "uart_reg_scan_test.sv"

  `include "sec1/register_tbr_test.sv"
  `include "sec1/register_fsr_w1c_test.sv"
  `include "sec1/register_rbr_test.sv"
  `include "sec1/register_reserved_test.sv"

  `include "sec2/baud_base_test.sv"
  `include "sec2/baud_16_2400_test.sv"
  `include "sec2/baud_16_4800_test.sv"
  `include "sec2/baud_16_9600_test.sv"
  `include "sec2/baud_16_19200_test.sv"
  `include "sec2/baud_16_38400_test.sv"
  `include "sec2/baud_16_76800_test.sv"
  `include "sec2/baud_16_115200_test.sv"

  `include "sec2/baud_13_2400_test.sv"
  `include "sec2/baud_13_4800_test.sv"
  `include "sec2/baud_13_9600_test.sv"
  `include "sec2/baud_13_19200_test.sv"
  `include "sec2/baud_13_38400_test.sv"
  `include "sec2/baud_13_76800_test.sv"
  `include "sec2/baud_13_115200_test.sv"
  `include "sec2/baud_switch_test.sv"
  `include "sec2/bge_disable_test.sv"

  `include "sec3/fd_base_test.sv"
  `include "sec3/fd_5bit_test.sv"
  `include "sec3/fd_6bit_test.sv"
  `include "sec3/fd_7bit_test.sv"
  `include "sec3/fd_8bit_test.sv"
  `include "sec3/fd_parity_even_test.sv"
  `include "sec3/fd_parity_odd_test.sv"
  `include "sec3/fd_parity_none_test.sv"
  `include "sec3/fd_stop1_test.sv"
  `include "sec3/fd_stop2_test.sv"
  `include "sec3/fd_randomize_test.sv"

  `include "sec4/ff_write_test.sv"
  `include "sec4/ff_full_test.sv"
  `include "sec4/ff_empty_test.sv"
  `include "sec4/ff_overflow_test.sv"

  `include "sec5/ff_rx_empty_test.sv"
  `include "sec5/ff_rx_full_test.sv"
  `include "sec5/ff_rx_overflow_test.sv"

  `include "sec6/itr_tx_empty_test.sv"
  `include "sec6/itr_tx_full_test.sv"
  `include "sec6/itr_rx_empty_test.sv"
  `include "sec6/itr_rx_full_test.sv"
  `include "sec6/itr_parity_test.sv"

  `include "sec7/err_rd_test.sv"
  `include "sec7/err_wr_test.sv"

  `include "sec8/random_test.sv"
  `include "sec8/half_duplex_test.sv"
  `include "sec8/stress_test.sv"

 
endpackage
