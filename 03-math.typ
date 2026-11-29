#import "/book.typ": badge-row, book-page, callout

#show: book-page.with(
  title: "03. 数学公式排版 (Shiroa · Pure Typst)",
  description: "Typst 皇冠明珠：零 LaTeX 反斜杠的纯原生数学公式排版（行内基线对齐、高斯二重积分推导、注意力与雅可比矩阵、Huber 分段函数、原生 @eq 标签交叉引用及美元符号转义）。",
)

// 启用 Typst 原生块级公式自动编号与中文前缀（支持全文 @eq-... 原生交叉引用）
#set math.equation(numbering: "(1)", supplement: [式])

#badge-row(
  "Math Engine: Native Typst 0.15 SVG",
  "LaTeX Backslashes: 0",
  "Cross-Ref: Native @eq-gaussian",
  "External Webfonts: 0",
)

数学公式排版是 #strong[Typst 最耀眼的皇冠明珠]。在传统 Markdown 生成器中，公式必须书写充斥反斜杠的 LaTeX 宏（且极易被 `pulldown-cmark` / `goldmark` 提前吞噬 `\\` 与 `\_`），再依赖 KaTeX（需加载十余个 `.woff2` 字体文件）或 MathJax 渲染。而在 Shiroa + Typst 中，#strong[全文不写哪怕一个 LaTeX 数学宏反斜杠]，直接以直观的现代数学表达式在构建期编译为自适应深浅双色的内联矢量 `<svg>`（`html.frame`），实现真正的零外部字体与零客户端 JS 计算！

#callout(kind: "tip", title: [Typst vs LaTeX (KaTeX / MathJax) 语法可读性直观对比])[
  - *分式与偏导*：LaTeX 写作 `\dfrac{\partial f_1}{\partial x_1}`，Typst 直接写作 `(partial f_1) / (partial x_1)`（外层圆括号自动消隐并转化为分式横线）。
  - *矩阵与分段函数*：LaTeX 需嵌套 `\begin{bmatrix} ... \end{bmatrix}` 与 `\\[6pt]`，Typst 直接调用原生函数 `mat(delim: "[", ...)` 与 `cases(...)`。
  - *原生标签交叉引用*：只需在块级公式末尾附着 `<eq-gaussian>`，正文中直接书写 `@eq-gaussian` 即可在编译期自动生成可跳转编号链接（如 @eq-gaussian）。
]

= 1. 行内公式与中英文混排基线对齐

考察重点：Typst 原生 `Libertinus Math` 矢量公式在中文字号下的缩放比例、上下标紧凑度，以及分数与根号与中文段落的基线融合表现。

- 质能方程 $E = m c^2$ 与欧拉恒等式 $e^(i pi) + 1 = 0$ 嵌入在连续中文段落中的视觉基线表现。
- 归并排序的平均时间复杂度为 $cal(O)(n log n)$，而空间复杂度为 $Theta(n)$；当输入规模满足 $n >= 2^16$ 时，常数因子差异显著。
- 贝叶斯条件概率公式行内排印：$P(A mid(|) B) = (P(B mid(|) A) thin P(A)) / P(B)$，以及带根号的欧氏距离 $d(bold(x), bold(y)) = sqrt(sum_(i=1)^n (x_i - y_i)^2)$。

= 2. 多行等式对齐推导（高斯二重积分）

在 Typst 块级公式中，无需包裹任何 `\begin{aligned}` 环境，直接使用 `&=` 指定对齐锚点、用行尾 `\` 换行，圆括号遇到高大积分号 `integral_(-infinity)^(+infinity)` 时会自动按数学排印规范伸缩（见 @eq-gaussian）：

$
  I^2 &= ( integral_(-infinity)^(+infinity) e^(-x^2) dif x ) ( integral_(-infinity)^(+infinity) e^(-y^2) dif y ) \
      &= integral.double_(bb(R)^2) e^(-(x^2 + y^2)) dif x dif y \
      &= integral_0^(2 pi) integral_0^(+infinity) e^(-r^2) r dif r dif theta \
      &= 2 pi dot lr([ - 1/2 e^(-r^2) ])_0^(+infinity) = pi ==> I = sqrt(pi)
$ <eq-gaussian>

= 3. 矩阵运算与注意力机制（`mat(delim: "[")`）

测试 Transformer 缩放点积注意力公式（@eq-attention）及 $m times n$ 雅可比（Jacobian）偏导矩阵排版（@eq-jacobian）：

$
  op("Attention")(Q, K, V) = op("softmax")((Q K^top) / sqrt(d_k)) V
$ <eq-attention>

$
  bold(J)_bold(f) (bold(x)) = mat(
    delim: "[",
    row-gap: #0.65em,
    column-gap: #0.9em,
    display((partial f_1) / (partial x_1)), display((partial f_1) / (partial x_2)), dots.c, display((partial f_1) / (partial x_n));
    display((partial f_2) / (partial x_1)), display((partial f_2) / (partial x_2)), dots.c, display((partial f_2) / (partial x_n));
    dots.v, dots.v, dots.down, dots.v;
    display((partial f_m) / (partial x_1)), display((partial f_m) / (partial x_2)), dots.c, display((partial f_m) / (partial x_n));
  )
$ <eq-jacobian>

= 4. 分段函数与优化目标（`cases` 环境）

测试机器学习鲁棒回归中的 Huber Loss 分段函数与自适应左侧大花括号对齐（见 @eq-huber）：

$
  cal(L)_delta (y, hat(y)) = cases(
    gap: #0.7em,
    display(1/2 (y - hat(y))^2\,) & "if " abs(y - hat(y)) <= delta\,,
    display(delta dot (abs(y - hat(y)) - 1/2 delta)\,) & "otherwise."
  )
$ <eq-huber>

*原生交叉引用汇总校验*：通过 Typst 内建 `#set math.equation(numbering: "(1)", supplement: [式])`，正文中书写的 `@eq-gaussian`（@eq-gaussian）、`@eq-attention`（@eq-attention）、`@eq-jacobian`（@eq-jacobian）与 `@eq-huber`（@eq-huber）在编译期由 Typst 符号解析器自动校验目标标签存在性并绑定页内锚点——若拼错任意标签名，`shiroa build` 会立即报错阻断构建。

= 5. 字面量美元符号 `\$` 转义边界测试

由于 Typst 同样使用 `$...$` 作为数学模式定界符，同一段落出现两个价格数字（例如基础套餐 \$29/月 与专业版 \$99/月）时，使用 `\$` 转义即可精准输出字面量美元符号，绝不会把中间的中文误解析为数学变量乘积；而在反引号原始代码片段（`raw`）中编写环境变量 `$HOME` 或 `awk '{print $1}'` 则由词法器直接进入字面量模式原样保留，无需额外反斜杠转义。
