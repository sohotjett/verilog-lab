// ============================================================
// tb_counter.v —— 01_counter.v 的测试平台（testbench）
// testbench 不是硬件：它没有端口，只负责"造时钟 + 灌激励 + 看结果"
// ============================================================
`timescale 1ns/1ps

module tb_counter8;

    reg        clk;
    reg        rst_n;
    reg        en;
    wire [7:0] cnt;
    wire       carry;

    // 例化待测设计（DUT）
    counter8 u_dut (
        .clk   (clk),
        .rst_n (rst_n),
        .en    (en),
        .cnt   (cnt),
        .carry (carry)
    );

    // 时钟：周期 10ns = 100MHz
    always #5 clk = ~clk;

    // 每个时钟沿采一次值，方便肉眼跟踪波形
    always @(posedge clk) begin
        if (rst_n && en && cnt < 8'd4)
            $display("  [edge] t=%0t cnt=%0d", $time, cnt);
    end

    initial begin
        $display("=== tb_counter8 START ===");
        clk = 0; rst_n = 0; en = 0;

        #12 rst_n = 1;                     // 释放复位

        repeat (5) @(posedge clk); #1;
        $display("1) 复位后且 en=0：cnt=%0d  期望 0", cnt);

        en = 1;
        repeat (20) @(posedge clk); #1;
        $display("2) en=1 跑 20 拍：cnt=%0d  期望 20", cnt);

        en = 0;
        repeat (5) @(posedge clk); #1;
        $display("3) en=0 再跑 5 拍：cnt=%0d  期望还是 20（使能真的挡住了）", cnt);

        // 跑到进位：两个分支谁先到谁结束
        en = 1;
        fork
            begin
                @(posedge carry);
                $display("4) carry 第一次拉高：cnt=%0d  期望 255", cnt);
            end
            begin repeat (400) @(posedge clk); end   // 保险，防止永远等不到
        join_any
        disable fork;

        // 再一个沿，确认 255 -> 0 回绕
        repeat (1) @(posedge clk); #1;
        $display("5) 再来一个沿：cnt=%0d  期望 0（上溢回绕）", cnt);

        repeat (3) @(posedge clk); #1;
        $display("6) 再跑 3 拍：cnt=%0d  期望 3", cnt);

        // 同步复位
        rst_n = 0;
        @(posedge clk); #1;
        $display("7) 同步复位后：cnt=%0d  期望 0", cnt);
        rst_n = 1;

        $display("=== tb_counter8 DONE ===");
        $finish;
    end

endmodule
