module dmem (
    input  wire        clk,
    input  wire        we,
    input  wire [31:0] addr,
    input  wire [31:0] wd,
    output wire [31:0] rd
);

    // 256 word = 1KB data memory
    reg [31:0] ram [0:255];

    // read (combinational)
    assign rd = ram[addr[9:2]];   // word aligned

    // write (sync)
    always @(posedge clk) begin
        if (we)
            ram[addr[9:2]] <= wd;
    end

endmodule
