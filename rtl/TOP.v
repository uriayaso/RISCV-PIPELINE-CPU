// =============================================================================
// Module:      TOP.v (RISC-V Core)
// Description: Top-level module connecting all pipeline stages, pipeline 
//              registers, forwarding unit, and hazard detection unit.
// =============================================================================

module TOP #(
	parameter WIDTH = 32,
	parameter PC_WIDTH = 32,
	parameter RF_ADDRW = 5
)(
	input wire clk, 
	input wire rst
);

// =========================================================================
// WIRES & REGISTERS DECLARATION
// =========================================================================
	
// WRITEBACK
	wire [WIDTH-1:0] WB_Data;
	
// IF / ID Stage
	wire [PC_WIDTH-1:0] PC_curr_F, PC_plus4_F;
	wire [WIDTH-1:0]    instruction_F;
	
	reg [PC_WIDTH-1:0]  PC_curr_D, PC_plus4_D;
    reg [WIDTH-1:0]     instruction_D;

// ID / EX Stage
	// Control
	wire 	   RegWrite_ctrl_D, MemRead_ctrl_D, MemWrite_ctrl_D; 
	wire 	   Br_ctrl_D, Jal_ctrl_D, Jalr_ctrl_D, LUI_ctrl_D, ALUSrc_ctrl_D;
	wire [1:0] MemtoReg_ctrl_D, ALUOp_ctrl_D;
	
	reg 	   RegWrite_ctrl_EX, MemRead_ctrl_EX, MemWrite_ctrl_EX;
	reg	 	   Br_ctrl_EX, Jal_ctrl_EX, Jalr_ctrl_EX, LUI_ctrl_EX, ALUSrc_ctrl_EX;
	reg  [1:0] MemtoReg_ctrl_EX, ALUOp_ctrl_EX;

	// Data 
	wire [WIDTH-1:0] rs1_val_D, rs2_val_D, Imm_val_D;
	reg [WIDTH-1:0]  rs1_val_EX, rs2_val_EX, Imm_val_EX;

	// ALU & PC
	wire [2:0] 		funct3_D;
	wire 			sub_Flag_D;
	reg [2:0] 		funct3_EX;
	reg 			sub_Flag_EX;	
	reg [PC_WIDTH-1:0] PC_curr_EX, PC_plus4_EX;
	reg [WIDTH-1:0] instruction_EX;
	
	// Reg Addr 
	wire [RF_ADDRW-1:0] rs1_D, rs2_D, rd_D;
	reg  [RF_ADDRW-1:0] rs1_EX, rs2_EX, rd_EX;

// EX / MEM Stage
	reg 	  RegWrite_ctrl_MEM, MemRead_ctrl_MEM, MemWrite_ctrl_MEM;
	reg [1:0] MemtoReg_ctrl_MEM;
	reg [PC_WIDTH-1:0] PC_curr_MEM, PC_plus4_MEM;
	reg [WIDTH-1:0] instruction_MEM;
	reg [RF_ADDRW-1:0] rd_MEM;
	
	wire [WIDTH-1:0] ALU_res_EX;
	reg  [WIDTH-1:0] ALU_res_MEM, rs2_val_MEM;

// MEM / WB Stage
	reg 	  RegWrite_ctrl_WB;
	reg [1:0] MemtoReg_ctrl_WB;
	reg [PC_WIDTH-1:0] PC_curr_WB, PC_plus4_WB;
	reg [WIDTH-1:0] instruction_WB;
	reg [RF_ADDRW-1:0] rd_WB;
	
	wire [WIDTH-1:0] MemData_MEM;
	reg  [WIDTH-1:0] ALU_res_WB, MemData_WB;

// Hazards & Forwarding
	wire [1:0] ForwardA, ForwardB;
	wire [1:0] ForwardA_Branch, ForwardB_Branch;
	reg [WIDTH-1:0] ALU_Input_A, ALU_Input_B;
	
	wire PC_Write_EN, IF_ID_Write_EN, Ctrl_sel;
	wire redirect, IF_ID_FLUSH;
	wire [WIDTH-1:0] PC_Target;

	
//-------------------------------------------------------------------------------------------------------
// Forwarding MUXes
//-------------------------------------------------------------------------------------------------------
always @(*) begin
	case(ForwardA)
		2'b00:   ALU_Input_A = rs1_val_EX;
		2'b01:   ALU_Input_A = WB_Data;
		2'b10:   ALU_Input_A = ALU_res_MEM;
		default: ALU_Input_A = rs1_val_EX;
	endcase
end

always @(*) begin
	case(ForwardB)
		2'b00:   ALU_Input_B = rs2_val_EX;
		2'b01:   ALU_Input_B = WB_Data;
		2'b10:   ALU_Input_B = ALU_res_MEM;
		default: ALU_Input_B = rs2_val_EX;
	endcase
end
//-------------------------------------------------------------------------------------------------------
// Modules Instantiations
//-------------------------------------------------------------------------------------------------------
FETCH FE (.clk(clk), .rst(rst), .PC_Src(IF_ID_FLUSH), .PC_Target(PC_Target), .PC_Write_EN(PC_Write_EN),
		  .PC_curr(PC_curr_F), .PC_plus4(PC_plus4_F), .instruction(instruction_F));

DECODE DE (.clk(clk), .rst(rst), .instruction(instruction_D), .WB_Data(WB_Data), .ALU_res_MEM(ALU_res_MEM), .WB_addr(rd_WB), .RegWrite_WB(RegWrite_ctrl_WB), .PC_curr(PC_curr_D),
		   .ForwardA_Branch(ForwardA_Branch), .ForwardB_Branch(ForwardB_Branch), .funct3(funct3_D), .sub_Flag(sub_Flag_D), .RegWrite_ctrl(RegWrite_ctrl_D), .MemRead_ctrl(MemRead_ctrl_D), .MemWrite_ctrl(MemWrite_ctrl_D),
		   .Br_ctrl(Br_ctrl_D), .Jal_ctrl(Jal_ctrl_D), .Jalr_ctrl(Jalr_ctrl_D), .LUI_ctrl(LUI_ctrl_D), 
		   .ALUSrc_ctrl(ALUSrc_ctrl_D), .MemtoReg_ctrl(MemtoReg_ctrl_D), .ALUOp_ctrl(ALUOp_ctrl_D),
		   .rs1_val(rs1_val_D), .rs2_val(rs2_val_D), .Imm_o(Imm_val_D),
		   .rs1_addr(rs1_D), .rs2_addr(rs2_D), .rd_addr(rd_D), .redirect(redirect), .PC_Target(PC_Target));

EXECUTE EX (.rs1_val(ALU_Input_A), .rs2_val(ALU_Input_B), .Imm_val(Imm_val_EX), .funct3(funct3_EX), 
            .sub_Flag(sub_Flag_EX), .ALUSrc_ctrl(ALUSrc_ctrl_EX), .ALUOp_ctrl(ALUOp_ctrl_EX),
			.ALU_res(ALU_res_EX));

MEMORY MEM (.clk(clk), .ALU_res(ALU_res_MEM), .rs2_val(rs2_val_MEM), .MemRead_ctrl(MemRead_ctrl_MEM),
			.MemWrite_ctrl(MemWrite_ctrl_MEM), .MemData_out(MemData_MEM));

WRITEBACK WB (.ALU_res(ALU_res_WB), .MemData_out(MemData_WB), .PC_plus4(PC_plus4_WB), .MemtoReg_ctrl(MemtoReg_ctrl_WB),
			  .WB_Data(WB_Data));

ForwardingUnit FWD(.RegWrite_MEM(RegWrite_ctrl_MEM), .RegWrite_WB(RegWrite_ctrl_WB), .rs1_EX(rs1_EX), .rs2_EX(rs2_EX),
				   .rs1_D(rs1_D), .rs2_D(rs2_D), .rd_MEM(rd_MEM), .rd_WB(rd_WB), 
				   .ForwardA(ForwardA), .ForwardB(ForwardB), .ForwardA_Branch(ForwardA_Branch), .ForwardB_Branch(ForwardB_Branch)); 	


HazardUnit HD(.MemRead_EX(MemRead_ctrl_EX), .rs1_D(rs1_D), .rs2_D(rs2_D), .rd_EX(rd_EX), 
			  .rd_MEM(rd_MEM), .RegWrite_EX(RegWrite_ctrl_EX), .MemRead_MEM(MemRead_ctrl_MEM), .Br_ctrl(Br_ctrl_D), .jalr_ctrl(Jalr_ctrl_D),
			  .redirect(redirect), .PC_Write_EN(PC_Write_EN), .IF_ID_Write_EN(IF_ID_Write_EN), .Ctrl_sel(Ctrl_sel), .IF_ID_FLUSH(IF_ID_FLUSH));

//-------------------------------------------------------------------------------------------------------
// Pipeline Registers
//-------------------------------------------------------------------------------------------------------

//-------------------------------------------------------------------------------------------------------
// IF / ID Register
//-------------------------------------------------------------------------------------------------------
always @(posedge clk) begin
	if(!rst) begin
		instruction_D <= {WIDTH{1'b0}};
		PC_curr_D     <= {PC_WIDTH{1'b0}};
		PC_plus4_D    <= {PC_WIDTH{1'b0}};
	end
	else if(IF_ID_FLUSH) begin
		instruction_D <= {WIDTH{1'b0}};
		PC_curr_D     <= {PC_WIDTH{1'b0}};
		PC_plus4_D    <= {PC_WIDTH{1'b0}};		
	end		
	else if(IF_ID_Write_EN) begin
		instruction_D <= instruction_F;
		PC_curr_D     <= PC_curr_F;
		PC_plus4_D    <= PC_plus4_F;
	end
end
//-------------------------------------------------------------------------------------------------------
// ID / EX Register
//-------------------------------------------------------------------------------------------------------	
always @(posedge clk) begin
	if(!rst) begin
	// Control Signals
		RegWrite_ctrl_EX  <= 1'b0;
		MemRead_ctrl_EX   <= 1'b0; 
		MemWrite_ctrl_EX  <= 1'b0; 
		Br_ctrl_EX        <= 1'b0;
		Jal_ctrl_EX       <= 1'b0; 
		Jalr_ctrl_EX      <= 1'b0; 
		LUI_ctrl_EX       <= 1'b0; 
		ALUSrc_ctrl_EX    <= 1'b0; 
		MemtoReg_ctrl_EX  <= 2'b00; 
		ALUOp_ctrl_EX     <= 2'b00;
	// Data Signals	
		rs1_val_EX        <= {WIDTH{1'b0}};
		rs2_val_EX        <= {WIDTH{1'b0}};
		Imm_val_EX        <= {WIDTH{1'b0}};
	// ALU Signals
		funct3_EX         <= 3'b000;
		sub_Flag_EX       <= 1'b0;
	// PC Signals 
		PC_curr_EX        <= {PC_WIDTH{1'b0}};
		PC_plus4_EX       <= {PC_WIDTH{1'b0}};
		instruction_EX    <= {WIDTH{1'b0}}; 
	// Reg_Addr Signals
		rs1_EX            <= {RF_ADDRW{1'b0}};
		rs2_EX            <= {RF_ADDRW{1'b0}};
		rd_EX             <= {RF_ADDRW{1'b0}};
		
	end
	
	else if(Ctrl_sel) begin   	// Stall - Insert Bubble
	// Control Signals
		RegWrite_ctrl_EX  <= 1'b0;
		MemRead_ctrl_EX   <= 1'b0; 
		MemWrite_ctrl_EX  <= 1'b0; 
		Br_ctrl_EX        <= 1'b0;
		Jal_ctrl_EX       <= 1'b0; 
		Jalr_ctrl_EX      <= 1'b0; 
		LUI_ctrl_EX       <= 1'b0; 
		ALUSrc_ctrl_EX    <= 1'b0; 
		MemtoReg_ctrl_EX  <= 2'b00; 
		ALUOp_ctrl_EX     <= 2'b00;	
	// Data Signals	
		rs1_val_EX        <= rs1_val_D;
		rs2_val_EX        <= rs2_val_D;
		Imm_val_EX        <= Imm_val_D;	
	// ALU Signals
		funct3_EX         <= funct3_D;
		sub_Flag_EX       <= sub_Flag_D;	
	// PC Signals 
		PC_curr_EX        <= PC_curr_D;
		PC_plus4_EX       <= PC_plus4_D;
		instruction_EX    <= instruction_D;
	// Reg_Addr Signals
		rs1_EX            <= rs1_D;
		rs2_EX            <= rs2_D;
		rd_EX             <= rd_D;	
	end
	
	else begin
	// Control Signals
		RegWrite_ctrl_EX  <= RegWrite_ctrl_D;
		MemRead_ctrl_EX   <= MemRead_ctrl_D; 
		MemWrite_ctrl_EX  <= MemWrite_ctrl_D; 
		Br_ctrl_EX        <= Br_ctrl_D;
		Jal_ctrl_EX       <= Jal_ctrl_D; 
		Jalr_ctrl_EX      <= Jalr_ctrl_D; 
		LUI_ctrl_EX       <= LUI_ctrl_D; 
		ALUSrc_ctrl_EX    <= ALUSrc_ctrl_D; 
		MemtoReg_ctrl_EX  <= MemtoReg_ctrl_D; 
		ALUOp_ctrl_EX     <= ALUOp_ctrl_D;
	// Data Signals	
		rs1_val_EX        <= rs1_val_D;
		rs2_val_EX        <= rs2_val_D;
		Imm_val_EX        <= Imm_val_D;	
	// ALU Signals
		funct3_EX         <= funct3_D;
		sub_Flag_EX       <= sub_Flag_D;	
	// PC Signals 
		PC_curr_EX        <= PC_curr_D;
		PC_plus4_EX       <= PC_plus4_D;
		instruction_EX    <= instruction_D;
	// Reg_Addr Signals
		rs1_EX            <= rs1_D;
		rs2_EX            <= rs2_D;
		rd_EX             <= rd_D;		

	end
end
//-------------------------------------------------------------------------------------------------------
// EX / MEM Register
//-------------------------------------------------------------------------------------------------------
always @(posedge clk) begin
	if(!rst) begin
	ALU_res_MEM        <= {WIDTH{1'b0}};
	rs2_val_MEM        <= {WIDTH{1'b0}};
	rd_MEM             <= {RF_ADDRW{1'b0}};
	PC_curr_MEM        <= {PC_WIDTH{1'b0}};
	PC_plus4_MEM       <= {PC_WIDTH{1'b0}};
	instruction_MEM    <= {WIDTH{1'b0}};
	RegWrite_ctrl_MEM  <= 1'b0;
	MemRead_ctrl_MEM   <= 1'b0; 
	MemWrite_ctrl_MEM  <= 1'b0; 
	MemtoReg_ctrl_MEM  <= 2'b00;
	
	end
	else begin
	ALU_res_MEM        <= ALU_res_EX;
	rs2_val_MEM        <= ALU_Input_B;
	rd_MEM             <= rd_EX;
	PC_curr_MEM        <= PC_curr_EX;
	PC_plus4_MEM       <= PC_plus4_EX;
	instruction_MEM    <= instruction_EX;
	RegWrite_ctrl_MEM  <= RegWrite_ctrl_EX;
	MemRead_ctrl_MEM   <= MemRead_ctrl_EX;
	MemWrite_ctrl_MEM  <= MemWrite_ctrl_EX;	
	MemtoReg_ctrl_MEM  <= MemtoReg_ctrl_EX;

	end
end

// MEM / WB Register
//-------------------------------------------------------------------------------------------------------
always @(posedge clk) begin
	if(!rst) begin
	MemData_WB        <= {WIDTH{1'b0}};
	ALU_res_WB        <= {WIDTH{1'b0}};
	rd_WB             <= {RF_ADDRW{1'b0}};
	PC_curr_WB        <= {PC_WIDTH{1'b0}};
	PC_plus4_WB       <= {PC_WIDTH{1'b0}};
	instruction_WB    <= {WIDTH{1'b0}};
	RegWrite_ctrl_WB  <= 1'b0;
	MemtoReg_ctrl_WB  <= 2'b00;
	
	end
	else begin
	MemData_WB        <= MemData_MEM;
	ALU_res_WB        <= ALU_res_MEM;
	rd_WB             <= rd_MEM;
	PC_curr_WB        <= PC_curr_MEM;
	PC_plus4_WB       <= PC_plus4_MEM;
	instruction_WB    <= instruction_MEM;
	RegWrite_ctrl_WB  <= RegWrite_ctrl_MEM;
	MemtoReg_ctrl_WB  <= MemtoReg_ctrl_MEM;

	end
end

endmodule