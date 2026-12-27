open_checkpoint reports/vivado/pa_clm_constrained/pa_clm_implemented.dcp

puts "===== IMPORTING PA-CLM SAIF ====="

read_saif \
    -strip_path tb_saif_mac \
    -out_file reports/vivado/pa_clm_constrained/pa_clm_saif_unmatched.rpt \
    -verbose \
    simulation/saif/pa_clm/pa_clm_50_normalized.saif

puts "===== SWITCHING ACTIVITY ====="

report_switching_activity [get_nets -hierarchical *] \
    -file reports/vivado/pa_clm_constrained/pa_clm_switching_activity.rpt

puts "===== POWER REPORT ====="

report_power \
    -file reports/vivado/pa_clm_constrained/pa_clm_power_saif_50.rpt

exit
