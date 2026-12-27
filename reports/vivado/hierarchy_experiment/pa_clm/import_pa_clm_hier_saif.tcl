open_checkpoint reports/vivado/hierarchy_experiment/pa_clm/pa_clm_hier_implemented.dcp

read_saif \
    -strip_path {tb_saif_mac/PROPOSED.dut} \
    -out_file reports/vivado/hierarchy_experiment/pa_clm/pa_clm_hier_saif_unmatched.rpt \
    simulation/saif/pa_clm/pa_clm_50_normalized.saif

puts "===== PA-CLM HIERARCHY SWITCHING ACTIVITY ====="
report_switching_activity [get_nets -hierarchical *] \
    -file reports/vivado/hierarchy_experiment/pa_clm/pa_clm_hier_switching_activity.rpt

puts "===== PA-CLM HIERARCHY POWER ====="
report_power \
    -file reports/vivado/hierarchy_experiment/pa_clm/pa_clm_hier_power_saif_50.rpt

exit
