
# ==========================================
# PA-CLM MAC - CONSTRAINED SYNTHESIS
# FPGA: Artix-7 XC7A35T
# Clock: 100 MHz
# ==========================================

set part_name xc7a35tcpg236-1
set project_dir [file normalize "reports/vivado/pa_clm_constrained"]
set rtl_dir [file normalize "rtl"]
set xdc_file [file normalize "constraints/vivado/mac_clock.xdc"]

create_project pa_clm_project $project_dir -part $part_name -force

add_files [list \
    "$rtl_dir/pa_clm_mac.v" \
    "$rtl_dir/clm_isolated.v" \
    "$rtl_dir/zero_detector.v" \
    "$rtl_dir/clm_signed.v" \
    "$rtl_dir/clm_core.v" \
]

add_files -fileset constrs_1 $xdc_file

set_property top pa_clm_mac [current_fileset]
update_compile_order -fileset sources_1

synth_design -top pa_clm_mac -part $part_name

report_utilization -file "$project_dir/pa_clm_utilization.rpt"
report_timing_summary -file "$project_dir/pa_clm_timing.rpt"

report_timing -delay_type max -max_paths 10 \
    -file "$project_dir/pa_clm_critical_paths.rpt"

write_checkpoint -force "$project_dir/pa_clm_synth.dcp"
write_verilog -force "$project_dir/pa_clm_synth_netlist.v"

puts "CONSTRAINED PA-CLM SYNTHESIS COMPLETED"

close_project
