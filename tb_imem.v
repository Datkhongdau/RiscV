module tb_imem;

    reg  [31:0] addr;
    wire [31:0] instr;

    imem dut (
        .addr(addr),
        .instr(instr)
    );

    initial begin
        addr = 0;   #10;
        addr = 4;   #10;
        addr = 8;   #10;
        addr = 12;  #10;
        addr = 16;  #10;
        addr = 20;  #10;

        $stop;
    end
endmodule
