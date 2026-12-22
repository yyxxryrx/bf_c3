# bf_c3

用 [C3](https://c3-lang.org/) 编写的 Brainfuck 解释器，支持从文件、标准输入和交互式 REPL 读取并执行程序。

## 特性

- 支持全部 8 个 Brainfuck 指令：`>` `<` `+` `-` `.` `,` `[` `]`
- 30,000 字节纸带，初始值全为 0；指针从纸带中间开始，程序可以同时向左、向右移动
- 循环括号按需匹配，并在单次运行中缓存匹配结果
- 支持文件、标准输入（管道/重定向）和交互式 REPL 三种运行方式
- 使用 [clip.c3l](https://github.com/yyxxryrx/clip.c3l) 解析命令行参数

## 构建

### 环境要求

- C3 编译器 `c3c`
- Git（用于获取子模块依赖）

### 获取源码并编译

```bash
git clone --recursive https://github.com/yyxxryrx/bf_c3.git
cd bf_c3
```

如果克隆时没有拉取子模块，执行：

```bash
git submodule update --init --recursive
```

然后编译：

```bash
c3c build
```

构建产物位于 `build/bf_c3`（Windows 下为 `build\bf_c3.exe`）。

也可以使用 `c3c run -- <参数>` 在构建后直接运行，例如：

```bash
c3c run -- program.bf
```

## 使用

```text
bf_c3 [OPTIONS] [FILE]
```

| 参数 | 说明 |
| --- | --- |
| `[FILE]` | Brainfuck 源文件路径；省略时从标准输入读取程序 |
| `-r`, `--repl` | 启动交互式 REPL |
| `-h`, `--help` | 显示帮助 |
| `-V`, `--version` | 显示版本 |

Windows 下请将下文示例中的 `./build/bf_c3` 替换为 `.\build\bf_c3.exe`。

### 从文件运行

```bash
./build/bf_c3 hello.bf
```

### 从标准输入运行

```bash
./build/bf_c3 < hello.bf
# 或者
cat hello.bf | ./build/bf_c3
```

> 程序中的 `,` 指令会从标准输入读取一个字节。如果程序源码本身来自标准输入，源码会被一直读取到 EOF，此时 `,` 读取到的也是 EOF，对应单元会被设为 `0`。需要为程序提供输入时，请将程序保存为文件后通过 `[FILE]` 传入。

### 交互式 REPL

```bash
./build/bf_c3 -r
```

```text
> ++++++++[>+++++++<-]>.
8
>
```

REPL 中每输入一行就执行一段 Brainfuck 程序。纸带和指针状态会在多行之间保留，按 `Ctrl+D`（Windows 下为 `Ctrl+Z` 后回车）触发 EOF 退出。

## 示例

`hello.bf`：

```brainfuck
++++++++[>++++[>++>+++>+++>+<<<<-]>+>+>->>+[<]<-]>>.>---.+++++++..+++.>>.<-.<.+++.------.--------.>>+.>++.
```

运行：

```bash
./build/bf_c3 hello.bf
```

输出：

```text
Hello World!
```

> 每次程序执行结束后，解释器都会额外输出一个换行符（`\n`），因此实际输出末尾会多出一个空行。

## 行为说明

- **纸带**：共 30,000 个字节单元，初始值均为 `0`；指针初始位置为下标 `15000`。
- **指针越界**：指针移动到 `[0, 30000)` 范围之外时，输出 `Index out of the bound` 并返回退出码 `2`。
- **输入**：`,` 从标准输入读取一个字节写入当前单元；遇到 EOF 时写入 `0`。
- **未匹配括号**：执行循环且需要查找匹配括号但找不到时，输出 `left bracket not match` 或 `right bracket not match`，并返回退出码 `1`。
- **其他字符**：除上述 8 个指令外的字符均被忽略，可作为注释使用。
- **输出**：`.` 写入的字节会先进入输出缓冲区，程序结束后统一刷新输出。

## 退出码

| 退出码 | 含义 |
| --- | --- |
| `0` | 执行成功 |
| `1` | 命令行参数错误、文件读取失败或括号不匹配 |
| `2` | 指针越界 |

## 项目结构

```text
src/
├── main.c3      命令行解析、输入来源选择以及 REPL 主循环
├── run.c3       Brainfuck 解释器核心实现
└── util.c3      源码读取与错误处理辅助函数
lib/
└── clip.c3l     命令行解析依赖（Git 子模块）
project.json     C3 项目配置
```

## 许可证

本项目采用 [MIT License](LICENSE)。
