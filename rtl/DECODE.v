// =============================================================================
// Module:      DECODE.v
// Description: Instruction Decode (ID) stage. Includes RF, Control Unit, ImmGen,
//              and early branch/jump resolution with forwarding support.
// =============================================================================

module DECODE #(
	parameter WIDTH = 32,
	parameter RF_ADDRW = 5 
)(
	// System Signals
	input wire clk, 
	input wire rst,
	
	// Inputs from IF Stage
	input wire [WIDTH-1:0] instruction,
	input wire [WIDTH-1:0] PC_curr,
	
	// Inputs from WB & MEM Stages
	input wire [WIDTH-1:0] WB_Data,
	input wire [WIDTH-1:0] ALU_res_MEM,
	input wire [RF_ADDRW-1:0] WB_addr,
	input wire RegWrite_WB,
	
	// Forwarding selectors
	input wire [1:0] ForwardA_Branch, 
	input wire [1:0] ForwardB_Branch,
	
	// ALU control signals
	output wire [2:0] funct3,
	output wire sub_Flag,
	
	// General control signals
	output wire RegWrite_ctrl, 
	output wire MemRead_ctrl, 
	output wire MemWrite_ctrl, 
	output wire Br_ctrl, 
	output wire Jal_ctrl, 
	output wire Jalr_ctrl, 
	output wire LUI_ctrl, 
	output wire ALUSrc_ctrl,
	output wire [1:0] MemtoReg_ctrl, 
	output wire [1:0] ALUOp_ctrl,
	
	// RF & Imm Outputs
	output wire [WIDTH-1:0] rs1_val, 
	output wire [WIDTH-1:0] rs2_val, 
	output wire [WIDTH-1:0] Imm_o,
	output wire [RF_ADDRW-1:0] rs1_addr, 
	output wire [RF_ADDRW-1:0] rs2_addr, 
	output wire [RF_ADDRW-1:0] rd_addr,
	
	// Branch/Jump resolution outputs
	output wire redirect,
	output wire [WIDTH-1:0] PC_Target
);

// Internal wires
wire [6:0] opcode;
wire [2:0] ImmSel_ctrl;
reg [WIDTH-1:0] rs1_eff;
reg [WIDTH-1:0] rs2_eff;

// Instruction Decoding
assign opcode = instruction[6:0];	
assign funct3 = instruction[14:12];
assign sub_Flag = instruction[30];

assign rs1_addr = instruction[19:15];
assign rs2_addr = instruction[24:20];
assign rd_addr  = instruction[11:7];

// -------------------------------------------------------------------------
// Module Instantiations
// -------------------------------------------------------------------------
Control CTL (
			.opcode(opcode), .RegWrite_ctrl(RegWrite_ctrl), .MemRead_ctrl(MemRead_ctrl), .MemWrite_ctrl(MemWrite_ctrl),
			.Br_ctrl(Br_ctrl),.Jal_ctrl(Jal_ctrl), .Jalr_ctrl(Jalr_ctrl), .LUI_ctrl(LUI_ctrl), .ALUSrc_ctrl(ALUSrc_ctrl), 
			.MemtoReg_ctrl(MemtoReg_ctrl), .ALUOp_ctrl(ALUOp_ctrl), .ImmSel_ctrl(ImmSel_ctrl)
			);
		
ImmGen IMM (
		   .instruction(instruction), .ImmSel(ImmSel_ctrl), .Imm_o(Imm_o)
		   );	   
		   
RF REG_FILE (
			.clk(clk), .rst(rst), .W_enable(RegWrite_WB), .W_addr(WB_addr), .R_addr1(rs1_addr), .R_addr2(rs2_addr),
			.W_data(WB_Data), .R_data1(rs1_val), .R_data2(rs2_val)
			);

//-------------------------------------------------------------------------------------------------------
// ID-stage forwarding MUXes (For Early Branch & JALR)
//-------------------------------------------------------------------------------------------------------
always @(*) begin
    case (ForwardA_Branch)
        2'b00: rs1_eff = rs1_val;      // from RF
        2'b01: rs1_eff = WB_Data;      // from WB
        2'b10: rs1_eff = ALU_res_MEM;  // from MEM 
        default: rs1_eff = rs1_val;
    endcase
end

always @(*) begin
    case (ForwardB_Branch)
        2'b00: rs2_eff = rs2_val;
        2'b01: rs2_eff = WB_Data;
        2'b10: rs2_eff = ALU_res_MEM;
        default: rs2_eff = rs2_val;
    endcase
end

//-------------------------------------------------------------------------------------------------------
// Early Control-Flow Resolution (BEQ, BNE, JAL, JALR)
//-------------------------------------------------------------------------------------------------------
localparam BEQ = 3'b000;
localparam BNE = 3'b001;

wire is_beq = (funct3 == BEQ);
wire is_bne = (funct3 == BNE);

// Evaluate branch condition using forwarded effective values
wire eq = (rs1_eff == rs2_eff);

wire branch_cond = (is_beq) ?  eq :
                   (is_bne) ? ~eq : 
                              1'b0;

wire branch_taken = Br_ctrl & branch_cond;

// Calculate target addresses
wire [WIDTH-1:0] br_target_D   = PC_curr + Imm_o;               // B-type target
wire [WIDTH-1:0] jal_target_D  = PC_curr + Imm_o;               // J-type target
wire [WIDTH-1:0] jalr_target_D = (rs1_eff + Imm_o) & ~32'd1;    // I-type target

// Final target selection and redirect signal
assign redirect  = Jal_ctrl | Jalr_ctrl | branch_taken;

assign PC_Target = (Jalr_ctrl) ? jalr_target_D :
                   (Jal_ctrl)  ? jal_target_D  :
                                 br_target_D;
endmodule		   