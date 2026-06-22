interface ahb_if(input logic hclk, input logic hresetn);

	logic[`AHB_ADDR_WIDTH-1:0]	haddr;
	logic[2:0]			hburst;
	logic[3:0]			hprot;
	logic[2:0] 			hsize;
	logic[1:0]			htrans;
	logic[`AHB_DATA_WIDTH-1:0]	hwdata;
	logic				hwrite;
	logic[`AHB_DATA_WIDTH-1:0]	hrdata;
	logic				hreadyout;
	logic				hresp;
	logic				hsel;
	logic				interrupt;

endinterface
