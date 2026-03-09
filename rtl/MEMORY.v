// =============================================================================
// Module:      MEMORY.v
// Description: Memory (MEM) stage. Acts as a wrapper for the Data Memory,
//              handling load and store operations.
// =============================================================================

module MEMORY #(
	parameter WIDTH = 32
)(
	// System Signals
	input wire clk,
	
	// Datapath inputs
	input wire [WIDTH-1:0] ALU_res, 
	input wire [WIDTH-1:0] rs2_val,
	
	// Control inputs
	input wire MemRead_ctrl, 
	input wire MemWrite_ctrl,
	
	// Outputs
	output wire [WIDTH-1:0] MemData_out
);

// Module Instantiation
DataMem DM (
	.clk(clk), .MemRead(MemRead_ctrl), .MemWrite(MemWrite_ctrl), .addr(ALU_res), 
	.write_data(rs2_val), .read_data(MemData_out)
	);

endmodule