// 本文档采用 知识共享 署名-非商业性使用-相同方式共享 4.0 国际许可协议 (CC BY-NC-SA 4.0) 进行许可。
// 详情请参阅：https://creativecommons.org/licenses/by-nc-sa/4.0/deed.zh-hans

#set page(
  paper: "a4",
  margin: (x: 0.3cm, y: 0.3cm),
)

#set text(
  font: ("JetBrainsMono NF", "Noto Sans CJK SC"),
  size: 5.5pt,
  weight: "regular",
)

#set par(spacing: 0.4em)

#show: columns.with(3, gutter: 2pt)

#show heading: it => {
  let font-size = if it.level == 1 { 6pt } else { 6pt }

  if it.level == 1 {
    block(
      fill: luma(230),
      width: 100%,
      inset: 2pt,
      radius: 2pt,
      above: 0.1em,
      below: 0.1em,
      text(size: font-size, weight: "bold", it.body),
    )
  } else if it.level == 2 {
    block(
      width: 100%,
      inset: (bottom: 2pt, top: 2pt),
      stroke: (bottom: 0.5pt + black),
      above: 0.1em,
      below: 0.5em,
      text(size: font-size, weight: "bold", it.body),
    )
  } else {
    block(
      above: 0.4em,
      below: 0.4em,
      text(size: 6.2pt, weight: "bold", it.body),
    )
  }
}

#show raw: it => {
  if it.block {
    set text(font: "JetBrainsMono NF", size: 6pt)
    rect(
      fill: luma(240),
      inset: 2pt,
      radius: 1pt,
      stroke: none,
      width: 100%,
      it,
    )
  } else {
    set text(font: "JetBrainsMono NF", size: 5.5pt)
    box(
      fill: luma(100%),
      inset: (x: 0.5pt),
      outset: (y: 0pt),
      it,
    )
  }
}

#set list(indent: 2pt, marker: ([•], [--]))
#show list: set block(spacing: 4pt)

= 1. 计算机系统漫游

== C语言编译的过程

`hello.c`$arrow.r^("cpp预处理")$`hello.i`$arrow.r^("cc1编译")$`hello.s`$arrow.r^("as汇编")$`hello.o`$arrow.r^("ld链接")$`hello`

- `gcc`预处理`-E`,编译`-S`,汇编`-c`,链接无参数

= 2. 数据表示

- Dec转Bin 分解为2的n次幂，1后面跟n个0
- 字长: 64bit 32bit 代表通用寄存器位数
- 16进制取反码：每位用F减去

// $(21)_(10) &= 2^4 + 2^2 + 2^0 \
// &= (10000)_(2) + (100)_(2) + (1)_(2) \
// &= (10101)_(2)$

== Dec小数转Bin小数(可能无限循环)

乘2取整, e.g. : 1.25 , 分离小数部分得： 0.25

$0.25 * 2 &= 0.5 quad& text(取) 0 text(余) 0.5$

$0.5 * 2 &= 1.0 quad& text(取) 1 text(余) 0$

从上往下：$(1.25)_(10) = (1.01)_(2)$

== 端序: 以*字节*为单位的顺序

e.g.: (i32) 0x1A3CFF12

#table(
  columns: (auto, auto, auto, auto),
  inset: 2pt,
  align: center,
  stroke: 0.5pt,
  table.header([], [小端序], [大端序], []),
  [低地址], [`12 FF 3C 1A`], [`1A 3C FF 12`], [高地址],
)

== 布尔代数，分清位运算和逻辑运算

- `&` / $and$与： `1 & 1 = 1`  `0 & ? = 0`
- `|` / $or$或： `1 | ? = 1`  `0 | 0 = 0`
- `~` / $not$非： 反转
- `^` / $xor$异或： 不相同 $=> 1$，相同 $=> 0$
- 注意：位运算优先级低于关系运算(><)，高于逻辑运算
- 逻辑运算： `&&`与，`||`或，`!`非，按位运算结果非0为真(1)0为假(0)
- 短路求值： 逻辑与`&&`左假则假不算右，逻辑或`||`左真则真不算右

== 左/右移

- 算术右移： （高位填符号） `0b10010101 >> 4 == 0b11111001`
- 逻辑右移： （高位填0） `0b10010101 >> 4 == 0b00001001`
- 注意：优先级低于算术运算，高于位运算

== 负数补码 = 正数的反码(非运算结果) + 1

// $(1)_(10) &= (00000001)_(2) quad text("假设为i8") \
// text("取反码") &= (11111110)_(2) \
// +1 &= (11111111)_(2) \
// text("验证") (00000001)_(2) &+ (11111111)_(2) = (00000000)_(2)$

== 整数

- 有符号和无符号比较时按无符号比较，注意`sizeof()`返回`size_t`是无符号机器字长类型
- 短整数和长整数比较按长整数比较(优先)
- 掩码判断第n位是否为1: `x & (1 << n) != 0`，注意n从0开始

=== 表示范围，$n$为位数

- 有符号数:`-2^(n-1)` 到 `2^(n-1)-1`
- 无符号数: `0` 到 `2^n - 1`

=== 溢出

- 有符号溢出：(正溢)正+正=负，(负溢)负+负=正
- 无符号溢出：大+大=小
- 加法满足结合律和交换律

== IEEE 754浮点数

- 浮点数转i32溢出是未定义行为，通常返回TMin(0x80000000)

#table(
  columns: (auto, auto, auto, auto, auto),
  inset: 2pt,
  align: center,
  stroke: 0.5pt,
  table.header([高地址], [`s`], [`exp`], [`frac`], [低地址]),
  [`f32`], [31=>1bit], [30\~23=>8bit], [22\~0=>23bit], [0],
  [`f64`], [63=>1bit], [62\~52=>11bit], [51\~0=>52bit], [0],
)

$V = (-1)^s * M * 2^E$

#grid(
  columns: (1fr, auto),
  column-gutter: 0pt,
  [
    - `s`: 符号位 1负 0正
    - `exp`: 阶码(无符号数)
  ],
  [
    - $"Bias"$: $2^(k-1) - 1$ $k$是阶码的位数
    - `frac`: 尾数
  ],
)
- $M$: 规格化时$M =$`frac`+1,非规格化时$M =$`frac`

#columns(2, gutter: 0pt)[
  === 规格化数

  阶码不全为`0`时

  - $E$ = `exp` - $"Bias"$
  - $M =$ `frac`+1

  #colbreak()

  === 非规格化数，表示非常接近0的数

  阶码全为`0`时

  - $E$ = `1` - $"Bias"$
  - $M =$ `frac`+0
]

非规格化数固定用`1`减的原因： 可以从非规格化值平滑转换到规格化值

=== 特殊值

- `inf`: `exp`全为`1`，`frac`全为`0`, 无穷大，有符号
- `NaN`: `exp`全为`1`，`frac`不全为`0`, 未定义(如0除0，无穷减无穷，负数sqrt)

=== 手工转换浮点数

e.g.: 将 $(10.2)_(10)$转为`f32` （规格化）

$10.2 = (1010.0011...)_(2) = (1.0100011... times 2^((3)_(10)))_(2)$

$s = 0$, $"Bias"$ = 127, $E = 3 + 127 = 130 = (10000010)_(2)$
- 取`frac`前23位：`01000110011001100110011`
- 组合：`0 10000010 01000110011001100110011`
\= `0x41233333`, 内存表示:（小端序存储为`33 33 23 41`）

=== 向最近偶数舍入

- 舍入位：最后一位要保留的位的下一位
- 守卫位：舍入位的下一位
- 粘滞位：守卫位之后的所有位的逻辑或
- 舍入规则：
  - 若舍入位为0，则直接截断
  - 若舍入位为1，且守卫位和粘滞位至少有一位为1，则向上进1
  - 若舍入位为1，且守卫位和粘滞位均为0，则看最后一保留位是奇数还是偶数，奇数则向上进1，偶数则直接截断

=== 间距(步长)

- 最大值间距: 2的负(frac位数+Bias)次方
- 最小值间距: 2的负(1-Bias+frac位数)次方
- 非规格化间距(恒定): 等于规格化最小值间距

=== 临界值

- 0: 有+0和-0两种表示，均为`exp`和`frac`全0
- 最小正规格化数`exp=1,frac=0`: 2^{1-Bias}
- 最大非规格化数`exp=0,frac=`全1: (1-2^{-frac位数})\*2^{1-Bias}

=== 上下溢

- 上溢: 超过最大可表示数，`exp`计算$>= 255$，变为`inf`
- 下溢: 低于最小可表示数，`exp`和`frac`均为0则变为`0`，`exp`为0`frac`不为0则非规格化数

== Unicode

- UTF-8: 变长编码，1-4字节，无大小端序
- UTF-16: 变长编码，2或4字节，有大小端序
- UTF-32: 定长编码，4字节，有大小端序

=== UTF-8编码规则

#table(
  columns: (auto, auto, auto, auto, auto),
  inset: 2pt,
  align: center,
  stroke: 0.5pt,
  table.header([范围U+], [1st], [2nd], [3rd], [4th]),
  [#text(size: 6pt)[00-7F]], [0xxxxxxx], [], [], [],
  [#text(size: 6pt)[080-7FF]], [110xxxxx], [ 10xxxxxx], [], [],
  [#text(size: 6pt)[0800-FFFF]], [1110xxxx], [10xxxxxx], [10xxxxxx], [#text(size: 5pt)[(常用汉字区)]],
  [#text(size: 5pt)[10000-10FFFF]], [11110xxx], [10xxxxxx], [10xxxxxx], [10xxxxxx],
)

e.g.: 编码"字": U+5B57

- 范围: U+0800-U+FFFF, 用3字节表示
- 二进制: (0101 1011 0101 0111)
- 使用3字节的模板: `1110xxxx 10xxxxxx 10xxxxxx`
- 按模板填充: `11100101 10110101 10010111` = `E5 BD 97`

= 程序的机器级表示，汇编(AT&T语法)

相同的`??`寄存器操作的是同一块存储单元，但位宽不同

== 寄存器大小

- 字母型寄存器(16位是原名，字母不够用x补): `rax`: 64位, `eax`: 32位, `ax`: 16位, `al`: 8位低, `ah`: 8位高
- 数字型寄存器: `r12`: 64位, `r12d`: 32位, `r12w`: 16位, `r12b`: 8位

== 有特殊用途的寄存器

- `%rax`: 存放函数返回值；系统调用号传参
- `%rsp`: 栈指针，指向当前栈顶位置
- `%rbp`: 基址指针，指向当前栈帧底部
- `%rip`: 指向下一条指令的地址，`call`和`ret`会修改它

=== 函数参数传递寄存器

- 64位程序: 按顺序依次用`%rdi`, `%rsi`, `%rdx`, `%rcx`(系统调用使用`%r10`), `%r8`, `%r9`，之后参数用栈传递
- 32位程序: 全部用栈传递(Linux x86-32)

== 常用指令

- `mov %src, %dst`: 将`%src`的值复制到`%dst`
- `push %src`: 将`%src`的值压入栈顶，`%rsp`会减8
- `pop %dst`: 将栈顶值弹出到`%dst`，`%rsp`会加8
- `lea (%src), %dst`: 计算`%src`的地址并存入`%dst`，不访问内存
- `call label`: 调用函数，跳转到`label`处执行，会自动将下一条指令地址压入栈中，栈会减机器字长(64位时为8)
- `ret`: 从函数返回，弹出栈顶地址到`%rip`
- `leave`: 销毁栈帧，等同于`mov %rbp, %rsp`和`pop %rbp`
- `$imm`: 立即数，常数值，如`$5`表示数字5
- `syscall`: 系统调用，用`%rax`传调用号

== 条件跳转

=== 标志位

#table(
  columns: (auto, auto, auto),
  inset: 2pt,
  align: center,
  stroke: 0.5pt,
  table.header([标志位], [含义], [置1时结果满足的条件]),
  [`ZF`], [零], [结果为0],
  [`SF`], [负], [结果最高位为1],
  [`CF`], [无符号进位], [无符号运算有进位],
  [`OF`], [有符号溢出], [有符号运算溢出],
  [`PF`], [偶], [最低字节中1的个数为偶数],
)

`cmp %aaa, %bbb` 计算 `%bbb` - `%aaa` 但不保存结果，只更新标志位

// - `ZF=1`
// - `< 0` (有符号) $=>$ `SF=1`
// - `%bbb` - `%aaa` 有符号溢出 $=>$ `OF=1`
// - `%bbb` < `%aaa` (无符号) $=>$ `CF=1` $>=$则为0

无符号：对`CF`和`ZF`进行逻辑上的组合即可

有符号： `SF != OF` 表示小于,相等则$>=$，以`SF`和`OF`的关系为单位与`ZF`进行逻辑组合

`test %aaa, %bbb` 类似 `and` 但不保存结果，只更新标志位

- 特殊：`CF`和`OF`均清0
// #columns(2, gutter: 0pt)[
//   - 结果为0 $=>$ `ZF=1`
//   - `SF`=结果的最高位
//   #colbreak()
//   - `CF`和`OF`均清0
//   - `PF`也会被更新
// ]
=== 常用条件跳转指令

指令格式为`j?? label或地址`

第一个`?`: 不: not, 或者空着

第二个`?`:

- 大于: greater(有符号)，above(无符号)
- 小于: less(有符号)，below(无符号)
- 等于: equal
- 还可以直接判断标志位`jz`,`jnc`等,`jpo=jnp`,`jpe=jp`

e.g.: 有符号不大于 $=>$ `jng` (not greater)或者`jle`

== lea指令的特殊用法

`lea`指令可以用来进行某些简单算术运算，效率更高：

`lea (%base, %index, scale), %dst`意思是计算`%base + %index * scale`并存入`%dst`

- 加法: `lea (%src1, %src2, 1), %dst` 计算 `%src1 + %src2`
- 乘法: `lea (%src, %src, n), %dst` 计算 `%src * (n + 1)`，`n`只能是1、2、4、8
- 地址计算: `lea 8(%base), %dst` 计算 `%base + 8`

== 地址访问

- 直接寻址: `mov 0x114514, %dst` 将地址`0x114514`处的值复制到`%dst`
- 寄存器间接寻址: `mov (%rax), %dst` 以`%rax`的值作为地址，将其处值复制到`%dst`
- 基址加偏移寻址: `mov 8(%rbp), %dst` 以`%rbp + 8`作为地址，将其处值复制到`%dst`
- 基址加变址寻址: `mov (%rbx, %rcx, 4), %dst` 以`%rbx + %rcx * 4`作为地址，将其处值复制到`%dst`，注意跟`lea`的区别，`lea`会直接将计算结果复制，不访问其处的值
- `d(b,i,s)`: `d`只能是立即数, `b`任何寄存器, `i`除`%rsp`外寄存器, `s`只能1,2,4,8

== 宽度指令

`xxx?`格式的指令 `xxxb`8位，`xxxw`16位，`xxxl`32位(特殊，64下会将目标*寄存器*的高32位清0)，`xxxq`64
- `movl $0x12345678, (%rsp)` 内存布局：

#grid(
  columns: (auto, 1fr),
  column-gutter: 2pt,
  table(
    columns: (auto, auto, auto, auto, auto),
    inset: 2pt,
    align: center,
    stroke: 0.5pt,
    table.header([地址], [`0x1000`], [`0x1001`], [`0x1002`], [`0x1003`]),
    [内容], [`0x78`], [`0x56`], [`0x34`], [`0x12`],
  ),
  [假设`%rsp` = `0x1000`],
)

== 扩展指令(小宽度复制到大宽度)

格式：`xxx???`，第一个为扩展方法`s`或`z`，第二三分别为源和目标的宽度

- `movswl`: 带符号扩展，32位目标剩余高位按16位源的符号位填充
- `movzbq`: 0扩展，64位目标剩余高位全部填0

== 条件传送`cmov?? %src, %dst`，`??`同条件跳转，不支持8位

== 栈操作

- 栈向低地址增长，`push`*后*`%rsp`减8，`pop`*后*`%rsp`加8
- 在栈上分配空间: `sub $size, %rsp`
- 释放栈空间: `add $size, %rsp`

== 函数调用约定

x86-64

- 调用者保存寄存器: `%rax`, `%rcx`, `%rdx`, `%rsi`, `%rdi`, `%r8`-`%r11`，由调用者负责在调用前保存和调用后恢复，函数内可以随便用
- 被调用者保存寄存器: `%rsp`, `%rbx`, `%rbp`, `%r12`-`%r15`，由函数自行保护和恢复，调用者不负责

== 被加数：结果存到哪哪就是被加数

== 各种计算指令

#grid(
  columns: (1fr, auto),
  column-gutter: 2pt,
  [
    - `add`: 加法
    - `sub`: 减法
    - `imul`: 有符号乘法
    - `mul`: 无符号乘法
  ],
  [
    - `sh?`: 逻辑左l/右移r(补0)
    - `sa?`: 算术左l/右移r(补符号)
    - `ro?`: 循环左l/右r移
  ],
)
- `neg`: 取相反数，会设置标志位`CF=1`(非0时)和`OF`

== GDB调试常用命令

#columns(2, gutter: 2pt)[
  - `break <func>`: 设置断点
  - `run <args>`: 运行程序并传参
  - `n`/`s`: 单步执行(不/进函数)
  - `x/<fmt> <addr>`: 查看内存，`fmt`格式如`8x`
  #colbreak()
  - `c`: 继续执行直到下一个断点
  - `p <var>`: 打印变量值
  - `i reg`: 查看寄存器状态
  - `i proc map`: 查看内存映射
  - `layout asm`: 查看汇编代码布局
]

// == 运行时栈帧布局
// #box(
//   rotate(
//     -90deg,
//     reflow: true,
//     image(
//       "assets/ch03/rt_stack.png",
//     ),
//   ),
//   height: 140pt,
// )
//
== 结构体对齐

- 成员起始地址 % 成员*类型*大小 == 0，成员前填充空字节对齐
- 结构体大小 % 最大成员*类型*大小 == 0，结构体末尾填充空字节
- 从大到小排最省空间

== 操作数

- `mov %src, %dst`中`%src`是源操作数，`%dst`是目标操作数
- 操作数类型有：寄存器、立即数、内存引用

== 攻击

- 栈溢出: 覆盖返回地址，跳转到恶意代码
- 格式化字符串漏洞: 利用`%n`写任意地址
- 使用后释放: 重复释放或使用已释放内存

== 防御

- 栈保护(金丝雀): 在栈帧中插入随机值，检测是否被篡改，`--fstack-protector`
- 地址空间布局随机化(ASLR): 随机化内存地址
- 数据执行保护(DEP): 标记内存区域为不可执行，防注入
- 主动检测缓冲区长度，防止溢出

= 4. 处理器体系结构,虚构Y86

- 超标量CPU平均时钟周期小于1

== Y86 ISA规范&阶段流程，变长指令阴影不占大小
#let diagonal-tiling = tiling(size: (5pt, 5pt))[
  #line(start: (0%, 0%), end: (100%, 100%), stroke: 0.7pt + black)
]
#grid(
  columns: (55%, 1fr),
  // 给左侧固定一个百分比宽度，防止挤压右侧
  column-gutter: 2pt,

  // --- 左侧列：指令表 + 寄存器表 ---
  stack(
    spacing: 2pt,
    // 1. 指令结构表
    table(
      columns: (auto, auto, auto, auto, auto, auto),
      inset: 2pt,
      align: center + horizon,
      stroke: 0.5pt,
      table.header([指令], [icode], [ifun], [rA], [rB], [valC]),
      [大小], [半], [半], [半], [半], [8],
      [halt],
      [0],
      [0],
      table.cell(fill: diagonal-tiling)[],
      table.cell(fill: diagonal-tiling)[],
      table.cell(fill: diagonal-tiling)[],
      [nop],
      [1],
      [0],
      table.cell(fill: diagonal-tiling)[],
      table.cell(fill: diagonal-tiling)[],
      table.cell(fill: diagonal-tiling)[],
      [rrmovq], [2], [0], [rA], [rB], table.cell(fill: diagonal-tiling)[],
      [irmovq], [3], [0], [F], [rB], [valC],
      [rmmovq], [4], [0], [rA], [rB], [valC],
      [mrmovq], [5], [0], [rA], [rB], [valC],
      [OPq], [6], [ifun], [rA], [rB], table.cell(fill: diagonal-tiling)[],
      [j??], [7], [ifun], table.cell(fill: diagonal-tiling)[], table.cell(fill: diagonal-tiling)[], [valC],
      [call], [8], [0], table.cell(fill: diagonal-tiling)[], table.cell(fill: diagonal-tiling)[], [valC],
      [ret],
      [9],
      [0],
      table.cell(fill: diagonal-tiling)[],
      table.cell(fill: diagonal-tiling)[],
      table.cell(fill: diagonal-tiling)[],
      [pushq], [A], [0], [rA], [F], table.cell(fill: diagonal-tiling)[],
      [popq], [B], [0], [rA], [F], table.cell(fill: diagonal-tiling)[],
    ),

    // 2. 寄存器表第一行
    table(
      columns: (12pt, ..(1fr,) * 8),
      // 使用 1fr 让单元格平分左侧剩余宽度
      inset: 2pt,
      align: center,
      stroke: 0.5pt,
      [R], [`rax`],
      [`rcx`], [`rdx`],
      [`rbx`], [`rsp`],
      [`rbp`], [`rsi`],
      [`rdi`], [code],
      [0], [1],
      [2], [3],
      [4], [5],
      [6], [7],
    ),

    // 3. 寄存器表第二行
    table(
      columns: (12pt, ..(1fr,) * 8),
      inset: 2pt,
      align: center,
      stroke: 0.5pt,
      [R], [`r8`],
      [`r9`], [`r10`],
      [`r11`], [`r12`],
      [`r13`], [`r14`],
      [无], [code],
      [8], [9],
      [A], [B],
      [C], [D],
      [E], [F],
    ),

    text("注意访存阶段不可使用valB,写回只能用valE/M；valB永远是被操作数，非空执行阶段valB必须出现"),
  ),

  // --- 右侧列：阶段流程 ---
  [
    #table(
      columns: (auto, auto),
      inset: 2pt,
      align: (center, left + horizon),
      stroke: 0.5pt,
      table.header([阶段], [操作SEQ]),
      [取指],
      [$"icode":"ifun"<-M_1["PC"]$ \ $"rA":"rB" <- M_1["PC"+1]$ \ $"valC" <- M_8["PC"+2]$, $"valP" <- "PC"+("指令长")$],

      [译码], [$"valA" <- R["rA"]$(或$R["%rsp"]$若栈或调用) \ $"valB" <- R["rB"]$ (或 $R["%rsp"]$ 若为栈操作)],
      [执行], [$"valE" <- "valB/A/C"$计算 或 $"valB" plus.minus 8$ (栈指针) Set CC],
      [访存], [$"valM" <- M_8["valE/A"]$ \ $M_8["valE"] <- "valA/P"$],
      [写回], [$R["rA"] <- "valE/valM"$ \ $R["%rsp"] <- "valE"$ (若更新rsp)],
      [更PC], [$"PC" <- "valC/M/P"$],
    )
    - `valA`: 存入内存的数据或弹出的地址
    - `valB`: 基址或当前栈指针
    - 条件码：`ZF`,`SF`,`OF`

  ],
)
- 程序状态：`AOK`: 正常，`HLT`: 停机，`ADR`: 非法地址，`INS`: 非法指令
// #grid(
//   columns: (auto, 1fr),
//   column-gutter: 2pt,
//   table(
//     columns: (auto, auto, auto, auto, auto, auto),
//     inset: 2pt,
//     align: center,
//     stroke: 0.5pt,
//     table.header([指令], [icode], [ifun], [rA], [rB], [valC]),
//     [大小], [半], [半], [半], [半], [8],
//     [halt], [0], [0], [], [], [],
//     [nop], [1], [0], [], [], [],
//     [rrmovq], [2], [0], [rA], [rB], [],
//     [irmovq], [3], [0], [], [rB], [valC],
//     [rmmovq], [4], [0], [rA], [rB], [valC],
//     [mrmovq], [5], [0], [rA], [rB], [valC],
//     [OPq], [6], [ifun], [rA], [rB], [],
//     [j??], [7], [ifun], [], [], [valC],
//     [call], [8], [0], [], [], [valC],
//     [ret], [9], [0], [], [], [],
//     [pushq], [A], [0], [rA], [], [],
//     [popq], [B], [0], [rA], [], [],
//   ),
//   table(
//     columns: (auto, auto),
//     inset: 2pt,
//     align: center,
//     stroke: 0.5pt,
//     table.header([阶段], [操作]),
//     [取指],
//     [$"icode":"ifun"<-M_1["PC"]$ \ $"rA":"rB"<-M_1["PC"+1]$ \ $"valC"<-M_8["PC"+2]$ \ $"valP"<- "PC"+("指令长度")$],

//     [译码], [$"valA"<-R["rA"]$ \ $"valB"<-R["rB"]$],
//     [执行], [$"valE"<-"ALU"("ifun","valA","valB")$ \ 更新CC],
//     [访存], [$"valM"<-M_8["valE"]$ \ $M_8["valE"]<-"valB"$],
//     [写回], [$R["rA"]<-"valE"$或$R["rA"]<-"valM"$],
//     [更新PC], [$"PC"<-"valC"或"valP"或"valM"$],
//   ),
// )

// #table(
//   columns: (auto, auto, auto, auto, auto, auto, auto, auto, auto, auto, auto, auto, auto, auto, auto, auto, auto),
//   inset: 2pt,
//   align: center,
//   stroke: 0.5pt,
//   [R],
//   [`%rax`],
//   [`%rcx`],
//   [`%rdx`],
//   [`%rbx`],
//   [`%rsp`],
//   [`%rbp`],
//   [`%rsi`],
//   [`%rdi`],
//   [`%r8`],
//   [`%r9`],
//   [`%r10`],
//   [`%r11`],
//   [`%r12`],
//   [`%r13`],
//   [`%r14`],

//   [无], [code], [0], [1], [2], [3], [4], [5], [6], [7], [8], [9], [A], [B], [C], [D], [E],
//   [F],
// )

== 指令执行步骤

- 取指F: 从(valP/C/M)选择PC从内存取出指令到寄存器，计算下一条指令地址(valP),取出立即数valC
- 译码D: 解析指令，最多读取两个寄存器(valA, valB)的值
- 执行E: 在算术逻辑单元(ALU)中执行指令计算结果valE，更新CC
- 访存M: 根据valE(此时为地址)写入内存或读取数据(valM)
- 写回W: 将结果(valE或valM)写回寄存器
- 更新PC: 根据指令类型和结果选择下一条指令地址(与取值同时进行)

== 流水线冒险

- 数据冒险：下游指令依赖上游指令结果，使用旁路转发，或直接暂停
  - valE冒险：直接转发valE到下游指令的D阶段
  - 加载使用冒险(valM)：在E插入1个气泡，之后转发
- 控制冒险：分支指令不知道跳转目标，使用分支预测或流水线停顿解决
  - 分支预测错误：E时发现错误，用2个气泡覆盖F和D的2个错误指令，从正确目标重新取指
  - ret：在M，E，D阶段插入3个气泡, 获得valM后F阶段选择其作为PC

== 时序/组合逻辑

- 时序逻辑: 有记忆功能，写操作使用
- 组合逻辑: 无记忆功能，读操作使用

= 5. 优化程序性能

C语言多维数组按行优先存储,`arr[100][50]`的布局为100个 有50个元素的行 依次存储，因此优先访问最后的`[]`效率最高
// #table(
//   columns: (auto, auto, auto, auto, auto),
//   inset: 2pt,
//   align: center,
//   table.header([相对地址], [0], [1], [2], [3]),
//   [`0x0`], [`arr[0][0]`], [`arr[0][1]`], [`arr[0][2]`], [`...`],
//   [`0x4`], [`arr[0][4]`], [`arr[0][5]`], [`arr[0][6]`], [`...`],
//   [`...`], [`...`], [`...`], [`...`], [`...`],
//   [`0x4997`], [`arr[99][47]`], [`arr[99][48]`], [`arr[99][49]`], [],
// )

== 优化方法

=== 一般有用的优化

- 代码移动：将重复计算的代码移出循环
- 减少函数调用开销: `static inline`内联函数，减少调用返回开销
- 共享子表达式消除: 使用指针代替索引，`img[h][w], ptr=&img[0][0]`,`img[i][j]`改为`*(ptr+i*w+j)`

=== 面向编译器优化

- 消除内存别名使用：使用`restrict`声明指针不重叠或局部变量存中间结果算完再写回
- 内联函数避免编译器因无法分析副作用而不进行优化

=== 超标量CPU优化

- 带累加器循环展开: 减少分支预测开销，增加指令级并行(打破顺序执行限制)
- 多个累积变量：利用更多运算单元同时工作

=== 向量处理器优化

- 向量化：SIMD指令(AVX等)，一次处理多个数据
- 数据对齐：确保以向量宽度对齐，加速向量加载和存储

=== Cache优化

- 优先访问多维数组的行: 利用空间局部性
- 分块：提高列元素的时间局部性，避免缓存抖动提高命中率

= 6. 存储器层次结构

== 易失性存储器

- SRAM: 只要有电就能保存数据，无需刷新，抗干扰
- DRAM: 会漏电，需要定期刷新保持数据，不稳定

== 非易失性存储器

- HDD: 延迟=寻道+旋转+传送，其中寻道时间最慢，可直接覆盖写入
- SSD: 写入单位是页，擦除单位是块，只能从1变0，不可覆盖写入，因此写入前需先擦除成1

== 存储器山

- `size`轴: 工作集大小，代表*时间局部性*
- `stride`轴: 访问步长，代表*空间局部性*
- 纵轴：吞吐量(MB/s)

== 高速缓存

#grid(
  columns: (1fr, auto),
  // 左边占剩余空间(1fr)，右边根据表格自动缩放(auto)
  column-gutter: 2pt,
  // 左右之间的间距

  // 左侧文字部分
  [
    这种结构成为`E`路*组相联*Cache，共有`S`组，若`S=1`则为*全相联*，若`E=1`则为*直接映射*，`block`大小称为块大小，现代CPU采用*组相连*
    - 冷/强制不命中：访问的块不在Cache中
    - 容量不命中：容量不足必须替换已有块
    访问Cache使用*物理地址*
  ],

  // 右侧表格部分
  table(
    columns: 5,
    inset: 1pt,
    align: center + horizon,
    stroke: 0.5pt,

    // Set 0
    table.cell(rowspan: 3)[Set 0],
    [valid], [tag], [block],
    table.cell(rowspan: 3)[E行],
    table.cell(colspan: 3)[......],
    [valid], [tag], [block],

    // Set 1
    table.cell(rowspan: 3)[Set 1],
    [valid], [tag], [block],
    table.cell(rowspan: 3)[E行],
    table.cell(colspan: 3)[......],
    [valid], [tag], [block],

    // Set S-1
    table.cell(rowspan: 3)[Set S-1],
    [valid], [tag], [block],
    table.cell(rowspan: 3)[E行],
    table.cell(colspan: 3)[......],
    [valid], [tag], [block],
  ),
)
- 冲突不命中：映射到同一组的块过多，导致替换

#grid(
  columns: (1fr, auto),
  // 左边占剩余空间(1fr)，右边根据表格自动缩放(auto)
  column-gutter: 2pt,
  [
    - `C`: 总缓存大小，`C=S*E*B`
    - `S`: 组数
    - `E`: 每组行数(路数)
    - `B`: 块大小(字节数),Intel为64B
    - `b`: 块内偏移位数: `log2(B)`
    - `s`: 组索引位数: `log2(S)`
  ],

  // 右侧表格部分
  table(
    columns: 3,
    inset: 2pt,
    align: center + horizon,
    stroke: 0.5pt,
    block(width: 1em, [高位]),
    block(width: 4em, [tag]),
    table.cell(block(width: 1em, [地址格式]), rowspan: 3),
    block(width: 1em, []),
    block(width: 4em, [组索引(组号)]),
    block(width: 1em, [低位]),
    block(width: 4em, [块内偏移]),
  ),
)

- 不命中率：不命中次数/总访问次数，总访问次数=写次数+读次数，不命中次数为从内存向Cache调入数据的次数
- 平均存取时间：不命中率 \* 不命中时间 + 命中率 \* 命中时间

== 写策略

=== 写命中

- 全写：立即更新Cache同时写入主存，效率低但数据一致
- 写回：只更新Cache，只有驱逐时才写入主存，效率高，需要新增脏位，为1代表比主存新，为0直接丢弃；效率高，多核逻辑复杂，有一致性问题

=== 写不命中

- 写分配：先读入Cache再写，适合空间局部性好的场景，常与写回搭配
- 非写分配：直接写入主存，常与全写搭配

= 7. 链接

- 可重定位目标文件和共享库代码地址从`0x0`开始
- 可执行文件地址从`0x400000`开始
- `call`和各种`jmp`实际存储的地址字节都是相对`%rip`的偏移量，`%rip`+偏移量=目标地址
- 加载器: `ld-linux.so.*`，负责加载共享库，处理动态链接

#{
  set text(4.5pt)
  grid(

    columns: (1fr, 1fr),
    column-gutter: 0pt,

    // --- 左侧：可重定位目标文件 (.o) ---
    [
      #set align(center); *可重定位目标文件 (.o)*
      #table(
        columns: (1.5fr, auto, 0.7fr),
        inset: 1.2pt,
        stroke: 0.3pt,
        align: (left, center, left),
        // 1. ELF Header
        table.cell(rowspan: 1, align: left)[位置/大小], [ELF 头], [段],

        // 2. 只读区域 (3行: .text, .rodata + 1个描述)
        table.cell(rowspan: 2, align: left, fill: rgb("#f0f8ff"))[代码/只读数据格式串跳转表],
        [.text],
        table.cell(rowspan: 2, align: left, fill: rgb("#f0f8ff"))[代码],
        [.rodata],
        // 跳过左右列

        // 3. 数据区域 (2行: .data, .bss)
        table.cell(rowspan: 2, align: left, fill: rgb("#fff5ee"))[data初始化非0  bss未初始化/0],
        [.data],
        table.cell(rowspan: 2, align: left, fill: rgb("#fff5ee"))[数据],
        [.bss],
        // 跳过左右列

        // 4. 重定位区域 (2行: .rel.text, .rel.data)
        table.cell(rowspan: 2, align: horizon + left)[重定位条目],
        [.rel.text],
        table.cell(rowspan: 2, align: left)[链接用],
        [.rel.data],
        // 跳过左右列

        // 5. 调试/符号 (4行)
        table.cell(rowspan: 4, align: horizon + left)[],
        [.debug / .line],
        table.cell(rowspan: 4, align: left)[调试/符号表],
        [.symtab], [.strtab], [节头部表],
      )
    ],

    // --- 右侧：可执行目标文件 ---
    [
      #set align(center); *可执行目标文件*
      #table(
        columns: (0.7fr, auto, 0.7fr),
        inset: 1.2pt,
        stroke: 0.3pt,
        align: (right, center, left),
        // 1. Header & PHT
        table.cell(rowspan: 2, align: horizon + left)[], [ELF 头], [第一条addr],
        [段头部表], [内存映射],

        // 2. Init & Read-only Segment (3行)
        [\_init用], [.init], [只读段开始],
        table.cell(rowspan: 2, align: right, fill: rgb("#f0f8ff"))[映射只读段],
        [.text],
        table.cell(rowspan: 2, align: left, fill: rgb("#f0f8ff"))[代码段],
        [.rodata],
        // 跳过左右列

        // 3. Read/Write Segment (2行)
        table.cell(rowspan: 2, align: right, fill: rgb("#fff5ee"))[映射读写段],
        [.data],
        table.cell(rowspan: 2, align: left, fill: rgb("#fff5ee"))[数据段],
        [.bss],
        // 跳过左右列

        // 4. 非加载区域 (4行)
        table.cell(rowspan: 4, align: right)[不加载内容],
        [.symtab],
        table.cell(rowspan: 4, align: left)[符号/调试区],
        [.debug], [.strtab], [节头部表],
      )
    ],
  )
}
== 重定位条目

- 外部函数：在`.rel.text`中，有符号名和重定位类型
- 全局变量：若全局使用则在`.rel.data`中，若局部使用则`.rel.text`

- `R_X86_64_32`: 绝对重定位，32位地址，符号地址
- `R_X86_64_PC32`: 相对PC的32位重定位，符号地址-`%rip`
- `R_X86_64_PLT32`: 函数的相对PC重定位，符号地址-`%rip`

== 链接命令

- `.a`被依赖的放在后面，循环依赖需要多次填写
- `.o`无顺序，同名只出现一次

== 链接流程

- 符号解析: 处理外部符号，找到符号定义位置
- 符号重定位: 修改代码和数据中的地址

== 静态&动态链接

- 生成静态库: `ar rcs libname.a file1.o file2.o ...`
- 动态链接库必须地址无关才能加载到内存的任何位置
- GOT: 全局偏移表，用于访问全局变量，加载器在运行时修改GOT条目为真实地址
- PLT&延迟绑定: 用于调用外部函数，第一次调用时才会修改GOT进行地址解析，后续直接通过GOT跳转

== 节和段

- 代码段`r-x`: `.text`+`.rodata`+`.init`+ELF头
  - `.text`: 代码节，存放程序指令
  - `.rodata`: 只读数据，全局`(static) const`、字符串常量、跳转表
  - `.init`: 初始化函数，如`_init`，程序入口前执行
- 数据段`rw-`: `.data`+`.bss`+`.got`
  - `.data`: *已初始化*的非0全局和静态变量
  - `.bss`: *未初始化*或初始化为0的全局和静态变量，只记录大小，运行时才分配空间并清零
- 栈段`rw-`: 栈空间
- 堆段`rw-`: 堆空间

== 符号解析

- 全局符号: 当前模块定义，并能被其他模块引用的符号
  - 强符号: 函数和已初始化的全局变量，不可重复定义
  - 弱符号: 未初始化的全局变量，可重复或被强符号覆盖，如果有多个弱符号无强符号则任选一个，只在链接前存在，现代编译器默认禁止隐式弱符号
- 局部符号(Local): 仅在当前文件可见，`static`修饰，并非局部变量
- 外部符号: 由其他模块定义被当前模块引用的全局符号，`extern`修饰，*静态*链接后消失

== 库打桩发生时机

- 编译时：使用宏定义在预处理阶段替换函数调用
- 静态链接时：定义`__wrap_<func>`函数，链接时用`-Wl,--wrap=<func>`
- 动态链接产物运行时： 用`LD_PRELOAD`环境变量指定替代共享库

= 8. 异常控制流

- 异常处理程序拥有系统资源的完全访问权限
- 异常发生时硬件通过*异常表*跳转到对应的内核异常处理子程序
- 0\~31号为硬件/内核异常，32\~255号为系统调用/外部IO信号/用户自定义异常

== 异常类型

#table(
  columns: (auto, auto, auto, auto),
  inset: 2pt,
  align: center,
  table.header([异常类型], [触发原因], [同/异步], [返回行为]),
  [中断], [来自I/O设备请求], [异步], [继续下一条指令],
  [陷阱], [程序有意(syscall)], [同步], [继续下一条指令],
  [故障], [潜在可恢复错误(整/0)], [同步], [可能重试或终止程序],
  [终止], [不可恢复的错误], [同步], [不返回],
)

== (非)本地跳转，都不是系统调用

- 本地跳转: 同一函数内跳转，使用`if`、`for`,`goto`等控制结构实现
- 非本地跳转: 跨函数跳转，`setjmp`保存,`longjmp`跳转并恢复，只会恢复寄存器和栈指针

== 进程

- 子进程必须由父进程回收，否则成为僵尸进程
- `errno`:记录错误码的外部全局变量，系统调用失败时设置，使用`strerror(errno)`获得错误原因
- 僵尸进程：子进程结束后父进程未调用`wait(pid)`回收，保留进程表项但资源已经释放
- 孤儿进程：父进程结束后子进程被`init`收养，若子进程结束则孙进程仍然被`init`收养

=== 调度

- 进程上下文包括：寄存器，一级页表*指针*(寄存器)，进程表，文件表(描述符)，不包含全局变量等内存中的数据
- 时间片轮转调度: 每个进程分配固定时间片，时间片用完则切换到下一个进程
- 上下文切换： 1)保存当前进程的上下文，2)恢复某个先前被抢占的进程被保存的上下文，3)将控制传递给这个新恢复的进程

=== pid_t fork()

创建父进程的副本作为子进程，调用一次父子各返回一次，子进程返回0，父进程返回子进程PID，继承文件描述符

=== int execve(\*filename, \*argv[], \*envp[]) 不返回

- `filename`: 可执行文件路径
- `argv[]`: 参数数组，`argv[0]`为程序名
- `envp[]`: 环境变量数组，可传全局变量`environ`

用新程序替换当前进程映像，加载新程序到当前进程空间并运行，保留PID和文件描述符

=== int waitpid(pid, int \*status, int options)

- `wait()`: 简化版，等同于`waitpid(-1, status, 0)`
- `pid`: 待回收的子进程PID，`-1`表示回收任意子进程
- `status`: 返回子进程退出状态，调用者传入缓冲区
- `options`: 怎么等待，`0`表示阻塞等待，其他选项:
// - `WNOHANG`: 子进程都在运行则立即返回`0`
// - `WUNTRACED`: 只要有一个子进程终止或暂停就返回
// - `WCONTINUED`: 只要有一个子进程终止或开始运行就返回

// 判断返回值的宏:
// - `WIFEXITED(status)`: 是否正常退出
// - `WEXITSTATUS(status)`: 获取退出码
// - `WIFSIGNALED(status)`: 是否被信号终止
// - `WTERMSIG(status)`: 获取终止信号编号
// - `WIFSTOPPED(status)`: 是否暂停
// - `WSTOPSIG(status)`: 获取暂停信号编号

#grid(
  columns: (auto, auto),
  // 左边占剩余空间(1fr)，右边根据表格自动缩放(auto)
  column-gutter: 2pt,
  [
    === pid_t getpid()
    获取当前进程的PID
    === pid_t getppid()
    获取当前进程的父进程PID
  ],
  [
    === pid_t getpgrp()
    获取当前进程所属的进程组ID
  ],
)

== 信号 使用kill \-? \<pid\> 发送

- `SIGINT(2)`: 中断，Ctrl+C
- `SIGKILL(9)`: 强制终止，无法捕获和忽略
- `SIGSEGV(11)`: 无效内存访问，段错误
- `SIGCHLD(17)`: 子进程状态改变通知父进程
- `SIGFPE(8)`: 浮点异常，但整数除0也有
- `SIGALRM(14)`: 定时器到期
- `SIGSTOP(19)`: 暂停进程，无法捕获和忽略，Ctrl+Z
- `SIGCONT(18)`: 继续执行暂停的进程
- `SIGTERM(15)`: 默认行为终止进程，可捕获和忽略

== 信号处理

- `signal(signum, handler)`: 注册信号处理函数,其中`SIG_IGN`忽略,`SIG_DFL`恢复默认
- 信号处理程序可被其他信号处理程序中断

== 信号阻塞

- `sigprocmask(how, \*set, \*oldset)`: 阻塞或解除阻塞set中的信号
  - `how`: `SIG_BLOCK`阻塞，`SIG_UNBLOCK`解除阻塞，`SIG_SETMASK`设置新的阻塞集
  - `set`: 指定要阻塞/解除的信号集
  - `oldset`: 可选，返回之前的阻塞集
- 还有其他函数`*empty*`，`*fill*`，`*add*`，`*del*`，`*ismember*`等

== 异步信号安全函数

- 信号处理程序中只能调用异步信号安全函数，否则可能引发死锁或数据损坏
- 系统调用都是异步信号安全的
- 纯C库的都不安全，带缓冲区，如`printf`、`malloc`等

== 等待信号，循环是一种浪费

- `sigsuspend(\*mask)`: 替换当前阻塞信号集为`mask`后挂起并等待信号，返回后恢复原阻塞集

== TinyShell
- shell定义：命令行解释器，提供用户与操作系统交互的接口，一个交互型的应用级程序，它代表用户运行其他程序
- 泰山服务器ARM架构上`char`为无符号类型，需要改为`signed char`强制指定，否则`getopt`返回`-1`时会被解析为`255`

=== 运行命令的流程

- 判断是否为内置命令，若是则直接执行
- 否则`fork()`创建子进程
- 在子进程中用`execve()`加载执行程序
- 父进程用`waitpid()`等待子进程结束并回收
- 子进程调用`exit(0)`退出并向shell发送`SIGCHLD`信号
- 父进程捕获`SIGCHLD`信号并回收子进程
- shell回到命令提示符，等待输入

= 9. 虚拟内存
#let color_kernel = luma(220)
#let color_env = rgb("#FFD700").lighten(70%)
#let color_arg = rgb("#FFD700").lighten(90%)
#let color_growth = rgb("#F0F8FF")
#let color_code = luma(245)
#grid(
  columns: (auto, 1fr),
  // 左边占剩余空间(1fr)，右边根据表格自动缩放(auto)
  column-gutter: 0pt,

  table(
    columns: (auto, auto),
    inset: 2pt,
    align: center + horizon,
    stroke: 0.5pt + black,

    // --- 内核部分 ---
    // 第一列：侧边栏（跨2行）
    table.cell(rowspan: 2, fill: color_kernel)[#text(weight: "bold")[内\ 核]],
    // 第二列：具体内容
    table.cell(fill: color_kernel)[内核代码&数据],

    table.cell(fill: luma(240))[进程相关数据结构],

    // --- 用户部分 ---
    // 第一列：侧边栏（跨9行）
    table.cell(rowspan: 8)[#text(weight: "bold")[进\ 程\ 虚\ 拟\ 内\ 存]],

    // 第二列：具体内容（第14题核心考点）
    table.cell(fill: color_env)[环境变量],

    table.cell(fill: color_arg)[命令行参数argv/c],

    table.cell(fill: color_growth)[用户栈\ ↓ %rsp 减小],
    // table.cell(fill: color_growth, inset: 3pt)[#text(size: 6pt, style: "italic")[]],

    table.cell(fill: color_growth)[↑共享库内存映射],

    // table.cell(fill: color_growth, inset: 3pt)[#text(size: 6pt, style: "italic")[]],
    table.cell(fill: color_growth)[↑ brk 增大\ 运行时堆],

    table.cell(fill: color_code)[数据段.bss],
    table.cell(fill: color_code)[数据段.data],
    table.cell(fill: color_code)[代码段.text等],
  ),
  [
    #linebreak()
    - 内存可视作为磁盘的缓存，程序使用虚拟地址访问内存，操作系统负责将虚拟地址映射到物理地址(DRAM或磁盘交换空间)
    - 虚拟内存用于：缓存，内存保护，内存管理
    - 已申请的内存为懒加载，第一次访问触发缺页异常；未申请的内存访问触发段错误(保护异常)
    - 虚拟地址到物理地址映射的建立由内核缺页处理程序完成
  ],
)

== 页

- 常见页大小4KB，大小为2^VPO位数
- 常见页对齐: 地址低12位为0(x86-64)

== 页表

- 每个页表通常有512个页表项；一个`PTE`占8B，一个`PTE`指向一个页或下一级页表，页表项数2^VPN位数
- 每个进程有独立页表，保护进程地址空间
- 页表项`PTE`包含`PPN`(12\~51位)和权限位，如`valid`(0位)、`read`、`write`、`exec`等
- MMU将虚拟地址转为页表项地址`PTEA`，查页表找到`PTE`得到物理页号`PPN`，再组合成物理地址`PA`

== 虚拟地址结构

#grid(
  columns: (auto, 1fr),
  column-gutter: 2pt,

  table(
    columns: (auto, auto, auto, auto),
    inset: 2pt,
    align: center,

    table.cell(block(width: 1em)[高地址], rowspan: 2),
    [VPN], [VPO],
    table.cell(block(width: 1em)[低地址], rowspan: 2),
    [页号], [页内偏移],
  ),
  [
    - 物理页面大小4KB，页内偏移12位
    - Intel常用48位虚拟地址，52位物理地址
  ],
)

== CPU访问虚拟内存流程

- CPU用虚拟地址`VA`访问MMU
- MMU将`VA`分为`VPN`和`VPO`
  - 若`VPN`在TLB中命中，取出`PPN`，组合`PA = PPN cat VPO`
  - 若`VPN`在TLB中未命中，计算`PTEA=`页表基址+`VPN*PTE`大小，访问页表得到`PTE`
    - 若`PTE`有效，取出`PPN`，组合`PA = PPN cat VPO`
    - 若`PTE`无效，触发缺页中断，从磁盘调入页面到内存后重试
- MMU通过`PA`访问内存并将数据返回CPU

== TLB(快表)

- 高速缓存页表条目，存储最近使用的`VPN`到`PTE`映射
- TLB命中则快速转换地址，未命中则访问页表
- Intel的TLB每行Block存储8字节

== 缺页中断，属于Fault故障，并非"中断"

判断合法性->选择牺牲页->调入目标页->更新页表->重新执行指令

== 多级页表，现代常用4级页表

// - 一个页表项`PTE`指向一个页(4KB)，PTE本身占8B，若单级页表管理$2^(48)$B虚拟内存，则需要$2^(48) * 2^(-12) * 8 = 2^(39)$B=512GB空间存大量页表
- 多级页表中，/*上一级页表的每个`PTE`指向下一级页表，最后一级页表的`PTE`指向物理页框，*/未使用的物理空间无需分配页表，多级页表中原虚拟地址的`VPN`被划分为每级页表的`VPN`

#grid(
  columns: (auto, 1fr),
  column-gutter: 0pt,

  table(
    columns: (auto, auto, auto, auto),
    inset: 2pt,
    stroke: 0.5pt,
    [级], [项数], [项索引大小], [总索引大小],
    [1], [512], [4KB], [512*4KB=2MB],
    [2], [512], [2MB], [512*2MB=1GB],
    [3], [512], [1GB], [512*1GB=512GB],
    [4], [512], [512GB], [512*512GB=256TB],
  ),
  [
    - 级别越*低*越*"靠近"*物理内存
    - 原理不是用更少页表管理更多内存，而是稀疏分配节省内存

  ],
)
- 一张4级页表管理256TB虚拟内存，低级页表稀疏分配，无需占满


== 内存映射

- 磁盘上的普通文件：比如可执行文件、数据文件
- 匿名文件： 由内核创建的全0"文件"，用于`.bss`，堆和栈，映射请求0的页

=== vm_area_struct链表，简称VMA，它们构成mm_struct

- `mm_struct`: 整个进程的虚拟内存空间
  - `pgd`: 一级页表指针
- `vm_start`和`vm_end`: 区域的起始和结束虚拟地址
- `vm_flags`: 保护权限，如`VM_READ`,`VM_WRITE`,`VM_EXEC`
- `vm_prot`: 读写执行权限

=== 用户级内存映射 mmap(start,len,prot,flags,fd,offset)

- `start`: 虚拟内存起始地址，`NULL`表示由内核选择地址
- `len`: 映射长度，按页对齐
- `prot`: 保护权限，如`PROT_READ`,`PROT_WRITE`,`PROT_EXEC`
- `flags`: 映射类型，如`MAP_PRIVATE`,`MAP_SHARED`,`MAP_ANONYMOUS`
- `fd`: 文件描述符，`MAP_ANONYMOUS`时忽略
- `offset`: 文件偏移，`MAP_ANONYMOUS`时忽略
- 返回指向映射区域起始的指针

== 共享对象

共享的数据在修改时使用写时复制COW，`fork()`函数同样使用COW，只有修改时才复制页面

== fork()实现，创建当前进程副本

- 创建当前进程的`mm_struct`,`vm_area_struct`和页表的副本，为子进程分配PID
- 将父子进程的每个页都标记为只读
- 将父子进程的每个`vm_area_struct`都标记为私有的COW
- 在子进程中返回时，子进程拥有与fork调用时父进程相同的虚拟内存
- 子进程之后的写操作通过COW创建新页

== execve()实现，替换当前进程

- *删除已存在的用户区域*`vm_area_struct`
- *映射私有区域*创建新的`vm_area_struct`，私有COW，将目标文件的`.text`,`.data`映射到代码和数据区，将`.bss`和堆栈映射到匿名文件；堆栈初始长度0
- *映射共享区域*用动态链接器将共享对象映射到新进程的共享区域，并对可重定位的代码和数据进行重定位
- 在栈中建立程序参数和环境变量
- *设置程序计数器*设置PC指向程序入口`_start`，返回用户态运行新程序
- 运行中通过缺页中断处理程序按需加载代码或数据页，更新页表
- 进程终止后向父进程发送`SIGCHLD`信号

= 不知道加什么了就放点定型文吧
#set text(4.7pt)
在终端中的命令行运行显示“Hello World”的执行程序hello，结合进程创建、加载、缺页中断、到存储访问（虚存）……等等，论述hello是怎么一步步执行的。
答：进程创建：fork,   1分
程序加载执行：execve、动态链接、mmap等虚拟地址空间，2分
执行指令：代码段缺页中断，恢复运行。2分 (TLB、Cache、RAM)
访问数据：数据段缺页中断，恢复运行。2分
显示输出：C标准函数调用printf、堆栈段缺页、系统调用write，系统级IO，显示RAM等。2分
进程终止：1分，释放。
#line(length: 100%, stroke: 0.5pt + black)
什么是共享库（动态连接库）？简述动态链接的实现方法。
答：共享库（动态连接库）是一个.so的目标模块（elf文件），在运行或加载时，由动态链接器程序加载到任意的内存地址，并和一个和内存中的程序（如当前可执行目标文件）动态完全连接为一个可执行程序。使用它可节省内存与硬盘空间，方便软件的更新升级。如标准C库libc.so 。1分
2分 加载时动态链接：应用程序第一次加载和运行时，通过ld-linnux.so动态链接器重定位动态库的代码和数据到某个内存段，再重定位当前应用程序中对共享库定义的符号的引用，然后将控制传递给应用程序（此后共享库位置固定了并不变）。
2分 运行时动态链接：在程序执行过程中，通过dlopen/dlsym函数加载和连接共享库，实现符号重定位，通过dlclose卸载动态库。
#line(length: 100%, stroke: 0.5pt + black)
(0)Linux系统中，Shell是一个交互型应用级程序，代表用户运行其他程序(是命令行解释器，以用户态方式运行的终端进程)。
其基本功能是解释并运行用户的指令，重复如下处理过程： 
(1)终端进程读取用户由键盘输入的命令行。 
(2)分析命令行字符串，获取命令行参数，并构造传递给execve的argv向量
(3)检查第一个(首个、第0个）命令行参数是否是一个内置的shell命令
(3)如果不是内部命令，调用fork( )创建新进程/子进程
(4)在子进程中，用步骤2获取的参数，调用execve( )执行指定程序。
(5)如果用户没要求后台运行(命令末尾没有&号）否则shell使用waitpid（或wait...)等待作业终止后返回。
(6)如果用户要求后台运行(如果命令末尾有&号），则shell返回；

#line(length: 100%, stroke: 0.5pt + gray)
#grid(
  columns: (auto, 1fr),
  gutter: 2pt,
  image("assets/by-nc-sa.svg", width: 35pt),
  // 这里可以插入图标
  text(size: 5pt, fill: gray)[
    本作品采用 #link("https://creativecommons.org/licenses/by-nc-sa/4.0/")[CC BY-NC-SA 4.0] 许可协议。
    任何人不得用于商业售卖或盈利目的，且在传播时必须保持相同许可协议
  ],
)

// == 动态内存分配

// - `malloc(size)`: 分配`>=size`字节内存，返回指向起始地址的指针，第一次读写时缺页中断初始化为0,之后再分配同一块内存不会缺页中断

// === 显式分配器和隐式分配器

// - 显式：手动分配和释放
// - 隐式：自动分配和释放，需要GC

// === 碎片：内存利用率低下

// - 内部碎片: 分配给的内存大于请求的内存
// - 外部碎片: 可用内存总量足够但不连续，无法分配连续空间

// === 分配方法

// - 隐式空闲链表：通过头部连接每个块(不空闲的也连)，慢但节省空间，t与总块数成正比
// - 显式空闲链表：空闲块中使用指针连接下一个空闲块，快但是浪费空间造成内部碎片，t与空闲块数成正比



