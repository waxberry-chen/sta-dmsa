# Copyright (C) 1988-2013 Synopsys, Inc.  All rights reserved.
# This script is proprietary and confidential information of Synopsys, Inc. and may be 
# used and disclosed only as authorized per your agreement with Synopsys, Inc. 
# controlling such use and disclosure.  

# split_eco_file.tcl - splits flat ECO file for hier implementation
# v1.2  02/008/2013  epperly
# Converted "puts" to "echo" to resolve output issue
#
# v1.1  11/03/2011  epperly
# Corrected issue with current_instance
#
# v1.0  02/14/2011  epperly
# Initial release

proc split_eco_file {args} {

 parse_proc_arguments -args $args p_args
   if {[info exists p_args(-instance_names)]} {
    set inames $p_args(-instance_names)
  }
   if {[info exists p_args(-out_file_names)]} {
    set fnames $p_args(-out_file_names)
  }
   if {[info exists p_args(-in_file_name)]} {
    set ifname $p_args(-in_file_name)
  }
 
redirect /dev/null { regsub -all -- {[[:space:]]+} $inames " " inames }
redirect /dev/null { regsub -all -- {[[:space:]]+} $fnames " " fnames }

set a_inames [split $inames " "]
set a_fnames [split $fnames " "]

if { [llength $a_inames] ne [llength $a_fnames] } {
  echo "ERROR : Instance name does not have a respective file name or vice versa"
  return 0
}

echo "################################################################"
set cnt 0
foreach item $a_inames {
 set   fname_array([lindex $a_inames $cnt])      [lindex $a_fnames $cnt]
 echo "Instance [lindex $a_inames $cnt] will be output to filename : $fname_array([lindex $a_inames $cnt]).tcl "
 set cnt [expr $cnt +1]
}

echo "All other instances and top will be mapped to : top_eco.tcl"
echo "################################################################"
set ECO_FILE [open $ifname "r"]


set c_output_file top_out.tcl
redirect   $c_output_file { echo  "# START eco file top_eco.tcl :: TOP LEVEL" }
 
foreach item $a_inames {
  redirect   $fname_array($item).tcl  { echo  "# START eco file $fname_array($item).tcl :: $item" }
}
 
set cnt1 0
set cnt2 0

while { [gets $ECO_FILE line] >=0 } {
  if { [regexp {current_instance} $line match] } {
    set c_output_file top_out.tcl
    if { [regexp {current_instance \S+} $line match] } {
      foreach item $a_inames {
       #echo $item
       if { [regexp $item $line match] } {
        #establish current output file, default top
         set  c_output_file $fname_array($item).tcl
	 #echo $line $item
	 regsub -all -- ${item}/ $line "" line
	 #echo $line
	 regsub -all -- $item  $line "" line
	 #echo $line
	}
      }
      redirect -append  $c_output_file { echo  "current_instance" }
      redirect -append  $c_output_file { echo $line }

    } else {
      redirect -append  $c_output_file { echo  "current_instance" }
    }
  } else {
    # output line to last file
	# echo "$line "
	# echo "$c_output_file "
	 redirect -append $c_output_file { echo $line }
  }
  set cnt1 [expr $cnt1 + 1]
  if { ${cnt1}==100 } { set cnt2 [expr $cnt2 + $cnt1]; echo " Processed $cnt2 lines ..."; set cnt1 0}
 }
 
set cnt2 [expr $cnt2 + $cnt1]; echo " Processed $cnt2 lines ... DONE ..."

# Outputing last current_instance in file
redirect  -append top_out.tcl { echo  "current_instance" }
foreach item $a_inames {
  redirect -append  $fname_array($item).tcl  { echo  "current_instance" }
}

close $ECO_FILE

}


define_proc_attributes  split_eco_file -hide_body \
  -info "Split FLAT ECO file for Hier implementation" \
  -define_args {
   {-instance_names      "string of Instance names in quotes" "string" string required}
   {-out_file_names      "string of File outputs (mapped to instances), top_eco.tcl is all others" "string" string required}
   {-in_file_name        "input TOP eco file" "string" string required}
}

