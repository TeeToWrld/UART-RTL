# SystemVerilog UART Controller (SoC Peripheral)

A fully synthesizable, modular UART (Universal Asynchronous Receiver-Transmitter) controller designed in SystemVerilog. This design features a robust 16x oversampling receiver engine to filter out line noise, an independent baud rate generator, and a fully automated loopback testbench.

## 🛠 Architecture Overview

The system is split into three decoupled sub-modules coordinated by a top-level wrapper:

*   **`baud_gen.sv`**: Generates a precise `16x` oversampling tick rate from the system clock.
*   **`uart_tx.sv`**: A Finite State Machine (FSM) that serializes an 8-bit parallel data byte, appending the required START and STOP bits.
*   **`uart_rx.sv`**: An FSM that samples incoming serial data at the dead-center (8th tick of the 16x window) of each bit period. It filters out false start-bit noise and validates framing errors on the stop bit.
*   **`top.sv`**: Connects the modules together to form a complete SoC-ready peripheral.

## 🚦 Verification

The design is verified using a self-checking integration testbench (**`tb_top.sv`**):
*   **Loopback Testing**: Physically routes `tx_out` directly into `rx_in` to verify end-to-end data integrity.
*   **Self-Checking**: Automatically monitors the `rx_done` flag and validates that the received parallel data matches the transmitted byte (`8'hA5`).
*   **Waveform Analysis**: Simulation compiled via **Icarus Verilog** and analyzed using **GTKWave**.

## 🚀 How to Run the Simulation

If you have `iverilog` and `gtkwave` installed, compile and run the simulation using:

```bash
# Compile the SystemVerilog source files
iverilog -g2012 -o sim.out baud_gen.sv uart_rx.sv uart_tx.sv top.sv tb_top.sv

# Run the simulation executable
vvp sim.out

# View the waveform results
gtkwave tb_top.vcd
