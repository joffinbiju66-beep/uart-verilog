# UART Transmitter and Receiver in Verilog

## Overview

This project implements a basic Universal Asynchronous Receiver-Transmitter (UART) communication system using Verilog HDL.

It includes a transmitter (TX) and receiver (RX), both designed using Finite State Machines (FSMs). After implementing the individual modules, they were verified using unit testbenches and then connected together for a complete TX-RX loopback test.

The baud rate timing is controlled using a parameter (`CLKS_PER_BIT`). The current implementation is configured for a 50 MHz clock and 115200 baud rate.

## Features

- **Configurable Baud Rate:** Uses a `CLKS_PER_BIT` parameter to adjust timing.
- **Standard UART Frame:** Supports 1 start bit (0), 8 data bits (LSB first), and 1 stop bit (1).
- **Hardware Status Signals:** Provides `transmit_busy`, `transmit_done`, and `receive_done` signals for communication status.
- **Loopback Integration:** TX output is directly connected to RX input and verified through an integration testbench.

## Project Structure

```
uart-verilog/

├── rtl/
│   ├── uart_tx.v
│   └── uart_rx.v
│
├── tb/
│   ├── uart_tx_tb.v
│   ├── uart_rx_tb.v
│   └── tb_uart_loopback.v
│
├── README.md
└── .gitignore
```

## Verification

The design was verified using **Icarus Verilog** and waveform analysis using **GTKWave**.

Verification was performed in three phases:

### TX Testbench

Verified that the transmitter correctly converts an 8-bit parallel input into the expected UART serial waveform.

### RX Testbench

Applied UART serial waveforms to the receiver and verified correct sampling and reconstruction of received data.

### TX-RX Loopback Test

The transmitter and receiver were connected together:

```
UART TX
   |
   | serial line
   |
UART RX
```

The transmitted data was compared with the received output automatically.

Test vectors used:

```
8'hA5
8'h3C
8'hFF
8'h00
```

All test cases passed successfully.

## How to Run

Compile and run the loopback test using:

```bash
iverilog -o loopback tb/tb_uart_loopback.v rtl/uart_tx.v rtl/uart_rx.v
vvp loopback
```

The generated `uart_loopback.vcd` waveform file can be viewed using GTKWave.

## Future Improvements

- Add parity bit support for error detection.
- Upgrade the receiver to use 16x oversampling instead of single-point sampling.
- Add a FIFO buffer for handling multiple received bytes.
