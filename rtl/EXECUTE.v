// =============================================================================
// Module:      EXECUTE.v
// Description: Execute (EX) stage. Contains the ALU, ALU Control, and operand 
//              routing (MUX for immediate vs. register value).
// =============================================================================

module EXECUTE #(
	parameter WIDTH = 32
)(
	// Datapath inputs
	input wire [WIDTH-1:0] rs1_val,
	input wire [WIDTH-1:0] rs2_val, 
	input wire [WIDTH-1:0] Imm_val,
	
	// Control inputs
	input wire [2:0] funct3,
	input wire sub_Flag,
	input wire  ALUSrc_ctrl,
	input wire [1:0] ALUOp_ctrl,
	
	// ALU outputs
	output wire [WIDTH-1:0] ALU_res
);
// Internal Wires
wire [3:0] ALU_ctrl;

//-------------------------------------------------------------------------------------------------------
// ALU Operand B Selection
// ALUSrc_ctrl: 0 = rs2_val, 1 = Imm_val
//-------------------------------------------------------------------------------------------------------
wire [WIDTH-1:0] ALU_SRC_B = (ALUSrc_ctrl) ? Imm_val : rs2_val;

//-------------------------------------------------------------------------------------------------------	
// Module Instantiations
//-------------------------------------------------------------------------------------------------------
ALUControl ALU_CTL (
	.ALUOp(ALUOp_ctrl), .funct3(funct3), .sub_Flag(sub_Flag), .ALU_ctrl(ALU_ctrl)
	);
//-------------------------------------------------------------------------------------------------------
// ALU
ALU ALU_U(
	.A(rs1_val), .B(ALU_SRC_B), .ALU_Ctrl(ALU_ctrl), .res(ALU_res)
	);
//-------------------------------------------------------------------------------------------------------

endmodule