# ==========================================
# BASELINE MAC - HIERARCHY EXPERIMENT
# Target: Artix-7 XC7A35T
# ==========================================

set project_dir [file normalize "reports/vivado/hierarchy_experiment/baseline"]

open_checkpoint "$project_dir/baseline_hier_synth.dcp"

opt_design
place_design
phys_opt_design
route_design

report_utilization \
    -file "$project_dir/baseline_hier_impl_utilization.rpt"

report_timing_summary \
    -file "$project_dir/baseline_hier_impl_timing.rpt"

report_timing -delay_type max -max_paths 10 \
    -file "$project_dir/baseline_hier_impl_critical_paths.rpt"

write_checkpoint -force \
    "$project_dir/baseline_hier_implemented.dcp"

write_verilog -force \
    "$project_dir/baseline_hier_implemented_netlist.v"

puts "BASELINE HIERARCHY EXPERIMENT IMPLEMENTATION COMPLETED"
