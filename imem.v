module imem (
    input  wire [31:0] addr,      // PC
    output wire [31:0] instr
);

    reg [31:0] rom [0:255];

    initial begin
        $readmemh("program.hex", rom);
    end

    assign instr = rom[addr[9:2]];  // word aligned

endmodule
