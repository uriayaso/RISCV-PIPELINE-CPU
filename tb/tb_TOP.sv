// =============================================================================
// Module:      tb_TOP.sv
// Description: Self-checking testbench for the RISC-V 5-stage pipeline core.
//              It monitors the Writeback (WB) stage for retired instructions,
//              tracks pipeline stalls, detects the END program signature 
//              (jal x0, END), and validates the final architectural state 
//              (Registers and Memory) against expected values.
// =============================================================================

`timescale 1ns/1ps

module tb_TOP;

  // --- Signals ---
  logic clk;
  logic rst; // Active-low reset

  // --- Device Under Test (DUT) ---
  TOP dut (
      .clk(clk), 
      .rst(rst)
  );

  // --- Clock Generation ---
  initial clk = 0;
  always #5 clk = ~clk;

  // --- Shadow State & Counters ---
  // Shadow regfile (architectural state captured from WB stage)
  logic [31:0] shadow_rf [0:31];

  integer i;
  integer stall_cnt;
  integer drain_cnt;
  bit     done_seen;

  // =========================================================================
  // Initialization & Timeout Watchdog
  // =========================================================================
  initial begin
    // Initialize shadow register file
    for (i = 0; i < 32; i++) shadow_rf[i] = 32'h0;
    
    stall_cnt = 0;
    done_seen = 0;
    drain_cnt = 0;

    // Apply Reset
    rst = 1'b0;
    repeat (4) @(posedge clk);
    rst = 1'b1;

    // Timeout watchdog (large enough for the program + pipeline drain)
    // Increased to 5000 cycles to allow for the longer 20-item algorithm
    repeat (5000) @(posedge clk);
    $display("** FAIL ** TIMEOUT: END instruction (0x0000006f) was not observed in WB stage.");
    $stop;
  end

  // =========================================================================
  // Monitor: Stalls, WB Retirement, END Detection, and Pipeline Drain
  // =========================================================================
  always @(posedge clk) begin
    if (rst) begin
      // Count pipeline stalls: whenever PC_Write_EN is 0
      if (dut.PC_Write_EN === 1'b0) begin
        stall_cnt++;
      end

      // WB stage trace & Shadow RF update
      if (dut.RegWrite_ctrl_WB) begin
        // Fail immediately if 'X' (unknown) propagates to WB Data
        if (^dut.WB_Data === 1'bX) begin
          $display("** FAIL ** 'X' detected in WB_Data at T=%0t PC_WB=0x%08x instr=0x%08x rd=%0d",
                   $time, dut.PC_curr_WB, dut.instruction_WB, dut.rd_WB);
          $stop;
        end

        // Update shadow register file (ignoring writes to x0)
        if (dut.rd_WB != 0) begin
          shadow_rf[dut.rd_WB] <= dut.WB_Data;
        end

        $display("[WB] T=%0t PC_WB=0x%08x instr=0x%08x rd=x%0d data=0x%08x  (stall_cnt=%0d)",
                 $time, dut.PC_curr_WB, dut.instruction_WB, dut.rd_WB, dut.WB_Data, stall_cnt);
      end

      // Detect END program signature: jal x0, END (encodes to 0x0000006f)
      if (!done_seen && (dut.instruction_WB === 32'h0000006f)) begin
        done_seen = 1;
        drain_cnt = 0;
        $display("[DONE] Reached END at T=%0t (PC_WB=0x%08x). Draining pipeline...",
                 $time, dut.PC_curr_WB);
      end

      // Drain pipeline for a few cycles before finalizing checks
      if (done_seen) begin
        drain_cnt++;
        if (drain_cnt == 8) begin
          finalize_checks();
          $finish;
        end
      end
    end
  end

  // =========================================================================
  // Validation Helpers
  // =========================================================================
  task automatic check_reg(input int r, input logic [31:0] exp);
    if (shadow_rf[r] !== exp) begin
      $display("** FAIL ** x%0d expected=0x%08x got=0x%08x", r, exp, shadow_rf[r]);
      $stop;
    end else begin
      $display("[OK] x%0d = 0x%08x", r, exp);
    end
  endtask

  task automatic check_mem_word(input int word_idx, input logic [31:0] exp);
    // Assuming DataMem is modeled as an array of 32-bit words: mem[word_idx]
    if (dut.MEM.DM.mem[word_idx] !== exp) begin
      $display("** FAIL ** DM.mem[%0d] expected=0x%08x got=0x%08x",
               word_idx, exp, dut.MEM.DM.mem[word_idx]);
      $stop;
    end else begin
      $display("[OK] DM.mem[%0d] = 0x%08x", word_idx, exp, dut.MEM.DM.mem[word_idx]);
    end
  endtask

  // =========================================================================
  // Final Verification Checks
  // =========================================================================
  task automatic finalize_checks;
    $display("--------------------------------------------------");
    $display("Final Verification Checks (20-Item Fibonacci + Sum + Odd Counter)");
    $display("Total Pipeline Stalls: %0d", stall_cnt);
    $display("--------------------------------------------------");

    // --- Core Registers Check ---
    check_reg(0,  32'h00000000); // Hardwired zero
    check_reg(1,  32'h00000078); // Address from JAL (Return Address inside loop)
    check_reg(2,  32'h00000000); // Counters should end at 0
    check_reg(3,  32'h00000A18); // Last 'a' = Fib[18] = 2584 (0xA18)
    check_reg(4,  32'h00001055); // Last 'b' = Fib[19] = 4181 (0x1055)
    check_reg(5,  32'h00001055); // Last 'c' = Fib[19] = 4181 (0x1055)
    
    // --- PHASE 2 TEST: Array Summation ---
    // Sum of first 20 Fib numbers (0 to 4181) = 10,945
    check_reg(6,  32'h00002AC1); // 10,945 is exactly 0x2AC1 in Hex!
    check_reg(7,  32'h00001055); // Last loaded value = 4181
    
    // --- PHASE 3 TEST: Bitwise & Branching ---
    // Count of Odd Numbers in first 20 Fib numbers is exactly 13
    check_reg(8,  32'h0000000D); // Odd Counter = 13 (0x0D)
    
    check_reg(9,  32'h00000050); // Address pointer ended at 80 (0x50)
    check_reg(10, 32'h00000001); // Last ANDI result (4181 is odd, so 1)

    // --- Data Memory Check (All 20 Fibonacci Numbers) ---
    check_mem_word(0,  32'd0);    // Fib[0]
    check_mem_word(1,  32'd1);    // Fib[1]
    check_mem_word(2,  32'd1);    // Fib[2]
    check_mem_word(3,  32'd2);    // Fib[3]
    check_mem_word(4,  32'd3);    // Fib[4]
    check_mem_word(5,  32'd5);    // Fib[5]
    check_mem_word(6,  32'd8);    // Fib[6]
    check_mem_word(7,  32'd13);   // Fib[7]
    check_mem_word(8,  32'd21);   // Fib[8]
    check_mem_word(9,  32'd34);   // Fib[9]
    check_mem_word(10, 32'd55);   // Fib[10]
    check_mem_word(11, 32'd89);   // Fib[11]
    check_mem_word(12, 32'd144);  // Fib[12]
    check_mem_word(13, 32'd233);  // Fib[13]
    check_mem_word(14, 32'd377);  // Fib[14]
    check_mem_word(15, 32'd610);  // Fib[15]
    check_mem_word(16, 32'd987);  // Fib[16]
    check_mem_word(17, 32'd1597); // Fib[17]
    check_mem_word(18, 32'd2584); // Fib[18]
    check_mem_word(19, 32'd4181); // Fib[19]

    $display("[PASS] THE ULTIMATE TEST: Core executed branches, function calls, bitwise ops, and handled all hazards perfectly!");
    $display("--------------------------------------------------");
  endtask

endmodule