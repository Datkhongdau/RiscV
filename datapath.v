module datapath (
    input  wire        clk,
    input  wire        reset,

    // instruction
    input  wire [31:0] instr,

    // control
    input  wire        RegWrite,
    input  wire        ALUSrc,
    input  wire [3:0]  ALUCtrl,
    input  wire        MemWrite,
    input  wire [1:0]  ResultSrc,
    input  wire        PCSrc,
    input  wire [1:0]  ImmSrc,
    input  wire        isJALR,

    // data memory
    input  wire [31:0] ReadData,
    output wire [31:0] WriteData,
    output wire [31:0] ALUResult,
    
    // NEW OUTPUT FOR HEX DISPLAY (RS1)
    output wire [31:0] SrcA_out, // <--- THÊM DÒNG NÀY

    // pc
    output wire [31:0] PC,
    output wire        Zero
);

    wire [31:0] PCNext, PCPlus4;
    wire [31:0] ImmExt;
    wire [31:0] SrcA, SrcB;
    wire [31:0] ALUOut;
    wire [31:0] Result;

    // Gán tín hiệu nội bộ ra output để hiển thị
    assign SrcA_out = SrcA; // <--- THÊM DÒNG NÀY

    // ========= PC =========
    pc pc_reg (
        .clk(clk),
        .reset(reset),
        .PCNext(PCNext),
        .PC(PC)
    );

    assign PCPlus4 = PC + 4;

    // ========= REGFILE =========
    regfile rf (
        .clk(clk),
        .we3(RegWrite),
        .a1(instr[19:15]),
        .a2(instr[24:20]),
        .a3(instr[11:7]),
        .wd3(Result),
        .rd1(SrcA),
        .rd2(WriteData)
    );

    // ========= IMM =========
    immgen imm (
        .instr(instr),
        .ImmSrc(ImmSrc),
        .ImmExt(ImmExt)
    );

    // ========= ALU =========
    assign SrcB = (ALUSrc) ? ImmExt : WriteData;

    alu alu_unit (
        .A(SrcA),
        .B(SrcB),
        .ALUCtrl(ALUCtrl),
        .Result(ALUOut),
        .Zero(Zero)
    );

    assign ALUResult = ALUOut;

    // ========= WRITE BACK =========
    assign Result = (ResultSrc == 2'b00) ? ALUOut :
                    (ResultSrc == 2'b01) ? ReadData :
                    (ResultSrc == 2'b10) ? PCPlus4 :
                    32'b0;

    // ========= PC NEXT =========
    assign PCNext = isJALR ? (SrcA + ImmExt) :
                    PCSrc  ? (PC + ImmExt) :
                             PCPlus4;

endmodule