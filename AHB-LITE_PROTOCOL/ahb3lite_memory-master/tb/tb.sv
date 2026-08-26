`timescale 1ns/1ps

import uvm_pkg::*;
`include "uvm_macros.svh"

`include "ahb3lite_memory-master/uvm/configuration/ahb_agent_config.sv"
`include "ahb3lite_memory-master/uvm/agent/ahb_seq_item.sv"
`include "ahb3lite_memory-master/uvm/agent/ahb_sequencer.sv"
`include "ahb3lite_memory-master/uvm/agent/ahb_driver.sv"
`include "ahb3lite_memory-master/uvm/agent/ahb_monitor.sv"
`include "ahb3lite_memory-master/uvm/agent/ahb_agent.sv"
`include "ahb3lite_memory-master/uvm/env/ahb_scoreboard.sv"
`include "ahb3lite_memory-master/uvm/env/ahb_coverage.sv"
`include "ahb3lite_memory-master/uvm/env/ahb_env.sv"
`include "ahb3lite_memory-master/uvm/tests/ahb_base_test.sv"
`include "ahb3lite_memory-master/uvm/seq/ahb_base_seq.sv"
`include "ahb3lite_memory-master/uvm/seq/ahb_single_seq.sv"
//`include "ahb3lite_memory-master/uvm/tests/ahb_burst_test.sv"
`include "ahb3lite_memory-master/uvm/tests/ahb_single_wr_test.sv"

`include "ahb3lite_memory-master/uvm/seq/ahb_incr_seq.sv"
`include "ahb3lite_memory-master/uvm/tests/ahb_incr_test.sv"

`include "ahb3lite_memory-master/uvm/seq/ahb_short_incr_seq.sv"
`include "ahb3lite_memory-master/uvm/tests/ahb_short_incr_test.sv"

`include "ahb3lite_memory-master/uvm/seq/ahb_medium_incr_seq.sv"
`include "ahb3lite_memory-master/uvm/tests/ahb_medium_incr_test.sv"

`include "ahb3lite_memory-master/uvm/seq/ahb_long_incr_seq.sv"
`include "ahb3lite_memory-master/uvm/tests/ahb_long_incr_test.sv"

`include "ahb3lite_memory-master/uvm/seq/ahb_wrap4_seq.sv"
`include "ahb3lite_memory-master/uvm/tests/ahb_wrap4_test.sv"

`include "ahb3lite_memory-master/uvm/seq/ahb_incr4_seq.sv"
`include "ahb3lite_memory-master/uvm/tests/ahb_incr4_test.sv"

`include "ahb3lite_memory-master/uvm/seq/ahb_wrap8_seq.sv"
`include "ahb3lite_memory-master/uvm/tests/ahb_wrap8_test.sv"

`include "ahb3lite_memory-master/uvm/seq/ahb_incr8_seq.sv"
`include "ahb3lite_memory-master/uvm/tests/ahb_incr8_test.sv"

`include "ahb3lite_memory-master/uvm/seq/ahb_wrap16_seq.sv"
`include "ahb3lite_memory-master/uvm/tests/ahb_wrap16_test.sv"

`include "ahb3lite_memory-master/uvm/seq/ahb_incr16_seq.sv"
`include "ahb3lite_memory-master/uvm/tests/ahb_incr16_test.sv"

`include "ahb3lite_memory-master/uvm/seq/ahb_cross_boundary_seq.sv"
`include "ahb3lite_memory-master/uvm/tests/ahb_cross_boundary_test.sv"

`include "ahb3lite_memory-master/uvm/seq/ahb_raw_hazard_seq.sv"
`include "ahb3lite_memory-master/uvm/tests/ahb_raw_hazard_test.sv"

`include "ahb3lite_memory-master/uvm/seq/ahb_back_to_back_seq.sv"
`include "ahb3lite_memory-master/uvm/tests/ahb_back_to_back_test.sv"

`include "ahb3lite_memory-master/uvm/seq/ahb_busy_seq.sv"
`include "ahb3lite_memory-master/uvm/tests/ahb_busy_test.sv"

`include "ahb3lite_memory-master/uvm/seq/ahb_boundary_seq.sv"
`include "ahb3lite_memory-master/uvm/tests/ahb_boundary_test.sv"

`include "ahb3lite_memory-master/uvm/seq/ahb_reset_seq.sv"
`include "ahb3lite_memory-master/uvm/tests/ahb_reset_test.sv"

`include "ahb3lite_memory-master/uvm/seq/ahb_hresp_check_seq.sv"
`include "ahb3lite_memory-master/uvm/tests/ahb_hresp_check_test.sv"

`include "ahb3lite_memory-master/uvm/seq/ahb_wrap16_align_seq.sv"
`include "ahb3lite_memory-master/uvm/tests/ahb_wrap16_align_test.sv"

`include "ahb3lite_memory-master/uvm/seq/ahb_incr_short_seq.sv"
`include "ahb3lite_memory-master/uvm/tests/ahb_incr_short_test.sv"

`include "ahb3lite_memory-master/uvm/seq/ahb_reset_read_seq.sv"
`include "ahb3lite_memory-master/uvm/tests/ahb_reset_read_test.sv"

`include "ahb3lite_memory-master/uvm/seq/ahb_random_regression_seq.sv"
`include "ahb3lite_memory-master/uvm/tests/ahb_random_regression_test.sv"

`include "ahb3lite_memory-master/uvm/seq/ahb_unaligned_word_seq.sv"
`include "ahb3lite_memory-master/uvm/tests/ahb_unaligned_word_test.sv"

module tb;

  // 1. Parameters
  parameter HADDR_SIZE = 32;
  parameter HDATA_SIZE = 32;
  parameter MEM_DEPTH  = 1024;

  // 2. AHB-Lite Bus Signals
  logic                  HCLK;
  
  // In a single-slave setup, tie HREADYOUT back to HREADY
  assign ahb_vif.HREADY = ahb_vif.HREADYOUT;

  // 3. DUT Instantiation
  ahb3lite_sram1rw #(
    .HADDR_SIZE(HADDR_SIZE),
    .HDATA_SIZE(HDATA_SIZE),
    .MEM_DEPTH(MEM_DEPTH)
  ) dut (
    .HRESETn   (ahb_vif.HRESETn),
    .HCLK      (HCLK),
    .HSEL      (ahb_vif.HSEL),
    .HTRANS    (ahb_vif.HTRANS),
    .HADDR     (ahb_vif.HADDR),
    .HWDATA    (ahb_vif.HWDATA),
    .HRDATA    (ahb_vif.HRDATA),
    .HWRITE    (ahb_vif.HWRITE),
    .HSIZE     (ahb_vif.HSIZE),
    .HBURST    (ahb_vif.HBURST),
    .HPROT     (ahb_vif.HPROT),
    .HREADYOUT (ahb_vif.HREADYOUT),
    .HREADY    (ahb_vif.HREADY),
    .HRESP     (ahb_vif.HRESP)
  );


  ahb_if #(
        .HADDR_SIZE(HADDR_SIZE),
        .HDATA_SIZE(HDATA_SIZE)
    ) ahb_vif (
        .HCLK(HCLK)
    );


  // 4. Clock Generation (100 MHz)
  initial begin
    HCLK = 0;
    forever #5 HCLK = ~HCLK;
  end

  /* 5. Basic Master Tasks (Address Phase -> Data Phase)
  task ahb_write_single(input [31:0] addr, input [31:0] data, input [2:0] size);
    begin
      // --- Address Phase ---
      @(posedge HCLK);
      while (!HREADY) @(posedge HCLK); // Wait if bus is stalled
      HSEL   <= 1'b1;
      HTRANS <= 2'b10;                 // NONSEQ (Start of transfer)
      HWRITE <= 1'b1;                  // Write operation
      HADDR  <= addr;
      HSIZE  <= size;
      HBURST <= 3'b000;                // SINGLE burst
      HPROT  <= 4'b0011;

      // --- Data Phase ---
      @(posedge HCLK);
      while (!HREADY) @(posedge HCLK); // Wait for slave ready
      HWDATA <= data;
      
      // Return bus to IDLE in the next address phase
      HSEL   <= 1'b0;
      HTRANS <= 2'b00;                 // IDLE
    end
  endtask

  task ahb_read_single(input [31:0] addr, output [31:0] data, input [2:0] size);
    begin
      // --- Address Phase ---
      @(posedge HCLK);
      while (!HREADY) @(posedge HCLK);
      HSEL   <= 1'b1;
      HTRANS <= 2'b10;                 // NONSEQ
      HWRITE <= 1'b0;                  // Read operation
      HADDR  <= addr;
      HSIZE  <= size;
      HBURST <= 3'b000;                // SINGLE burst
      HPROT  <= 4'b0011;

      // --- Data Phase ---
      @(posedge HCLK);
      while (!HREADY) @(posedge HCLK);
      
      // Return bus to IDLE
      HSEL   <= 1'b0;
      HTRANS <= 2'b00;                 // IDLE
      
      // Read data is valid at the end of the data phase
      @(posedge HCLK);
      while (!HREADY) @(posedge HCLK);
      data = HRDATA;
    end
  endtask

  // 6. Test Sequence Execution
  logic [31:0] read_val;

  initial begin
    // Initialize defaults
    HRESETn = 0;
    HSEL    = 0;
    HTRANS  = 2'b00;
    HBURST  = 3'b000;
    HWRITE  = 0;
    HSIZE   = 3'b010; // 32-bit word
    HPROT   = 4'b0011;
    HADDR   = 0;
    HWDATA  = 0;

    // Apply Reset
    #20 HRESETn = 1;
    #10;

    $display("--- Starting Basic AHB-Lite Single Write/Read Test ---");
    
    // Write 0xDEADBEEF to address 0x0000_0004
    ahb_write_single(32'h0000_0004, 32'hDEADBEEF, 3'b010);
    
    // Read back from address 0x0000_0004
    ahb_read_single(32'h0000_0004, read_val, 3'b010);
    
    $display("Read Data from 0x0000_0004: 0x%0h", read_val);
    if (read_val === 32'hDEADBEEF)
      $display("SUCCESS: Data match!");
    else
      $display("ERROR: Data mismatch!");

    #50 $finish;
  end*/

  // 6. Reset logic
  initial begin
        ahb_vif.HRESETn = 0; 
		#100; 
		ahb_vif.HRESETn = 1; 
  end

  initial begin
    // Set the interface in config_db for the TEST to pick up
    uvm_config_db #(virtual ahb_if)::set(null, "uvm_test_top", "ahb_vif", ahb_vif);
    
    run_test("ahb_base_test");
  end


endmodule
