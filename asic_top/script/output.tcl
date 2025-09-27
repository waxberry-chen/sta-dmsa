
##
# Report
##

report_annotated_parasitics                                     > ${ReportDir}/report_annotated_parasitics.rpt
report_design                                                   > ${ReportDir}/report_design.rpt
report_reference -nosplit                                       > ${ReportDir}/report_reference.rpt
check_timing -v                                                 > ${ReportDir}/check_timing.rpt
check_timing -v -override clock_crossing                        > ${ReportDir}/check_clkcross.rpt
#report_analysis_coverage -status_details untested -nosplit -sort_by slack    > ${ReportDir}/analysis_converage.rpt
report_analysis_coverage -nosplit                               > ${ReportDir}/analysis_converage.rpt
report_clock -nosplit                                           > ${ReportDir}/report_clock.rpt
report_clock_timing -type summary -nosplit                      > ${ReportDir}/report_clock_timing.rpt
report_constraints -all -nosplit                                > ${ReportDir}/all_violation.rpt
sh perl ${ScriptDir}/GetTimeSum.pl ${ReportDir}/all_violation.rpt ${ReportDir}/qor_summary.rpt

check_noise -include noise_immunity                         > ${ReportDir}/check_noise_immunity.rpt
report_noise -slack_type height -nosplit -all_violators     > ${ReportDir}/report_noise_all.rpt
# Clock Network Double Switching Report
report_si_double_switching -nosplit -rise -fall             > ${ReportDir}/report_si_double_switching.rpt

##
# Data
##

if {$GenETM == "true"} \
{
set_input_transition -max 2.5 [all_inputs]
set_input_transition -min 0.0 [all_inputs]
    extract_model -output ${DESIGN_NAME}_${sce_mode}_${sce_corner}_etm -format {lib db} -library_cell 
}

if {$GenSDF == "true"} \
{
    write_sdf -include {SETUPHOLD RECREM} -context verilog -version 3.0 ${OutputDir}/${DESIGN_NAME}_${sce_mode}_${sce_corner}.sdf
}

if {$SaveSession == "true"} \
{
    save_session ${OutputDir}/${DESIGN_NAME}.${sce_mode}.${sce_corner}.${view}.ssn
}


