module control_unit (
    input  wire [6:0] opcode,
    input  wire [2:0] funct3,
    input  wire [6:0] funct7,
    input  wire       Zero,

    output reg        RegWrite,
    output reg        ALUSrc,
    output reg [3:0]  ALUCtrl,
    output reg        MemWrite,
    output reg [1:0]  ResultSrc,
    output reg        PCSrc,
    output reg [1:0]  ImmSrc,

    // debug
    output reg        isBEQ,
    output reg        isJAL,
    output reg        isJALR
);

    always @(*) begin
        // default
        RegWrite  = 0;
        ALUSrc    = 0;
        ALUCtrl   = 4'b0000;
        MemWrite  = 0;
        ResultSrc = 2'b00;
        PCSrc     = 0;
        ImmSrc    = 2'b00;
        isBEQ     = 0;
        isJAL     = 0;
        isJALR    = 0;

        case (opcode)

            // ========= R-TYPE =========
            7'b0110011: begin
                RegWrite = 1;
                case ({funct7, funct3})
                    {7'b0000000,3'b000}: ALUCtrl = 4'b0000; // ADD
                    {7'b0100000,3'b000}: ALUCtrl = 4'b0001; // SUB
                    {7'b0000000,3'b111}: ALUCtrl = 4'b0010; // AND
                    {7'b0000000,3'b110}: ALUCtrl = 4'b0011; // OR
                    {7'b0000000,3'b010}: ALUCtrl = 4'b0100; // SLT
                endcase
            end

            // ========= ADDI =========
            7'b0010011: begin
                RegWrite = 1;
                ALUSrc   = 1;
                ALUCtrl  = 4'b0000;
                ImmSrc   = 2'b00;
            end

            // ========= LW =========
            7'b0000011: begin
                RegWrite  = 1;
                ALUSrc    = 1;
                ALUCtrl   = 4'b0000;
                ResultSrc = 2'b01;
                ImmSrc    = 2'b00;
            end

            // ========= SW =========
            7'b0100011: begin
                ALUSrc   = 1;
                MemWrite = 1;
                ALUCtrl  = 4'b0000;
                ImmSrc   = 2'b01;
            end

            // ========= BEQ =========
            7'b1100011: begin
                ALUCtrl = 4'b0001;
                PCSrc   = Zero;
                ImmSrc  = 2'b10;
                isBEQ   = 1;
            end

            // ========= JAL =========
            7'b1101111: begin
                RegWrite  = 1;
                ResultSrc = 2'b10;
                PCSrc     = 1;
                ImmSrc    = 2'b11;
                isJAL     = 1;
            end

            // ========= JALR =========
            7'b1100111: begin
                RegWrite  = 1;
                ALUSrc    = 1;
                ResultSrc = 2'b10;
                PCSrc     = 1;
                ImmSrc    = 2'b00;
                isJAL     = 1;
                isJALR    = 1;
            end
        endcase
    end
endmodule
