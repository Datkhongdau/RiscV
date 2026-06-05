module top_core (
    input  wire        CLOCK_50,
    input  wire [3:0]  KEY,      // KEY[0]: Reset, KEY[1]: Manual Clock Step
    output wire [8:0]  LEDG,
    output wire [17:0] LEDR,
    // CẬP NHẬT: Thêm HEX6, HEX7 vào danh sách Output
    output wire [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

    // ========= 1. XỬ LÝ CLOCK & RESET =========
    wire reset_n = KEY[0];     
    wire reset = ~reset_n;     
    
    // Logic Debounce cho KEY[1]
    wire manual_clk_clean;
    wire cpu_clk;

    debounce db_step (
        .clk(CLOCK_50),
        .btn_in(KEY[1]),
        .btn_out(manual_clk_clean)
    );
    
    assign cpu_clk = manual_clk_clean;

    // ========= 2. KHAI BÁO DÂY TÍN HIỆU =========
    wire [31:0] PC;
    wire [31:0] instr;
    wire [31:0] ALUResult;
    wire [31:0] WriteData;
    wire [31:0] ReadData;
    wire [31:0] SrcA;
    wire Zero;

    // Control signals
    wire RegWrite, ALUSrc, MemWrite, PCSrc;
    wire [3:0] ALUCtrl;
    wire [1:0] ResultSrc, ImmSrc;
    wire isBEQ, isJAL, isJALR;

    // ========= 3. KẾT NỐI MODULE CON =========
    
    imem imem_inst (.addr(PC), .instr(instr));

    control_unit cu (
        .opcode(instr[6:0]), .funct3(instr[14:12]), .funct7(instr[31:25]),
        .Zero(Zero),
        .RegWrite(RegWrite), .ALUSrc(ALUSrc), .ALUCtrl(ALUCtrl),
        .MemWrite(MemWrite), .ResultSrc(ResultSrc), .PCSrc(PCSrc), .ImmSrc(ImmSrc),
        .isBEQ(isBEQ), .isJAL(isJAL), .isJALR(isJALR)
    );

    datapath dp (
        .clk(cpu_clk),       
        .reset(reset),
        .instr(instr),
        .RegWrite(RegWrite), .ALUSrc(ALUSrc), .ALUCtrl(ALUCtrl),
        .MemWrite(MemWrite), .ResultSrc(ResultSrc), .PCSrc(PCSrc), .ImmSrc(ImmSrc), .isJALR(isJALR),
        .ReadData(ReadData), .WriteData(WriteData), .ALUResult(ALUResult),
        .PC(PC), .Zero(Zero),
        .SrcA_out(SrcA)
    );

    dmem dmem_inst (
        .clk(cpu_clk),       
        .we(MemWrite), 
        .addr(ALUResult), 
        .wd(WriteData), 
        .rd(ReadData)
    );

    // ========= 4. HIỂN THỊ (ĐÃ SỬA ĐỔI) =========
    
    // LED Status
    assign LEDG[0] = cpu_clk;      // Nháy theo nút nhấn
    assign LEDG[1] = reset;        // Sáng khi Reset
    assign LEDG[2] = isBEQ & Zero; // Sáng khi Branch Taken
    assign LEDG[3] = isJAL | isJALR; // Sáng khi Jump

    // LEDR: Hiển thị Opcode để debug (PC đã chuyển lên HEX)
    assign LEDR[6:0]   = instr[6:0];   // Opcode
    assign LEDR[17:15] = instr[14:12]; // Funct3

    // --- CẬP NHẬT QUAN TRỌNG: PC LÊN HEX7-HEX6 ---
    // Hiển thị 8 bit thấp của PC (đủ cho chương trình nhỏ)
    // Ví dụ: PC=0 -> 00, PC=4 -> 04, PC=20 -> 14 (Hex)
    hex7seg h7 (PC[7:4], HEX7);
    hex7seg h6 (PC[3:0], HEX6);

    // HEX5-4: ALU Result
    hex7seg h5 (ALUResult[7:4], HEX5);
    hex7seg h4 (ALUResult[3:0], HEX4);

    // HEX3-2: WriteData (RS2)
    hex7seg h3 (WriteData[7:4], HEX3);
    hex7seg h2 (WriteData[3:0], HEX2);

    // HEX1-0: SrcA (RS1)
    hex7seg h1 (SrcA[7:4], HEX1);
    hex7seg h0 (SrcA[3:0], HEX0);

endmodule