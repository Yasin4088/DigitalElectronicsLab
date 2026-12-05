# MIPS Stage 1 - FPGA observation interface (BASE, EXT=0, PC_WIDTH=5)
# Target: xc7a35tftg256-1; top: fpga_top; RESET_ACTIVE_LOW=0
# Pin source: Xilinx second-generation remote pin mapping workbook, web sheet.
# Dedicated page-controlled CLK / RST. Do not use fixed CLK2/CLK3.
# Confirm actual remote connector numbers and board bank VCCO before programming.
# LVCMOS33 per platform guide recommendation; verify actual board voltage.

# Clock and reset
set_property PACKAGE_PIN E3 [get_ports {clk}]
set_property PACKAGE_PIN K5 [get_ports {rst}]

# pc: remote FPGA output connector 18..22; bit 0 first
set_property PACKAGE_PIN D9 [get_ports {pc[0]}]
set_property PACKAGE_PIN E12 [get_ports {pc[1]}]
set_property PACKAGE_PIN E13 [get_ports {pc[2]}]
set_property PACKAGE_PIN E11 [get_ports {pc[3]}]
set_property PACKAGE_PIN T10 [get_ports {pc[4]}]

# srca: remote FPGA output connector 23..26; bit 0 first
set_property PACKAGE_PIN R5 [get_ports {srca[0]}]
set_property PACKAGE_PIN T5 [get_ports {srca[1]}]
set_property PACKAGE_PIN R6 [get_ports {srca[2]}]
set_property PACKAGE_PIN R7 [get_ports {srca[3]}]

# signimm: remote FPGA output connector 27..30; bit 0 first
set_property PACKAGE_PIN D14 [get_ports {signimm[0]}]
set_property PACKAGE_PIN D15 [get_ports {signimm[1]}]
set_property PACKAGE_PIN F12 [get_ports {signimm[2]}]
set_property PACKAGE_PIN F13 [get_ports {signimm[3]}]

# aluresult: remote FPGA output connector 31..34; bit 0 first
set_property PACKAGE_PIN E16 [get_ports {aluresult[0]}]
set_property PACKAGE_PIN B4 [get_ports {aluresult[1]}]
set_property PACKAGE_PIN A3 [get_ports {aluresult[2]}]
set_property PACKAGE_PIN C3 [get_ports {aluresult[3]}]

# regwrite: remote FPGA output connector 35
set_property PACKAGE_PIN C2 [get_ports {regwrite}]

# aluop: remote FPGA output connector 36..39; bit 0 first
set_property PACKAGE_PIN B2 [get_ports {aluop[0]}]
set_property PACKAGE_PIN C1 [get_ports {aluop[1]}]
set_property PACKAGE_PIN B1 [get_ports {aluop[2]}]
set_property PACKAGE_PIN E2 [get_ports {aluop[3]}]

# Explicit I/O standard for all top-level ports
set_property IOSTANDARD LVCMOS33 [get_ports {clk rst pc[0] pc[1] pc[2] pc[3] pc[4] srca[0] srca[1] srca[2] srca[3] signimm[0] signimm[1] signimm[2] signimm[3] aluresult[0] aluresult[1] aluresult[2] aluresult[3] regwrite aluop[0] aluop[1] aluop[2] aluop[3]}]

# Timing target only: 1 MHz (1000 ns), assumed maximum for manual/slow clock.
# Change period to match the fastest clock actually selected on the remote platform.
create_clock -name cpu_clk -period 1000.000 [get_ports {clk}]

# Extended PC output
set_property PACKAGE_PIN D1 [get_ports {pc[5]}]
set_property IOSTANDARD LVCMOS33 [get_ports {pc[5]}]