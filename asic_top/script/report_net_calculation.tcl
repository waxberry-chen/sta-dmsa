# report_net_calculation.tcl - perform report_delay_calculation on worst net arc
# chrispy@synopsys.com
#
# v1.0  09/24/2004 chrispy
#  initial release
# v1.1  04/18/2005 chrispy
#  fixed to handle unconstrained (infinite-slack) nets

proc report_net_calculation {args} {
 set results(-thresholds) 0
 set results(-crosstalk) 0
 set results(-min) 0
 set results(-max) 0
 parse_proc_arguments -args $args results

 if {$results(-min) && $results(-max)} {
  echo "Error: can only specify one of: -min, -max"
  return 0
 }

 # make sure we have just one net
 set net [get_nets $results(net)]
 if {$net == ""} {
  echo "Error: no net specified"
  return 0
 } elseif {[sizeof_collection $net] > 1} {
  echo "Error: more than one net specified"
  return 0
 }

 # build up options for report_delay_calculation
 set options ""
 if {$results(-thresholds)} {
  append options " -thresholds"
 }
 if {$results(-crosstalk)} {
  append options " -crosstalk"
 }
 set slack_type max
 if {$results(-min)} {
  append options " -min"
  set slack_type min
 } elseif {$results(-max)} {
  append options " -max"
 }

 # get worst net arc
 set worst_slack {INFINITY}
 foreach_in_collection arc [get_timing_arcs -of $net -filter "is_disabled == false"] {
  set from_pin [get_attribute $arc from_pin]
  set to_pin [get_attribute $arc to_pin]
  foreach rf {rise fall} {
   set from_pin_slack [get_attribute -quiet $from_pin ${slack_type}_${rf}_slack]
   set to_pin_slack [get_attribute -quiet $to_pin ${slack_type}_${rf}_slack]

   # the slack of an arc is the max() of the slacks of its from/to pins
   #
   # I'd much rather do this max() with a ?: conditional in expr,
   # but Tcl is buggy when it comes to dealing with infinite values
   if {$from_pin_slack > $to_pin_slack} {
    set this_arc_slack $from_pin_slack
   } else {
    set this_arc_slack $to_pin_slack
   }

   if {$this_arc_slack <= $worst_slack} {
    set worst_slack $this_arc_slack
    set worst_from_pin $from_pin
    set worst_to_pin $to_pin
   }
  }
 }

 # execute report_delay_calculation on desired arc
 eval report_delay_calculation -from $worst_from_pin -to $worst_to_pin $options
}

define_proc_attributes report_net_calculation \
 -info "Show delay calculation for worst arc of a net" \
 -define_args \
 {
  {-thresholds "Show library thresholds" "" boolean optional}
  {-crosstalk "Show crosstalk information" "" boolean optional}
  {-min "Report minimum delay calculation" "" boolean optional}
  {-max "Report maximum delay calculation - default" "" boolean optional}
  {net "Net to examine" "net" string required}
 }

