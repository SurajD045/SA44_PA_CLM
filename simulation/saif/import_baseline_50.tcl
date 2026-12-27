open_checkpoint reports/vivado/baseline_constrained/baseline_implemented.dcp

puts "===== IMPORTING BASELINE SAIF ====="

read_saif \
    -strip_path tb_saif_mac \
    -out_file reports/vivado/baseline_constrained/baseline_saif_unmatched.rpt \
    -verbose \
    simulation/saif/baseline/baseline_50.saif

puts "===== SWITCHING ACTIVITY REPORT ====="
report_switching_activity

puts "===== POWER REPORT ====="
report_power \
    -file reports/vivado/baseline_constrained/baseline_power_saif_50.rpt

exit
