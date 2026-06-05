module tb_regfile;
    reg clk, we;
    reg [4:0] a1, a2, a3;
    reg [31:0] wd;
    wire [31:0] rd1, rd2;

    regfile dut (clk, we, a1, a2, a3, wd, rd1, rd2);

    always #5 clk = ~clk;

    initial begin
        clk = 0; we = 1;
        a3 = 5; wd = 32'h12345678; #10;

        we = 0;
        a1 = 5; a2 = 0; #10;

        $stop;
    end
endmodule
