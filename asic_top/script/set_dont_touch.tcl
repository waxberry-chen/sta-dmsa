#---------------
# dont touch list
#---------------

# dont touch top or block

# dont touch special pin cell net path


#set_dont_touch [get_cells -hier -filter "full_name =~ *_MUX"]
#set_dont_touch [get_cells -hier -filter "full_name =~ *BUF*"]
#set_dont_touch [get_nets -of [get_cells -hier -filter "full_name =~ *BUF*"]]
#set_dont_touch [get_nets digit_rto_io]
#set_dont_touch [get_nets eeprom_rto_io]
#set_dont_touch [get_nets digit_sns_io]
#set_dont_touch [get_nets eeprom_sns_ioall]


#set_dont_touch [get_cells -hier -filter "full_name =~ *CLK2_MUX"]
#set_dont_touch [get_cells -hier -filter "full_name =~ *CLK8_INV"]
#set_dont_touch [get_cells -hier -filter "full_name =~ *DATAIN_MUX"]
#set_dont_touch [get_cells -hier -filter "full_name =~ *BUF"]
#set_dont_touch [get_cells -hier -filter "full_name =~ *TS_rst_n_BUF"]
#set_dont_touch [get_cells -hier -filter "full_name =~ *send_final_out_BUF"]


#set_dont_touch [get_cells -hier -filter "full_name =~ *ICG_CELL*"]
#set_dont_touch [get_cells -hier -filter "full_name =~ *_MUX"]
#set_dont_touch [get_cells -hier -filter "full_name =~ *_DFF"]
#set_dont_touch [get_cells -hier -filter "full_name =~ *CKDIV*"]
#set_dont_touch [get_cells -hier -filter "full_name =~ *CK_DIV*"]
#

#set_dont_touch [get_nets -of [get_cell bbox_analog/u_apple_ana]]
#set_dont_touch [get_nets -of [get_cell bbox_analog/u_PLL]]
#set_dont_touch [get_nets -of [get_cell bbox_analog/uADC0]]
#set_dont_touch [get_nets -of [get_cell u_cpusys_pf/u_syscore/u_eflash_controller/u_flash_rom32]]
#set_dont_touch [get_nets -of [get_cell u_cpusys_pf/u_syscore/u_sram0]]
#

#set_dont_touch_network  -no_propagate  [get_flat_pins -of [get_flat_cell u_io_ring/pa*_pad]]
#set_dont_touch_network  -no_propagate  [get_flat_pins -of [get_flat_cell u_io_ring/pb*_pad]]
#set_dont_touch_network  -no_propagate  [get_flat_pins -of [get_flat_cell u_io_ring/pc*_pad]]
#set_dont_touch_network  -no_propagate  [get_flat_pins -of [get_flat_cell u_io_ring/pd*_pad]]

#
#set_dont_touch [get_nets -of [get_ports]]
#
#

#set_dont_touch [get_cells -hier -filter "full_name =~ *BUF_IO*"]
#set_dont_touch [get_cells -hier -filter "full_name =~ *BUF_ADC*"]
#set_dont_touch [get_cells -hier -filter "full_name =~ *BUF_PLL*"]
#set_dont_touch [get_cells -hier -filter "full_name =~ *BUF_FLASH*"]
#set_dont_touch [get_cells -hier -filter "full_name =~ *BUF_SRAM*"]
#set_dont_touch [get_cells -hier -filter "full_name =~ *BUF_ANA*"]
#
#set_dont_touch [get_cells -hier -filter "full_name =~ *BUF_ANA*"]
#set_dont_touch [get_nets -of [get_cells u0_flash_ahb/u0_sttmram_4m]]
set_dont_touch [get_nets -of [get_ports]]

