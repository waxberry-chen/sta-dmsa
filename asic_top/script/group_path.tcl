
puts "RM-Info: Running script [info script]\n"

#################################################################################
# Default Path Groups
#################################################################################

set ports_clock_root [filter_collection [get_attribute [get_clocks] sources] object_class==port]
group_path -name REGOUT -to [all_outputs] 
group_path -name REGIN -from [remove_from_collection [all_inputs] ${ports_clock_root}] 
group_path -name FEEDTHROUGH -from [remove_from_collection [all_inputs] ${ports_clock_root}] -to [all_outputs]

foreach_in_collection m [get_cells -hierarchical -filter "ref_name =~ TSDN* && is_hierarchical == false"] {
  set m_name [get_object_name $m]
  set m_new_name [ regsub -all {\/} $m_name {_} ]
puts "$m_name"
  group_path -name ${m_new_name}_out -from [get_cell $m_name]
  group_path -name ${m_new_name}_in  -to [get_cell $m_name]

}
foreach_in_collection m [get_cells -hierarchical -filter "ref_name =~ TS1N* && is_hierarchical == false"] {
  set m_name [get_object_name $m]
  set m_new_name [ regsub -all {\/} $m_name {_} ]
puts "$m_name"
  group_path -name ${m_new_name}_out -from [get_cell $m_name]
  group_path -name ${m_new_name}_in  -to [get_cell $m_name]

}


#################################################################################
# Addition Path Groups
#################################################################################

puts "RM-Info: Completed script [info script]\n"
