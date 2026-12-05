######################################################################
# PULP on ZCU104
# Clean bring-up baseline
#
# Reference clock : 125 MHz differential
# Bring-up focus  : Reset + JTAG + UART
#
# IMPORTANT:
# - Reset stays on fabric routing; JTAG TCK retains its global buffer
# - No internal JTAG tck_n CLOCK_DEDICATED_ROUTE waiver
# - No s_in_cam_pclk CLOCK_DEDICATED_ROUTE waiver
# - No stale safe_domain clock-group constraints
######################################################################


######################################################################
# PRIMARY REFERENCE CLOCK - 125 MHz
######################################################################

set_property -dict {PACKAGE_PIN F23 IOSTANDARD LVDS} [get_ports ref_clk_p]
set_property -dict {PACKAGE_PIN E23 IOSTANDARD LVDS} [get_ports ref_clk_n]

create_clock -period 8.000 -name ref_clk [get_ports ref_clk_p]


######################################################################
# RESET
######################################################################

set_property -dict {PACKAGE_PIN M11 IOSTANDARD LVCMOS33} [get_ports pad_reset]

# External asynchronous reset is not a synchronous data path.
set_false_path -from [get_ports pad_reset]

# Reset is a high-fanout asynchronous control signal, not a functional clock.
# Prevent implementation from promoting it onto a BUFG, because that
# conflicts with the JTAG TCK global-clock ingress on this ZCU104 placement.
set_property CLOCK_DEDICATED_ROUTE TRUE [get_nets pad_reset_IBUF_inst/O]
set_property CLOCK_BUFFER_TYPE NONE [get_nets pad_reset_IBUF_inst/O]


######################################################################
# JTAG - PMOD0
######################################################################

set_property -dict {PACKAGE_PIN G8 IOSTANDARD LVCMOS33} [get_ports pad_jtag_tdi]

set_property -dict {PACKAGE_PIN H8 IOSTANDARD LVCMOS33} [get_ports pad_jtag_tms]

set_property -dict {PACKAGE_PIN G7 IOSTANDARD LVCMOS33} [get_ports pad_jtag_tck]

set_property -dict {PACKAGE_PIN H7 IOSTANDARD LVCMOS33} [get_ports pad_jtag_tdo]

# TRST is currently removed from the bring-up wrapper.
# Do NOT enable unless pad_jtag_trst exists again.
#
#set_property -dict {PACKAGE_PIN G6 IOSTANDARD LVCMOS33} #     [get_ports pad_jtag_trst]


# JTAG TCK = 10 MHz
create_clock -period 100.000 -name tck -waveform {0.000 50.000} [get_ports pad_jtag_tck]

set_input_jitter tck 1.000

# Exact reference-style waiver for the external TCK ingress.
set_property CLOCK_DEDICATED_ROUTE FALSE [get_nets pad_jtag_tck_IBUF_inst/O]


# JTAG external interface timing from reference XDC.
set_input_delay -clock tck -clock_fall 5.000 [get_ports pad_jtag_tdi]

set_input_delay -clock tck -clock_fall 5.000 [get_ports pad_jtag_tms]

set_output_delay -clock tck 5.000 [get_ports pad_jtag_tdo]

set_max_delay -to [get_ports pad_jtag_tdo] 20.000
set_max_delay -from [get_ports pad_jtag_tms] 20.000
set_max_delay -from [get_ports pad_jtag_tdi] 20.000


######################################################################
# UART
######################################################################

set_property -dict {PACKAGE_PIN A20 IOSTANDARD LVCMOS18} [get_ports pad_uart_rx]

set_property -dict {PACKAGE_PIN C19 IOSTANDARD LVCMOS18} [get_ports pad_uart_tx]


######################################################################
# I2C0 - FMC LPC
######################################################################

set_property -dict {PACKAGE_PIN K19 IOSTANDARD LVCMOS18} [get_ports FMC_i2c0_scl]

set_property -dict {PACKAGE_PIN K18 IOSTANDARD LVCMOS18} [get_ports FMC_i2c0_sda]


######################################################################
# I2S - FMC LPC
######################################################################

set_property -dict {PACKAGE_PIN E18 IOSTANDARD LVCMOS18} [get_ports FMC_i2s0_sck]

set_property -dict {PACKAGE_PIN E17 IOSTANDARD LVCMOS18} [get_ports FMC_i2s0_ws]

set_property -dict {PACKAGE_PIN G18 IOSTANDARD LVCMOS18} [get_ports FMC_i2s0_sdi]

set_property -dict {PACKAGE_PIN F18 IOSTANDARD LVCMOS18} [get_ports FMC_i2s1_sdi]


######################################################################
# SDIO - FMC LPC
######################################################################

set_property -dict {PACKAGE_PIN L15 IOSTANDARD LVCMOS18} [get_ports FMC_sdio_data0]

set_property -dict {PACKAGE_PIN K15 IOSTANDARD LVCMOS18} [get_ports FMC_sdio_data1]

set_property -dict {PACKAGE_PIN C13 IOSTANDARD LVCMOS18} [get_ports FMC_sdio_data2]

set_property -dict {PACKAGE_PIN C12 IOSTANDARD LVCMOS18} [get_ports FMC_sdio_data3]

set_property -dict {PACKAGE_PIN D11 IOSTANDARD LVCMOS18} [get_ports FMC_sdio_cmd]

set_property -dict {PACKAGE_PIN D10 IOSTANDARD LVCMOS18} [get_ports FMC_sdio_sck]


######################################################################
# QSPI - FMC LPC
######################################################################

set_property -dict {PACKAGE_PIN A8 IOSTANDARD LVCMOS18} [get_ports FMC_qspi_sdio0]

set_property -dict {PACKAGE_PIN A7 IOSTANDARD LVCMOS18} [get_ports FMC_qspi_sdio1]

set_property -dict {PACKAGE_PIN B9 IOSTANDARD LVCMOS18} [get_ports FMC_qspi_sdio2]

set_property -dict {PACKAGE_PIN B8 IOSTANDARD LVCMOS18} [get_ports FMC_qspi_sdio3]

set_property -dict {PACKAGE_PIN A11 IOSTANDARD LVCMOS18} [get_ports FMC_qspi_csn0]

set_property -dict {PACKAGE_PIN C9 IOSTANDARD LVCMOS18} [get_ports FMC_qspi_sck]

set_property -dict {PACKAGE_PIN C8 IOSTANDARD LVCMOS18} [get_ports FMC_qspi_csn1]


######################################################################
# CAMERA - ZCU104 FMC LPC J5
######################################################################

set_property -dict {PACKAGE_PIN H18 IOSTANDARD LVCMOS18} [get_ports FMC_cam_pclk]

set_property -dict {PACKAGE_PIN H17 IOSTANDARD LVCMOS18} [get_ports FMC_cam_hsync]

set_property -dict {PACKAGE_PIN K17 IOSTANDARD LVCMOS18} [get_ports FMC_cam_vsync]

set_property -dict {PACKAGE_PIN J17 IOSTANDARD LVCMOS18} [get_ports FMC_cam_data0]

set_property -dict {PACKAGE_PIN H16 IOSTANDARD LVCMOS18} [get_ports FMC_cam_data1]

set_property -dict {PACKAGE_PIN G16 IOSTANDARD LVCMOS18} [get_ports FMC_cam_data2]

set_property -dict {PACKAGE_PIN G15 IOSTANDARD LVCMOS18} [get_ports FMC_cam_data3]

set_property -dict {PACKAGE_PIN F15 IOSTANDARD LVCMOS18} [get_ports FMC_cam_data4]

set_property -dict {PACKAGE_PIN F11 IOSTANDARD LVCMOS18} [get_ports FMC_cam_data5]

set_property -dict {PACKAGE_PIN E10 IOSTANDARD LVCMOS18} [get_ports FMC_cam_data6]

set_property -dict {PACKAGE_PIN B11 IOSTANDARD LVCMOS18} [get_ports FMC_cam_data7]

# Exact waiver present in the reference ZCU104 XDC.
set_property CLOCK_DEDICATED_ROUTE FALSE [get_nets i_pulp/pad_frame_i/padinst_cam_pclk/iobuf_i/O]


######################################################################
# HYPERBUS - FMC LPC
######################################################################

set_property -dict {PACKAGE_PIN D17 IOSTANDARD LVCMOS18} [get_ports FMC_hyper_csn1]

set_property -dict {PACKAGE_PIN C17 IOSTANDARD LVCMOS18} [get_ports FMC_hyper_csn0]

set_property -dict {PACKAGE_PIN F12 IOSTANDARD LVCMOS18} [get_ports FMC_hyper_ck]

set_property -dict {PACKAGE_PIN E12 IOSTANDARD LVCMOS18} [get_ports FMC_hyper_ckn]

set_property -dict {PACKAGE_PIN F17 IOSTANDARD LVCMOS18} [get_ports FMC_hyper_rwds0]

set_property -dict {PACKAGE_PIN F16 IOSTANDARD LVCMOS18} [get_ports FMC_hyper_dqio0]

set_property -dict {PACKAGE_PIN H13 IOSTANDARD LVCMOS18} [get_ports FMC_hyper_dqio1]

set_property -dict {PACKAGE_PIN H12 IOSTANDARD LVCMOS18} [get_ports FMC_hyper_dqio2]

set_property -dict {PACKAGE_PIN C7 IOSTANDARD LVCMOS18} [get_ports FMC_hyper_dqio3]

set_property -dict {PACKAGE_PIN C6 IOSTANDARD LVCMOS18} [get_ports FMC_hyper_dqio4]

set_property -dict {PACKAGE_PIN K10 IOSTANDARD LVCMOS18} [get_ports FMC_hyper_dqio5]

set_property -dict {PACKAGE_PIN J10 IOSTANDARD LVCMOS18} [get_ports FMC_hyper_dqio6]

set_property -dict {PACKAGE_PIN F7 IOSTANDARD LVCMOS18} [get_ports FMC_hyper_dqio7]

set_property -dict {PACKAGE_PIN E7 IOSTANDARD LVCMOS18} [get_ports FMC_hyper_reset]


######################################################################
# END OF CLEAN BRING-UP BASELINE
######################################################################

#new

######################################################################
# CDC first-stage synchronization paths
######################################################################

# Slow clock is sampled as data by the SoC event-generator synchronizer.
set_false_path -from [get_clocks clk_out1_xilinx_slow_clk_mngr] -to [get_pins {i_pulp/soc_domain_i/pulp_soc_i/soc_peripherals_i/u_evnt_gen/r_ls_sync_reg[0]/D}]

# Reference clock is sampled as data by the cluster-timer synchronizer.
set_false_path -from [get_clocks ref_clk] -to [get_pins i_pulp/cluster_domain_i/cluster_i/cluster_peripherals_i/cluster_timer_wrap_i/timer_unit_i/s_ref_clk0_reg/D]

# DMI JTAG two-phase CDC acknowledgement synchronizers.
# The common_cells cdc_2phase RTL already implements two-stage ACK
# synchronization, but these source-side registers lack ASYNC_REG metadata.
set_property ASYNC_REG true [get_cells i_pulp/soc_domain_i/pulp_soc_i/i_dmi_jtag/i_dmi_cdc/i_cdc_req/i_src/ack_src_q_reg]
set_property ASYNC_REG true [get_cells i_pulp/soc_domain_i/pulp_soc_i/i_dmi_jtag/i_dmi_cdc/i_cdc_req/i_src/ack_q_reg]
set_property ASYNC_REG true [get_cells i_pulp/soc_domain_i/pulp_soc_i/i_dmi_jtag/i_dmi_cdc/i_cdc_resp/i_src/ack_src_q_reg]
set_property ASYNC_REG true [get_cells i_pulp/soc_domain_i/pulp_soc_i/i_dmi_jtag/i_dmi_cdc/i_cdc_resp/i_src/ack_q_reg]

# HyperBus RWDS returned clock
create_clock -period 200.000 -name rwds_clk [get_ports FMC_hyper_rwds0]

# HyperBus PHY timing model.
# Current ZCU104 implementation equivalent of the reference
# periph_clk_i -> clk0_o clock chain.
create_generated_clock -name phy_twotimes -source [get_pins i_pulp/soc_domain_i/pulp_soc_i/i_clk_rst_gen/i_fpga_clk_gen/i_clk_manager/inst/mmcme4_adv_inst/CLKOUT1] -multiply_by 2 [get_pins i_pulp/soc_domain_i/pulp_soc_i/soc_peripherals_i/i_udma/i_hyper/udma_hyperbus_i/ddr_clk/r_clk0_o_reg/C]

create_generated_clock -name clk_phy -source [get_pins i_pulp/soc_domain_i/pulp_soc_i/soc_peripherals_i/i_udma/i_hyper/udma_hyperbus_i/ddr_clk/r_clk0_o_reg/C] -divide_by 2 [get_pins i_pulp/soc_domain_i/pulp_soc_i/soc_peripherals_i/i_udma/i_hyper/udma_hyperbus_i/ddr_clk/r_clk0_o_reg/Q]
# HyperBus forwarded/90-degree PHY clock.
# Physical clk90 is 5 MHz for the current 10 MHz peripheral clock,
# with a 50 ns phase offset. This matches the reference HyperBus model.
create_generated_clock -name hyper_ck_o -source [get_pins i_pulp/soc_domain_i/pulp_soc_i/i_clk_rst_gen/i_fpga_clk_gen/i_clk_manager/inst/mmcme4_adv_inst/CLKOUT1] -edges {2 4 6} [get_pins i_pulp/soc_domain_i/pulp_soc_i/soc_peripherals_i/i_udma/i_hyper/udma_hyperbus_i/ddr_clk/r_clk90_o_reg/Q]
# ============================================================
# I2S/PDM internal clock generator 0
# ============================================================
# Runtime programmable divider:
#   f_out = f_parent / (2 * (cfg_div + 1))
#
# cfg_div = 0 is legal and gives the fastest possible clock.
# Model this fastest legal case for static timing.
#
# Current parent = 10 MHz -> clkgen0 max = 5 MHz / 200 ns.
#
# NOTE:
# This models clkgen0 only. Other I2S clock-source modes
# (clkgen1 / external SCK) require separate validation if used.
create_generated_clock -name i2s_clkgen0_max -source [get_pins i_pulp/soc_domain_i/pulp_soc_i/soc_peripherals_i/i_udma/i_i2s_udma/i_clkws_gen/i_clkgen0/r_clk_reg/C] -divide_by 2 [get_pins i_pulp/soc_domain_i/pulp_soc_i/soc_peripherals_i/i_udma/i_i2s_udma/i_clkws_gen/i_clkgen0/r_clk_reg/Q]

# -------------------------------------------------------------------------
# Legacy LINT JTAG CDC synchronizer metadata
# -------------------------------------------------------------------------
# Toggle-handshake synchronization between asynchronous JTAG TCK
# and SoC clock domains.
#
# Only the first two stages are metastability-resolution stages.
# *_ff2q registers are history registers used for toggle detection and
# intentionally are not marked ASYNC_REG.

set_property ASYNC_REG true [get_cells i_pulp/soc_domain_i/pulp_soc_i/i_lint_jtag/dbg_module_i/i_dbg_lint/lint_biu_i/rdy_sync_tff1_reg]
set_property ASYNC_REG true [get_cells i_pulp/soc_domain_i/pulp_soc_i/i_lint_jtag/dbg_module_i/i_dbg_lint/lint_biu_i/rdy_sync_tff2_reg]
set_property ASYNC_REG true [get_cells i_pulp/soc_domain_i/pulp_soc_i/i_lint_jtag/dbg_module_i/i_dbg_lint/lint_biu_i/str_sync_wbff1_reg]
set_property ASYNC_REG true [get_cells i_pulp/soc_domain_i/pulp_soc_i/i_lint_jtag/dbg_module_i/i_dbg_lint/lint_biu_i/str_sync_wbff2_reg]

# Camera unused in current ZCU104 PULP/JTAG/UART bring-up.
# Force the external camera pixel clock inactive so the unused
# camera path does not form an unconstrained internal clock domain.
#
# Remove this constraint when enabling the camera interface and
# replace it with the real FMC_cam_pclk/source-synchronous timing model.
set_case_analysis 0 [get_ports FMC_cam_pclk]

# HyperBus RWDS and internal PHY clocks are asynchronous.
# CDC structures inside the HyperBus PHY/FIFO handle the crossings.
set_false_path -from [get_clocks rwds_clk] -to [get_clocks clk_phy]
set_false_path -from [get_clocks clk_phy] -to [get_clocks rwds_clk]

