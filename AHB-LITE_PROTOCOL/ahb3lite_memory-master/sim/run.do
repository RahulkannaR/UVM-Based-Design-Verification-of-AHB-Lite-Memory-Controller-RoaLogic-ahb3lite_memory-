# ============================================================================
# UVM Compilation and Execution Script for I2C Master
# ============================================================================

# //1. Clean the environment (Delete old compiled libraries)
if {[file exists work]} {
    vdel -lib work -all
}

# //2. Create a fresh work library
vlib work

# //3. UVM 1.2 folder
vlog -sv -cover bcst +incdir+D:/uvm-1.2/src D:/uvm-1.2/src/uvm_pkg.sv

# //4. Compile the RTL (Hardware Design)
# //Assuming you are running this from the sim/ directory

vlog ahb3lite_pkg-master/rtl/verilog/ahb3lite_pkg.sv
vlog -work work ahb3lite_memory-master/rtl/verilog/ahb3lite_sram1rw.sv

# //5. Compile the Interface (Must compile before UVM classes)
vlog -work work ahb3lite_memory-master/tb/ahb_if.sv

# 6. Compile the UVM Environment (The Top Level)
# Notice the +incdir+ flags! This tells Questa to look inside these specific 
# folders to find the files we `included inside tb_top.sv
vlog -work work \
	+incdir+D:/uvm-1.2/src \
	+incdir+ahb3lite_memory-master/uvm/configuration \
   +incdir+ahb3lite_memory-master/uvm/agent \
   +incdir+ahb3lite_memory-master/uvm/env \
    +incdir+ahb3lite_memory-master/uvm/seq \
   +incdir+ahb3lite_memory-master/uvm/tests \
   ahb3lite_memory-master/tb/tb.sv

# //7. Load the Simulation
# //+acc ensures our signals aren't optimized away so we can see them in waveforms
# //+UVM_TESTNAME tells the UVM factory exactly which test to run!
vsim -voptargs="+acc" \
     -sv_lib C:/questasim64_10.7c/uvm-1.2/win64/uvm_dpi \
     work.tb -sv_seed 3 \
	 +UVM_VERBOSITY=UVM_HIGH \
     +UVM_TESTNAME=ahb_reset_read_test \
	 -do "coverage save -onexit reset_read_test.ucdb;"

# //8. Add Waveforms
# //We want to see the physical interface, the master internal state, and AXI ports
add wave -position insertpoint sim:/tb/ahb_vif/*
add wave -position insertpoint sim:/tb/dut/*
#//add wave -position insertpoint sim:/tb_top/master_1/*
#//add wave -position insertpoint sim:/tb_top/master_dut/cmd_fifo_empty
#//add wave -position insertpoint sim:/tb_top/master_dut/data_fifo_empty

# //Format the waves to be easily readable
configure wave -namecolwidth 250
configure wave -valuecolwidth 100
configure wave -justifyvalue left
configure wave -signalnamewidth 1
configure wave -timelineunits ns

#// 9. Run the Simulation completely
run -all

#// 10. Generate and print the Functional Coverage Report to the transcript
coverage report -detail -cvg

#vcover merge merged_final.ucdb single_wr_test.ucdb incr_test.ucdb short_incr_test.ucdb medium_incr_test.ucdb long_incr_test.ucdb incr4_test.ucdb incr8_test.ucdb incr16_test.ucdb wrap4_test.ucdb wrap8_test.ucdb wrap16_test.ucdb cross_boundary_test.ucdb raw_hazard_test.ucdb back_to_back_test.ucdb busy_test.ucdb boundary_test.ucdb reset_test.ucdb hresp_check_test.ucdb wrap16_align_test.ucdb incr_short_test.ucdb reset_read_test.ucdb random_regression_seed1.ucdb random_regression_seed2.ucdb unaligned_word_test.ucdb

#vcover report -html merged_final.ucdb -output coverage_html_report -verbose

#vcover report -html -htmldir coverage_html_report merged_final.ucdb -verbose

#vcover report -html -htmldir coverage_html_report -verbose merged_final.ucdb
