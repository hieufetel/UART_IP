# UART IP Verification — Final Project

A complete UVM-based functional verification environment for a UART IP (RTL revision 2.0), written in SystemVerilog and simulated with QuestaSim/ModelSim.

## Project Overview

The DUT is a UART controller accessed through an AHB-to-APB bridge. The testbench drives the AHB bus via a custom VIP, sends/receives raw serial data via a UART VIP, and cross-checks results with a self-checking scoreboard and a UVM Register Abstraction Layer (RAL) model.

```
AHB Master (VIP) ──► AHB-to-APB Bridge ──► APB Decoder ──► Registers
                                                         ──► TX FIFO ──► UART Transmitter ──► uart_txd
                                                         ──► RX FIFO ◄── UART Receiver   ◄── uart_rxd
                                                         ──► Baud Generator
                                                         ──► Interrupt Controller
```

## Directory Structure


## Register Map

| Register | Offset | Access | Description |
|----------|--------|--------|-------------|
| MDR      | 0x00   | RW     | Mode / Oversampling select (16x / 13x) |
| DLL      | 0x04   | RW     | Divisor Latch Low |
| DLH      | 0x08   | RW     | Divisor Latch High |
| LCR      | 0x0C   | RW     | Line Control (word length, parity, stop bits) |
| IER      | 0x10   | RW     | Interrupt Enable |
| FSR      | 0x14   | RW/W1C | FIFO Status |
| TBR      | 0x18   | WO     | Transmit Buffer |
| RBR      | 0x1C   | RO     | Receive Buffer |

## Quick Start

### 1. Set up the environment

```bash
source sim/project_env.bash
```

### 2. Compile

```bash
cd sim
make build
```

### 3. Run a single test

```bash
make run TESTNAME=uart_base_test
# or with a random seed
make run TESTNAME=FD_randomize_test SEED=random
```

### 4. Run the full regression

```bash
perl regress.pl regress.cfg
```

### 5. Run with coverage

```bash
make all TESTNAME=uart_base_test COV=ON
# Merge all coverage databases after regression
make cov_merge
```

### 6. View waveform

```bash
make wave
```



