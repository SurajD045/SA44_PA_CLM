open_checkpoint reports/vivado/baseline_constrained/baseline_implemented.dcp

read_saif \
    -strip_path tb_saif_mac \
    -out_file reports/vivado/baseline_constrained/baseline_saif_unmatched.rpt \
    simulation/saif/baseline/baseline_50.saif

puts "===== MATCHED DESIGN ACTIVITY ====="
report_switching_activity [get_nets -hierarchical *] \
    -file reports/vivado/baseline_constrained/baseline_switching_activity.rpt

puts "===== POWER REPORT ====="
report_power \
    -file reports/vivado/baseline_constrained/baseline_power_saif_50.rpt

exit
