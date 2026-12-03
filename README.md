# micro:bit 学习套件资料

micro:bit 学习套件 A / B(2) / C 套餐的配套资料，已**去除压缩密码**并重新打包为 RAR5 分卷。

## 下载

全部文件以分卷形式存放在 [Releases](https://github.com/qyr0721/microbit-learning-kit/releases/latest) 中，单个分卷 500 MB：

| 套餐 | 分卷 | 解压后大小 | 文件数 |
| --- | --- | --- | --- |
| A 套餐 | `microbit-A.part1~4.rar`（4 卷） | 1.9 GB | 6347 |
| B（2）套餐 | `microbit-B2.part1~4.rar`（4 卷） | 2.0 GB | 143 |
| C 套餐 | `microbit-C.part1~2.rar`（2 卷） | 598 MB | 56 |

各分卷的 SHA-256 见仓库内 [`SHA256SUMS.txt`](SHA256SUMS.txt)，上传后已与 GitHub 记录的摘要逐一核对，全部一致。

## 解压

**关键：只需要对每个包的第 1 卷操作，WinRAR / 7-Zip / unrar 会自动按顺序读取后续分卷。**

```bash
# WinRAR（Windows，双击也可）
"C:\Program Files\WinRAR\UnRAR.exe" x microbit-A.part1.rar

# 7-Zip
7z x microbit-A.part1.rar

# Linux / macOS
unrar x microbit-A.part1.rar
```

分卷必须放在同一目录下，缺任何一卷都无法解压。

校验：

```bash
# Linux / macOS
sha256sum -c SHA256SUMS.txt
# Windows PowerShell
Get-FileHash microbit-A.part1.rar -Algorithm SHA256
```

## 内容结构

### A 套餐（入门 + 开发环境）

```
1.学前先看            硬件介绍、接线总览
2.开发环境            7351 项，MakeCode / Python / 驱动 / 工具链
3.案例程序            说明文件
4.视频教程            第 1~4 讲（开发前准备、电脑端与手机端搭建、软件介绍）
5.实验接线图          说明文件
6.面包板接线软件
7.配套数据手册        26 份
8.赠送资料            （空壳，仅 3 项）
9.其他开发辅助软件
10.Scratch 互动编程
```

### B（2）套餐（进阶实验，第 15 讲起）

```
3.案例程序    106 项   第 15 讲 雨滴检测 → 第 20 讲 声音传感器 …
4.视频教程     67 项   与案例同讲次，含原理图
5.实验接线图   39 项
```

### C 套餐

```
3.案例程序     43 项
4.视频资料     28 项
5.实验接线图   15 项
```

## 已知缺失

- **B（1）套餐未收录**：内容为第 1~14 讲的案例、视频与接线图，B（2）从第 15 讲开始，因此中间有断档。
- **赠送资料（374 MB）未收录**：原始包设置了独立密码，现有密码均无法解开，90 个文件的数据全部加密。

## 说明

- 分卷采用 RAR5 的「仅存储」模式（`-m0`），不做二次压缩，包内数据与原始解压结果逐字节一致。
- 资料版权归原作者 / 教材出版方所有，此处仅作个人学习备份，请勿用于商业传播。
- 整理日期：2026-12-03。
