open_checkpoint reports/vivado/hierarchy_experiment/baseline/baseline_hier_implemented.dcp

read_saif \
    -strip_path {tb_saif_mac/BASELINE.dut} \
    -out_file reports/vivado/hierarchy_experiment/baseline/baseline_hier_saif_unmatched.rpt \
    simulation/saif/baseline/baseline_50.saif

puts "===== BASELINE HIERARCHY SWITCHING ACTIVITY ====="
report_switching_activity [get_nets -hierarchical *] \
    -file reports/vivado/hierarchy_experiment/baseline/baseline_hier_switching_activity.rpt

puts "===== BASELINE HIERARCHY POWER ====="
report_power \
    -file reports/vivado/hierarchy_experiment/baseline/baseline_hier_power_saif_50.rpt

exit
