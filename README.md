# Verilog 求职实验室 · Day 01

> 2026-12-30 晚｜目标岗位：合肥君正 NPU / SOC 数字前端 IC 设计
> 今晚只有一条主线：**能编译、能仿真、能自己写出一遍三段式状态机。**

---

## 一、环境（已经装好，你不用再动）

| 项目 | 状态 |
| --- | --- |
| Icarus Verilog 12.0 | 已装，路径 `C:\Users\cook\eda\iverilog\bin`（已加入用户 PATH） |
| vvp 仿真器 | 同目录，已可用 |
| 一键仿真脚本 | `sim.ps1`，本目录下 |
| GTKWave（看波形） | 今晚不装，先用 `$display` 打印，够用 |
| Git 2.56.1（便携版） | 已装 `C:\Users\cook\eda\git\cmd`，已加入用户 PATH，仓库已初始化并提交 |

新开一个 PowerShell 窗口，输入 `iverilog -V` 能看到版本号，就说明 PATH 生效了。

## 二、怎么跑

```powershell
cd C:\Users\cook\Doubao\chats\2026-12-30\new-chat\verilog-lab

# 跑计数器
.\sim.ps1 -Files .\day01\01_counter.v, .\day01\tb_counter.v

# 跑状态机
.\sim.ps1 -Files .\day01\02_traffic_fsm.v, .\day01\tb_traffic_fsm.v
```

不想用脚本，手敲这两行等价：

```powershell
iverilog -g2012 -o build\x.vvp 01_counter.v tb_counter.v
vvp build\x.vvp
```

## 三、Day 01 已经跑通的证据

计数器 7 项检查全过：复位清零、使能挡得住、255 进位、上溢回绕、同步复位归零。
状态机 one-hot 全程合法，行人请求把绿灯从 10 拍压到 6 拍，然后自动循环。

```
  t=106000  GREEN   上一状态持续 10 拍
>> 行人按下请求 ped_req=1
  t=166000  YELLOW  上一状态持续 6 拍      <- 提前切，符合设计
  t=196000  RED     上一状态持续 3 拍
=== PASS：全程 one-hot 正确，状态流转正常 ===
```

## 四、今晚 6 小时排班（自己掐表，别超时）

| 时段 | 干什么 | 完成标志 |
| --- | --- | --- |
| 0:00–1:00 | 读 `01_counter.v` / `02_traffic_fsm.v` 并跑仿真，做下面 4 个"改坏实验" | 4 个现象都看到了、能说出原因 |
| 1:00–2:00 | HDLBits：Getting Started + Basics + Vectors 三组，刷到 30 题 | 30 题绿灯 |
| 2:00–3:00 | **关掉参考文件**，空白新建 `my_fsm.v` 手写三段式，用同一个 tb 跑通 | 自己的 FSM 打印 PASS |
| 3:00–4:00 | 手画 RV32I 五级流水线框图（IF/ID/EX/MEM/WB），标出 PC、RegFile、ALU、旁路 | 一张手拍图 |
| 4:00–4:40 | 给君正三个岗位发打招呼 + 简历加一行项目 | 3 条消息发出去 |
| 4:40–5:40 | 建 GitHub 仓库 `rv32i-core`，push 今天代码，写 README | 仓库有链接 |
| 5:40–6:00 | 写日报（模板在下面） | 一条日报 |

### 四个改坏实验（这一步比多写一个模块更值钱）

1. 把 `02_traffic_fsm.v` 里 `nstate = state;` 这行默认赋值删掉 → 跑仿真看不出问题，但综合会生成锁存器（latch）。记住这条：**组合 always 里必须给默认值。**
2. 把 `timer >= limit - 8'd1` 改成 `timer > limit - 8'd1` → 红灯多亮一拍，打印出来对不上。
3. 把 `cnt <= cnt + 8'd1` 的 `<=` 改成 `=` → 单块仿真常常也"对"，这就是最阴的坑：**时序逻辑只用非阻塞。**
4. 把同步复位改成异步（`always @(posedge clk or negedge rst_n)`）→ 对比复位释放那一拍的差别。

## 五、8 周路线（贴在墙上，别改）

| 周 | 交付物 | 判断标准 |
| --- | --- | --- |
| W1 | 组合/时序基础 + 三段式 FSM + HDLBits 80 题 | 能不看书写出 FSM |
| W2 | RV32I 单周期 CPU（取指、译码、执行、访存、写回） | 能跑 10 条指令的 tb |
| W3 | 改成五级流水线 | 指令吞吐 = 1 IPC |
| W4 | 数据旁路 + 暂停（load-use、分支） | 冒险测试通过 |
| W5 | Yosys 综合 + 面积/时序报告 | 能给出一张综合结果表 |
| W6 | 分支预测 或 乘除法扩展 或 AXI-Lite 接口（选一个） | 有对比数据 |
| W7 | 简历包装 + 项目文档 + GitHub 整理 | 一页 A4 + 仓库 |
| W8 | 投递 + 面试题（setup/hold、CDC、跨时钟、低功耗） | 每场面试有复盘 |

**W2 就要开始投递**，不要等到"学完"。

## 六、君正三条岗位怎么打招呼（一条消息覆盖三个方向）

> 您好，我是 2026 届本科（应用物理学，安徽建筑大学），目前在实习。自学 Verilog 与计算机体系结构，正在做一个 RV32I 五级流水线 CPU 的 RTL 与综合（含旁路与冒险处理）。看到贵司 NPU、SOC 前端、XBurst CPU 三个方向都在招，我的背景更适合哪一条？可以发简历给您评估。

投递顺序：**NPU（写接受无数字前端经验）→ SOC 前端 → XBurst CPU（要求最高）**。同一家公司不重复海投，一条消息问清楚方向。

简历里先占一行，等 W2 有代码再换成真实数据：

> 项目：RV32I 五级流水线 CPU（Verilog）— 独立完成取指/译码/执行/访存/写回五级流水，实现数据旁路与 load-use 暂停，Yosys 综合评估面积与时序

## 七、日报模板（每天 3 行，别写作文）

```
日期：12-30
今天做完：Icarus 环境 + 计数器 + 三段式 FSM 仿真通过 + HDLBits 30 题
今天卡住：xxx（一句话）
明天第一件事：xxx（一句话）
```

## 八、目录约定

```
verilog-lab\            <- 这个目录本身就是 git 仓库根（已 init 并提交 3dd90c7）
  sim.ps1              一键编译+仿真
  day01\               今天的练习（不要删，W1 结束要回看）
  build\               编译产物 .vvp，已写进 .gitignore
  rv32i-core\          W2 开始在这里写 CPU
```

## 九、Git 常用四条（新开终端后直接可用）

```powershell
git status                     # 看改了哪些文件
git add -A; git commit -m "说明"   # 存一个存档点
git log --oneline              # 看历史
git push                       # 推到 GitHub（第一次要先建远程仓库 + 登录）
```

第一次推 GitHub，在你自己的仓库页面上建好空仓库后执行：

```powershell
git remote add origin https://github.com/你的用户名/verilog-lab.git
git push -u origin main
```

会弹窗让你登录 GitHub（授权一次就够）。仓库设成 **Public**，简历上才能贴链接。
