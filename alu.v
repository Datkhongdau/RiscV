module alu (
    input  wire [31:0] A,
    input  wire [31:0] B,
    input  wire [3:0]  ALUCtrl,
    output reg  [31:0] Result,
    output wire        Zero
);

    always @(*) begin
        case (ALUCtrl)
            4'b0000: Result = A + B;                       // ADD
            4'b0001: Result = A - B;                       // SUB
            4'b0010: Result = A & B;                       // AND
            4'b0011: Result = A | B;                       // OR
            4'b0100: Result = ($signed(A) < $signed(B));   // SLT
            default: Result = 32'b0;
        endcase
    end

    assign Zero = (Result == 0);

endmodule
