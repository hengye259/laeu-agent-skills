# Note

## 新项目开发

### Mode A：Auto SDD
应当保证以需求为唯一约束，应当使用SDD 工作方式进行开发，然而还可以看项目情况而定所选哪个skill：
1. 瀑布型开发模式，从零开始、需求相对清晰的中大型项目，Spec Kit 更合适。Spec Kit 被定位为“蓝图派”，适合 0 到 1 的全新项目。它的核心优势在于阶段门控——你必须先有规范，才能做计划；先有计划，才能拆任务；最后才能写代码。这种强制顺序对于新项目有实际价值：需求漂移和架构失控是 AI 辅助开发在大项目上的典型问题，而 Spec Kit 的“规格即法律”思路正是用结构化流程来兜底。Microsoft 的官方培训材料也把 Spec Kit 的 greenfield 场景作为标准教学案例，流程是：初始化项目 → 写 constitution → 生成 spec → 生成 plan → 生成 tasks → 实现 MVP。阿里云开发者社区的文章说得更直接：“如果你是新项目，大型项目，需要完整的开发流程，严格的规范，那么你无脑冲 speckit”。
2. 敏捷开发模式，需求尚未定型、需要边做边调：OpenSpec 的 Delta Spec 机制允许你随时追加或修改需求，不需要重写整份规范。它的三步流程（propose → apply → archive）比 Spec Kit 的七步线性流程轻得多。主要专注于本次需求的changes 做SDD而不是整个项目的生命周期。

### Mode B：Manual SDD
参考原则：土豆姐和Matt的开发经验。
设计阶段：
1. 先使用/grill-me 让AI 以拷问的方式问清楚我们的需求
2. 然后说还用/In-your-own-words 让AI 用它自己的话复述需求，检查是否理解正确
3. 使用/Reframe 来用相关领域的专业术语重新描述一遍需求。
4. 使用/To-Spec 来把讨论清楚的内容整理出正式规格文档(可提交到git上)
5. 使用/To-tickets 把大需求拆成工作量合适且有依赖关系的开发task(可提交到git上)
实施阶段(使用新的session)：
1. 使用/create-verification-skill, 来为当前项目建立一套可重复执行的真实功能验证流程。
   - 先分析项目
   - 用什么工具操作软件
   - 怎么收集证据
这个skill 会把以上的步骤整理成当前项目专属的skill
2. 使用TDD的方式开始开发，当然也可以先BDD，再TDD
3. /retro 复盘AI 编程的过程，找出怎样改善后续工作的方法。
4. 最后可以使用/no-prose 来让AI 检查写给AI的文档，看哪些规则本身就能通过代码体现了，就清理，减少后续的token消耗。

## 项目维护
当项目已经开发完成，处于维护，bug修复阶段，推荐使用Ponytail，项目进入维护阶段后，代码库已经有了大量可复用的组件、工具函数和既有模式。但 AI 编码代理有一个典型毛病：它倾向于把每一个小需求都当成从零开始的工程问题，引入新依赖、新建抽象层、铺开完整的错误处理。
Ponytail 的核心规则只有一条：先看已经有什么，再决定写什么。它的决策阶梯是：这东西需要存在吗 → 代码库里已经有了吗 → 标准库能做吗 → 平台原生功能 → 已安装依赖 → 一行能搞定吗 → 只有到这一步才写能跑的最少代码。
有实测案例很能说明问题：没有 Ponytail 时，代理会装一个日期库或从零手写日历，输出 335 行；有 Ponytail 后，代理发现项目里已有 Input 组件，浏览器自带原生日期选择器，10 行搞定。

在开始修复前，可以使用Graphify 对源码进行分析导航，为AI 找源码里面的关系省token。
如果需要生成项目的架构图，API 时序图，逻辑的流程图等，可以使用 **Archify**，Archify 是一个 Agent Skill，核心能力是把技术意图变成经过校验的可交互架构图。它支持五种图类型：架构图、工作流图、时序图、数据流图、生命周期图。
它的关键机制是：Agent 生成结构化 JSON IR，Archify 对 Schema、布局、连线冲突进行校验后才渲染。如果校验失败，它会指出具体问题而非直接交付一张“看起来漂亮但有错”的图。此外，它支持比较两个架构快照，以 Before/Delta/After 方式标出变更。

improve-codebase-arhitecture 可以找到值得改进的代码结构，帮助你选择，讨论具体的重构方向。

如果是一些性能提升的工作需求，可以使用/Sharpen 来把普通提示词打磨更深入，会像一个行业高手来审视你的需求
   - 你没提到的关键步骤
   - 最原始的材料
   - 具体的工具和方法
   - 客观的外部检查

## 代码审查（PR-Agent）

PR-Agent 是开源的 AI PR 审查工具（上游 qodo-ai/pr-agent，PyPI 包名 `pr-agent`）。本地 CLI 就能审 GitHub PR：读 PR → LLM 按内置 prompt 找问题 → 把意见发回 PR（行内评论 + 一条持久 review 评论）。本机装的是 `pr-agent 0.51.0`。

### 原理
- 输入：通过 GitHub API 取 PR 的 diff（以及标题/描述、已有评论）；用 `CONFIG__CUSTOM_MODEL_MAX_TOKENS` 控制模型上下文窗口（本项目设 128000）。
- 处理：LiteLLM 调任意 OpenAI 兼容模型，按内置 review prompt（可叠加 `PR_REVIEWER__EXTRA_INSTRUCTIONS`）产出结构化意见：文件 + 行号 + 问题描述 + 可选 `text fix` 代码块。
- 输出：GitHub 行内 review comment + 一条 persistent review 评论（重复运行更新同一条，不刷屏）。每条评论带 `<!-- pr-agent-dedup: ... -->` 幂等标记用于去重；但换模型/改指令后 dedup id 会变，同一问题可能被重报，这时在 extra instructions 里写明「勿重报已处理项」。
- 模型接入：`CONFIG__MODEL=openai/<model>` 配 `OPENAI__API_BASE` 指向任意 OpenAI 兼容端点（DeepSeek、GLM 等），`OPENAI__KEY` 填 key；`GITHUB__USER_TOKEN` 用 `gh auth token` 即可。
- 它只读 PR 发评论、不改代码；finding 仍需人工核实（经验：先复现再修——成立的写红测再修，不成立的带代码/测试证据在 PR 评论逐条回覆）。

### 使用方式
- 安装：`pip install pr-agent==0.51.0`（Windows 下命令在 Python Scripts 目录，如 `...\Python\...\Scripts\pr-agent.exe`）；需已 `gh auth login`。
- 关键环境变量（双下划线对应 pr-agent 配置节）：
  - `GITHUB__USER_TOKEN=$(gh auth token)`
  - `OPENAI__KEY=<API key>`、`OPENAI__API_BASE=https://api.deepseek.com`（或其它兼容端点）
  - `CONFIG__MODEL=openai/deepseek-chat`
  - `CONFIG__CUSTOM_MODEL_MAX_TOKENS=128000`、`CONFIG__FALLBACK_MODELS='[]'`、`LITELLM_LOCAL_MODEL_COST_MAP=True`
  - `PR_REVIEWER__EXTRA_INSTRUCTIONS='...'`（只报新发现、勿重报已处理项、输出精简、语言）
- 命令：`pr-agent --pr_url=<PR URL> review`；`doctor` 自检模型/配置；还有 `describe`（生成 PR 描述）、`improve`（带可提交修复建议）、`ask "问题"`。
- 本仓库包装脚本：`tools/pr-agent/run-pr-agent.sh <PR_URL> "<extra instructions>" [model]`。key 放仓库外 `~/.pr-agent.env`（格式见 `tools/pr-agent/pr-agent.env.example`）。
- 经验：`deepseek-flash` 在大 diff 上可能 `finish_reason: length` 返回空内容 → 换 `deepseek-chat`；GLM 免费额度容易限流；GitHub 上请求 `copilot-pull-request-reviewer[bot]` 当 reviewer，实测私有仓常被静默忽略，所以以本地 PR-Agent 为主；review 循环超 3 轮仍有新 issue 要转人工 review。

### 换电脑
- 结论：**CLI 不用入库，新电脑重装即可**。`pr-agent` 只是 PyPI 上的 Python 包，`pip install pr-agent==0.51.0` 一条命令；把 site-packages/可执行文件放进 git 又大又是平台相关，还混第三方代码。本仓库是 public，**API key 绝不能进仓**。
- 建议入库的只有无 secret 的轻量文件（已放在 `tools/pr-agent/`）：包装脚本 + `pr-agent.env.example`。
- 新电脑四步：`pip install pr-agent==0.51.0` → `gh auth login` → 照 `pr-agent.env.example` 填写 `~/.pr-agent.env`（放自己的 key）→ `tools/pr-agent/run-pr-agent.sh <PR_URL>`。

## 前端开发
- Open Design
适合“方向不明确、需要先看画面感”的情况。它可以快速产出可丢弃的原型或 HTML demo，帮你把模糊的设计目标变成具体的视觉方向。它比单纯的 Skill 重得多，需要更多设置和工作流投入，但如果你的目标是“让设计工件和编码 Agent 活在同一个工作流里”，它是对口的。
- awesome-design（awesome-design-skill）
品牌风格库。它本身不“设计”，而是把 Stripe、Linear、Apple 等 100+ 品牌的设计系统写成 DESIGN.md，让 AI 照着复刻。触发条件很严格：你必须明确指定风格（如“用 Linear 风格做”），否则它不会主动介入。
- ui-ux-pro-max
综合设计系统生成器。覆盖 50+ 风格、97 套配色、57 组字体搭配、99 条 UX 准则，能根据产品类型（SaaS、电商、医疗等）直接输出完整设计系统。适合需要快速定下产品类型、配色、字体、版式的场景。
- taste skill（design-taste-frontend）
反“AI 模板感”的设计方向生成器。它先让 AI 理解项目特点（店名含义、所在地、照片素材），再从 20+ 设计方向中给出几个选项，配好字体、颜色、布局，最后还会打开浏览器按桌面/平板/手机三档检查成品并自动修改。适合从零开始、不知道要什么风格时用。
- critique
设计审查工具。它不修改代码，只输出问题清单和影响排序。强制要求先截图（Playwright 或用户提供），再从视觉层级、清晰度、反套路模式等角度挑毛病。适合做完之后、交付之前用。

从0开发前端时，可以如此配合使用
一个务实的顺序是：

第一步：用 Open Design 或 ui-ux-pro-max 定方向。 如果你完全没画面感，Open Design 的 web-prototype 或 mobile-app skill 可以快速出一个可看的 HTML 原型。如果你已经清楚产品类型（SaaS 仪表盘、落地页、电商），ui-ux-pro-max 直接输出设计系统更高效。

第二步：需要品牌参照时，加 awesome-design。 明确说“像 Linear 那样克制”或“像 Stripe 那样精致”，让它读取对应品牌的设计语言。

第三步：用 taste skill 做 anti-slop 补强。 如果第一版出来感觉“像 AI 做的”，用 taste skill 的旋钮调一下方差和密度，打破模板感。

第四步：用 critique 或 Open Design 的审查 skill 把关。 检查视觉层级、可访问性、响应式覆盖，再进入实现。

> Open Design 是“设计工作站”，其他几个是“设计规则包”。从 0 开始时，用 Open Design 出原型和方向，用 ui-ux-pro-max 或 taste skill 做特定环节的补强，而不是全部同时启用。


## 网络爬取
Firecrawl 的 Skill 是一套自包含的知识包，安装后 AI 编码代理（如 Claude Code、Cursor、Codex）能自动发现并学会使用 Firecrawl 的网页数据能力，无需手动配置端点或编写工具定义。
### 它解决什么问题
AI 代理自带的网页抓取工具通常会在 JavaScript 渲染重的站点上失效，或者把整页 HTML 塞进上下文，浪费大量 token。Firecrawl Skill 让代理学会用统一的 CLI 接口获取干净的 Markdown 或结构化 JSON，结果直接写入文件系统而非堆在对话里。


## 学习
- Build your own x
是一个免费的开源教程汇总列表，核心主张是：通过从零开始重新实现一个你日常使用的工具，来真正理解它的工作原理。
涵盖哪些内容
教程覆盖的范围非常广，从底层系统到应用层都有：

类别	示例
系统与底层	操作系统、编程语言、数据库、Docker、Git
网络与协议	Web 服务器、BitTorrent 客户端、网络栈
图形与多媒体	3D 渲染器、模拟器/虚拟机、体素引擎
AI 与数据	神经网络、AI 模型、搜索引擎
工具与前端	Shell、文本编辑器、正则引擎、前端框架
教程以语言标签标注（Python、JavaScript、C、C++、Go 等），其中 Python 教程最多（约 72 篇），其次是 JavaScript（51 篇）和 C（49 篇）。


## 实用类工具
- MarkitDown
微软开源的，能将大部分的文件转成markdown格式的文档



## 视频制作
一条完整的“AI Agent 驱动视频生产链”：OpenMontage 做总控，HyperFrames 或 Remotion 做画面渲染，VoiceStudio 做声音生成。你不需要自己判断用哪个引擎，只需要把需求说清楚，让 OpenMontage 在提案阶段替你选。

### 四者分工一览
工具	角色	你需不需要直接操作
OpenMontage	总控编排层：拆解需求、选引擎、调度全流程	只需要用自然语言描述需求
HyperFrames	画面引擎 A：HTML/CSS 出片，适合排版类动画	不需要（由 OpenMontage 调度）
Remotion	画面引擎 B：React 编程出片，适合镜头感强的片子	不需要（由 OpenMontage 调度）
VoiceStudio	声音层：配音、克隆、转录	通过 MCP 让 Agent 调用，或直接调 API
### 实际配合方式
第一步：OpenMontage 接管需求

你在 Claude Code 里向 OpenMontage 描述要做什么视频。它在提案阶段会同时决定两件事：创意语法（renderer_family，如讲解类、产品展示类）和技术引擎（render_runtime，即 HyperFrames / Remotion / FFmpeg）。如果机器上两个引擎都装了，它有硬性规则必须把选项摆给你看，不能偷偷默认。

第二步：引擎选择逻辑（OpenMontage 自动判断）

根据 OpenMontage 官方决策矩阵：

选 HyperFrames：需要数据图表、颗粒叠加、着色器转场等 registry block（HyperFrames 独有）；画面以排版、信息图为主。

选 Remotion：已有 React 场景组件可复用（文字卡、统计卡、TalkingHead 等）；需要逐词字幕烧录或数字人口型同步。

选 FFmpeg：纯剪辑拼接，不需要动效。

一个简单的判断口径：画面以“排版”为主选 HyperFrames，以“镜头”为主选 Remotion。

第三步：VoiceStudio 补声音

VoiceStudio 通过 MCP 服务器接入 Claude Code，安装一条命令：

bash
claude mcp add voicestudio uvx voicestudio-mcp
装好后 Agent 会多出 vs_generate_speech、vs_clone_voice 等工具。你只需要说“用某个声音念这段旁白”，Agent 调用后返回 WAV 文件路径。也有现成的 VoiceStudio + HyperFrames 流水线项目，用 curl 直接调 VoiceStudio 的本地 API（默认端口 3900）生成旁白，再交给 HyperFrames 渲染。

第四步：合成输出

OpenMontage 的 compose 阶段会把 edit_decisions、asset_manifest 等产物翻译成对应引擎的项目文件，跑 lint → validate → render，返回最终 MP4 路径。


## 模型训练
autoresearch
