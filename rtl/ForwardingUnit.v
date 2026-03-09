// =============================================================================
// Module:      ForwardingUnit.v
// Description: Resolves data hazards by forwarding results from the MEM and WB 
//              stages back to the EX stage (for ALU) and ID stage (for Branch).
// =============================================================================

module ForwardingUnit #(
	parameter RF_ADDRW = 5
)(
	// Control inputs
	input wire RegWrite_MEM, 
	input wire RegWrite_WB,
	
	// Register addresses from ID stage
	input wire [RF_ADDRW-1:0] rs1_D, 
	input wire [RF_ADDRW-1:0] rs2_D,
	
	// Register addresses from EX stage
	input wire [RF_ADDRW-1:0] rs1_EX, 
	input wire [RF_ADDRW-1:0] rs2_EX,

	// Destination register addresses from MEM and WB stages
	input wire [RF_ADDRW-1:0] rd_MEM, 
	input wire [RF_ADDRW-1:0] rd_WB,
	
	// Forwarding Selectors
	output reg [1:0] ForwardA, 
	output reg [1:0] ForwardB,
	output reg [1:0] ForwardA_Branch, 
	output reg [1:0] ForwardB_Branch
);

// -------------------------------------------------------------------------
// EX Stage Forwarding (ALU Operands)
// Priority: EX/MEM hazard  > MEM/WB hazard 
// -------------------------------------------------------------------------
always @(*) begin
	// default
	ForwardA = 2'b00;
	ForwardB = 2'b00;
	
	// ForwardA - rs1
	if(RegWrite_MEM && (rd_MEM !=0) && (rd_MEM == rs1_EX))
		ForwardA = 2'b10;
	else if(RegWrite_WB && (rd_WB !=0) && (rd_WB == rs1_EX))
		ForwardA = 2'b01;
	
	// ForwardB - rs2
	if(RegWrite_MEM && (rd_MEM !=0) && (rd_MEM == rs2_EX))
		ForwardB = 2'b10;
	else if(RegWrite_WB && (rd_WB !=0) && (rd_WB == rs2_EX))
		ForwardB = 2'b01;	
end

// -------------------------------------------------------------------------
// ID Stage Forwarding (Early Branch / JALR Operands)
// -------------------------------------------------------------------------
always @(*) begin
	// default
	ForwardA_Branch = 2'b00;
	ForwardB_Branch = 2'b00;
	
	// ForwardA - rs1
	if(RegWrite_MEM && (rd_MEM !=0) && (rd_MEM == rs1_D))
		ForwardA_Branch = 2'b10;
	else if(RegWrite_WB && (rd_WB !=0) && (rd_WB == rs1_D))
		ForwardA_Branch = 2'b01;
	
	// ForwardB - rs2
	if(RegWrite_MEM && (rd_MEM !=0) && (rd_MEM == rs2_D))
		ForwardB_Branch = 2'b10;
	else if(RegWrite_WB && (rd_WB !=0) && (rd_WB == rs2_D))
		ForwardB_Branch = 2'b01;	
end

endmodule