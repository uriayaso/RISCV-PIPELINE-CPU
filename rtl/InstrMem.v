module InstrMem #(
    parameter PC_WIDTH = 32,
	parameter WIDTH = 32,
	parameter MEM_DEPTH  = 256
)(
    input  wire [PC_WIDTH-1:0] addr,         // PC (byte address)
    output wire [WIDTH-1:0] instruction   // 32-bit instruction word
);

    // 256 words, each 32 bits
    reg [WIDTH-1:0] mem [0:MEM_DEPTH -1];

    // Word index: use bits [9:2] of the byte address
    wire [7:0] word_index;
    assign word_index = addr[9:2];

    // Initialize memory contents from a HEX file
    initial begin
        $readmemh("RISCV/test/ITCM.hex", mem);       // maybe we will change it to the tb
    end

    // Combinational read from ROM
    assign instruction = mem[word_index];

endmodule
