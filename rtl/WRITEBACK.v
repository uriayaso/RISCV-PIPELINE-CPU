// =============================================================================
// Module:      WRITEBACK.v
// Description: Writeback (WB) stage. Selects the data to be written back 
//              to the Register File (ALU result, Memory data, or PC+4).
// =============================================================================

module WRITEBACK #(
	parameter WIDTH = 32
)(
	// Datapath inputs
	input wire [WIDTH-1:0] ALU_res, 
	input wire [WIDTH-1:0] MemData_out, 
	input wire [WIDTH-1:0] PC_plus4,
	
	// Control input
	input wire [1:0] MemtoReg_ctrl,
	
	// Output
	output reg [WIDTH-1:0] WB_Data
);

// --- Selectors ---
localparam ALU = 2'b00;
localparam MEM = 2'b01;
localparam PC  = 2'b10;

// --- Writeback MUX ---
always @(*) begin
	case(MemtoReg_ctrl)
		ALU:     WB_Data = ALU_res;
		MEM:     WB_Data = MemData_out;
		PC:      WB_Data = PC_plus4;
		default: WB_Data = {WIDTH{1'b0}};
	endcase
end

endmodule		