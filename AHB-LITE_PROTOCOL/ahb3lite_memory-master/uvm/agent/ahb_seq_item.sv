typedef enum bit [2:0] {
  SINGLE = 3'b000,
  INCR   = 3'b001,
  WRAP4  = 3'b010,
  INCR4  = 3'b011,
  WRAP8  = 3'b100,
  INCR8  = 3'b101,
  WRAP16 = 3'b110,
  INCR16 = 3'b111
} hburst_e;

typedef enum bit [1:0] {
  IDLE   = 2'b00,
  BUSY   = 2'b01,
  NONSEQ = 2'b10,
  SEQ    = 2'b11
} htrans_e;

class ahb_seq_item extends uvm_sequence_item;
  `uvm_object_utils(ahb_seq_item)

  // ---- Fields you set (directly, or via randomize() with constraints) ----
  rand bit [31:0] haddr;
  rand bit        hwrite;
  rand bit [2:0]  hsize;      // 0=byte, 1=halfword, 2=word (32b bus)
  rand hburst_e   hburst;
  bit  [2:0]      hprot;
  rand int        incr_len;   // only meaningful when hburst == INCR (undefined length)
  bit  [31:0]     wdata_q[$]; // one entry per beat; auto-filled if left empty on a write

  // ---- Fields the driver fills in as it runs the burst ----
  bit [31:0] addr_q[$];   // per-beat addresses (computed by build_beats)
  htrans_e   trans_q[$];  // NONSEQ for beat 0, SEQ for the rest
  bit [31:0] rdata_q[$];  // captured read data, one entry per beat
  bit        hresp_q[$];  // captured HRESP, one entry per beat (0=OKAY,1=ERROR)
  bit [7:0]		 busy_q[$];

  constraint c_size    { hsize inside {0, 1, 2}; }
  constraint c_incrlen { incr_len inside {[1:16]}; }
  constraint c_align { (haddr & ((32'h1 << hsize) - 1)) == 0; }

  function new(string name = "ahb_seq_item");
    super.new(name);
  endfunction

  // Call once (driver does this automatically) to expand hburst/haddr into the actual per-beat address sequence, including WRAP boundary math.
  function void build_beats();
    int num_beats;
	//$display("BUILD_BEATS ENTRY -- busy_q BEFORE any modification: %p", busy_q);
    addr_q.delete();
    trans_q.delete();

    case (hburst)
      SINGLE : num_beats = 1;
      INCR   : num_beats = incr_len;
      INCR4  : num_beats = 4;
      INCR8  : num_beats = 8;
      INCR16 : num_beats = 16;
      WRAP4  : num_beats = 4;
      WRAP8  : num_beats = 8;
      WRAP16 : num_beats = 16;
      default: num_beats = 1;
    endcase

    if (hburst == WRAP4 || hburst == WRAP16 || hburst == WRAP8)
      gen_wrap_addrs(num_beats);
    else
      gen_incr_addrs(num_beats);

    for (int i = 0; i < num_beats; i++)
      trans_q.push_back(i == 0 ? NONSEQ : SEQ);

    if (hwrite) begin
      while (wdata_q.size() < num_beats) wdata_q.push_back($urandom);
      while (wdata_q.size() > num_beats) void'(wdata_q.pop_back());
	end

	while (busy_q.size() < num_beats) begin
		//$display("busy queue is push back with 0");
		busy_q.push_back(0);
	end
	while (busy_q.size() > num_beats) void'(busy_q.pop_back());
  endfunction

  // Plain INCR / INCR4 / INCR8 / INCR16: address just keeps climbing, no wrap.
  local function void gen_incr_addrs(int num_beats);
    bit [31:0] addr = haddr;
    for (int i = 0; i < num_beats; i++) begin
      addr_q.push_back(addr);
      addr += (1 << hsize);
    end
  endfunction

  // WRAP4 / WRAP8 / WRAP16: address increments within an aligned window of size
  // (num_beats * transfer_size) and wraps back to the window's low edge
  // once it reaches the top. Start address need not be window-aligned.
  local function void gen_wrap_addrs(int num_beats);
    bit [31:0] boundary = num_beats * (1 << hsize); // wrap window size in bytes
    bit [31:0] lower    = haddr - (haddr % boundary);
    bit [31:0] upper    = lower + boundary;
    bit [31:0] addr     = haddr;
    for (int i = 0; i < num_beats; i++) begin
      addr_q.push_back(addr);
      addr += (1 << hsize);
      if (addr >= upper) addr = lower;
    end
  endfunction

  function string convert2string();
    return $sformatf("hwrite=%0b haddr=0x%0h hsize=%0d hburst=%s beats=%0d",
                      hwrite, haddr, hsize, hburst.name(), addr_q.size());
  endfunction
endclass

