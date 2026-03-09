// =============================================================================
// Module:      ALU.v
// Description: Arithmetic Logic Unit. Performs basic arithmetic, logical, 
//              and comparison operations based on ALU_Ctrl.
// =============================================================================

module ALU #(
	parameter WIDTH = 32
)(
	// Datapath inputs
	input wire [WIDTH-1:0] A,
	input wire [WIDTH-1:0] B,
	
	// Control inputs
	input wire [3:0] ALU_Ctrl,
	
	// Outputs
	output reg [WIDTH-1:0] res
);

// -------------------------------------------------------------------------
// ALU Operations
// -------------------------------------------------------------------------  
always @(*) begin
	case(ALU_Ctrl)
		4'b0000: res = A + B;
		4'b0001: res = A - B;
		4'b0010: res = A & B;
		4'b0011: res = A | B;
		4'b0100: res = A ^ B;
		4'b0101: res = ($signed(A) < $signed(B)) ? {{WIDTH-1{1'b0}}, 1'b1} : {WIDTH{1'b0}};
		4'b0110: res = B;
		default: res = {WIDTH{1'b0}};
	endcase
end

endmodule