# Asynchronous FIFO timing constraints

# Clock definitions
create_clock -name wr_clk -period 10.0 [get_ports wr_clk]
create_clock -name rd_clk -period 14.0 [get_ports rd_clk]

# Declare asynchronous clock domains
set_clock_groups -asynchronous \
    -group [get_clocks wr_clk] \
    -group [get_clocks rd_clk]

# Clock uncertainty
set_clock_uncertainty 0.1 [get_clocks {wr_clk rd_clk}]

# Input delays
set_input_delay 1.0 -clock wr_clk [get_ports {wr_en data_in[*]}]
set_input_delay 1.0 -clock rd_clk [get_ports rd_en]

# Output delays
set_output_delay 1.0 -clock rd_clk [get_ports {data_out[*] empty}]
set_output_delay 1.0 -clock wr_clk [get_ports full]

# Asynchronous reset
set_false_path -from [get_ports rst_n]
