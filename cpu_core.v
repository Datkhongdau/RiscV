module cpu_core (
    input  wire clk,
    input  wire reset
);

    // =========================
    // INTERNAL WIRES
    // =========================
    wire [31:0] pc;
    wire [31:0] instr;

    // =========================
    // INSTRUCTION MEMORY
    // =========================
    imem imem_inst (
        .addr  (pc),
        .instr (instr)
    );

    // =========================
    // DATAPATH
    // =========================
    datapath dp (
		 .clk(clk),
		 .reset(reset),
		 .instr(instr),

		 .RegWrite(RegWrite),
		 .ALUSrc(ALUSrc),
		 .ALUCtrl(ALUCtrl),
		 .MemWrite(MemWrite),
		 .ResultSrc(ResultSrc),
		 .PCSrc(PCSrc),
		 .ImmSrc(ImmSrc),
		 .isJALR(isJALR),

		 .ReadData(ReadData),

		 .WriteData(WriteData),
		 .ALUResult(ALUResult),
		 .PC(PC),
		 .Zero(Zero)
	);

	 
	 dmem dmem_inst (
		 .clk(clk),
		 .we(MemWrite),
		 .addr(ALUResult),
		 .wd(WriteData),
		 .rd(ReadData)
	);


endmodule
