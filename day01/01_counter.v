// ============================================================
// 01_counter.v —— 第一天的第一个可综合模块
// 8 位同步计数器：同步复位、带使能、带进位输出
// 目的：先把 "always @(posedge clk)" + "非阻塞 <= " 刻进肌肉记忆
// ============================================================
`timescale 1ns/1ps

module counter8 (
    input  wire       clk,     // 时钟
    input  wire       rst_n,   // 同步复位，低有效
    input  wire       en,      // 计数使能，高有效
    output reg  [7:0] cnt,     // 计数值
    output wire       carry    // 溢出到 255 且使能时拉高 1 拍
);

    // 进位：组合逻辑，不要用 always 块
    assign carry = en & (&cnt);   // &cnt 是"归约与"，等价于 cnt == 8'hFF

    // 时序逻辑：只写一件事 —— 下一个时钟沿 cnt 怎么变
    always @(posedge clk) begin
        if (!rst_n) begin
            cnt <= 8'd0;
        end else if (en) begin
            cnt <= cnt + 8'd1;    // 位宽自动回绕，255+1 -> 0
        end
    end

endmodule
