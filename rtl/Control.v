// =============================================================================
// Module:      Control.v
// Description: Main Control Unit. Decodes the 7-bit opcode to generate 
//              control signals for all pipeline stages.
// =============================================================================

module Control (
	input wire [6:0] opcode,
	output reg RegWrite_ctrl, 
	output reg MemRead_ctrl, 
	output reg MemWrite_ctrl, 
	output reg Br_ctrl, 
	output reg Jal_ctrl, 
	output reg Jalr_ctrl, 
	output reg LUI_ctrl, 
	output reg ALUSrc_ctrl,
	output reg [1:0] MemtoReg_ctrl, 
	output reg [1:0] ALUOp_ctrl,
	output reg [2:0] ImmSel_ctrl
);

// --- Opcode Definitions ---
localparam OP_RTYPE  = 7'b0110011;
localparam OP_ITYPE  = 7'b0010011;
localparam OP_LW     = 7'b0000011;
localparam OP_SW     = 7'b0100011;
localparam OP_BRANCH = 7'b1100011;
localparam OP_LUI    = 7'b0110111;
localparam OP_JAL    = 7'b1101111;
localparam OP_JALR   = 7'b1100111;
	   
// --- Control Logic ---
always @(*) begin
	// Default Assignments
	RegWrite_ctrl = 1'b0;
	MemRead_ctrl  = 1'b0;
	MemWrite_ctrl = 1'b0;
	Br_ctrl       = 1'b0;
	Jal_ctrl      = 1'b0;
	Jalr_ctrl     = 1'b0;
	LUI_ctrl      = 1'b0;
	ALUSrc_ctrl   = 1'b0;
	ImmSel_ctrl   = 3'b000;
	MemtoReg_ctrl = 2'b00;
	ALUOp_ctrl    = 2'b00;
	// 2. Opcode Decode
     case(opcode)
		OP_RTYPE: begin
			RegWrite_ctrl = 1'b1;
			ALUOp_ctrl    = 2'b10;
		end

		OP_ITYPE: begin
			RegWrite_ctrl = 1'b1;
			ALUSrc_ctrl   = 1'b1;
			ImmSel_ctrl   = 3'b001;
		end

		OP_LW: begin
			RegWrite_ctrl = 1'b1;
			MemRead_ctrl  = 1'b1;
			ALUSrc_ctrl   = 1'b1;
			ImmSel_ctrl   = 3'b001;
			MemtoReg_ctrl = 2'b01;
		end

		OP_SW: begin
			MemWrite_ctrl = 1'b1;
			ALUSrc_ctrl   = 1'b1;
			ImmSel_ctrl   = 3'b010;
		end     

		OP_BRANCH: begin
			Br_ctrl       = 1'b1;
			ImmSel_ctrl   = 3'b011;
			ALUOp_ctrl    = 2'b01;
		end     

		OP_LUI: begin
			RegWrite_ctrl = 1'b1;
			LUI_ctrl      = 1'b1;
			ALUSrc_ctrl   = 1'b1;
			ImmSel_ctrl   = 3'b100;
			ALUOp_ctrl    = 2'b11;
		end     

		OP_JAL: begin
			RegWrite_ctrl = 1'b1;
			Jal_ctrl      = 1'b1;
			ALUSrc_ctrl   = 1'b1;
			ImmSel_ctrl   = 3'b101;
			MemtoReg_ctrl = 2'b10;
		end     

		OP_JALR: begin
			RegWrite_ctrl = 1'b1;
			Jalr_ctrl     = 1'b1;
			ALUSrc_ctrl   = 1'b1;
			ImmSel_ctrl   = 3'b001;
			MemtoReg_ctrl = 2'b10;
		end             
		
		default: begin
			RegWrite_ctrl = 1'b0;
			MemRead_ctrl  = 1'b0;
			MemWrite_ctrl = 1'b0;
			Br_ctrl       = 1'b0;
			Jal_ctrl      = 1'b0;
			Jalr_ctrl     = 1'b0;
			LUI_ctrl      = 1'b0;
			ALUSrc_ctrl   = 1'b0;
			ImmSel_ctrl   = 3'b000;
			MemtoReg_ctrl = 2'b00;
			ALUOp_ctrl    = 2'b00;
		end 
	endcase
end

endmodule