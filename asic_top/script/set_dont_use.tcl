#---------------
# dont use list
#--------------

set LIBRARY_DONT_USE_FILE                 "$ScriptDir/cell_list"

# add dont_use attribute for setup and hold fix
define_user_attribute pt_dont_use -quiet -type boolean -class lib_cell
proc set_pt_dont_use {lib_cell} {
    set_user_attribute -class lib_cell [get_lib_cell -quiet */$lib_cell] pt_dont_use true
}

#set fid [open $LIBRARY_DONT_USE_FILE r]
#
#while {[gets $fid line] >=0} {
#    if {[regexp {^\#(\w+)$} $line match cell]} {
#        set_pt_dont_use $cell
#    }
#}

set pat_list "SDF* SEDF* BUFT* AO*222* AO*33* OA*222* OA*33* LH* LN* *D0BWP* *D32BWP* *D24BWP* TIE* ED* DFCS* DFK* DFM* G* DEL* BHD* DCCK* *OPT* CK* CKL*ULVT CKL*HVT"


foreach p $pat_list {
echo $p
set_dont_use [get_lib_cells */$p]
set_pt_dont_use $p
}



# add dont_use attribute for drv fix
# define a lib_cell-specific user attribute
define_user_attribute dont_use_lib_cell -quiet -type string -class lib_cell
# add it to the alternative cell restrictions list
if {[lsearch -exact $::eco_alternative_cell_attribute_restrictions {dont_use_lib_cell}] == -1} {
    lappend ::eco_alternative_cell_attribute_restrictions {dont_use_lib_cell}
}
# remove it from all lib_cells
remove_user_attribute -quiet [get_lib_cells */* -filter {undefined(pt_dont_use)}] dont_use_lib_cell
# apply it to only the dont_use lib_cells
foreach_in_collection lib_cell [get_lib_cells */* -filter {defined(pt_dont_use)}] {
    set_user_attribute -class lib_cell $lib_cell dont_use_lib_cell [get_object_name $lib_cell]
}

define_user_attribute -classes lib_cell -type string family
set_user_attribute [get_lib_cells */* -f "full_name!~*/MAO && full_name!~*/MOA*"] family nornal
set_user_attribute [get_lib_cells "*/MAO* */MOA*"] family moa
set eco_alternative_cell_attribute_restrictions "family"
