#---- pt dmsa sta config file

#set_message_info -id RC-008   -limit 10
# ----------------------- main setting ------------------------------------------ #

#########################
#     DIR STRUCTURE     #
#########################
set CurTime              [sh date +%Y%m%d_%H%M]
set Cur_DIR              [pwd]
# WORK_DIR is sta/asic_top
set WORK_DIR             [file dirname $Cur_DIR] 
set DESIGN_NAME          [file tail $WORK_DIR]
# ---------- DMSA DIRECTORIES ---------- #
set DMSA_ScriptDir       $WORK_DIR/script
set DMSA_ReportDir       $WORK_DIR/dmsa/report
set DMSA_OutputDir       $WORK_DIR/dmsa/output
set ENV_DIR              ${WORK_DIR}/../../scr/env
set INPUT_DIR            [file normalize "${WORK_DIR}/../../input"]
set OUTPUT_DIR           [file normalize "${WORK_DIR}/../../output"]

######################
#     PARAMETERS     #
######################
# -------------- Set PVT/rc corners -------------- #
source -echo -verbose ${ENV_DIR}/global_env.tcl.${DESIGN_NAME}

set MaxCores             6
# set true if only restore saved sessions. restore all $DMSAActiveSession sessions
#set DMSARestore          "true"
set DMSARestore          "false"
# set -all to restore all sessions or set specified sessions
set DMSAActiveSession    "-all"
# set true no exit, set false exit
set DMSA_DontExit        "true"

# -------------------- fix eco drc/timing/leak for dmsa run -------------------------------- #
# fix_eco_timing enable,  true or false, default is false
set ECOFixPower          "false"
set ECOFixDRC            "false"
set ECOFixSetup          "false"
set ECOFixHold           "false"
set ECOFixLeakage        "false"
# DRC violation type : max_transition, max_capacitance, noise; default both (no fix for max_fanout)
set ECODRCType           ""
# Timing path group, default all groups
set ECOFixTimGroup       ""
# Alter cell type : combinational, sequential; leave as "" for both
set ECOFixLeakCell       ""
set ECOHoldMargin        "0"
set ECOSetupMargin       "0"
set ECOHoldUpThreshold   "0"
set ECOSetupUpThreshold  "0"
set ECOHoldLowThreshold  "0"
set ECOSetupLowThreshold "0"
set ECOFixBufList        ""
set ECOFixVTPattern      "HVT RVT LVT"

#-------------------- tool env setting--------------------------------------------
set multi_scenario_working_directory .
set multi_scenario_merged_error_log ./dmsa.error.log
#set_multi_scenario_license_limit -feature PrimeTime $MaxCores
#set_multi_scenario_license_limit -feature PrimeTime-SI $MaxCores
set report_default_significant_digits 4

#eco prefix setting
set eco_instance_name_prefix "ECOINS_${CurTime}"
set eco_net_name_prefix      "ECONET_${CurTime}"

set eco_report_unfixed_reason_max_endpoints 50
set timing_report_unconstrained_paths true
#-------------------- multi-scenatio setting -------------------------------------

#set DMSAScenario "FUNCTION_CMAX_SS FUNCTION_CMIN_FF FUNCTION_CTYP_TT"
#set DMSAScenario "FUNCTION_CMAX_SS"

#####################
#     SCENARIOS     #
#####################
# ---------------- Will Be Parsed and Passed to sta.tcl ---------------- #
# 3 Parameters: sce_mode sce_corner view
# set DMSAScenario "
# func.tt_0p9v_25c.all \
# func.ss_0p81v_125c.setup \
# func.ff_v0p99_0c.hold \
# "
set DMSAScenario "
func.ss_0p81v_125c.setup \
"
#func_rcmax_v0p99_125c \
#func_cmin_v1p21_-40c \
#func_cmax_v0p99_125c \
#func_rcmin_v1p21_-40c \
