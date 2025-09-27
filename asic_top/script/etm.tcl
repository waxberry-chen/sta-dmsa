########### PT STA TCL ##########################################################

set enable_page_mode                              true
set sh_enable_page_mode                           true
set_host_options -max_cores 4
#set timing_save_pin_arrival_and_slack             true
#set timing_save_pin_arrival_and_required          true
set si_enable_analysis                                 true
set report_default_significant_digits                  4
set timing_remove_clock_reconvergence_pessimism        true
set hier_modeling_version                              2
set extract_model_status_level                         high
set extract_model_capacitance_limit                    64
set extract_model_clock_transition_limit               5
set extract_model_data_transition_limit                5
set extract_model_num_capacitance_points               7
set extract_model_num_clock_transition_points          7
set extract_model_num_data_transition_points           7
set extract_model_use_conservative_current_slew        true
set extract_model_with_clock_latency_arcs              true
set rc_cache_min_max_rise_fall_ceff                    true
#set extract_model_with_3d_arcs                         false
set extract_model_lib_format_with_check_pins           true
set extract_model_write_case_values_to_constraint_file false
#set model_validation_timing_tolerance             "0.05 0.05"
set_message_info -id UITE-216 -limit 10
set_message_info -id RC-004   -limit 10
set_message_info -id RC-009   -limit 10
set_message_info -id PTE-060  -limit 10


insert_buffer [all_input] BUFHDV4
insert_buffer [all_output] BUFHDV4
update_timing

set timing_model  ${DesignTopName}_${MODE}_${CORNER}_prects
file delete -force ./ETM/${timing_model}
extract_model -library_cell -test_design -block_scope -format { db lib } -output $timing_model 
foreach file [glob ./ETM/*/mod*lib*] {
    puts $file
    set dirname   [file dirname $file]
    set dirname2  [file dirname $dirname]
    set filename  [file tail    $dirname]
    set extension [file extension $file]
    puts "$dirname $dirname2 $filename $extension"
    set newname   "$dirname2/$filename$extension"
    puts $newname
    file delete -force $newname
    file rename -force $file $newname
}

#set session_name session_${DESIGN_NAME}_${LIB_CORNER}
#save_session     $session_name

#exit


