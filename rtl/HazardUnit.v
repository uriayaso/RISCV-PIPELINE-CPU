// =============================================================================
// Module:      HazardUnit.v
// Description: Hazard Detection Unit. Handles stalls for load-use hazards and
//              control-flow data dependencies, and flushes on branch taken.
// =============================================================================

module HazardUnit #(
	parameter RF_ADDRW = 5
)(
	// ID stage inputs
	input wire [RF_ADDRW-1:0] rs1_D, 
	input wire [RF_ADDRW-1:0] rs2_D,
	input wire Br_ctrl,
	input wire jalr_ctrl,
	input wire redirect,
	
	// EX stage inputs
	input wire [RF_ADDRW-1:0] rd_EX,
	input wire RegWrite_EX,
	input wire MemRead_EX,
	
	// MEM stage inputs
	input wire [RF_ADDRW-1:0] rd_MEM,
	input wire MemRead_MEM,
	
	// Outputs
	output reg PC_Write_EN, 
	output reg IF_ID_Write_EN, 
	output reg Ctrl_sel,
	output wire IF_ID_FLUSH
);

// Helper Signals
wire is_cf = Br_ctrl || jalr_ctrl;

// -------------------------------------------------------------------------
// Stall Conditions
// -------------------------------------------------------------------------
// 1. Standard Load-Use Hazard
wire stall_loaduse = (!is_cf &&MemRead_EX && (rd_EX != 0) &&
					 (rd_EX == rs1_D || rd_EX == rs2_D));

// 2. Control-Flow Hazard: Depends on preceding ALU or Load in EX (1 stall)
wire stall_cf_EX = (is_cf && RegWrite_EX && (rd_EX != 0) && 
				   (rd_EX == rs1_D || (rd_EX == rs2_D && Br_ctrl)));

// 3. Control-Flow Hazard: Depends on preceding Load in MEM (1 stall)
wire stall_cf_lw_MEM = (is_cf && MemRead_MEM && (rd_MEM != 0) &&
					   (rd_MEM == rs1_D || (rd_MEM == rs2_D && Br_ctrl)));

wire stall = stall_loaduse || stall_cf_EX || stall_cf_lw_MEM;

// Output Logic
always @(*) begin
	if (stall) begin
		PC_Write_EN    = 1'b0; // HOLD PC
		IF_ID_Write_EN = 1'b0; // HOLD IF/ID Reg
		Ctrl_sel       = 1'b1; // Insert bubble
	end else begin
		PC_Write_EN    = 1'b1;
		IF_ID_Write_EN = 1'b1;
		Ctrl_sel       = 1'b0;
	end
end

// Flush IF/ID register if branch/jump is taken AND we are not currently stalling
assign IF_ID_FLUSH = redirect && !stall;

endmodule
		