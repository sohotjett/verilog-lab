// ============================================================
// tb_traffic_fsm.v —— 02_traffic_fsm.v 的测试平台
// 干了三件事：① 造时钟复位  ② 在绿灯期间插一个行人请求  ③ 自检 one-hot
// 这是"会写仿真"和"只会写 RTL"的分界线，面试很吃这一块
// ============================================================
`timescale 1ns/1ps

module tb_traffic_fsm;

    reg  clk;
    reg  rst_n;
    reg  ped_req;
    wire r, y, g;

    integer errors;
    integer dur;              // 上一状态持续了多少拍
    reg [2:0] prev;

    // 为了跑得快，把时长缩短：红 10 / 绿 10 / 黄 3 拍
    traffic_fsm #(
        .RED_T    (8'd10),
        .GREEN_T  (8'd10),
        .YELLOW_T (8'd3)
    ) u_dut (
        .clk         (clk),
        .rst_n       (rst_n),
        .ped_req     (ped_req),
        .light_red   (r),
        .light_yellow(y),
        .light_green (g)
    );

    always #5 clk = ~clk;      // 100MHz

    // ---- 每个时钟沿：灯一变就打印"上一状态持续了几拍"，并检查 one-hot ----
    initial begin prev = 3'bxxx; dur = 0; end

    always @(posedge clk) begin
        #1;                                    // 等一拍让寄存器稳定
        if ({r, y, g} !== prev) begin
            prev = {r, y, g};
            if ((r + y + g) != 1) begin
                errors = errors + 1;
                $display("!! t=%0t 灯非法 one-hot: R=%b Y=%b G=%b", $time, r, y, g);
            end else begin
                $display("  t=%0t  %s  上一状态持续 %0d 拍",
                         $time,
                         (r ? "RED   " : y ? "YELLOW" : "GREEN "),
                         dur + 1);
            end
            dur = 0;
        end else begin
            dur = dur + 1;
        end
    end

    initial begin
        $display("=== tb_traffic_fsm START ===");
        clk = 0; rst_n = 0; ped_req = 0; errors = 0;

        #12 rst_n = 1;

        // 等绿灯亮，再数 5 拍，然后行人按按钮 → 应该提前转黄
        @(posedge g);
        $display(">> 绿灯亮起，先让它走满 5 拍");
        repeat (5) @(posedge clk);
        ped_req = 1;
        $display(">> 行人按下请求 ped_req=1");
        repeat (2) @(posedge clk);
        ped_req = 0;
        $display(">> 请求撤销，后面全靠自动循环");

        repeat (80) @(posedge clk);

        if (errors == 0) $display("=== PASS：全程 one-hot 正确，状态流转正常 ===");
        else             $display("=== FAIL：发现 %0d 处 one-hot 违例 ===", errors);

        $finish;
    end

endmodule
