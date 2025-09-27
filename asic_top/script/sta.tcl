# ----- pt sta single run script ----- # 

################################
#     1. READ DEPENDENCIES     #
################################
source -echo -verbose ../../script/sta_setup.tcl

#set_program_options -enable_fast_analysis

##----Initial environment
set Sta_Tmp_Dir "$WORK_DIR/sta_tmp_dir"

set pt_tmp_dir $Sta_Tmp_Dir

#if {[file exists $ReportDir] == 1} \
#{
#    sh mv $ReportDir ${ReportDir}.backup_${CurTime}
#}
sh mkdir -p $ReportDir

#if {[file exists $OutputDir] == 1} \
#{
#    sh mv $OutputDir ${OutputDir}.backup_${CurTime}
#}
sh mkdir -p $OutputDir

##############################
#     READ & LINK DESIGN     #
##############################
foreach each_netlist $StaNetlist \
{
    read_verilog $each_netlist
    sh cksum $each_netlist > $ReportDir/file.cksum
}
current_design $DESIGN_NAME
link

if {[file exists $DesignUPF] == 1} \
{
    load_upf $DesignUPF
}

##----spef back annotation
set parasitics_log_file ${ReportDir}/read_parastics_${DESIGN_NAME}_${sce_mode}_${sce_corner}.log

# if {[file exists $STATopSpef] == 1} {
#    read_parasitics -quiet -keep_capacitive_coupling -format SPEF $STATopSpef
#    sh cksum $STATopSpef >> ${ReportDir}/file.cksum
#    foreach onepath [split "$STAPathSpef" "-"] \
#    {
#        if {[regexp {(\S+)\s+(\S+)} $onepath match inst_path spef_file]} \
#        {
#            read_parasitics -quiet -keep_capacitive_coupling -format SPEF $spef_file -path $inst_path -increment
#            sh cksum $spef_file >> ${ReportDir}/file.cksum
#        }
#    }
# } else {
#    read_parasitics -quiet -keep_capacitive_coupling -format SPEF $STABlockSpef
#    sh cksum $STABlockSpef >> ${ReportDir}/file.cksum
# }

# ---------- Parse space -> Traverse List ---------- #
if {[file exists $STATopSpef] == 1} {
    read_parasitics -quiet -keep_capacitive_coupling -format SPEF $STATopSpef
    sh cksum $STATopSpef >> ${ReportDir}/file.cksum
    foreach {inst_path spef_file} $STAPathSpef \
    {
        read_parasitics -quiet -keep_capacitive_coupling -format SPEF $spef_file -path $inst_path -increment
        sh cksum $spef_file >> ${ReportDir}/file.cksum
    }
} else {
    read_parasitics -quiet -keep_capacitive_coupling -format SPEF $STABlockSpef
    sh cksum $STABlockSpef >> ${ReportDir}/file.cksum
}

set_operating_conditions -analysis_type $AnaType -library $OPLIBName 

##----timing constraint
source $STASDC
sh cksum $STASDC >> ${ReportDir}/file.cksum
set_propagated_clock [all_clocks]

##----dont use & dont touch setting---------------------------------
source -echo -verbose $ScriptDir/set_dont_use.tcl
source -echo -verbose $ScriptDir/set_dont_touch.tcl

##----Timing Margin
source -echo -verbose $ScriptDir/timing_margin.tcl

##----Group Path
source -echo -verbose $ScriptDir/group_path.tcl

##----Physical Information
#source -echo -verbose $ScriptDir/physical.tcl

source -echo -verbose $ScriptDir/set_false_path.tcl

##----Dump report and data
source -echo -verbose $ScriptDir/output.tcl

