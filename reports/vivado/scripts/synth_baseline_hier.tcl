# ==========================================
# BASELINE MAC - HIERARCHY PRESERVED
# FPGA: Artix-7 XC7A35T
# Clock: 100 MHz
# Experiment: SAIF hierarchy mapping
# ==========================================

set part_name xc7a35tcpg236-1
set project_dir [file normalize "reports/vivado/hierarchy_experiment/baseline"]
set rtl_dir [file normalize "rtl"]
set xdc_file [file normalize "constraints/vivado/mac_clock.xdc"]

create_project baseline_hier_project $project_dir -part $part_name -force

add_files [list \
    "$rtl_dir/baseline_mac.v" \
    "$rtl_dir/clm_signed.v" \
    "$rtl_dir/clm_core.v" \
]

add_files -fileset constrs_1 $xdc_file

set_property top baseline_mac [current_fileset]
update_compile_order -fileset sources_1

synth_design -top baseline_mac -part $part_name -flatten_hierarchy none

report_utilization -file "$project_dir/baseline_hier_utilization.rpt"
report_timing_summary -file "$project_dir/baseline_hier_timing.rpt"

write_checkpoint -force "$project_dir/baseline_hier_synth.dcp"
write_verilog -force "$project_dir/baseline_hier_netlist.v"

puts "BASELINE HIERARCHY-PRESERVED SYNTHESIS COMPLETED"

close_project
