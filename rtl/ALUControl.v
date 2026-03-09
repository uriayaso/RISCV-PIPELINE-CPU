// =============================================================================
// Module:      ALUControl.v
// Description: Decodes ALUOp and instruction fields to generate the specific 
//              4-bit control signal for the ALU.
// =============================================================================

module ALUControl (
	input wire [1:0] ALUOp,
	input wire [2:0] funct3,      // instruction[14:12]
	input wire       sub_Flag,      // instruction[30]  use for add/sub
	output reg [3:0] ALU_ctrl
);

// --- ALU Operations ---
localparam ADD = 4'b0000;
localparam SUB = 4'b0001;
localparam AND = 4'b0010;
localparam OR  = 4'b0011;
localparam XOR = 4'b0100;
localparam SLT = 4'b0101;
localparam MOV = 4'b0110;

// --- ALUOp Encodings ---
localparam Itype  = 2'b00;      // Used for I-type arithmetic & Load/Store
localparam Branch = 2'b01;      // Legacy: unused by EX stage in early-branch resolution
localparam Rtype  = 2'b10;
localparam LUI    = 2'b11;
		   
always @(*) begin
	case (ALUOp)
		Rtype: begin
			case (funct3)                             
				3'b000: ALU_ctrl = (sub_Flag) ? SUB : ADD;
				3'b010: ALU_ctrl = SLT;
				3'b100: ALU_ctrl = XOR;
				3'b110: ALU_ctrl = OR;
				3'b111: ALU_ctrl = AND;
				default: ALU_ctrl = ADD;
			endcase
		end
			
		Itype: begin
			case (funct3)                             
				3'b000: ALU_ctrl = ADD;
				3'b100: ALU_ctrl = XOR;
				3'b110: ALU_ctrl = OR;
				3'b111: ALU_ctrl = AND;
				default: ALU_ctrl = ADD; // Catches Load/Store funct3 (000, 001, 010)
			endcase
		end
				
		Branch:  begin                                  
				ALU_ctrl = SUB;   
		end

		LUI:    begin
			    ALU_ctrl = MOV;                        
		end
		
		default: begin
		       ALU_ctrl = ADD;
		end
	endcase
end
endmodule