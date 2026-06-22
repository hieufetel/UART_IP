`timescale 1ns/1ps
module testbench;  

  `include "uvm_macros.svh"
  import uvm_pkg::*;
  import ahb_pkg::*;
  import uart_pkg::*;
  import env_pkg::*;
  import test_pkg::*;

  logic hclk;
  logic hresetn;

  ahb_if ahb_vif(
	  .hclk(hclk),
	  .hresetn(hresetn)
  );

  uart_if uart_vif();

  uart_top dut(
	  .HCLK(hclk),
	  .HRESETN(ahb_vif.hresetn),
	  .HADDR(ahb_vif.haddr),
	  .HTRANS(ahb_vif.htrans),
	  .HBURST(ahb_vif.hburst),
	  .HSIZE(ahb_vif.hsize),
	  .HPROT(ahb_vif.hprot),
	  .HWRITE(ahb_vif.hwrite),
	  .HSEL(ahb_vif.hsel),
	  .HWDATA(ahb_vif.hwdata),
	  .HREADYOUT(ahb_vif.hreadyout),
	  .HRDATA(ahb_vif.hrdata),
	  .HRESP(ahb_vif.hresp),

	  .uart_rxd(uart_vif.tx),
	  .uart_txd(uart_vif.rx),
	  .interrupt(ahb_vif.interrupt)
  );

	initial hclk = 1'b0;
	always #5ns hclk = ~hclk;

	initial begin
		hresetn = 1'b0;
		uart_vif.tx = 1'b1;
		#100;
		hresetn = 1'b1;
	end

	initial begin
		uvm_config_db#(virtual ahb_if)::set(uvm_root::get(),  "uvm_test_top", "ahb_vif", ahb_vif);
	        uvm_config_db#(virtual uart_if)::set(uvm_root::get(), "uvm_test_top.env", "uart_vif", uart_vif);
		run_test();
	end

  	initial begin
	  	#2000ms;
	  	`uvm_fatal("ERROR", "TEST HANG.......");
  	end


endmodule


