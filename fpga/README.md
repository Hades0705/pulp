
# PULP FPGA Port

PULP has been implemented on various AMD Xilinx FPGA boards.
Please refer to the corresponding subdirectory for board-specific
configuration and documentation.

## Supported FPGA Boards

| Board | Board-specific files | Status |
| --- | --- | --- |
| Xilinx ZCU102 | [pulp-zcu102](pulp-zcu102/) | Upstream support |
| Xilinx ZCU104 | [pulp-zcu104](pulp-zcu104/) | Initial hardware bring-up completed |
| Xilinx VCU118 | [pulp-vcu118](pulp-vcu118/) | Untested |

For detailed ZCU104 hardware setup, bitstream generation,
RISC-V debugging and application execution instructions, see the
[ZCU104 Bring-up Guide](pulp-zcu104/README.md).

## Bitstream Generation

First, initialize the required dependencies, generate the
required iDMA RTL and generate the FPGA compilation scripts.

From the repository root directory:

```bash
make init-fpga
```

The generated FPGA compilation scripts are located in:

```text
fpga/pulp/tcl/generated/
```

Then, enter the FPGA directory:

```bash
cd fpga
```

Select the target FPGA board.

### Xilinx ZCU102

```bash
make zcu102
```

### Xilinx ZCU104

```bash
make zcu104
```

### Xilinx VCU118

```bash
make vcu118
```

The common FPGA build flow generates the required Xilinx IPs,
creates the Vivado project, synthesizes and implements the
PULP design, and generates the corresponding bitstream.

The top-level RTL wrapper, pin constraints and FPGA settings
are located in the corresponding board-specific directory.

The generated bitstream and binary configuration files are
copied to the `fpga/` directory.

For example, the ZCU104 target generates:

```text
fpga/pulp_zcu104.bit
fpga/pulp_zcu104.bin
```

If a different Vivado executable is required, specify it
using the `VIVADO` Makefile variable.

## ZCU104 Build Targets

| Command | Description |
| --- | --- |
| `make zcu104` | Generate the ZCU104 bitstream |
| `make zcu104 gui=1` | Launch the Vivado GUI build flow |
| `make zcu104_elaborate` | Elaborate the ZCU104 RTL design |
| `make clean_zcu104` | Remove generated ZCU104 build files |
| `make help` | Display available FPGA build targets |

Run these commands from the `fpga/` directory.

## Bitstream Programming

The generated FPGA bitstream can be programmed using
Vivado Hardware Manager.

For detailed ZCU104 FPGA programming instructions,
refer to the [ZCU104 Bring-up Guide](pulp-zcu104/README.md).

## Compiling and Running Applications

Applications must be compiled using a compatible PULP
RISC-V toolchain and runtime.

For ZCU104, the provided OpenOCD configuration and
ELF execution script support application loading and
execution through the external RISC-V JTAG interface.

From the repository root directory:

```bash
bash fpga/pulp-zcu104/elf_run.sh application.elf
```

For hardware connections, OpenOCD configuration,
GDB commands, UART setup and troubleshooting, refer to
the [ZCU104 Bring-up Guide](pulp-zcu104/README.md).

## References

- [PULP Platform](https://pulp-platform.org/)
- [Upstream PULP Repository](https://github.com/pulp-platform/pulp)
- [ZCU104 FPGA Port](pulp-zcu104/README.md)
