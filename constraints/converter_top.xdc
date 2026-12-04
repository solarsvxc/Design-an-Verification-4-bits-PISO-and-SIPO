##==============================================================================
## File   : converter_top.xdc
## Board  : Digilent Basys3 (Xilinx Artix-7 xc7a35tcpg236-1)
## Target : converter_top (DATA_WIDTH = 4, 19 total top-level ports)
##==============================================================================

## Configuration Bank Voltage Setup (clears DRC CFGBVS-1)
set_property CFGBVS VCCO [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]

##------------------------------------------------------------------------------
## 1. 100 MHz System Clock (On-board Oscillator -> Pin W5)
##------------------------------------------------------------------------------
set_property -dict { PACKAGE_PIN W5   IOSTANDARD LVCMOS33 } [get_ports clk]
create_clock -add -name sys_clk_pin -period 10.000 -waveform {0.000 5.000} [get_ports clk]

##------------------------------------------------------------------------------
## 2. Reset & Mode / Control Inputs (Slide Switches & Pushbutton)
##------------------------------------------------------------------------------
## Active-low asynchronous reset mapped to SW15 (UP = normal operation)
set_property -dict { PACKAGE_PIN R2   IOSTANDARD LVCMOS33 } [get_ports rst_n]
set_false_path -from [get_ports rst_n]

## Loopback enable mapped to SW6 (UP = internal P2S->S2P loopback)
set_property -dict { PACKAGE_PIN W14  IOSTANDARD LVCMOS33 } [get_ports loopback_en_i]

## Parallel load trigger mapped to Center Pushbutton BTNC
set_property -dict { PACKAGE_PIN U18  IOSTANDARD LVCMOS33 } [get_ports tx_load_i]

##------------------------------------------------------------------------------
## 3. 4-Bit Parallel Input Word tx_p_data_i[3:0] (SW0 .. SW3)
##------------------------------------------------------------------------------
set_property -dict { PACKAGE_PIN V17  IOSTANDARD LVCMOS33 } [get_ports {tx_p_data_i[0]}]
set_property -dict { PACKAGE_PIN V16  IOSTANDARD LVCMOS33 } [get_ports {tx_p_data_i[1]}]
set_property -dict { PACKAGE_PIN W16  IOSTANDARD LVCMOS33 } [get_ports {tx_p_data_i[2]}]
set_property -dict { PACKAGE_PIN W17  IOSTANDARD LVCMOS33 } [get_ports {tx_p_data_i[3]}]

##------------------------------------------------------------------------------
## 4. External Serial Receiver Inputs (SW4 .. SW5, active when loopback_en_i=0)
##------------------------------------------------------------------------------
set_property -dict { PACKAGE_PIN W15  IOSTANDARD LVCMOS33 } [get_ports rx_serial_i]
set_property -dict { PACKAGE_PIN V15  IOSTANDARD LVCMOS33 } [get_ports rx_serial_valid_i]

##------------------------------------------------------------------------------
## 5. S2P Recovered Parallel Word & Data Ready Flag (LED0 .. LED4)
##------------------------------------------------------------------------------
set_property -dict { PACKAGE_PIN U16  IOSTANDARD LVCMOS33 } [get_ports {rx_p_data_o[0]}]
set_property -dict { PACKAGE_PIN E19  IOSTANDARD LVCMOS33 } [get_ports {rx_p_data_o[1]}]
set_property -dict { PACKAGE_PIN U19  IOSTANDARD LVCMOS33 } [get_ports {rx_p_data_o[2]}]
set_property -dict { PACKAGE_PIN V19  IOSTANDARD LVCMOS33 } [get_ports {rx_p_data_o[3]}]
set_property -dict { PACKAGE_PIN W18  IOSTANDARD LVCMOS33 } [get_ports rx_data_ready_o]

##------------------------------------------------------------------------------
## 6. P2S Serial Link & Handshake Status Outputs (LED5 .. LED8)
##------------------------------------------------------------------------------
set_property -dict { PACKAGE_PIN U15  IOSTANDARD LVCMOS33 } [get_ports tx_serial_o]
set_property -dict { PACKAGE_PIN U14  IOSTANDARD LVCMOS33 } [get_ports tx_serial_valid_o]
set_property -dict { PACKAGE_PIN V14  IOSTANDARD LVCMOS33 } [get_ports tx_done_o]
set_property -dict { PACKAGE_PIN V13  IOSTANDARD LVCMOS33 } [get_ports tx_ready_o]

##------------------------------------------------------------------------------
## 7. Synchronous Board I/O Timing Budgets (2.0 ns input / output delay)
##------------------------------------------------------------------------------
set sync_inputs [get_ports {loopback_en_i tx_load_i tx_p_data_i[*] rx_serial_valid_i rx_serial_i}]
set sync_outputs [get_ports {tx_ready_o tx_serial_valid_o tx_serial_o tx_done_o rx_data_ready_o rx_p_data_o[*]}]

set_input_delay  -clock [get_clocks sys_clk_pin] -min 0.500 $sync_inputs
set_input_delay  -clock [get_clocks sys_clk_pin] -max 2.000 $sync_inputs
set_output_delay -clock [get_clocks sys_clk_pin] -min 0.000 $sync_outputs
set_output_delay -clock [get_clocks sys_clk_pin] -max 2.000 $sync_outputs
