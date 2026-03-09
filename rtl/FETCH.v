module FETCH #(
    parameter PC_WIDTH = 32,
	parameter WIDTH = 32
)(
	input  wire clk, rst,
	input  wire PC_Src,
	input  wire [PC_WIDTH-1:0] PC_Target,
	input  wire PC_Write_EN,
	
	output reg [PC_WIDTH-1:0] PC_curr,
	output wire [PC_WIDTH-1:0] PC_plus4,
	output wire [WIDTH-1:0]	instruction 
);

localparam PC = 1'b0, BR_JMP = 1'b1;
localparam [PC_WIDTH-1:0] Zero_Vec = {PC_WIDTH{1'b0}};

reg [PC_WIDTH-1:0] PC_Next;

// PC Register
always @(posedge clk or negedge rst) begin
	if(!rst)
		PC_curr <= Zero_Vec;
	else if(PC_Write_EN)
		PC_curr <= PC_Next;
end

// PC + 4
assign PC_plus4 = PC_curr + 'd4;

// MUX for NEXT PC
always @(*) begin
	case(PC_Src)
		PC : 
			PC_Next = PC_plus4;
		BR_JMP :
			PC_Next = PC_Target;
		default:
			PC_Next = PC_plus4;
	endcase
end

// Instruction Memory
InstrMem imem (.addr(PC_curr), .instruction(instruction));

endmodule