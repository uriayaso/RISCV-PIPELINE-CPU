// =============================================================================
// Module:      DataMem.v
// Description: Data Memory block. Implements synchronous write and 
//              asynchronous read operations. Converts byte-addresses to 
//              word-aligned indices.
// =============================================================================

module DataMem #(
	parameter WIDTH = 32,
    parameter MEM_DEPTH  = 256,
	parameter ADDR_WIDTH = 8
)(
	// System Signals
	input wire clk,
	
	// Control inputs
	input wire MemRead,
	input wire MemWrite,
	
	// Address and Data
	input wire [WIDTH-1:0] addr,
	input wire [WIDTH-1:0] write_data,
	output wire [WIDTH-1:0] read_data
);

// Memory Array
reg [WIDTH-1:0] mem [0:MEM_DEPTH-1];

// -------------------------------------------------------------------------
// Address Alignment 
// -------------------------------------------------------------------------
// RISC-V uses byte-addressing. To access 32-bit words, we drop the lowest 2 bits.
// addr[9:2] extracts an 8-bit index, matching ADDR_WIDTH and MEM_DEPTH (2^8 = 256).
wire [ADDR_WIDTH-1:0] word_index;
assign word_index = addr[9:2];

// Write Operation
always @(posedge clk) begin
	if(MemWrite)
		mem[word_index] <= write_data;
end

// Read Operation
assign read_data = MemRead ? mem[word_index] : {WIDTH{1'b0}};

endmodule