package ahb3lite_pkg;

  // --------------------------------------------------------
  // HSIZE (Transfer Size) Definitions
  // --------------------------------------------------------
  parameter HSIZE_SIZE = 3;

  parameter [HSIZE_SIZE-1:0] HSIZE_BYTE  = 3'b000; // 8-bit
  parameter [HSIZE_SIZE-1:0] HSIZE_HWORD = 3'b001; // 16-bit
  parameter [HSIZE_SIZE-1:0] HSIZE_WORD  = 3'b010; // 32-bit
  parameter [HSIZE_SIZE-1:0] HSIZE_DWORD = 3'b011; // 64-bit
  parameter [HSIZE_SIZE-1:0] HSIZE_B128  = 3'b100; // 128-bit
  parameter [HSIZE_SIZE-1:0] HSIZE_B256  = 3'b101; // 256-bit
  parameter [HSIZE_SIZE-1:0] HSIZE_B512  = 3'b110; // 512-bit
  parameter [HSIZE_SIZE-1:0] HSIZE_B1024 = 3'b111; // 1024-bit

  // --------------------------------------------------------
  // HBURST (Burst Type) Definitions
  // --------------------------------------------------------
  parameter HBURST_SIZE = 3;

  parameter [HBURST_SIZE-1:0] HBURST_SINGLE = 3'b000;
  parameter [HBURST_SIZE-1:0] HBURST_INCR   = 3'b001;
  parameter [HBURST_SIZE-1:0] HBURST_WRAP4  = 3'b010;
  parameter [HBURST_SIZE-1:0] HBURST_INCR4  = 3'b011;
  parameter [HBURST_SIZE-1:0] HBURST_WRAP8  = 3'b100;
  parameter [HBURST_SIZE-1:0] HBURST_INCR8  = 3'b101;
  parameter [HBURST_SIZE-1:0] HBURST_WRAP16 = 3'b110;
  parameter [HBURST_SIZE-1:0] HBURST_INCR16 = 3'b111;

  // --------------------------------------------------------
  // HTRANS (Transfer Type) Definitions
  // --------------------------------------------------------
  parameter HTRANS_SIZE = 2;

  parameter [HTRANS_SIZE-1:0] HTRANS_IDLE   = 2'b00;
  parameter [HTRANS_SIZE-1:0] HTRANS_BUSY   = 2'b01;
  parameter [HTRANS_SIZE-1:0] HTRANS_NONSEQ = 2'b10;
  parameter [HTRANS_SIZE-1:0] HTRANS_SEQ    = 2'b11;

  // --------------------------------------------------------
  // HRESP (Transfer Response) Definitions
  // --------------------------------------------------------
  parameter HRESP_SIZE = 1; // AHB-Lite uses 1 bit for response (0=OKAY, 1=ERROR)

  parameter [HRESP_SIZE-1:0] HRESP_OKAY  = 1'b0;
  parameter [HRESP_SIZE-1:0] HRESP_ERROR = 1'b1;

endpackage
