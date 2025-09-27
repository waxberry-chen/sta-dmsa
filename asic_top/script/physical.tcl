#
#set tech_lef_files "$TECH_LEF"
#
#if {$SIGNOFF_FLOW == "FLAT_ONLY"} {
#    set lef_files [concat "$STD_LEF $MACRO_LEF $BLOCK_LEF"]
#    set def_files [concat "$DEF(STA)"]
#} else {
#    set lef_files [concat "$STD_LEF $MACRO_LEF"]
#    set def_files [concat "$DEF(STA) $BLOCK_DEF"]
#}
#

set tech_lef_files "/home/chase/wa/project/hust_2024_06_tape/pr/asic_top/../DATA/LEF/tsmcn28_10lm5X2Y2RUTRDL.pt.tlef "

set def_files "/home/chase/wa/project/hust_2024_06_tape/pr/asic_top/OUTPUT/latest/asic_top.def.gz"
set lef_files  [list \
/home/chase/wa/project/hust_2024_06_tape/pr/asic_top/../DATA/LEF/tcbn28hpcplusbwp12t35p140ulvt.lef \
/home/chase/wa/project/hust_2024_06_tape/pr/asic_top/../DATA/LEF/tcbn28hpcplusbwp12t35p140hvt.lef \
/home/chase/wa/project/hust_2024_06_tape/pr/asic_top/../DATA/LEF/tcbn28hpcplusbwp12t35p140.lef \
/home/chase/wa/project/hust_2024_06_tape/pr/asic_top/../DATA/LEF/tpbn28v_10lm.lef \
/home/chase/wa/project/hust_2024_06_tape/pr/asic_top/../DATA/LEF/tphn28hpcpgv18_8lm.lef \
/home/chase/wa/project/hust_2024_06_tape/pr/asic_top/../DATA/LEF/TCITSMCN28HPCPGPMPLLA1.lef \
/home/chase/wa/project/hust_2024_06_tape/pr/asic_top/../DATA/LEF/TRNG.lef \
/home/chase/wa/project/hust_2024_06_tape/pr/asic_top/../DATA/LEF/0715/TS1N28HPCPHVTB8192X32M4SW.lef \
/home/chase/wa/project/hust_2024_06_tape/pr/asic_top/../DATA/LEF/0620/TS1N28HPCPUHDHVTB64X64M2S.lef \
/home/chase/wa/project/hust_2024_06_tape/pr/asic_top/../DATA/LEF/0715/TS1N28HPCPUHDHVTB256X64M2S.lef \
/home/chase/wa/project/hust_2024_06_tape/pr/asic_top/../DATA/LEF/0715/TSDN28HPCPA1024X48M4F.lef \
/home/chase/wa/project/hust_2024_06_tape/pr/asic_top/../DATA/LEF/0715/tsdn28hpcpa1024x64m4m_130a.lef \
/home/chase/wa/project/hust_2024_06_tape/pr/asic_top/../DATA/LEF/0715/TSDN28HPCPA2048X32M8F.lef \
]

set filler_cells " \
FILL64BWP12T35P140 \
FILL32BWP12T35P140 \
FILL16BWP12T35P140 \
FILL8BWP12T35P140 \
FILL4BWP12T35P140 \
FILL3BWP12T35P140 \
FILL2BWP12T35P140 \
 DCAP64BWP12T35P140 \
 DCAP32BWP12T35P140 \
 DCAP16BWP12T35P140 \
 DCAP8BWP12T35P140 \
 DCAP4BWP12T35P140 \
 DCAPBWP12T35P140 \
"

set_eco_options \
    -filler_cell_names $filler_cells \
    -physical_tech_lib_path $tech_lef_files \
    -physical_lib_path $lef_files \
    -physical_design_path $def_files \
    -log_file ./lef_def.log

