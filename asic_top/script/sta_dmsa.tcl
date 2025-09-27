# ----- pt run dmsa script ----- #
#####################
#     SETUP ENV     #
#####################
source -echo -verbose ../script/sta_dmsa_setup.tcl

#backup  dmsa.all_violation.rpt if exists
#if {[file exists $DMSA_ReportDir/dmsa.all_violation.rpt]} \
#{
#    sh mv $DMSA_ReportDir/dmsa.all_violation.rpt $DMSA_ReportDir/dmsa.all_violation.rpt.backup_$CurTime
#}

# Create new pt_tmp_dir, DMSA_ReportDir, DMSA_OutputDir
set Sta_Tmp_Dir "$WORK_DIR/sta_tmp_dir"
if {[file exists $Sta_Tmp_Dir] == 1} \
{
    sh rm -rf $Sta_Tmp_Dir
}
sh mkdir -p $Sta_Tmp_Dir
set pt_tmp_dir $Sta_Tmp_Dir

if {$DMSARestore == "false"} {
if {[file exists $DMSA_ReportDir] == 1} \
{
    sh mv $DMSA_ReportDir ${DMSA_ReportDir}.backup_${CurTime}
}
sh mkdir -p $DMSA_ReportDir

if {[file exists $DMSA_OutputDir] == 1} \
{
    sh mv $DMSA_OutputDir ${DMSA_OutputDir}.backup_${CurTime}
}
sh mkdir -p $DMSA_OutputDir
}

####################
#     RUN DMSA     #
####################
# ----- Restore Mode ----- #
if {$DMSARestore == "true"} \
{
    if {$DMSAActiveSession == "-all"} \
    {
        set DMSAActiveSession $DMSAScenario
    }
    foreach one_scenario $DMSAActiveSession \
    {
        #regexp {([^_]*)_(.*)} $one_scenario dummy sce_mode sce_corner view
        regexp {(.*)\.(.*)\.(.*)} $one_scenario dummy sce_mode sce_corner view
        create_scenario -name $one_scenario \
                    -image $DMSA_OutputDir/${sce_mode}.${sce_corner}.${view}/${DESIGN_NAME}.${sce_mode}.${sce_corner}.${view}.ssn
    }
    set NumProcess [llength $DMSAActiveSession]
} \
else \
{
    foreach one_scenario $DMSAScenario \
    {
        #regexp {([^_]*)_(.*)} $one_scenario dummy sce_mode sce_corner
        regexp {(.*)\.(.*)\.(.*)} $one_scenario dummy sce_mode sce_corner view
        create_scenario -name $one_scenario \
            -specific_variables {sce_mode sce_corner view WORK_DIR CurTime DESIGN_NAME ENV_DIR INPUT_DIR OUTPUT_DIR} \
            -specific_data "$DMSA_ScriptDir/sta.tcl"
    }
    set NumProcess [llength $DMSAScenario]
}
set_host_options -name mul_host -num_process $NumProcess -max_cores $MaxCores
start_hosts
report_host_usage -verbose
current_session $DMSAActiveSession
remote_execute {update_timing}
if {!$DMSARestore} \
{
    report_constraint -all -nosplit > ${DMSA_ReportDir}/dmsa.all_violation.rpt
    sh perl ${DMSA_ScriptDir}/GetTimeSum.pl ${DMSA_ReportDir}/dmsa.all_violation.rpt ${DMSA_ReportDir}/dmsa_summary.rpt
}
    sh cat ${DMSA_ReportDir}/*/report_noise_all.rpt > ${DMSA_ReportDir}/report_noise_all.rpt
    sh cat ${DMSA_ReportDir}/*/report_si_double_switching.rpt > ${DMSA_ReportDir}/report_si_double_switching.rpt

##################################################################
#    Fix ECO Power Section                                       #
##################################################################
if {$ECOFixPower} \
{
    #size down
    fix_eco_power \
        -hold_margin $ECOHoldMargin \
        -setup_margin $ECOSetupMargin \
        -verbose

    #remove buffer
    fix_eco_power \
        -method remove_buffer \
        -hold_margin $ECOHoldMargin \
        -setup_margin $ECOSetupMargin \
        -verbose

    remote_execute {update_timing}
    remote_execute {write_changes -format icctcl -output $ReportDir/fix_eco_power.tcl}
    remote_execute {report_constraint -all -nosplit > $ReportDir/all_violation_afterecopower.rpt}
    report_constraint -all -nosplit > $DMSA_ReportDir/dmsa.all_violation_afterecopower_$CurTime.rpt
    sh perl ${DMSA_ScriptDir}/GetTimeSum.pl $DMSA_ReportDir/dmsa.all_violation_afterecopower_$CurTime.rpt $DMSA_ReportDir/dmsa.all_violation_afterecopower_${CurTime}_sum.rpt
}

##################################################################
#    Fix ECO DRC Section                                         #
##################################################################
if {$ECOFixDRC} \
{
    ## fix max transition 
    fix_eco_drc \
        -type max_transition \
        -hold_margin $ECOHoldMargin \
        -setup_margin $ECOSetupMargin \
        -method { size_cell insert_buffer } \
        -buffer_list $ECOFixBufList \
        -physical_mode open_site \
        -verbose

    # fix max capacitance 
    fix_eco_drc \
        -type max_capacitance \
        -hold_margin $ECOHoldMargin \
        -setup_margin $ECOSetupMargin \
        -method { size_cell insert_buffer } \
        -buffer_list $ECOFixBufList \
        -physical_mode open_site \
        -verbose

    # fix noise 
    fix_eco_drc \
        -type noise \
        -hold_margin $ECOHoldMargin \
        -setup_margin $ECOSetupMargin \
        -method { size_cell insert_buffer } \
        -buffer_list $ECOFixBufList \
        -physical_mode open_site \
        -verbose

    remote_execute {update_timing}
    remote_execute {write_changes -format icctcl -output $ReportDir/fix_eco_drc.tcl}
    remote_execute {report_constraint -all -nosplit > $ReportDir/all_violation_afterecodrc.rpt}
    report_constraint -all -nosplit > ${DMSA_ReportDir}/dmsa.all_violation_afterecodrc_${CurTime}.rpt
    sh perl ${DMSA_ScriptDir}/GetTimeSum.pl ${DMSA_ReportDir}/dmsa.all_violation_afterecodrc_${CurTime}.rpt ${DMSA_ReportDir}/dmsa.all_violation_afterecodrc_${CurTime}_sum.rpt
}

##################################################################
#    Fix ECO Timing Section                                      #
##################################################################

# run dmsa fix_eco_timing for setup
if {$ECOFixSetup} \
{
        if {$ECOFixTimGroup == ""} \
        {
                fix_eco_timing -type setup                \
                -slack_lesser_than $ECOSetupUpThreshold   \
                -slack_greater_than $ECOSetupLowThreshold \
                -hold_margin $ECOHoldMargin               \
                -setup_margin $ECOSetupMargin             \
                -physical_mode open_site \
                -verbose
        } \
        else \
        {
                fix_eco_timing -type setup                \
                -slack_lesser_than $ECOSetupUpThreshold   \
                -slack_greater_than $ECOSetupLowThreshold \
                -hold_margin $ECOHoldMargin               \
                -setup_margin $ECOSetupMargin             \
                -group $ECOFixTimGroup                    \
                -physical_mode open_site \
                -verbose
        }

        remote_execute {update_timing}
        remote_execute {write_changes -format icctcl -output ${ReportDir}/fix_eco_timing_setup.tcl}
        remote_execute {report_constraint -all -nosplit > ${ReportDir}/all_violation_afterecosetup.rpt}
        report_constraint -all -nosplit > ${DMSA_ReportDir}/dmsa.all_violation_afterecosetup_${CurTime}.rpt
        sh perl ${DMSA_ScriptDir}/GetTimeSum.pl ${DMSA_ReportDir}/dmsa.all_violation_afterecosetup_${CurTime}.rpt ${DMSA_ReportDir}/dmsa.all_violation_afterecosetup_${CurTime}_sum.rpt
}

# run dmsa fix_eco_timing for hold
if {$ECOFixHold} \
{
        if {$ECOFixTimGroup == ""} \
        {
                fix_eco_timing -type hold                 \
                -slack_lesser_than $ECOHoldUpThreshold   \
                -slack_greater_than $ECOHoldLowThreshold \
                -hold_margin $ECOHoldMargin               \
                -setup_margin $ECOSetupMargin             \
                -physical_mode open_site \
                -verbose
        } \
        else \
        {
                fix_eco_timing -type hold                 \
                -slack_lesser_than $ECOHoldUpThreshold   \
                -slack_greater_than $ECOHoldLowThreshold \
                -hold_margin $ECOHoldMargin               \
                -setup_margin $ECOSetupMargin             \
                -group $ECOFixTimGroup                    \
                -physical_mode open_site \
                -verbose
        }

        remote_execute {update_timing}
        remote_execute {write_changes -format icctcl -output ${ReportDir}/fix_eco_timing_hold.tcl}
        remote_execute {report_constraint -all -nosplit > ${ReportDir}/all_violation_afterecohold.rpt}
        report_constraint -all -nosplit > ${DMSA_ReportDir}/dmsa.all_violation_afterecohold_${CurTime}.rpt
        sh perl ${DMSA_ScriptDir}/GetTimeSum.pl ${DMSA_ReportDir}/dmsa.all_violation_afterecohold_${CurTime}.rpt ${DMSA_ReportDir}/dmsa.all_violation_afterecohold_${CurTime}_sum.rpt
}

# run dmsa fix_eco_leakage
if {$ECOFixLeakage} \
{
    remote_execute {report_cell_usage -pattern_priority $ECOFixVTPattern > ${ReportDir}/report_cell_usage_beforeeco.rpt}

        if {$ECOFixLeakCell == ""} \
        {
                fix_eco_leakage -pattern_priority $ECOFixVTPattern \
                -verbose
        } \
        else \
        {
                fix_eco_leakage -pattern_priority $ECOFixVTPattern \
                -cell_type $ECOFixLeakCell \
                -verbose
        }

        remote_execute {update_timing}
        remote_execute {write_changes -format icctcl -output ${ReportDir}/fix_eco_leakage.tcl}
        remote_execute {report_cell_usage -pattern_priority $ECOFixVTPattern > ${ReportDir}/report_cell_usage_aftereco.rpt}
        report_constraint -all -nosplit > ${DMSA_ReportDir}/dmsa.all_violation_afterecoleakage_${CurTime}.rpt
}

##################################################################
#    Fix ECO Output Section                                      #
##################################################################
if {$ECOFixPower || $ECOFixDRC || $ECOFixSetup || $ECOFixHold || $ECOFixLeakage} {
    remote_execute {write_changes -format icctcl -output ${ReportDir}/eco_change.tcl}
    report_constraint -all -nosplit > ${DMSA_ReportDir}/dmsa.all_violation_aftereco_${CurTime}.rpt
}

if {!$DMSARestore && !$DMSA_DontExit} \
{
    exit
}


