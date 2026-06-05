module clock_div #(parameter MAX_COUNT = 25_000_000) ( // Mặc định là 25 triệu cho mạch thật
    input  wire clk,
    input  wire reset,
    output reg  clk_out
);
    reg [25:0] cnt;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            cnt     <= 0;
            clk_out <= 0;
        end else begin
            cnt <= cnt + 1;
            // Dùng tham số MAX_COUNT thay vì số cứng
            if (cnt >= MAX_COUNT) begin 
                clk_out <= ~clk_out;
                cnt <= 0;
            end
        end
    end
endmodule