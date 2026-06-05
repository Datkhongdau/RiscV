`timescale 1ns/1ps

module cpu_tb;

    reg clk;
    reg reset_n; // KEY[0] là active low
    
    // Gọi top_core với tham số SIMULATION = 1 để chạy nhanh
    top_core #( .SIMULATION(1) ) uut (
         .CLOCK_50(clk),
         .KEY({3'b111, reset_n}), // KEY[0]
         .LEDG(),
         .LEDR(),
         .HEX0(), .HEX1(), .HEX2(),
         .HEX3(), .HEX4(), .HEX5()
    );

    // Tạo clock 50MHz giả lập
    always #10 clk = ~clk; 

    // Các task check_reg, check_mem GIỮ NGUYÊN như cũ
    // Lưu ý: Đường dẫn uut.dp.rf.rf[r] vẫn đúng nếu bạn đặt tên instance là 'dp' và 'rf'

    // =========================
    // TASK: CHECK REG
    // =========================
    task check_reg;
        input integer r;
        input integer exp;
        begin
            // Chờ một chút để tín hiệu ổn định
            #1; 
            if (uut.dp.rf.rf[r] === exp)
                $display("[PASS] x%0d = %0d", r, exp);
            else begin
                $display("[FAIL] x%0d expected %0d got %0d",
                          r, exp, uut.dp.rf.rf[r]);
                $stop;
            end
        end
    endtask
    
    // task check_mem giữ nguyên...

    initial begin
        $display("===== FULL CPU TEST START =====");

        clk = 0;
        reset_n = 0; // Nhấn Reset
        #50;
        reset_n = 1; // Thả Reset

        // ---------------------------------------------------------
        // 1. Kiểm tra ADDI x1, x0, 5 (Tại PC=0)
        // ---------------------------------------------------------
        // Chờ đến khi PC nhảy sang 4 (nghĩa là lệnh tại PC=0 đã chạy xong)
        wait(uut.PC === 32'h4); 
        #1; // Chờ thêm 1 xíu để dữ liệu ổn định hẳn
        check_reg(1, 5); // Lúc này x1 phải bằng 5

        // ---------------------------------------------------------
        // 2. Kiểm tra ADDI x2, x0, 10 (Tại PC=4)
        // ---------------------------------------------------------
        // Chờ đến khi PC nhảy sang 8 (lệnh tại PC=4 xong)
        wait(uut.PC === 32'h8); 
        #1;
        check_reg(2, 10); // Lúc này x2 phải bằng 10

        // ---------------------------------------------------------
        // 3. Kiểm tra ADD x3, x1, x2 (Tại PC=8) -> 5 + 10 = 15
        // ---------------------------------------------------------
        wait(uut.PC === 32'hC);
        #1;
        check_reg(3, 15);

        // ---------------------------------------------------------
        // 4. Kiểm tra SUB x4, x3, x1 (Tại PC=C) -> 15 - 5 = 10
        // ---------------------------------------------------------
        wait(uut.PC === 32'h10);
        #1;
        check_reg(4, 10);

        // ---------------------------------------------------------
        // 5. Kiểm tra SW x4, 0(x0) (Tại PC=10) -> Mem[0] = 10
        // ---------------------------------------------------------
        wait(uut.PC === 32'h14);
        #1;
        // Kiểm tra bộ nhớ (cần truy cập vào bên trong dmem)
        if (uut.dmem_inst.ram[0] === 10)
            $display("[PASS] MEM[0] = 10");
        else
            $display("[FAIL] MEM[0] expected 10 got %0d", uut.dmem_inst.ram[0]);

        // ---------------------------------------------------------
        // 6. Kiểm tra LW x5, 0(x0) (Tại PC=14) -> x5 = Mem[0] = 10
        // ---------------------------------------------------------
        wait(uut.PC === 32'h18);
        #1;
        check_reg(5, 10);

        // ---------------------------------------------------------
        // 7. Kiểm tra BEQ x5, x4, label (Tại PC=18)
        // ---------------------------------------------------------
        wait(uut.isBEQ === 1);   // Chờ tín hiệu báo lệnh Branch
        wait(uut.PC !== 32'h18); // Chờ PC thay đổi
        #1;
        
        if (uut.PC === 32'h24) begin
             $display("[PASS] BEQ Taken correctly to 0x24");
             $display("--> Continuing simulation to observe execution at 0x24...");
        end else begin
             $display("[FAIL] Jumped to wrong address: %h", uut.PC);
        end

        // --- CHẠY THÊM ĐỂ XEM TIẾP ---
        // Chúng ta chờ thêm vài chu kỳ nữa để xem CPU làm gì tại 0x24
        // (Ví dụ: Nếu code tại 0x24 là vòng lặp vô tận, PC sẽ đứng im hoặc nhảy về cũ)
        
        #500; // Chạy thêm 500ns nữa (đủ cho khoảng 2-3 lệnh tiếp theo nếu có)
        
        $display("🎉 FINISH EXTENDED SIMULATION at PC = %h", uut.PC);
        $stop;
    end

endmodule