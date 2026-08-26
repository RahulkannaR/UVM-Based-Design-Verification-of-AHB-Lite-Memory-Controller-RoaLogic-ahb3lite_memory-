
        vsim -c -voptargs="+acc" \
        -sv_lib C:/questasim64_10.7c/uvm-1.2/win64/uvm_dpi \
        work.tb -sv_seed 1 \
        +UVM_VERBOSITY=UVM_LOW \
        +UVM_TESTNAME=ahb_wrap16_test \
        -do "coverage save -onexit D:/my_projects/AHB-LITE_PROTOCOL/coverage_runs/wrap16_test.ucdb; run -all; quit"
    