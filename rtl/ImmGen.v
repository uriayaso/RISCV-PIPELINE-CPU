// =============================================================================
// Module:      ImmGen.v
// Description: Immediate Generator. Extracts and sign-extends the immediate 
//              values from the 32-bit instruction based on the instruction type.
// =============================================================================

module ImmGen #(
	parameter WIDTH = 32
)(
	// Inputs
	input wire [WIDTH-1:0] instruction,
	input wire [2:0] ImmSel,
	
	// Output
	output reg [WIDTH-1:0] Imm_o
);

// Immediate Type Selectors 
localparam I_type = 3'b001;
localparam S_type = 3'b010;
localparam B_type = 3'b011;
localparam U_type = 3'b100;
localparam J_type = 3'b101;	

// Internal Wires
wire [WIDTH-1:0] Imm_I, Imm_S, Imm_B, Imm_U, Imm_J;

// I-Type
assign Imm_I = {{20{instruction[31]}}, instruction[31:20]};

// S-Type
assign Imm_S = {{20{instruction[31]}}, instruction[31:25], instruction[11:7]};

// B-Type
assign Imm_B = {{19{instruction[31]}}, instruction[31], instruction[7], instruction[30:25], instruction[11:8], 1'b0};

// U-Type
assign Imm_U = {instruction[31:12], 12'b0};

// J-Type
assign Imm_J = {{11{instruction[31]}}, instruction[31], instruction[19:12], instruction[20], instruction[30:21], 1'b0};

// Immediate MUX
always @(*) begin
	case(ImmSel) 
		I_type :  Imm_o = Imm_I;
		S_type :  Imm_o = Imm_S;
		B_type :  Imm_o = Imm_B;
		U_type :  Imm_o = Imm_U;
		J_type :  Imm_o = Imm_J;
		default:  Imm_o = {WIDTH{1'b0}};
	endcase
end

endmodule