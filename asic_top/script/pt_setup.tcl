
#----------------------- main setting ------------------------------------------
set DesignTopName               ""
set StaNetlist                  "" 
set DesignUPF                   ""
set ScriptDir                   "$WORK_DIR/pt_script"
set ReportDir                   "$WORK_DIR/dmsa/report/${MODE}_${CORNER}"
set OutputDir                   "$WORK_DIR/dmsa/output/${MODE}_${CORNER}"
set NoiseReport                 "false"
set Noise_ReportDir             "$ReportDir"
#std, io, mem, ip .db directory
set DB_DIR                      ""
#block .db directory
set BLOCK_DB_DIR                ""
set BLOCK_DB(CMAX_SS)           ""
set BLOCK_DB(CMIN_FF)           ""
set BLOCK_DB(CTYP_TT)           ""
set SDC_LIST(FUNC)              ""
set SDC_LIST(SCAN)              ""
set SDC_LIST(MBIST)             ""
set SDC_LIST(OCC)               ""

#----------------------- signoff criteria---------------------------------------
# Stage: prects postcts 
set Stage                       "postcts"
# set op analysis mode ocv bc_wc single
set AnaType                     "on_chip_variation"
# enable SI analysis
set SIEnable                    "true"
if {$Stage == "prects"} {set SIEnable "false"}
set NoiseDcMargin               "0.3"

# PT flow variables
set SaveSession                 "true"
set GenSDF                      "false"
set GenETM                      "false"

set ECOHoldMargin               "0"
set ECOSetupMargin              "0"
set ECOHoldUpThreshold          "0"
set ECOSetupUpThreshold         "0"
set ECOHoldLowThreshold         "0"
set ECOSetupLowThreshold        "0"
set ECOFixBufList               ""

#--------------------- PT variables -----------------------------------
set search_path             "$BLOCK_DB_DIR $DB_DIR/STD/synopsys $DB_DIR/IO/synopsys $DB_DIR/MEM/synopsys $DB_DIR/IP/synopsys"
#
#------------------------ tool env setting--------------------------------------
set timing_remove_clock_reconvergence_pessimism   true
set sh_script_stop_severity                       "E"
set sh_continue_on_error                          "false"
set report_default_significant_digits             4
set timing_save_pin_arrival_and_slack             true
#set timing_save_pin_arrival_and_required          true
#set enable_page_mode                              true
#set sh_enable_page_mode                           true
set si_enable_analysis                            true
set timing_remove_clock_reconvergence_pessimism   true

if {$SIEnable} {
    set si_enable_analysis true
    set si_xtalk_delay_analysis_mode               all_paths
    set si_xtalk_exit_on_max_iteration_count       2
    set si_xtalk_exit_on_max_iteration_count_incr  2
    set timing_slew_propagation_mode               worst_slew
    if {$NoiseReport} {
   # set_noise_parameters -enable_propagation -analysis_mode report_at_source
   # set si_noise_immunity_default_height_ratio $NoiseDcMargin
   # set si_noise_limit_propagation_ratio 0.75
   # set si_xtalk_double_switching_mode clock_network
    }
}

# Set the variables that control model extraction
#set extract_model_tolerance 
#set extract_model_min_resolution 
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

#eco prefix setting
set eco_instance_name_prefix "ECOINS_${CurTime}"
set eco_net_name_prefix      "ECONET_${CurTime}"

#--------------------- MCMM cases -----------------------------------
switch $MODE \
{
FUNC  { set STASDC  $SDC_LIST(FUNC)  }
MBIST { set STASDC  $SDC_LIST(MBIST) }
SCAN  { set STASDC  $SDC_LIST(SCAN)  }
OCC   { set STASDC  $SDC_LIST(OCC)   }
}

switch $CORNER \
{
CMAX_SS \
{
    set link_library "* \
                      $BLOCK_DB(CMAX_SS) \
    "
    set OPLIBName    ""
    set OPCondition  ""
    set STATopSpef   ""
    set STAPathSpef  ""
    set STABlockSpef ""
}
CMIN_FF \
{
    set link_library "* \
                      $BLOCK_DB(CMIN_FF) \
    "
    set OPLIBName    ""
    set OPCondition  ""
    set STATopSpef   ""
    set STAPathSpef  ""
    set STABlockSpef ""
}
CTYP_TT \
{
    set link_library "* \
                      $BLOCK_DB(CTYP_TT) \
    "
    set OPLIBName    ""
    set OPCondition  ""
    set STATopSpef   ""
    set STAPathSpef  ""
    set STABlockSpef ""
}
}

