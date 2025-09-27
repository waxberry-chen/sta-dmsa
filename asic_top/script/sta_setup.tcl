# ---- pt sta config file ----- #
### INPUT API ###
# sce_mode sce_corner view WORK_DIR CurTime DESIGN_NAME ENV_DIR INPUT_DIR OUTPUT_DIR

#----------------------- main setting ------------------------------------------
set DesignUPF                   ""
set ScriptDir                 "$WORK_DIR/script"
set ReportDir                 "$WORK_DIR/dmsa/report/${sce_mode}.${sce_corner}.${view}"
set OutputDir                 "$WORK_DIR/dmsa/output/${sce_mode}.${sce_corner}.${view}"

source -echo -verbose ${ENV_DIR}/global_env.tcl.${DESIGN_NAME}

#----------------------- signoff criteria---------------------------------------

# set SIGNOFF_FLOW : TOP_ONLY, FLAT, HIER
set SIGNOFF_FLOW                "TOP_ONLY"
# set op analysis mode ocv bc_wc single
set AnaType                     "on_chip_variation"
# enable SI analysis
set SIEnable                    "true"
set NoiseDcMargin               "0.3"

# PT flow variables
set SaveSession                 "true"
set GenSDF                      "true"
set GenETM                      "false"
set ECOFixVTPattern             "HVT RVT LVT"
set ECOFixLeakCell              ""
set UseSDCUncertainty           "false"

#--------------------- PT variables -----------------------------------
set search_path             " \
    ${INPUT_DIR}/db/STD \
    ${INPUT_DIR}/db/IO \
    ${INPUT_DIR}/db/MEM/0715 \
    ${INPUT_DIR}/db/MACRO \
    ${INPUT_DIR}/db/BLOCK \
"

#------------------------ tool env setting--------------------------------------
set sh_script_stop_severity "E"
set sh_continue_on_error    "true"
set report_default_significant_digits 4
set timing_save_pin_arrival_and_slack             true
set timing_save_pin_arrival_and_required          true
set timing_report_unconstrained_paths             true
set enable_page_mode                              false
set sh_enable_page_mode                           false
set read_parasitics_load_locations                true
set eco_allow_filler_cells_as_open_sites          true
set eco_enable_mim                                true
set eco_report_unfixed_reason_max_endpoints       50
#set si_xtalk_double_switching_mode                clock_network
set si_xtalk_double_switching_mode                full_design

# TSMC Recommened 
set delay_calc_waveform_analysis_mode full_design
set si_enable_analysis                true
set_host_options -max_cores 6


# Set the variables that control model extraction
set hier_modeling_version                              2
set extract_model_status_level                         high
set extract_model_num_capacitance_points               7
set extract_model_num_clock_transition_points          7
set extract_model_num_data_transition_points           7
set extract_model_use_conservative_current_slew        true
set extract_model_with_clock_latency_arcs              true
set extract_model_lib_format_with_check_pins           true
set rc_cache_min_max_rise_fall_ceff                    true
#set_message_info -id UITE-216 -limit 10
#set_message_info -id RC-004   -limit 10
#set_message_info -id RC-009   -limit 10
#set_message_info -id PTE-060  -limit 10

#eco prefix setting
set eco_instance_name_prefix "ECOINS_${CurTime}"
set eco_net_name_prefix      "ECONET_${CurTime}"

#--------------------- MCMM cases -----------------------------------
set STASDC  $SDC($sce_mode)
set OPLIBName $LIB_NAME($sce_corner)

### In global_env.tcl.asic_top
# set NETLIST_FILE(STA)   "/home/chase/wa/project/hust_2024_06_tape/pr/asic_top/OUTPUT/latest/asic_top.pr.vg.gz"
# set NETLIST_FILE(LVS)   ""
# set BLOCK_NETLIST_FILES ""

if {$SIGNOFF_FLOW == "TOP_ONLY"} {
    set StaNetlist $NETLIST_FILE(STA)
    set link_library "* $TARGET_DB_FILES($sce_corner) $MACRO_DB_FILES($sce_corner) $BLOCK_DB_FILES($sce_corner)"
    # rc parasitic corner
    set STABlockSpef $TOP_SPEF($sce_corner)
    set STATopSpef ""
    set STAPathSpef ""
} elseif {$SIGNOFF_FLOW == "FLAT"} {
    set StaNetlist [concat "$NETLIST_FILE(STA) $BLOCK_NETLIST_FILES"]
    set link_library "* $TARGET_DB_FILES($sce_corner) $MACRO_DB_FILES($sce_corner)"
    set STABlockSpef $TOP_FLAT_SPEF($sce_corner)
    set STATopSpef ""
    set STAPathSpef ""
} elseif {$SIGNOFF_FLOW == "HIER"} {
    set StaNetlist [concat "$NETLIST_FILE(STA) $BLOCK_NETLIST_FILES"]
    set link_library "* $TARGET_DB_FILES($sce_corner) $MACRO_DB_FILES($sce_corner)"
    set STABlockSpef ""
    set STATopSpef $TOP_SPEF($sce_corner)
    set STAPathSpef $BLOCK_PATH_SPEF($sce_corner)
}


