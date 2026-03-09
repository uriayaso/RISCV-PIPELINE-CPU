// =============================================================================
// Module:      RF.v
// Description: 32x32-bit Register File for RISC-V. Features asynchronous read 
//              and synchronous write on the negative clock edge to naturally 
//              resolve WB-to-ID phase hazards. Register x0 is hardwired to 0.
// =============================================================================

module RF #(
	parameter WIDTH = 32,
	parameter ADDR_WIDTH = 5,
	parameter NUMREGS = 32
)(
	// System Signals
	input wire clk, 
	input wire rst, 
	
	// Write Ports (from WB stage)
	input wire W_enable,
	input wire [ADDR_WIDTH-1:0] W_addr, 
	input wire [WIDTH-1:0] W_data,
	
	// Read Ports (from ID stage)
	input wire [ADDR_WIDTH-1:0] R_addr1, 
	input wire [ADDR_WIDTH-1:0] R_addr2,
	output wire [WIDTH-1:0] R_data1,
	output wire [WIDTH-1:0] R_data2

);

// Register Storage
reg [WIDTH-1:0] regs [0:NUMREGS-1];
integer i;
	
// Write Operation
always @(negedge clk or negedge rst) begin
	if (!rst) begin
		for (i=0; i < NUMREGS; i = i + 1)
			regs[i] <= {WIDTH{1'b0}};
	end
	else if (W_enable) begin
		if(W_addr != {ADDR_WIDTH{1'b0}})
			regs[W_addr] <= W_data;
	end
end
	
// Read Operation
assign R_data1 = regs[R_addr1];
assign R_data2 = regs[R_addr2];
	
endmodule