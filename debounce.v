module debounce (
    input wire clk,       // 50MHz clock
    input wire btn_in,    // Nút nhấn (Active Low)
    output reg btn_out    // Tín hiệu sạch (Active High pulse)
);
    reg [19:0] count;
    reg btn_prev;
    wire btn_active_high = ~btn_in; // Đảo ngược vì KEY active low

    always @(posedge clk) begin
        if (btn_active_high == 1'b1) begin
            if (count < 20'hFFFFF) count <= count + 1;
        end else begin
            count <= 0;
        end
        
        // Tạo xung 1 chu kỳ khi nút nhấn ổn định
        if (count == 20'hFFFFF) begin 
            if (btn_prev == 0) btn_out <= 1;
            else btn_out <= 0;
            btn_prev <= 1;
        end else begin
            btn_out <= 0;
            btn_prev <= 0;
        end
    end
endmodule