// ============================================================
// 02_traffic_fsm.v —— 三段式状态机（面试必问，今晚必须默写出来）
// 结构：① 状态寄存器  ② 次态组合逻辑  ③ 输出寄存器
// 功能：红/绿/黄三态循环，绿灯期间收到行人请求可以提前切黄
// ============================================================
`timescale 1ns/1ps

module traffic_fsm #(
    parameter RED_T    = 8'd20,   // 红灯持续拍数
    parameter GREEN_T  = 8'd20,   // 绿灯持续拍数
    parameter YELLOW_T = 8'd5     // 黄灯持续拍数
)(
    input  wire clk,
    input  wire rst_n,
    input  wire ped_req,          // 行人过街请求，高有效
    output reg  light_red,
    output reg  light_yellow,
    output reg  light_green
);

    // ---------- 状态编码：用 localparam，别写魔法数字 ----------
    localparam S_RED    = 2'd0,
               S_GREEN  = 2'd1,
               S_YELLOW = 2'd2;

    reg [1:0] state;      // 现态
    reg [1:0] nstate;     // 次态
    reg [7:0] timer;      // 本状态已持续拍数

    // 当前状态的持续时长（组合）
    wire [7:0] limit = (state == S_RED)    ? RED_T :
                       (state == S_GREEN)  ? GREEN_T : YELLOW_T;

    // ---------- ① 状态寄存器 ----------
    always @(posedge clk) begin
        if (!rst_n) state <= S_RED;
        else        state <= nstate;
    end

    // ---------- ② 次态逻辑（纯组合，用阻塞赋值 =） ----------
    always @(*) begin
        nstate = state;                   // 默认保持，防锁存器
        case (state)
            S_RED:    if (timer >= limit - 8'd1) nstate = S_GREEN;

            S_GREEN:  if (ped_req && timer >= 8'd5) nstate = S_YELLOW;  // 提前切
                      else if (timer >= limit - 8'd1) nstate = S_YELLOW;

            S_YELLOW: if (timer >= limit - 8'd1) nstate = S_RED;

            default:  nstate = S_RED;
        endcase
    end

    // ---------- 计时器 ----------
    always @(posedge clk) begin
        if (!rst_n)                timer <= 8'd0;
        else if (nstate != state)  timer <= 8'd0;   // 换状态就清零
        else                       timer <= timer + 8'd1;
    end

    // ---------- ③ 输出寄存器（三段式的第三段，输出无毛刺） ----------
    always @(posedge clk) begin
        if (!rst_n) begin
            light_red    <= 1'b1;
            light_yellow <= 1'b0;
            light_green  <= 1'b0;
        end else begin
            light_red    <= (nstate == S_RED);
            light_yellow <= (nstate == S_YELLOW);
            light_green  <= (nstate == S_GREEN);
        end
    end

endmodule
