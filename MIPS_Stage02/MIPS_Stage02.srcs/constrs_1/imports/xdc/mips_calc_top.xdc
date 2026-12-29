############################################################################
# mips_calc_top.xdc -- final MIPS-software calculator pin constraints
# Board: xc7a35tftg256-1, Xilinx 2nd-gen remote pin map (sheet web)
#
# Inputs (16):
#   kp1_r[3:0] -> input pins 0..3,  kp1_c[3:0] -> input pins 4..7
#   kp2_r[3:0] -> input pins 8..11, kp2_c[3:0] -> input pins 12..15
# Outputs (50):
#   real_int[15:0]  -> output pins 0..15    (Q16.16 integer part, signed)
#   real_frac[15:0] -> output pins 16..31   (Q16.16 fraction part)
#   status[1:0]     -> output pins 32..33
#   imag_int[7:0]   -> output pins 34..41   (Q8.8 integer part, signed)
#   imag_frac[7:0]  -> output pins 42..49   (Q8.8 fraction part)
############################################################################

set_property PACKAGE_PIN E3 [get_ports clk]
set_property PACKAGE_PIN K5 [get_ports rst_n]
set_property IOSTANDARD LVCMOS33 [get_ports {clk rst_n}]

# keypad 1
set_property PACKAGE_PIN B9  [get_ports {kp1_r[0]}]
set_property PACKAGE_PIN D11 [get_ports {kp1_r[1]}]
set_property PACKAGE_PIN B11 [get_ports {kp1_r[2]}]
set_property PACKAGE_PIN B12 [get_ports {kp1_r[3]}]
set_property PACKAGE_PIN A10 [get_ports {kp1_c[0]}]
set_property PACKAGE_PIN B10 [get_ports {kp1_c[1]}]
set_property PACKAGE_PIN J13 [get_ports {kp1_c[2]}]
set_property PACKAGE_PIN K15 [get_ports {kp1_c[3]}]

# keypad 2
set_property PACKAGE_PIN K16 [get_ports {kp2_r[0]}]
set_property PACKAGE_PIN P6  [get_ports {kp2_r[1]}]
set_property PACKAGE_PIN D10 [get_ports {kp2_r[2]}]
set_property PACKAGE_PIN C8  [get_ports {kp2_r[3]}]
set_property PACKAGE_PIN C9  [get_ports {kp2_c[0]}]
set_property PACKAGE_PIN A8  [get_ports {kp2_c[1]}]
set_property PACKAGE_PIN A9  [get_ports {kp2_c[2]}]
set_property PACKAGE_PIN J1  [get_ports {kp2_c[3]}]

# real integer part
set_property PACKAGE_PIN L14 [get_ports {real_int[0]}]
set_property PACKAGE_PIN M14 [get_ports {real_int[1]}]
set_property PACKAGE_PIN L15 [get_ports {real_int[2]}]
set_property PACKAGE_PIN M15 [get_ports {real_int[3]}]
set_property PACKAGE_PIN K13 [get_ports {real_int[4]}]
set_property PACKAGE_PIN L13 [get_ports {real_int[5]}]
set_property PACKAGE_PIN L12 [get_ports {real_int[6]}]
set_property PACKAGE_PIN T9  [get_ports {real_int[7]}]
set_property PACKAGE_PIN C6  [get_ports {real_int[8]}]
set_property PACKAGE_PIN D6  [get_ports {real_int[9]}]
set_property PACKAGE_PIN D5  [get_ports {real_int[10]}]
set_property PACKAGE_PIN A2  [get_ports {real_int[11]}]
set_property PACKAGE_PIN D3  [get_ports {real_int[12]}]
set_property PACKAGE_PIN C4  [get_ports {real_int[13]}]
set_property PACKAGE_PIN D16 [get_ports {real_int[14]}]
set_property PACKAGE_PIN C7  [get_ports {real_int[15]}]

# real fraction part
set_property PACKAGE_PIN D8  [get_ports {real_frac[0]}]
set_property PACKAGE_PIN A12 [get_ports {real_frac[1]}]
set_property PACKAGE_PIN D9  [get_ports {real_frac[2]}]
set_property PACKAGE_PIN E12 [get_ports {real_frac[3]}]
set_property PACKAGE_PIN E13 [get_ports {real_frac[4]}]
set_property PACKAGE_PIN E11 [get_ports {real_frac[5]}]
set_property PACKAGE_PIN T10 [get_ports {real_frac[6]}]
set_property PACKAGE_PIN R5  [get_ports {real_frac[7]}]
set_property PACKAGE_PIN T5  [get_ports {real_frac[8]}]
set_property PACKAGE_PIN R6  [get_ports {real_frac[9]}]
set_property PACKAGE_PIN R7  [get_ports {real_frac[10]}]
set_property PACKAGE_PIN D14 [get_ports {real_frac[11]}]
set_property PACKAGE_PIN D15 [get_ports {real_frac[12]}]
set_property PACKAGE_PIN F12 [get_ports {real_frac[13]}]
set_property PACKAGE_PIN F13 [get_ports {real_frac[14]}]
set_property PACKAGE_PIN E16 [get_ports {real_frac[15]}]

# status
set_property PACKAGE_PIN B4 [get_ports {status[0]}]
set_property PACKAGE_PIN A3 [get_ports {status[1]}]

# imaginary integer part
set_property PACKAGE_PIN C3 [get_ports {imag_int[0]}]
set_property PACKAGE_PIN C2 [get_ports {imag_int[1]}]
set_property PACKAGE_PIN B2 [get_ports {imag_int[2]}]
set_property PACKAGE_PIN C1 [get_ports {imag_int[3]}]
set_property PACKAGE_PIN B1 [get_ports {imag_int[4]}]
set_property PACKAGE_PIN E2 [get_ports {imag_int[5]}]
set_property PACKAGE_PIN D1 [get_ports {imag_int[6]}]
set_property PACKAGE_PIN E5 [get_ports {imag_int[7]}]

# imaginary fraction part
set_property PACKAGE_PIN F4 [get_ports {imag_frac[0]}]
set_property PACKAGE_PIN F3 [get_ports {imag_frac[1]}]
set_property PACKAGE_PIN F2 [get_ports {imag_frac[2]}]
set_property PACKAGE_PIN E1 [get_ports {imag_frac[3]}]
set_property PACKAGE_PIN G5 [get_ports {imag_frac[4]}]
set_property PACKAGE_PIN G4 [get_ports {imag_frac[5]}]
set_property PACKAGE_PIN G2 [get_ports {imag_frac[6]}]
set_property PACKAGE_PIN G1 [get_ports {imag_frac[7]}]

# I/O standards
set_property IOSTANDARD LVCMOS33 [get_ports {kp1_r[*] kp1_c[*] kp2_r[*] kp2_c[*]}]
set_property IOSTANDARD LVCMOS33 [get_ports {real_int[*] real_frac[*] status[*] imag_int[*] imag_frac[*]}]
