
#set_false_path -from [get_flat_pin U_digit/U_mem_if/div_rstn_reg/CP] -to [get_flat_pin U_digit/U_mem_if/CKDIV_*__U_clk_div2/CK_DIV/CDN]
#

#proc set_false_rdn_sdn {cell} {
#    puts "set_false_path -from \[get_pins ${cell}\/RDN\] -to \[get_pins ${cell}\/SDN\]"
#    set_false_path -from [get_pins ${cell}/RDN] -to [get_pins ${cell}/SDN]
#    puts "set_false_path -from \[get_pins ${cell}\/SDN\] -to \[get_pins ${cell}\/RDN\]"
#    set_false_path -from [get_pins ${cell}/SDN] -to [get_pins ${cell}/RDN]
#
#    set_disable_timing -from RDN -to SDN ${cell}
#}
#set_false_rdn_sdn  u0_dec2apb2enc_fifo/u0_asyn_fifo2_v2/u_wptr_full/wfull_reg
#set_false_rdn_sdn  u0_dec2apb2enc_fifo/u0_asyn_fifo2_v2/u_wptr_full/wfull2_reg
#set_false_rdn_sdn  u0_dec2apb2enc_fifo/u0_asyn_fifo2_v2/u_async_cmp/DFF_DIR
#set_false_rdn_sdn  u0_dec2apb2enc_fifo/u0_asyn_fifo2/u_async_cmp/DFF_DIR
#set_false_rdn_sdn  u0_dec2apb2enc_fifo/u0_asyn_fifo2/u_wptr_full/wfull_reg
#set_false_rdn_sdn  u0_dec2apb2enc_fifo/u0_asyn_fifo2/u_wptr_full/wfull2_reg
#
#
#
#    set_false_path -from  [get_ports POR_RESET_PAD]
