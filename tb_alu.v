module tb_alu;
    reg  [31:0] A, B;
    reg  [3:0]  ALUCtrl;
    wire [31:0] Result;
    wire Zero;

    alu dut (.A(A), .B(B), .ALUCtrl(ALUCtrl), .Result(Result), .Zero(Zero));

    initial begin
        A = 10; B = 5;

        ALUCtrl = 4'b0000; #10; // ADD
        ALUCtrl = 4'b0001; #10; // SUB
        ALUCtrl = 4'b0010; #10; // AND
        ALUCtrl = 4'b0011; #10; // OR
        ALUCtrl = 4'b0100; #10; // SLT

        $stop;
    end
endmodule
