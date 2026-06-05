`timescale 1ns / 1ps

module tb_top_core;

    // 1. Khai báo tín hiệu giao tiếp với top_core
    reg CLOCK_50;
    reg [3:0] KEY; // KEY[0]: Reset, KEY[1]: Step (Sẽ bị bypass)
    
    wire [8:0] LEDG;
    wire [17:0] LEDR;
    wire [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7;

    // 2. Kết nối Module top_core (UUT)
    top_core uut (
        .CLOCK_50(CLOCK_50),
        .KEY(KEY),
        .LEDG(LEDG),
        .LEDR(LEDR),
        .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3), 
        .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
    );

    // 3. Tạo Clock hệ thống 50MHz (Vẫn cần để mạch hoạt động nền)
    initial begin
        CLOCK_50 = 0;
        forever #10 CLOCK_50 = ~CLOCK_50;
    end

    // 4. TASK: Step CPU (Bỏ qua Debounce)
    // Thay vì nhấn KEY[1], ta "hack" vào dây tín hiệu bên trong để tạo xung clock cho CPU
    task cpu_tick;
        begin
            // Ép dây manual_clk_clean lên 1 (mô phỏng xung dương)
            force uut.manual_clk_clean = 1; 
            #20; 
            // Ép dây manual_clk_clean xuống 0
            force uut.manual_clk_clean = 0; 
            #20;
            // Nhả ra để tránh lỗi logic nếu cần (dù ở đây ta nắm toàn quyền)
            release uut.manual_clk_clean;
            
            // In thông tin debug sau mỗi bước nhảy
            $display("PC: %2h | Instr: %h | x10(Sum): %d | x11(Ctr): %d | x12(Mem): %d", 
                     uut.PC[7:0], uut.instr, uut.dp.rf.rf[10], uut.dp.rf.rf[11], uut.dp.rf.rf[12]);
        end
    endtask

    // 5. Kịch bản kiểm tra (Test Scenario)
    initial begin
        $display("================ START SIMULATION ================");
        
        // --- Giai đoạn 1: Reset mạch ---
        KEY = 4'b1111; // Key nhả (Active High logic trong code debounce của bạn là Active Low input)
        #50;
        KEY[0] = 0;    // Nhấn Reset (Active Low)
        $display(">> Dang Reset he thong...");
        #100;
        KEY[0] = 1;    // Nhả Reset
        #50;

        // --- Giai đoạn 2: Chạy từng lệnh theo ASM ---
        
        // 1. Chạy 6 lệnh đầu (Logic AND, OR, SLT)
        // addi x1, addi x2, and x3, or x4, slt x5, slt x6
        $display("\n--- TEST LOGIC & SLT ---");
        repeat (6) cpu_tick();

        // Kiểm tra kết quả ngay lập tức
        if (uut.dp.rf.rf[3] === 3) $display("   [PASS] AND: x3 = 3");
        else $display("   [FAIL] AND: x3 = %d (Expected 3)", uut.dp.rf.rf[3]);

        if (uut.dp.rf.rf[5] === 1) $display("   [PASS] SLT: 3 < 15 (True)");
        else $display("   [FAIL] SLT: x5 = %d (Expected 1)", uut.dp.rf.rf[5]);

        // 2. Chạy Vòng lặp tính tổng (Sum 3+2+1)
        // Setup: addi x10, 0; addi x11, 3
        $display("\n--- TEST LOOP (3+2+1) ---");
        cpu_tick(); // addi x10, 0
        cpu_tick(); // addi x11, 3

        $display(">> Bat dau vao Loop...");
        // Loop chạy 3 vòng, mỗi vòng khoảng 4 lệnh (BEQ, ADD, ADDI, JAL) + lệnh thoát BEQ
        // Chạy dư ra một chút khoảng 20 chu kỳ để đảm bảo loop xong
        repeat (20) cpu_tick();

        if (uut.dp.rf.rf[10] === 6) $display("   [PASS] SUM Loop: x10 = 6");
        else $display("   [FAIL] SUM Loop: x10 = %d (Expected 6)", uut.dp.rf.rf[10]);

        // 3. Chạy Memory Test (SW, LW)
        $display("\n--- TEST MEMORY (SW/LW) ---");
        // Lúc này PC đang ở đoạn SW
        cpu_tick(); // sw x10, 84(x0)
        cpu_tick(); // lw x12, 84(x0)

        // Kiểm tra giá trị load lại vào x12
        if (uut.dp.rf.rf[12] === 6) $display("   [PASS] LW Check: x12 = 6");
        else $display("   [FAIL] LW Check: x12 = %d (Expected 6)", uut.dp.rf.rf[12]);

        // Kiểm tra trực tiếp trong RAM (Word addr = 84 / 4 = 21)
        if (uut.dmem_inst.ram[21] === 6) $display("   [PASS] RAM Check: Addr[84] = 6");
        else $display("   [FAIL] RAM Check: Addr[84] = %d", uut.dmem_inst.ram[21]);

        $display("\n================ SIMULATION DONE ================");
        $finish;
    end

    // (Tùy chọn) Dump sóng để xem trên GTKWave / ModelSim
    initial begin
        $dumpfile("cpu_wave.vcd");
        $dumpvars(0, tb_top_core);
    end

endmodule