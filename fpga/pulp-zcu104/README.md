# PULP FPGA Port for AMD Xilinx ZCU104

## 1. Overview

This directory provides an FPGA port of the PULP
(Parallel Ultra-Low-Power) platform for the AMD Xilinx
ZCU104 Evaluation Board.

The implementation is based on the existing ZCU102
FPGA port provided by the PULP Platform project,
with board-specific modifications for the ZCU104.

The objective of this port is to enable PULP FPGA
implementation, RISC-V debugging, and bare-metal
application execution on the ZCU104 platform.

### Main contributions

- ZCU104-specific FPGA configuration.
- Board-specific top-level RTL wrapper.
- FPGA pin assignment and timing constraints.
- Clock and reset configuration.
- External JTAG interface using an OLIMEX adapter.
- OpenOCD configuration for RISC-V debugging.
- UART interface for application output.
- ELF loading and execution script.

## 2. Hardware and Software Environment

### Hardware

| Component | Configuration |
| --- | --- |
| FPGA board | AMD Xilinx ZCU104 |
| FPGA device | xczu7ev-ffvc1156-2-e |
| Vivado board part | xilinx.com:zcu104:part0:1.1 |
| JTAG adapter | OLIMEX ARM-USB-OCD-H |
| JTAG interface | External PULP JTAG via PMOD |
| UART interface | Board UART connection |

### Recommended software environment

| Software | Version / Requirement |
| --- | --- |
| Operating system | Ubuntu 24.04 |
| AMD Xilinx Vivado | 2024.1 |
| OpenOCD | 0.12.0 |
| RISC-V toolchain | PULP-compatible RISC-V GCC |
| Dependency management | Bender |
| Build system | GNU Make |
| Python | Python 3 with venv support |
| Serial terminal | Minicom or equivalent |

Make sure that Vivado, Bender, OpenOCD and the
RISC-V toolchain are available in your PATH.

The RISC-V compiler and runtime configuration must
match the processor and ISA configuration of the
generated FPGA design.

## 3. Directory Structure

```text
pulp-zcu104/
├── constraints/
│   └── zcu104.xdc
├── rtl/
│   └── xilinx_pulp.v
├── fpga-settings.mk
├── openocd-zcu104-olimex-jtag.cfg
├── elf_run.sh
└── README.md
```

| File | Description |
| --- | --- |
| zcu104.xdc | Pin assignments and timing constraints |
| xilinx_pulp.v | ZCU104 top-level RTL wrapper |
| fpga-settings.mk | FPGA device and clock configuration |
| openocd-zcu104-olimex-jtag.cfg | RISC-V JTAG debug configuration |
| elf_run.sh | ELF loading and execution script |

## 4. FPGA Configuration

### 4.1. Clock Configuration

The board-specific clock parameters are defined in
`fpga-settings.mk`.

| Clock | Configured frequency | Period |
| --- | ---: | ---: |
| Reference clock | 125 MHz | 8 ns |
| Fabric Controller clock | 10 MHz | 100 ns |
| Cluster clock | 10 MHz | 100 ns |
| Peripheral clock | 10 MHz | 100 ns |
| Slow clock | Approximately 32.768 kHz | 30517 ns |
| JTAG timing constraint | 10 MHz | 100 ns |
| OpenOCD adapter speed | 1 MHz | 1000 ns |

The JTAG timing constraint and the actual OpenOCD
adapter speed are separate configuration parameters.

The reference clock is provided through the
differential FPGA clock input.

The actual generated clock frequencies should be
verified in the Vivado clocking and timing reports.

### 4.2. Reset Configuration

The external reset input is active high.

The top-level wrapper generates the active-low
PULP reset signal as follows:

```verilog
assign reset_n = ~pad_reset;
```

Unlike the original ZCU102 wrapper, the ZCU104
wrapper does not expose a separate external
JTAG TRST input.

The internal PULP JTAG TRST input is tied high.

### 4.3. FPGA Pin Assignment

The complete pin assignment is available in
`constraints/zcu104.xdc`.

The main signals required for bring-up are:

| Signal | FPGA package pin | I/O standard |
| --- | --- | --- |
| ref_clk_p | F23 | LVDS |
| ref_clk_n | E23 | LVDS |
| pad_reset | M11 | LVCMOS33 |
| pad_jtag_tdi | G8 | LVCMOS33 |
| pad_jtag_tms | H8 | LVCMOS33 |
| pad_jtag_tck | G7 | LVCMOS33 |
| pad_jtag_tdo | H7 | LVCMOS33 |
| pad_uart_rx | A20 | LVCMOS18 |
| pad_uart_tx | C19 | LVCMOS18 |

These are FPGA package pin assignments, not physical
connector pin numbers.

Refer to the ZCU104 board documentation and schematic
before connecting external hardware.

## 5. Hardware Setup

### 5.1. FPGA Programming Interface

Connect the ZCU104 FPGA programming interface to
the host computer.

This connection is used by Vivado Hardware Manager
to program the FPGA bitstream.

### 5.2. External PULP JTAG Interface

Connect the OLIMEX ARM-USB-OCD-H adapter to the
external PULP JTAG signals mapped to the PMOD
interface.

The required signals are:

| JTAG adapter signal | PULP signal |
| --- | --- |
| TCK | pad_jtag_tck |
| TMS | pad_jtag_tms |
| TDI | pad_jtag_tdi |
| TDO | pad_jtag_tdo |
| GND | Board ground |

Ensure that the adapter voltage reference and signal
levels are compatible with the board's 3.3 V
JTAG interface.

The FPGA programming JTAG interface and the external
PULP RISC-V JTAG interface serve different purposes:

- FPGA programming JTAG: programs the FPGA fabric.
- PULP JTAG: accesses the RISC-V debug infrastructure
  implemented inside the FPGA fabric.

### 5.3. UART Interface

Connect the appropriate ZCU104 UART interface to
the host computer.

Identify the corresponding serial device:

```bash
ls /dev/ttyUSB*
```

The serial device name depends on the host system
and USB interface enumeration.

## 6. Bitstream Generation

### 6.1. Clone the Repository

```bash
git clone https://github.com/Hades0705/pulp.git
cd pulp
```

### 6.2. Prepare Dependencies

Initialize the FPGA build environment:

```bash
make init-fpga
```

This target prepares the dependencies, generates
the required iDMA RTL, and generates the FPGA
source scripts using Bender.

The generated FPGA compilation scripts are located
in:

```text
fpga/pulp/tcl/generated/
```

### 6.3. Generate the Bitstream

From the repository root directory:

```bash
cd fpga
make zcu104
```

The common PULP FPGA build flow performs:

1. Xilinx IP generation.
2. Vivado project creation.
3. RTL source compilation.
4. RTL elaboration.
5. Synthesis.
6. Placement and routing.
7. Bitstream generation.
8. Timing and utilization report generation.

The expected bitstream output is:

```text
fpga/pulp/pulp-zcu104.runs/impl_1/xilinx_pulp.bit
fpga/pulp_zcu104.bit
```

The corresponding binary configuration file is:

```text
fpga/pulp/pulp-zcu104.runs/impl_1/xilinx_pulp.bin
fpga/pulp_zcu104.bin
```

Implementation reports are generated under:

```text
fpga/pulp/reports/
```

If Vivado is not available through the default
command, specify its executable using the VIVADO
Makefile variable.

### 6.4. Timing Verification

Before programming the FPGA, review the
implementation reports.

In particular, verify:

- Setup and hold timing.
- Unconstrained timing paths.
- Clock domain crossings.
- FPGA design rule checks.
- LUT, FF, BRAM and DSP utilization.

Successful bitstream generation alone does not
guarantee timing closure or functional correctness.

## 7. FPGA Programming

Open Vivado Hardware Manager.

1. Power on the ZCU104 board.
2. Open Hardware Manager.
3. Open the hardware target.
4. Select the ZCU104 FPGA device.
5. Select Program Device.
6. Load the generated `xilinx_pulp.bit` file.
7. Program the FPGA.

The external PULP JTAG interface becomes available
after successful FPGA configuration and reset
release.

## 8. RISC-V Debugging

### 8.1. Start OpenOCD

From the repository root directory:

```bash
openocd -f fpga/pulp-zcu104/openocd-zcu104-olimex-jtag.cfg
```

The configuration uses the following parameters:

| Parameter | Value |
| --- | --- |
| Adapter | OLIMEX ARM-USB-OCD-H |
| Transport | JTAG |
| Adapter speed | 1000 kHz |
| RISC-V target | riscv.cpu |
| Target core ID | 0x3e0 (992) |
| Memory access preference | sysbus, progbuf |
| Default GDB port | 3333 |

The expected JTAG TAP configuration is:

| TAP | IR length | Expected IDCODE |
| --- | ---: | --- |
| riscv.unknown0 | 5 | 0x10102001 |
| riscv.cpu | 5 | 0x249511C3 |

After successful initialization and target halt,
the configuration prints:

```text
Ready for Remote Connections
```

This message indicates that the initialization
sequence has completed. Check the OpenOCD output
for errors before proceeding.

### 8.2. Connect GDB

Open a separate terminal:

```bash
riscv32-unknown-elf-gdb application.elf
```

Inside GDB:

```gdb
target extended-remote localhost:3333
monitor halt
load
info files
```

Inspect the ELF entry point reported by GDB and
set the program counter to that address before
continuing execution.

```gdb
set $pc = <ELF_ENTRY_POINT>
continue
```

Replace `<ELF_ENTRY_POINT>` with the actual entry
address of the application.

Do not assume that every ELF file has the same
entry point.

## 9. Compiling Applications

Applications must be compiled using a compatible
PULP RISC-V toolchain and runtime.

The application build configuration must match:

- RISC-V instruction set architecture.
- FPGA processor configuration.
- PULP memory map.
- Linker script.
- Fabric Controller clock frequency.
- Cluster clock frequency.
- Peripheral clock frequency.
- UART baud rate.
- Application loading mechanism.

The resulting ELF file must have loadable sections
mapped to memory regions accessible through the
selected debug interface.

Verify the ELF file before loading:

```bash
readelf -h application.elf
readelf -l application.elf
```

Use the application build instructions provided
by the corresponding PULP runtime project.

## 10. Running Applications

### 10.1. Open the UART Terminal

For an application configured to use 115200 baud:

```bash
minicom -D /dev/ttyUSB0 -b 115200
```

Replace `/dev/ttyUSB0` with the correct serial
device on your host computer.

The UART baud rate must match the application
configuration.

### 10.2. Run an ELF File

The provided `elf_run.sh` script automates the
OpenOCD and GDB execution flow.

Make sure no other OpenOCD instance is using the
same adapter or GDB port.

From the repository root directory:

```bash
bash fpga/pulp-zcu104/elf_run.sh application.elf
```

The script performs the following operations:

1. Checks the input ELF file.
2. Checks the required tools.
3. Extracts the ELF entry point.
4. Starts OpenOCD.
5. Waits for target initialization.
6. Connects GDB to the RISC-V target.
7. Loads the ELF into target memory.
8. Sets the program counter.
9. Starts application execution.

The UART terminal is opened separately.

### 10.3. Custom Toolchain Paths

If the required executables are not available
in PATH, specify their locations explicitly:

```bash
OPENOCD_BIN=/path/to/openocd \
GDB_BIN=/path/to/riscv32-unknown-elf-gdb \
bash fpga/pulp-zcu104/elf_run.sh application.elf
```

The OpenOCD configuration file may also be
overridden using the `OPENOCD_CFG` environment
variable.

## 11. Debug and Execution Flow

```text
Host Computer
    |
    +-- Vivado Hardware Manager
    |       |
    |       +-- FPGA Configuration JTAG
    |               |
    |               v
    |          ZCU104 FPGA
    |
    +-- RISC-V GDB
    |       |
    |       v
    |    OpenOCD
    |       |
    |       v
    |    OLIMEX JTAG Adapter
    |       |
    |       v
    |    External PULP JTAG
    |       |
    |       v
    |    JTAG TAP / DTM
    |       |
    |       v
    |    DMI / CDC
    |       |
    |       v
    |    RISC-V Debug Module
    |       |
    |       +-- Hart Debug Control
    |       |
    |       +-- System Bus Access
    |               |
    |               v
    |           PULP Memory
    |
    +-- UART Terminal
            ^
            |
        PULP UART
```

## 12. Differences from the ZCU102 Port

| Component | ZCU102 | ZCU104 |
| --- | --- | --- |
| FPGA device | xczu9eg-ffvb1156-2-e | xczu7ev-ffvc1156-2-e |
| Board configuration | ZCU102 | ZCU104 |
| Reference clock | 125 MHz | 125 MHz |
| FPGA constraints | zcu102.xdc | zcu104.xdc |
| Pin mapping | ZCU102-specific | ZCU104-specific |
| External JTAG TRST | Present | Not exposed |
| Top-level reset | Board-specific | Active-high external reset |
| Debug adapter configuration | Digilent / OLIMEX | OLIMEX |
| ELF execution script | Original upstream script | Configurable standalone script |

The common PULP architecture and FPGA build
infrastructure are reused wherever possible.

## 13. Troubleshooting

### JTAG Chain Detection Fails

Check:

- FPGA bitstream has been programmed.
- Board power and reset state.
- JTAG cable connection.
- TCK, TMS, TDI and TDO pin assignments.
- Adapter voltage reference and common ground.
- OpenOCD adapter configuration.
- USB device access permissions.

Reducing the JTAG adapter speed may help identify
signal-integrity or timing-related issues.

### RISC-V Target Cannot Be Halted

Check:

- JTAG TAP detection and expected IDCODEs.
- DTM and DMI communication.
- Debug Module initialization.
- SoC clock and reset state.
- JTAG-to-SoC clock domain crossing.
- OpenOCD target and core ID configuration.

Successful JTAG TAP detection does not necessarily
indicate successful Debug Module communication.

### ELF Loading Fails

Check:

- ELF architecture and instruction set.
- Linker script and memory map.
- ELF loadable segments.
- Target halt state.
- Debug Module memory access configuration.
- Target memory accessibility.

### No UART Output

Check:

- Correct UART device.
- UART baud rate.
- Peripheral clock configuration.
- UART initialization in the application.
- Application entry point.
- GDB execution state.
- UART pin assignment and signal levels.

### Vivado Implementation Fails

Check:

- Correct FPGA device and board part.
- Installed Vivado board files.
- Bender dependencies and generated RTL.
- Generated Xilinx IP configuration.
- XDC object references.
- Clock and reset constraints.
- Placement and routing reports.

## 14. Validation Status and Known Limitations

Initial ZCU104 bring-up has been reported successful
by the port author.

A clean-clone build and complete regression of the
published repository should be performed before
declaring the port fully validated.

The current scope focuses on:

- FPGA implementation.
- RISC-V JTAG debugging.
- ELF loading and application execution.
- UART-based application output.

The presence of FPGA pin assignments for additional
peripherals does not imply that these peripherals
have been functionally validated.

Further validation is required for:

- Automated ELF execution using the published script.
- Comprehensive timing and CDC sign-off.
- Multi-core cluster workloads.
- DMA and memory subsystem regression.
- External FMC peripheral interfaces.
- Camera, HyperBus, SDIO, QSPI, I2C and I2S interfaces.

In the current XDC configuration, the camera clock
input is constrained as inactive for bring-up.
Camera operation requires a separate timing model
and functional validation.

## 15. References

- [PULP Platform](https://pulp-platform.org/)
- [PULP Upstream Repository](https://github.com/pulp-platform/pulp)
- [Original ZCU102 FPGA Port](https://github.com/pulp-platform/pulp/tree/master/fpga/pulp-zcu102)
- [AMD ZCU104 Evaluation Board User Guide (UG1267)](https://docs.amd.com/v/u/en-US/ug1267-zcu104-eval-bd)
- [OpenOCD Documentation](https://openocd.org/pages/documentation.html)
- [RISC-V Debug Specification](https://github.com/riscv/riscv-debug-spec)

## 16. Acknowledgments and License

This work is based on the PULP Platform project
developed by ETH Zurich, the University of Bologna,
and the open-source PULP community.

The ZCU104 port extends the existing FPGA
infrastructure provided by the upstream project.

All original copyright and license notices
are preserved.

Refer to the repository-level
[LICENSE.md](../../LICENSE.md) and individual
source file headers for applicable license terms.

