interface ahb_if #(
  parameter HADDR_SIZE = 32,
  parameter HDATA_SIZE = 32
) (
  input logic HCLK
);

  // Master -> Slave Signals
  logic                  HRESETn;
  logic                  HSEL;
  logic [1:0]            HTRANS;
  logic [2:0]            HBURST;
  logic                  HWRITE;
  logic [2:0]            HSIZE;
  logic [3:0]            HPROT;
  logic [HADDR_SIZE-1:0] HADDR;
  logic [HDATA_SIZE-1:0] HWDATA;
  logic                  HREADY;    // Transfer ready input (from interconnect or slave)
  
  // Slave -> Master Signals
  logic [HDATA_SIZE-1:0] HRDATA;
  logic                  HREADYOUT; // Transfer ready output (from slave)
  logic                  HRESP;     // 0 = OKAY, 1 = ERROR

  // Modport for a Master (Driver)
  modport master (
    input  HCLK, HRESETn, HRDATA, HREADYOUT, HRESP, HREADY,
    output HSEL, HTRANS, HBURST, HWRITE, HSIZE, HPROT, HADDR, HWDATA
  );

  // Modport for a Slave (DUT)
  modport slave (
    input  HCLK, HRESETn, HSEL, HTRANS, HBURST, HWRITE, HSIZE, HPROT, HADDR, HWDATA, HREADY,
    output HRDATA, HREADYOUT, HRESP
  );

  // Modport for a Passive Monitor
  modport monitor (
    input HCLK, HRESETn, HSEL, HTRANS, HBURST, HWRITE, HSIZE, HPROT, HADDR, HWDATA, HREADY, HRDATA, HREADYOUT, HRESP
  );

  task automatic assert_reset_pulse(input int low_cycles = 2);
	  	@(posedge HCLK);
        HRESETn <= 1'b0;
        repeat(low_cycles) @(posedge HCLK);
        HRESETn <= 1'b1;
    endtask

endinterface : ahb_if
