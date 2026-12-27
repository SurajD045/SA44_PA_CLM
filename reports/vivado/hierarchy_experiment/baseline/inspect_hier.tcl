open_checkpoint reports/vivado/hierarchy_experiment/baseline/baseline_hier_implemented.dcp

puts "===== DESIGN TOP ====="
puts [current_design]

puts "===== RELEVANT HIERARCHICAL CELLS ====="
foreach c [get_cells -hierarchical *] {
    if {[string match "*multiplier*" $c] ||
        [string match "*core*" $c] ||
        [string match "*baseline*" $c]} {
        puts $c
    }
}

exit
