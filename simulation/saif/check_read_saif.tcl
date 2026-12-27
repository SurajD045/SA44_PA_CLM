puts "===== READ_SAIF OPTIONS ====="
catch {read_saif -help} result
puts $result

puts "===== READ_SAIF SYNTAX ====="
catch {report_property [get_commands read_saif]} result
puts $result

exit
