
##
# Timing margin for STA
##

############################################################
#1. DRV setting
#   Max Tran:
#      Worst Corner:
#          Data  Path 600ps
#          Clock Path 200ps
#      Best Corner:
#          Data  Path 300ps
#          Clock Path 100ps
#   Max Fanout:
#      Data  Path 20
#      Clock Path 20
#   Max Cap:
#      Follow library
############################################################

#set STA_MaxTran       $MaxTran($sce_corner)
#set STA_ClkMaxTran    $ClkMaxTran($sce_corner)
#set_max_transition $STA_MaxTran      [current_design]
#set_max_transition $STA_ClkMaxTran   -clock_path [all_clocks]
#set_max_fanout     $MaxFanout    [current_design]

set_max_transition 0.2 [get_clocks PLL_CLK] -clock_path
set_max_transition 0.35 [get_clocks PLL_CLK] -data_path

set_max_transition 0.35 [remove_from_collection [all_clocks] [get_clocks PLL_CLK]] -clock_path
set_max_transition 0.45 [remove_from_collection [all_clocks] [get_clocks PLL_CLK]] -data_path
set_max_fanout     36    [current_design]


############################################################
#2. Uncertanity
#   setup : Clock jitter
#   hold  : 50ps
############################################################

set Factor 0.03
# Define Uncertainy
if {!$UseSDCUncertainty} {
    remove_clock_uncertainty -setup [all_clocks]
    remove_clock_uncertainty -hold  [all_clocks]

    foreach_in_collection clock [get_clocks -filter "defined(sources)"] {
        set clock_name          [get_attribute $clock full_name]
        set clock_period        [get_attribute $clock period]
        #set ClkUncertaintySetup [expr $clock_period * $Factor]
        #
        set setup_unc [ expr $clock_period * 0.04 + 0.025 ]
        if {$setup_unc > 0.5} {set setup_unc 0.5}

        set_clock_uncertainty -setup $setup_unc [get_clocks $clock]
        set_clock_uncertainty -hold  0.02  [get_clocks $clock]
    }
} else {}

# Check Uncertainy
foreach_in_collection clock [get_clocks -filter "defined(sources)"] {
    set clock_name          [get_attribute $clock full_name]
    set clock_period        [get_attribute $clock period]
    set ClkUncertaintySetup [get_attribute $clock setup_uncertainty]
    set ClkUncertaintyHold  [get_attribute $clock hold_uncertainty]
    echo "# Uncertainty Infomation"                        >> ${ReportDir}/${sce_corner}.uncertainty.rpt
    echo "#\tClock : $clock_name , Period : $clock_period" >> ${ReportDir}/${sce_corner}.uncertainty.rpt
    echo "#\tSetup Uncertainty : $ClkUncertaintySetup"     >> ${ReportDir}/${sce_corner}.uncertainty.rpt
    echo "#\tHold  Uncertainty : $ClkUncertaintyHold"      >> ${ReportDir}/${sce_corner}.uncertainty.rpt
}

############################################################
#3. OCV Derate
#   data  derate
#   clock derate
#       setup : early -10%
#       hold  : late  +10%
############################################################

set_timing_derate -clock -early $ClkDerateEarly($sce_corner)
set_timing_derate -clock -late $ClkDerateLate($sce_corner)
set_timing_derate -data -early $DataDerateEarly($sce_corner)
set_timing_derate -data -late $DataDerateLate($sce_corner)

set spatial "0.001"
if {[regexp {tt} $sce_corner]} {
} else {
  if {[regexp {setup} $view]} {
    if {[regexp {ss} $sce_corner]} {
      set_timing_derate -data  -cell_delay -late  [expr 1.0 + 0.069 ]  ;# Data Path
      set_timing_derate -clock -cell_delay -late  [expr 1.0 + 0.020 ]  ;# Launch Clock
      set_timing_derate -data  -cell_delay -early [expr 1.0 ]
      set_timing_derate -clock -cell_delay -early [expr 1.0 - 0.020 - 0.043]  ;# Capture Clock
  
      set_timing_derate -data  -net_delay -late   [expr 1.0 + 0.06 ]  ;# Data Path
      set_timing_derate -clock -net_delay -late   [expr 1.0 + 0.06 ]  ;# Launch Clock
      set_timing_derate -data  -net_delay -early  [expr 1.0]
      set_timing_derate -clock -net_delay -early  [expr 1.0 - 0.06 ]  ;# Capture Clock
    }
    set_false_path -hold -from [all_clocks]
  } else {
    if {[regexp {ss} $sce_corner]} {
      set_timing_derate -data  -cell_delay -late  [expr 1.0]
      set_timing_derate -clock -cell_delay -late  [expr 1.0 + 0.032 ]         ;# Capture Clock
      set_timing_derate -data  -cell_delay -early [expr 1.0 - 0.097 - 0.076]  ;# Data Path
      set_timing_derate -clock -cell_delay -early [expr 1.0 - 0.032 - 0.076]  ;# Launch Clock
  
      set_timing_derate -data  -net_delay -late   [expr 1.0 ]
      set_timing_derate -clock -net_delay -late   [expr 1.0 ]
      set_timing_derate -data  -net_delay -early  [expr 1.0 - 0.085]         ;# Data Path
      set_timing_derate -clock -net_delay -early  [expr 1.0 - 0.085]         ;# Launch Clock
    } else {
      set_timing_derate -data  -cell_delay -early [expr 1.0 - 0.121]         ;# Data Path
      set_timing_derate -clock -cell_delay -early [expr 1.0 - 0.037]         ;# Launch Clock
      set_timing_derate -data  -cell_delay -late  [expr 1.0]                    
      set_timing_derate -clock -cell_delay -late  [expr 1.0 + 0.037 + 0.056]  ;# Capture Clock
  
      set_timing_derate -data  -net_delay -early  [expr 1.0 - 0.0  ]    ;# Data Path
      set_timing_derate -clock -net_delay -early  [expr 1.0 - 0.0  ]    ;# Launch Clock
      set_timing_derate -data  -net_delay -late   [expr 1.0 ]
      set_timing_derate -clock -net_delay -late   [expr 1.0 + 0.085]    ;# Capture Clock
    }
    set_false_path -setup -from [all_clocks]
  }
}

############################################################
#4. gating check
#   500ps for synthesis
############################################################

set all_clock_cells      [all_fanout -clock_tree -flat -only_cells]
set all_clock_cells_comb [filter_collection $all_clock_cells "is_combinational==true"]
set pin_list             {}
foreach_in_collection cell $all_clock_cells_comb {
    foreach_in_collection pin [get_pins -of_objects $cell -filter "direction==in"] {
        set pinname [get_attribute $pin full_name]
        lappend pin_list $pinname
    }
}

if {$pin_list != ""} {
    set_clock_gating_check -setup 0.2 -hold 0.1 [get_pins $pin_list]
}

