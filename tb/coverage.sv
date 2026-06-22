class uart_coverage extends uvm_component;
       `uvm_component_utils(uart_coverage)

	uvm_analysis_imp_ahb		#(ahb_transaction, uart_coverage) cov_ahb;


	virtual ahb_if ahb_vif;

	localparam bit [9:0] MDR=10'h0, DLL=10'h004, DLH=10'h008, LCR=10'h00C,
			     IER=10'h010, FSR=10'h014, TBR=10'h018, RBR=10'h01C;

	bit [7:0] sh_dll, sh_dlh;
	bit sh_osm;

	int unsigned cfg_baud_idx;
	bit[1:0] cfg_wls;
	bit	 cfg_stb, cfg_pen, cfg_eps, cfg_bge, cfg_osm;
	bit[4:0] ier_val;
	bit	 int_pin;
	bit	 fsr_parity_detected;
	bit	 fsr_tx_full, fsr_tx_empty, fsr_rx_full, fsr_rx_empty;

	bit[9:0] err_addr;
	bit	 err_hresp;
	bit	 err_is_write;

	covergroup cg_config;
		option.per_instance = 1;
		cp_baud: coverpoint cfg_baud_idx { bins rate[] ={[0:6]}; }
		cp_wls:  coverpoint cfg_wls {bins w5={0}; bins w6={1}; bins w7={2}; bins w8={3};}
		cp_stop: coverpoint cfg_stb {bins one={0}; bins two={1}; }
		cp_pen:  coverpoint cfg_pen {bins off={0}; bins on={1}; }
		cp_eps:  coverpoint cfg_eps {bins odd={0}; bins even={1}; }
		cp_osm:  coverpoint cfg_osm {bins x16={0}; bins x13={1};}
		cp_bge:	 coverpoint cfg_bge {bins dis={0}; bins en={1};}
		x_baud_osm: cross cp_baud, cp_osm;
		x_wls_parity: cross cp_wls, cp_eps;
		x_wls_stop: cross cp_wls, cp_stop;

	endgroup



	covergroup cg_interrupt;
		option.per_instance = 1;
		cp_ier_txfull: 	coverpoint ier_val[0] {bins off={0}; bins on={1};}
		cp_ier_txempty: coverpoint ier_val[1] {bins off={0}; bins on={1};}
		cp_ier_rxfull:  coverpoint ier_val[2] {bins off={0}; bins on={1};}
		cp_ier_rxempty: coverpoint ier_val[3] {bins off={0}; bins on={1};}
		cp_ier_parity:  coverpoint ier_val[4] {bins off={0}; bins on={1};}
		cp_int_pin:  	coverpoint int_pin    {bins low={0}; bins high={1};}
		
		cp_parity_detected: coverpoint fsr_parity_detected{
			bins not_set = {0};
			bins set     = {1};
		}
	endgroup

	covergroup cg_fifo;
		option.per_instance = 1;
		cp_tx_full:  coverpoint fsr_tx_full {bins notfull={0};  bins full={1};}
		cp_tx_empty: coverpoint fsr_tx_empty{bins notempty={0}; bins empty={1};}
		cp_rx_full:  coverpoint fsr_rx_full {bins notfull={0};  bins full={1};}
		cp_rx_empty: coverpoint fsr_rx_empty{bins notempty={0}; bins empty={1};}
	
		x_tx_state: cross cp_tx_full, cp_tx_empty {
			illegal_bins impossible = binsof(cp_tx_full.full) && binsof(cp_tx_empty.empty);
		}
		x_rx_state: cross cp_rx_full, cp_rx_empty {
			illegal_bins impossible = binsof(cp_rx_full.full) && binsof(cp_rx_empty.empty);
		}
	endgroup

	covergroup cg_error;
		option.per_instance = 1;
		cp_hresp: coverpoint err_hresp{bins okay={0}; bins error={1};}
		cp_addr:  coverpoint err_addr{
			bins valid_regs[] = {MDR, DLL, DLH, LCR, IER, FSR, TBR, RBR};
			bins out_of_bounds = default;
		}
	cp_rw: coverpoint err_is_write {bins rd={0}; bins wr={1};}
	x_access_hresp: cross cp_rw, cp_hresp;
	endgroup
	
	function new(string name="uart_coverage", uvm_component parent);
		super.new(name, parent);
		cg_config 	= new();
		cg_interrupt 	= new();
		cg_fifo		= new();
		cg_error	= new();
	endfunction

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		cov_ahb = new("cov_ahb", this);
	endfunction

	function int unsigned recon_baud(bit[7:0] dll, bit[7:0] dlh, bit osm);
		int unsigned divisor = {dlh, dll};
		int unsigned factor  = osm ? 13: 16;
		if(divisor == 0) return 0;
		return 100000000 / (divisor * factor);
	endfunction

	function int unsigned baud_index(int unsigned baud);
		int unsigned rates[7] = '{2400, 4800, 9600, 19200, 38400, 76800, 115200};
		int unsigned best = 0, bestdiff = 32'hFFFF_FFFF, d;
		foreach(rates[i]) begin
			d = (baud > rates[i]) ? (baud - rates[i]) : (rates[i] - baud);
			if(d < bestdiff) begin bestdiff = d; best = i; end
		end
		return best;
	endfunction

	function void write_ahb(ahb_transaction tr);
		if(tr.trans_type == ahb_transaction::WRITE) begin
			case(tr.addr)
				DLL: sh_dll = tr.data[7:0];
				DLH: sh_dlh = tr.data[7:0];
				MDR: sh_osm = tr.data[0];
				LCR: begin
					cfg_wls = tr.data[1:0];
					cfg_stb = tr.data[2];
					cfg_pen = tr.data[3];
					cfg_eps = tr.data[4];
					cfg_bge = tr.data[5];
					cfg_osm = sh_osm;
					cfg_baud_idx = baud_index(recon_baud(sh_dll, sh_dlh, sh_osm));
					cg_config.sample();
				end
				IER: begin
					ier_val = tr.data[4:0];
					if(ahb_vif != null) int_pin = ahb_vif.interrupt;
					cg_interrupt.sample();
				end
			endcase
		end

		if(tr.trans_type == ahb_transaction::READ && tr.addr == FSR) begin
			fsr_tx_full 	= tr.rdata[0];
			fsr_tx_empty	= tr.rdata[1];
			fsr_rx_full	= tr.rdata[2];
			fsr_rx_empty	= tr.rdata[3];
			fsr_parity_detected = tr.rdata[4];
			if(ahb_vif != null) int_pin = ahb_vif.interrupt;
			cg_fifo.sample();
			cg_interrupt.sample();
		end

		err_addr	= tr.addr;
		err_hresp	= tr.hresp;
		err_is_write	= (tr.trans_type == ahb_transaction::WRITE);
		cg_error.sample();
	endfunction
endclass

















		




































