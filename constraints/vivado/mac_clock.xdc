# Common clock constraint for baseline MAC and PA-CLM MAC
# Evaluation target: 100 MHz

create_clock -name sys_clk -period 10.000 [get_ports clk]
