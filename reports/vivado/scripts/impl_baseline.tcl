# ==========================================
# BASELINE MAC - FPGA IMPLEMENTATION
# Target: Artix-7 XC7A35T
# Clock: 100 MHz
# ==========================================

set project_dir [file normalize "reports/vivado/baseline_constrained"]

open_checkpoint "$project_dir/baseline_synth.dcp"

opt_design
place_design
phys_opt_design
route_design

report_utilization \
    -file "$project_dir/baseline_impl_utilization.rpt"

report_timing_summary \
    -file "$project_dir/baseline_impl_timing.rpt"

report_timing -delay_type max -max_paths 10 \
    -file "$project_dir/baseline_impl_critical_paths.rpt"

write_checkpoint -force \
    "$project_dir/baseline_implemented.dcp"

write_verilog -force \
    "$project_dir/baseline_implemented_netlist.v"

puts "BASELINE IMPLEMENTATION COMPLETED"
