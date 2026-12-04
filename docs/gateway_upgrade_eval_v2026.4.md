# OpenClaw Gateway 升级评估：v2026.3.13-1 → v2026.4.x

> 初次评估：2026-04-04
> 二次评估：2026-04-10（上游已到 v2026.4.9，#59265 仍 OPEN）
> 三次评估：2026-04-29（实证查明：#59265 已 closed but no fix evidence + 发现 v2026.4.26 新硬阻塞 #73358 + 引入 tripwire 决策框架）
> 四次评估：2026-05-05（#73358 已 v2026.4.27 修复，战略路径已开，推荐方案 C 等 5.x 沉淀，第十三节）
> 五次评估：2026-06-08（上游 v2026.6.1，6.x 加 SQLite/plugin breaking，#59265 仍无 fix，用户决策 hold 到 6/20 时间表，目标 v2026.4.27，第十四节）
> **升级执行：2026-06-11 完成 3.13-1 → v2026.4.27**（前置验证当日 GO，实录见第十五节）
> 六次评估：2026-07-04（深评「4.27 能否无损继续升级」→ 继续 hold；三结构性迁移 M1/M2/M3 + 回滚退化为有损单向门；设三条收敛判据，第十七节）
> 七次评估：2026-07-20（2026.7.1 stable 触发判据跟踪 → 继续 hold，判据全未满足；Node 门槛升为区间黑名单，第十八节）
> 八次评估：2026-09-01（2026.8.1 stable 触发判据跟踪 → 继续 hold；判据 ② 首次满足、① 仍未满足、③ 待我方确认；新增「默认自主行为扩张」风险与可量化持有成本，第十九节）
> 九次评估：2026-09-06（2026.8.2 / 9.1 / 9.2 三个 stable 5 天内发布触发判据跟踪 → 继续 hold；判据 ① ❌ 三版全 DIRTY、② 🔴 由 ✅ 退回（6 天 4 个 stable）、③ ✅；上游 changelog 换格式 → 19.8 协议按其自带重标定分支加行内 PR 引用量；默认自主行为再增 3 项进 7.0 前置 C，第二十节）
> 十次评估：2026-09-09（2026.9.3 stable 触发——20.6 预设跟踪点到期 → 继续 hold；判据 ① ❌ 9.3 DIRTY 16 计数仍 0、② 🔴 9.2→9.3 间隔 3 天「积压冲刷」假设证伪、③ ✅ 但 engines 首次在 8.x/9.x 线内收紧为 `>=24.16.0 <25 || >=26.1.0`（SQLite 文本截断驱动，Node↔SQLite 耦合二次收紧）；默认自主行为再增 2 项进 7.0 前置 C（10→12），第二十一节）
> 十一次评估：2026-09-13（2026.9.4 stable 触发——21.5 预设跟踪点到期 → 继续 hold；判据 ① ❌ 9.4 DIRTY 9 计数仍 0 且**上游 changelog 自述 schema 变更阻断自动回滚 = 17.4 单向门被上游文档追认**、② 🔴 9.3→9.4 间隔又 3 天（连续两个 3 天间隔，节奏稳态化）→ 预注册评估节奏日落规则「三项全同只追加读数不新开节」、③ ✅ engines 与 9.3 逐字同；第四类风险经 dist 源码核实零新增（Cloud ready workers 需云后端配置 / Command review 门控 mode=auto），前置 C 保持 12 项，第二十二节）
> 十二次评估：2026-09-22（2026.9.5 stable 触发——22.5 预设跟踪点到期，且判据 ② 由 🔴 变 🟡 = 日落规则「任一判据状态变化」→ 新开节而非追加读数 → 继续 hold；判据 ① ❌ 9.5 DIRTY 2 计数仍 0（连续第六个 DIRTY，Highlights 首条即 session 历史保留/修复）、② 🟡 9.4→9.5 间隔 7.94 天（7.1→8.1 以来首个 ≥7 天，但 4 周窗主线 1.75/周 + 维护线 7.33–7.35 四天三版，🟡 ≠ ✅）、③ ✅ engines 三版逐字同；第四类风险 **+1**：`tools.message.crossContext.allowAcrossProviders` 默认 false→true（#149875，dist 9.4 `=== true` → 9.5 `!== false`），`message` 在 PA 白名单内 → 前置 C 12→13；并发上限 `cpus × 4` 且 16 上限退役（#147423）第 7 项原位加注；Daybreak cyberFailover 经 dist 核实只对 OpenAI 原生错误码触发登记不入；预注册 tripwire [2/6] 版本差距 39/50 约 4 周内触发时的处置，第二十三节）
> 十三次评估：2026-09-24（2026.9.6 stable 触发——23.5 预设跟踪点到期，判据 ② 由 🟡 回到 🔴（9.5→9.6 间隔 4.91 天）= 日落规则「任一判据状态变化」→ 新开节 → 继续 hold；判据 ① ❌ 9.6 DIRTY 7 计数仍 0（连续第七个 DIRTY，「complete schema migrations when updating from 2026.9.2」#153657 = 多跳升级状态修复第四次按起跳版本补）、② 🔴 4 周窗主线 8 个 stable = 2.0/周（历次最高）、③ ✅ engines 四版逐字同；19.8 协议第十点：叙述段 bullet 形态再换（`- Xxx:` 非 `- **`）叙述条目读数归 0，仅行内引用 651 过门槛可判；第四类风险候选 3 项：Tool Search 默认开（#154068）**dist 核实门控仅对 Ollama/LM Studio/`localService` 路由生效、我方自定义 provider 不触发，但 changelog/docs 宣称「embedded runs 未设即开」与代码不一致 → 前置 C 第 14 项作预防性显式关闭**（若触发，proxy 白名单会剥掉 `tool_search`/`tool_call` = PA 静默失能），Desktop sharing / Telegram 批处理登记不入；tripwire [2/6] 40/50 剩 10，第二十四节）
> 十四次评估：2026-10-02（2026.9.7 stable 触发——24.5 预设跟踪点到期，三条判据与第十三次逐项相同（❌🔴✅：① 9.7 DIRTY 20 计数仍 0，连续第八个 DIRTY，Highlights 头两条都是迁移安全；② 9.6→9.7 间隔 6.19 天仍 🔴，4 周窗主线回落到 1.5/周属单点读数；③ engines 五版逐字同），但 Discord `allowBots` 省略时由丢弃变接收（#157091，dist `=== true` → `?? true`）= 代码级新默认自主行为 → 按日落规则新开节；前置 C 14 → 15（预防性：当前 `groupPolicy` 空白名单下不触发，保护来自运营配置而非代码门控）；前置 B 加 weixin 2.4.9 仍引用三个 removal-pending SDK 子路径的核对；预注册「新默认自主行为」判定口径；tripwire [2/6] 43/50，第二十五节）
> **2026.9.8 追加读数：2026-10-05**（2026.9.8 stable 10-03 发布——25.5 预设跟踪点到期；三条判据与第十四次逐项相同 ❌🔴✅，且按 25.5 预注册口径无新默认自主行为（9.8 自述「No intentional capability changes」hotfix；Tool Search 门控函数 9.7↔9.8 逐字节相同；discord `allowBots ?? true` 不变）→ 按日落规则只在第二十五节追加 **25.6**，不新开节、不重置 LAST_EVAL_DATE。① 9.8 协议六点读数 12/0/35/12/16 按门槛不可判，按 19.8 本日修订的「hotfix 规模 stable」分支内容直判 → DIRTY 2（SQLite contention / Windows 9.4 schema transitions），连续干净计数仍 0；② 9.7→9.8 间隔 2.94 天 🔴；③ engines 六版逐字同 ✅；tripwire [2/6] 45/50 剩 5，预计 10-12 或 10-19 触发）
> **2026.9.9 / 10.1 / 10.2 追加读数：2026-10-12**（9.8 之后 9 天连发 3 个 stable——9.9（10-08，hotfix）/ **10.1**（10-10，新 minor 线）/ 10.2（10-12）；三条判据与第十四次逐项相同 ❌🔴✅，且按 25.5 口径无新默认自主行为（10.2 provider-native compaction 默认只对 `openai` / `anthropic` provider 生效，我方 `qwen-local` openai-completions 不在门控路径；Claws 迁移是手动命令 + experimental 开关；Tool Search 门控函数与 9.8 逐字节相同；discord `allowBots` 不变）→ 第二十五节追加 **25.7**，不新开节、不重置 LAST_EVAL_DATE。① 9.9 DIRTY 1（hotfix 分支，结论不依赖该分支是否适用）/ 10.1 DIRTY 28 / 10.2 DIRTY 1，连续干净计数仍 0；② 间隔 5.31 / 2.55 / 1.28 天 🔴；③ engines 九版逐字同 ✅（9.3 起）。**前置 B 跟踪点兑现**：10.1 真删除 `config-runtime` / `channel-message` / `infra-runtime`（exports 与 dist 文件均无），weixin **2.4.10**（10-11）是迁移版本 → 目标 ≥10.1 须与 core 同窗口装 weixin ≥2.4.10；7.2 / 7.4 加 WhatsApp 凭据迁移核对（10.1 Doctor 把 legacy 共享根凭据移入 `credentials/whatsapp/default/`）；tripwire [2/6] 48/50 剩 2，预计 **10-19** 触发，处置按 23.5 预注册）
> 十五次评估：2026-10-20（tripwire [2/6] 触发日（现行口径 52/50，10-19 周一 09:10 的运行触发）+ 2026.10.3 / 10.4 / 10.5 三个 stable → 继续 hold；判据与第十四次逐项相同 ❌🔴✅（① 10.3 DIRTY 4 / 10.4 按 hotfix 分支直判 DIRTY 1 / 10.5 DIRTY 21，计数仍 0；② 间隔 1.34 / 2.43 / 2.89 天，4 周窗主线 2.25/周为历次最高；③ engines 自 9.3 起十二版逐字同），但 dist 实证 owner-conversation automation repair 默认开（`cron` 在 PA 白名单）= 新默认自主行为 → 按日落规则新开节；前置 C 15 → 18（+ exec 空输出完成事件 / 多 agent 入站兜底改变）+ 1 项开窗前全量基线；**更正 25.7**：repair 代码自 10.1 起即在、10.1 changelog 未写 → 候选来源补 docs 默认值增量对比；tripwire 计数按 23.5 预注册由用户选「改口径」→ 主线 minor stable 52 → 39，第二十六节；同日 26.6：Mac Mini 实测 + dev 实跑两段 Doctor → 前置 D 两段式升级（7 月前安装须先过 2026.9.5）+ 第 18 项定档为给 research 加 `default: true`）
> 十六次评估：2026-10-27（2026.10.6 / 10.7 两个 stable 触发——26.5 预设跟踪点到期，且判据 ③ 由 ✅ 变 ❌ = 日落规则「任一判据状态变化」→ 新开节 → 继续 hold；判据 ❌🔴❌：① 10.6 DIRTY 4 / 10.7 DIRTY 1 计数仍 0（连续第十六至十七个 DIRTY）、② 10.5→10.6 3.64 天 / 10.6→10.7 1.79 天 🔴（4 周窗主线 2.5/周历次最高）、③ **10.6 起 `engines.node` 收紧为 `>=24.22.1 <25 || >=26.12.1`**（根因 = Node 2026-10 安全发布拒绝 eMudhra 事件被攻破密钥签发的 TLS 链，非 SQLite；10.6+ 启动守卫与 `openclaw update` 预检都执行该下限）而 Mac Mini 26.5.0 在区间外；dist 复查七个门控函数 10.5↔10.7 哈希归一化后逐字同、docs 默认值对比仅 4 条新增（★ 1 登记不入）→ 无新默认自主行为，前置 C 保持 18 项；26.6 升级路径文档对比首次执行：桥接版本 2026.9.5 未变；行动 = `brew upgrade node` 至 ≥26.12.1 不等开窗（Node 安全修复本身就该做），第二十七节）
> **2026.10.8 / 10.9 追加读数：2026-11-02**（10.7 之后 5 天连发 2 个 stable——**10.8**（10-27 11:24Z，162 个 PR，第十六次评估当日下午）/ **10.9**（10-29 15:46Z，48 个 PR，自述维护版）；三条判据与第二十七节 10-27 后记记录的状态逐项相同 ❌🔴✅——① 10.8 DIRTY 2 / 10.9 按 19.8 hotfix 分支内容直判 DIRTY 2（结论不依赖该分支是否适用），计数仍 0；② 10.7→10.8 3.16 天 / 10.8→10.9 2.18 天 🔴，4 周窗主线 2.5/周；③ engines 两版与 10.6 逐字同，Mac Mini 26.12.1 在区间（上游、我方两半皆在区间；我方侧的变化已于 10-27 后记登记，本次读数无状态变化）；按 25.5 口径 dist 核实无新默认自主行为（七个门控函数 10.7↔10.9 哈希归一化后逐字同；docs 默认值对比 4 条 ★ 1 为 Control UI 心跳间隔登记不入；26.6 升级路径文档对比桥接版本 2026.9.5 未变；exports 零变化）→ 按日落规则只在第二十七节追加 **27.6**，不新开节、不重置 LAST_EVAL_DATE。持有成本 59 stable（主线 43 / 维护线 13 / -N 3）、tripwire [2/6] 43/50 剩 7（预计 11-23 前后触发按 23.5 处置）、weixin 2.4.10 落后 5 版 / 133 天、4.27 未 deprecate 187 天）
> **2026.10.10 / 11.1 / 11.2 追加读数：2026-11-09**（10.9 之后 10 天连发 3 个主线 stable——**10.10**（11-03 02:26Z，3,018 in-range PR，beta.1–beta.5 跑了约一周的大版本）/ **11.1**（11-05 09:41Z，**新 minor 线**，78 PR）/ **11.2**（11-08 09:48Z，115 PR）；三条判据的状态符号与 27.6 全同 ❌🔴✅——① 10.10 DIRTY 3 / 11.1 DIRTY 4 / **11.2 CLEAN 0 命中 = 19.8 协议建立以来第一个 CLEAN，连续干净计数由 0 变 1（1/2）**，状态符号仍 ❌；② 4.44 / 2.30 / 3.00 天 🔴，4 周窗主线 2.75/周历次最高；③ **上游放宽**——10.10 起 engines 回到 `>=24.16.0 <25 || >=26.1.0`，10.6 的安全下限降为非阻塞「安全推荐」warning，Mac Mini 26.12.1 在新旧区间与推荐档内 ✅ 不回退；按 25.5 口径 dist 核实无新默认自主行为（七个门控函数 10.9↔11.2 逐字同；docs 默认值对比 133 条 ★ 35 逐条登记不入；**Doctor `allowFrom → groupAllowFrom` 复制**（whatsapp 能力位 10.10 起、11.1 收紧）= 物化既有运行时回退非自主行为，登记不入前置 C 但进 7.2 / 7.4 核对）→ 按日落规则只在第二十七节追加 **27.7**，不新开节、不重置 LAST_EVAL_DATE；前置 B：exports 10.9→10.10 +5/−1（删 `path-existence-runtime`）后零变化、weixin 仍 2.4.10 → 不变；26.6 对比：桥接 2026.9.5 未变，但 27.6 登记的四条 10.9 文档事实在 11.2 被收回或删除；持有成本 62 stable（主线 46 / 维护线 13 / -N 3）、**tripwire [2/6] 46/50 剩 4（预计 11-16 或 11-23 触发按 23.5 处置）**、weixin 落后 5 版 / 140 天、4.27 未 deprecate 194 天；**下一 stable 若再 CLEAN → ① 满足 = 状态变化 → 新开第二十八节做开窗前正式评估**）
> **2026.11.3 追加读数：2026-11-11**（11.2 之后 2.34 天发 **11.3**（11-10 17:59Z，自述 34 in-range + 0 seed-only，Changes 段原文「No new configuration options or features」= hotfix 规模）；三条判据的状态符号与 27.7 全同 ❌🔴✅——① 协议六点读数 20 / 10 / 24 / 30 / 34 按门槛不可判，19.8 hotfix 分支三条件全满足 → 内容直判 0 命中 → **N/A_HOTFIX，不计入任一侧，连续干净计数仍 1/2**（不走该分支则 rc=3 同样不计入，结论不依赖分支）；② 2.34 天 🔴，4 周窗主线 2.5/周；③ engines 与 11.2 逐字同 ✅；十个门控函数 11.2↔11.3 逐字同、docs 默认值对比 3 条（★ 0，全在 Ollama 面）；**26.6 升级路径文档对比抓到一处 changelog 未写的默认值变化**——未设 `maxTokens` 的模型行默认输出上限 8192 → 32768（dist `DEFAULT_MODEL_MAX_TOKENS` 两版对照），我方 `qwen-local` 行记录为显式 8192 → 不生效、Doctor 只报一条信息不改写，非自主行为 → 登记不入前置 C，进 7.2 / 7.4 核对 → 按日落规则只在第二十七节追加 **27.8**，不新开节、不重置 LAST_EVAL_DATE；exports +1（weixin 不引用）、桥接 2026.9.5 未变；持有成本 64 stable（主线 47 / 维护线 14 / -N 3）、**tripwire [2/6] 47/50 剩 3（预计 11-16 或 11-23 触发按 23.5 处置）**、weixin 落后 5 版 / 142 天、4.27 未 deprecate 195 天；下一 stable 的两个分支不变：再 CLEAN → 新开第二十八节做开窗前正式评估，DIRTY → 计数归零）
> 十七次评估：2026-11-19（2026.11.4 / 11.5 两个 stable 触发——27.8 预设跟踪点到期；三条判据的状态符号与 27.8 全同 ❌🔴✅，但 ① 11.4 DIRTY 2 / 11.5 DIRTY 3，**连续干净计数 1 → 0**；② 5.42 / 1.25 天，4 周窗主线 2.5/周；③ engines 与 11.3 逐字同。**11.5 dist 实证 heartbeat 机制整体退役**（`runHeartbeatOnce` 16 处 → 0，新增 `createDefaultProactiveJob`：默认启用、每 30 分钟、agent 主会话回合、投递 owner 私聊；heartbeat 配置键成为无效配置，由 Doctor 转成普通自动化任务，重复抑制与无路由跳过取消）= 落在我方面上的默认自主行为变化 → 按日落规则新开节；前置 C 第 3、6 项原位改写（仍 18 项 + 1 项全量基线），7.2 / 7.4 加 heartbeat 读数与任务核对；上游文档存在 9.5 / 9.7 两个中转版本、我方工作区用的嵌套 `workspace-state.json` 布局指向 9.7，登记为开窗前实跑要回答的问题；共享状态库升到 schema 30；11.5 构建产物变量名混淆，dist 对照改用标识符归一化比较。两段 Doctor 串联的结果本次未能实跑（dev Node 不在区间、下载被权限策略拒绝），登记为开窗前必做。tripwire [2/6] 49/50 剩 1。第二十八节）
> **2026.11.6 机械读数：2026-11-20**（按 11-19 节奏规则只做三条判据读数，见 **28.6**：① 协议读数 17 / 52 / 137 / 69 / 33，两量皆低于门槛 → 不可判，不计入任一侧，连续干净计数仍 0/2（自述 189 in-range，hotfix 分支不适用；整份迁移关键词 0 命中但不可判优先，不记 CLEAN）；② 11.5 → 11.6 间隔 2.29 天 🔴，4 周窗主线 2.5/周；③ engines 与 11.5 逐字同 ✅；4.27 未被弃用（207 天）；tripwire [2/6] 读数 50/50 到阈值 → 用户决策阈值 50 → 75；不新开评估节、不重置 LAST_EVAL_DATE）
> **2026.11.7 / 11.8 / 11.9 / 11.10 机械读数：2026-11-27**（按节奏规则只做三条判据读数，见 **28.7**：① 11.7 读数 39 / 93 / 297 / 132 / 125 → DIRTY 2；11.8 读数 103 / 33 / 195 / 136 / 305 → DIRTY 41；11.9 读数 50 / 3 / 12 / 53 / 13 → 不可判，不计入任一侧；11.10 读数 57 / 1795 / 5013 / 1852 / 233 → DIRTY 46；连续干净计数仍 0/2；② 间隔 3.35 / 1.37 / 0.60 / 0.19 天 🔴，4 周窗主线 2.75/周；③ engines 四版与 11.6 逐字同 ✅；4.27 未被弃用（211 天）；tripwire [2/6] 读数 54/75；11.8 起 changelog 新增「Upcoming deprecations」清单，其中的迁移指南链接会让协议每版都命中——只登记，不改规则；不新开评估节、不重置 LAST_EVAL_DATE）
> **2026.11.11 / 11.12 / 11.13 / 12.1 / 12.2 机械读数：2026-12-04**（按节奏规则只做三条判据读数，见 **28.8**：① 11.11 读数 8 / 0 / 7 / 8 / 8 → 不可判，不计入任一侧；11.12 读数 38 / 8 / 85 / 46 / 134 → DIRTY 44，44 条全部在弃用期限清单里、清单外 0 条；11.13 读数 75 / 29 / 540 / 104 / 363 → DIRTY 45（清单外 2 条）；12.1 读数 14 / 21 / 816 / 35 / 32 → 不可判（自述 837 in-range，整份 0 命中，不记 CLEAN）；12.2 读数 12 / 2 / 35 / 14 / 33 → 不可判；连续干净计数仍 0/2；② 间隔 2.96 / 1.07 / 1.82 / 1.15 / 1.64 天 🔴，4 周窗主线 3.5/周；③ engines 五版与 11.10 逐字同 ✅；4.27 未被弃用（218 天）；tripwire [2/6] 读数 59/75；12.1 起 changelog 不再带「Upcoming deprecations」小节；不新开评估节、不重置 LAST_EVAL_DATE）
> 评估者：Claude Code
>
> 🔴 **当前态（本行为单一真理源，其余章节均为各自时点快照）**
> 部署版本 **v2026.4.27**（2026-06-11 起）| 上游 latest **2026.12.2**（2026-12-03；11.11–12.2 机械读数见 28.8，11.7–11.10 机械读数见 28.7，11.6 机械读数见 28.6；最近一次正式评估对象 11.4 / 11.5 见第二十八节；11.3 追加读数见 27.8，上一个 stable 2026.11.2 与 10.10 / 11.1 见 27.7，10.8 / 10.9 见 27.6，10.6 / 10.7 见第二十七节，10.3 / 10.4 / 10.5 见第二十六节）|
> 决策 **继续 hold**（第十七次评估，2026-11-19）| 判据与下次跟踪点见 **第二十八节 28.5** | tripwire [2/6] 自 10-20 起按主线 minor stable 计数（10-27 读数 41/50，11-02 读数 43/50，11-09 读数 46/50，11-11 读数 47/50，11-19 读数 49/50，11-20 读数 50/50 到阈值 → 用户决策阈值调为 75，读数记 50/75，11-27 读数 54/75，12-04 读数 59/75）| 判据 ③ 我方侧已于 2026-10-27 回 ✅（Mac Mini Node 26.5.0 → 26.12.1，restart.sh 健康；10.10 起上游区间放宽，不回退）| 判据 ① 连续干净计数 **0/2**（11.2 首个 CLEAN，27.7；11.3 为 hotfix 规模、不计入任一侧，27.8；11.4 / 11.5 均 DIRTY，计数归零，第二十八节；11.6 不可判、不计入任一侧，28.6；11.7 / 11.8 / 11.10 DIRTY、11.9 不可判，28.7；11.12 / 11.13 DIRTY、11.11 / 12.1 / 12.2 不可判，28.8） | **节奏规则（2026-11-19 用户决策）**：hold 期间每个新 stable 只做机械读数，完整评估只在第二十八节末后记列出的触发条件出现时做；沙箱实跑两段 Doctor 留到开窗前

---

## 一、版本概览

> ⚠️ **2026-04 初次评估时点快照**（勿作当前判断依据）。当前部署版本与上游 latest 见文档头部「当前态」行。

| 项目 | 值（初次评估时） |
|------|------|
| 当时部署版本 | v2026.3.13-1（已于 2026-06-11 升级到 v2026.4.27） |
| 原 hold 条件 | 等 @openclaw/whatsapp 正式发布 + ClawHub 429 修复 |
| 最新稳定版 | **v2026.4.9**（2026-04-10 确认，npm 可用） |
| 上次评估最新版 | v2026.4.2（2026-04-03） |
| 中间版本 | v2026.3.23 → 3.23-2 → 3.24 → 3.28 → 3.31 → 4.1 → 4.2 → 4.5 → 4.7 → 4.8 → 4.9 |

## 二、原 Hold 条件评估

### 条件 1：@openclaw/whatsapp 正式发布 → **已满足**

- WhatsApp sidecar 在 v2026.3.23 已重新打包为 bundled plugin（`dist/extensions/whatsapp/light-runtime-api.js` 随 npm tarball 分发）
- v2026.4.1 进一步改进：WhatsApp inbound message timestamps 注入 model context
- 相关 issue #52838（WhatsApp silently broken）已关闭
- 相关 issue #53247（missing light-runtime-api crash）已关闭

### 条件 2：ClawHub 429 #54446 → **仍未修复，但已不阻塞**

- ClawHub 429 是 marketplace 服务端限流问题，影响 `openclaw plugins install` 从 ClawHub 安装
- WhatsApp 已改为 bundled 分发（不再需要从 ClawHub 下载），因此 429 不影响 WhatsApp 功能
- 结论：此条件降级为**非阻塞**

**Hold 条件综合判定：已满足，可以评估升级。**

## 三、v2026.4.1 新功能（与我们相关的）

| 功能 | 影响 | 价值 |
|------|------|------|
| **WhatsApp timestamp 注入** | 消息时间戳传入 model context | 中：PA 可感知消息发送时间 |
| **`/tasks` 任务面板** | 会话内查看后台任务状态 | 低：我们用 system crontab |
| **Per-job tool allowlists** (`openclaw cron --tools`) | cron 任务可指定工具子集 | 低：我们的 cron 多数是 system crontab |
| **Bundled SearXNG provider** | 自托管搜索引擎 | 低：我们用 Brave Search |
| **Amazon Bedrock/Guardrails** | 新 provider 支持 | 无：我们用自定义 qwen-local |
| **Plugin allowlist 兼容** | bundled channel plugins 在限制性 allowlist 下仍可加载 | 中：确保 WhatsApp 不被意外屏蔽 |

## 四、Breaking Changes（关键风险）

### 4.1 配置迁移策略变更（⚠️ 中风险）

**变更**：超过 2 个月的 legacy config key 不再自动迁移，改为 validation 失败。

**影响评估**：
- 我们的 `openclaw.json` 在 v2026.3.13-1 时代创建
- 需要在升级前运行 `openclaw doctor --fix` 检查和修复 legacy key
- 如果有 2 个月前的旧格式 key，升级后 Gateway 可能无法启动

**缓解**：升级前先备份 `~/.openclaw/openclaw.json`，运行 `openclaw doctor --fix`

### 4.2 Plugin SDK 废弃旧接口（⚠️ 低风险）

**变更**：Plugin SDK 废弃 legacy provider compat subpaths + 旧 bundled provider 设置。

**影响评估**：
- 我们不使用自定义 plugin，风险低
- 但 WhatsApp/Discord bundled plugins 的内部加载路径可能变化
- 升级后需验证 `openclaw channels status --probe`

### 4.3 qwen-portal-auth 移除（✅ 无影响）

**变更**：移除 portal.qwen.ai OAuth，需迁移到 Model Studio。

**影响评估**：我们通过自建 Adapter(:5001) 对接远程 GPU，不使用 qwen-portal-auth。**零影响**。

### 4.4 x_search 配置路径变更（✅ 无影响）

**变更**：x_search 从 `core tools.web.x_search.*` 移到 `plugins.entries.xai.config.*`。

**影响评估**：我们不使用 x_search（用 Brave Search）。**零影响**。

## 五、已知 Bug 与新增风险

### 5.1 #59265: Agents working in secret — no actions visible in chat（⚠️⚠️ 高风险）

**描述**：Agent 在后台执行操作，但 chat 中不显示任何 action。
**状态**：OPEN，未修复，无 assignee。**v2026.4.2 macOS 上也已确认复现**。
**症状**：Chat history 消失、agent 输出不可见、WebSocket 断连重连 (code 1001)。
**关联**：可能与 auto-failover 功能有关。

**影响评估**：
- 如果影响 WhatsApp 通道，用户将看不到 PA 的工具调用过程
- **v2026.4.2 未修复此问题**
- **建议**：此 bug 是当前最大升级阻塞，等修复后再考虑

### 5.2 `trusted-proxy` auth 变更（⚠️⚠️ 高风险，v2026.3.31）

**变更**：拒绝混合 shared-token 配置，local-direct fallback 需要配置 token，不再隐式信任同主机调用。

**影响评估**：
- 我们的 Tool Proxy(:5002) 转发请求到 Gateway(:18789)，都在 localhost
- 如果 Gateway 之前隐式信任 localhost 调用，此变更可能**中断 Proxy→Gateway 链路**
- **必须在升级前确认** `openclaw.json` 中的 auth 配置是否充分

### 5.3 #58701: v2026.3.31 bundled plugin runtime deps（✅ 已修复）

**描述**：v2026.3.31 npm tarball 缺少 grammy、@aws-sdk 等依赖。
**状态**：CLOSED，v2026.4.1 已修复。

### 5.4 Exec 环境安全加固（⚠️ 中风险，v2026.3.31）

**变更**：exec 环境屏蔽 proxy/TLS/Docker/Python 包索引/编译器路径等环境变量。
**影响评估**：我们的 cron 脚本通过 `bash -lc` 加载环境。如果 Gateway exec 工具屏蔽了某些 env，可能影响 openclaw cron 内的 agent 任务。System crontab 不受影响。

## 六、我们的集成点风险矩阵

### 6.1 高影响集成点

| 集成点 | 调用量 | 升级风险 | 验证方法 |
|--------|--------|----------|----------|
| `openclaw message send` (WhatsApp) | 35+ 处 | 🟡 中 | `openclaw message send --channel whatsapp -t "$PHONE" -m "test"` |
| `openclaw message send` (Discord) | 35+ 处 | 🟡 中 | `openclaw message send --channel discord -t "$DISCORD_TARGET" -m "test"` |
| Gateway :18789 /health | 8+ 脚本 | 🟢 低 | `curl -s http://localhost:18789/health` |
| `openclaw.json` 配置 | 核心 | 🟡 中 | `openclaw doctor --fix` + 启动验证 |
| Session 管理 | 每 6h 清理 | 🟢 低 | 清理脚本用 rm，不依赖 Gateway API |
| launchd KeepAlive | 进程管理 | 🟢 低 | plist 不随 npm 升级变化 |
| 媒体存储路径 | 图片理解 | 🟡 中 | 发送图片 → 检查 `~/.openclaw/media/inbound/` |

### 6.2 Tool Proxy 兼容性

| 关注点 | 风险 | 说明 |
|--------|------|------|
| OpenAI-compatible API 格式 | 🟢 低 | Gateway → Proxy(:5002) 的请求格式是 OpenAI 标准，不太可能变 |
| 工具 schema 格式 | 🟡 中 | 如果 Gateway 改变工具 schema 传递方式，proxy_filters 可能需要调整 |
| SSE 响应格式 | 🟢 低 | 标准 SSE 格式，变化可能性低 |
| `sessions_spawn`/`sessions_send` | 🟡 中 | 多 Agent 功能可能有行为变化 |

## 七、升级 SOP（如决定升级）

### 7.0 前置条件

> **目标版本不在本节硬编码**——由**最近一次评估的结论**决定（评估节按时间倒序：第二十八节 = 最新）。
> 截至第十七次评估（2026-11-19）结论为**继续 hold，无目标版本**；本 SOP 仅在用户明确决定升级后启用。

- [ ] **目标版本**：读最新评估节的结论确定（当前第二十八节 28.5）。**禁止沿用本文档任何历史节里的版本号**——它们是当时的时点判断。
- [ ] **时间窗口**：工作日白天，确保能快速处置（注意：回滚不再是无损的，见 7.5）
- [ ] **在 Mac Mini 上 SSH 直连执行**（禁止通过 WhatsApp 触发）
- [ ] **前置 A · Node 版本区间**（第七次评估 18.4 起）：确认 `node -v` 落在目标版本 `engines.node` 声明的区间内。7.1/8.1/8.2/9.1/9.2 的区间是 `>=22.22.3 <23 || >=24.15.0 <25 || >=25.9.0`（**区间黑名单**，排除 node 23.x 全部与 24.0–24.14），根因是 SQLite WAL 数据损坏安全；**9.3 起收紧为 `>=24.16.0 <25 || >=26.1.0`**（Node 22.x / 25.x 全部退出，根因是 SQLite 文本截断，第十次评估 21.3）——区间会随 stable 变动，**每次以目标版本 `npm view openclaw@<目标> engines.node` 实测为准，不能只确认「够新」**。**9.4 与 9.3 逐字相同**（第十一次评估 22.3）。**9.5 与 9.4 / 9.3 逐字相同**（第十二次评估 23.3，三版未变）。**9.6 与 9.5 / 9.4 / 9.3 逐字相同**（第十三次评估 24.3，四版未变）；9.6 继续修 updater 的 Node 路径（「complete managed Gateway upgrades after Node.js installation paths change」#145335 等）= 升级后 Node/服务环境核对仍必要。**9.7 与 9.6 / 9.5 / 9.4 / 9.3 逐字相同**（第十四次评估 25.3，五版未变）；9.7「macOS keeps saved Gateway runtime pins instead of replacing them automatically」与下述 updater 替换风险同向缓解，核对仍保留（以实测为准）。**9.4 起升级路径自身会动 Node**：updater 会在服务 Node 运行时不受支持时替换 launchd 托管服务的运行时（「replace unsupported service Node runtimes」#142195…#144031）+ CLI 在可用的受支持 Node 下重执行（#143464）+ 不兼容时主动提议 Node.js 更新（#142742/#143344）——**升级后核实 plist/服务实际执行的 node 未被 updater 替换**（V37.9.13 单一管理者语义；Mac Mini 26.5.0 在区间时不应触发，触发即异常）。 **10.6 起收紧为 `>=24.22.1 <25 || >=26.12.1`**（第十六次评估 27.3；根因 = Node 2026-10 安全发布拒绝 eMudhra 事件被攻破密钥签发的 TLS 链，不是 SQLite；10.6+ 的启动守卫 `assertSupportedRuntime`、Gateway 运行时选择与 `openclaw update` 预检都执行该下限，旧 Node 上目标版本**拒绝启动**）——**Mac Mini 26.5.0 现在区间外**：开窗前须 `brew upgrade node` 至 ≥26.12.1，并用 restart.sh 验证 4.27 三服务健康（4.27 自身守卫只要求 `>=22.14.0`，与 2026-07-24 25.6.1 → 26.5.0 同款验证）；这一项**不等开窗**，Node 安全修复本身就该做。核对命令见 27.5。**【2026-10-27 同日后记】已执行**：`brew upgrade node` 26.5.0 → 26.12.1_1，核对命令输出「在区间」，restart.sh 三服务健康 → 我方侧回 ✅；开窗当天只需按目标版本 `engines.node` 再核一次。 **【2026-11-09 追加读数 27.7】10.10 / 11.1 / 11.2 放宽回 `>=24.16.0 <25 || >=26.1.0`**：10.6 的安全下限 24.22.1 / 26.12.1 降为非阻塞「安全推荐」warning（dist 新增 `NODE_SECURITY_RELEASE_FLOORS` + `recordNodeSecurityWarning`；10.10 自述「installs and updates work again on Node `>=24.16.0 <25 || >=26.1.0`; Node 24.22.1 or 26.12.1 remains the security recommendation」）；Mac Mini 26.12.1 在新旧区间与推荐档内，**不回退 Node**；开窗当天仍以目标版本 `engines.node` 实测为准。 **【2026-11-19 第十七次评估 28.3】11.4 / 11.5 与 11.3 逐字同** `>=24.16.0 <25 || >=26.1.0`，Mac Mini 26.12.1 在区间内。
- [ ] **前置 B · 外部插件锁步**（第八次评估 19.5）：M1 插件外部化后，`@openclaw/whatsapp` / `@openclaw/discord` 与 core **同版本发布**且声明 `peerDependencies: { openclaw: '>=<同版本>' }`。确认目标版本对应的 channel 插件存在；同时确认第三方插件（如 `@tencent-weixin/openclaw-weixin`）的 `peerDependencies.openclaw` 与目标版本相容。**第十一次评估 22.4 追加**：`sdk-untrusted-context-identifier-aliases` 到期日（09-08）已过但 9.4 仍 `removal-pending`（#142708，等插件 reader 迁移验证 + 显式 breaking 接受，真移除时本项加 `MsgContext.Channel*` 核对）；`agent-harness-credential-prompt-string-argument` 09-09 起弃用、旧字符串签名支持至 **2026-11-30**（#143238）——第三方插件（weixin）若调用 `buildCredentialSafetyPrompt` 须已迁移到 `{ controlToolsAvailable }`。**第十二次评估 23.4 追加**：weixin **2.4.9 已转 stable**（09-17）但 peer 仍 `>=2026.5.12`（4.27 上限 2.4.4，落后 4 版 / 92 天）；9.5 新增 **Gateway V2 传输迁移**（Gateway handler / node-session imports 如实暴露 WebSocket / framed / HTTP polling 三种能力，WebSocket-only 操作前须 narrow `node.client.webSocket`，framed 操作 narrow `node.client.socket`，node wire protocol 不变，`/plugins/sdk-migration/compatibility-policy#gateway-node-transport-sdk-v2`）——第三方插件若直接消费这些 imports 须已迁移。**第十四次评估 25.4 追加**：9.7 把 `openclaw/plugin-sdk/config-runtime` / `channel-message` / `infra-runtime` 列为 **removal pending after 2026-10-01**（「removal-pending entries stay until supported external plugin migration is verified」= 等外部插件迁移验证后才真移除），而 weixin **2.4.9**（仍为 latest）包内三个都在 import（`infra-runtime` 4 处 / `config-runtime` 1 / `channel-message` 1）——升级时核对目标版本是否已移除这三个子路径、weixin 是否已发迁移版本（在 weixin 包目录跑 `grep -rhoE "openclaw/plugin-sdk/[a-z-]+" . | sort | uniq -c`），未迁移的插件会在真移除的那个版本之后加载失败。**25.7 追加（2026-10-12）**：跟踪点兑现——**10.1 真删除了这三个子路径**（`exports` 与 `dist/plugin-sdk/*.js` 均已不存在，同版另删 `command-auth` / `channel-lifecycle` / `channel-reply-pipeline` / `discord` / `telegram-account`，而 10.1 的弃用段文案仍写 removal-pending = 以包内容为准、不以文案为准）；weixin **2.4.10**（10-11）是迁移版本——改为导入 `channel-outbound` / `channel-ingress-runtime` / `config-mutation` / `temp-path`，仅在 `ERR_PACKAGE_PATH_NOT_EXPORTED` 时回退旧 `channel-message`，全部导入在 10.2 与 9.8 的 exports 中均可解析；2.4.9 在 10.x 上缺 4 个子路径、必然加载失败 → **目标 ≥10.1 时 weixin 须 ≥2.4.10，且与 core 在同一升级窗口安装**（先装 core、后装插件的空窗内 weixin 不可加载）；peer 仍 `>=2026.5.12`。 **第十七次评估 28.4 追加**：11.5 `exports` +13 / −2（删 `heartbeat-runtime` 与 `memory-core-host-transcript-stats`），并带一条 Breaking（第三方 harness 须在 `runAttempt` 回调内登记会话级 active run；插件 RPC handler 把 `chatAbortControllers` / `chatQueuedTurns` 换成授权的 Gateway 方法分发；`expiresAtMs` 改名 `startDeadlineAtMs`）；weixin 2.4.10 不引用被删子路径与这四个标识符，13 个 SDK 导入对 11.5 仍 12/13 可解析 → 结论不变。weixin 另有 3.0.0-beta-0（11-09，peer 仍 `>=2026.5.12`），转 stable 时复核。
- [ ] **前置 D · 两段式升级：7 月前的安装须先过桥接版本**（第十五次评估 26.6）：目标版本自带的 `docs/install/updating.md`「Upgrading very old versions」要求 2026-07-01 前的安装先升到它指名的桥接版本（10.5 时为 2026.9.5）、跑该版本的 `doctor --fix`、再升目标版本；4.27 发布于 2026-04-27 → 适用。直跳的后果分两半：7 月前退役的配置键，10.x 的 Doctor 拒绝改写并指向桥接版本（响亮）；7 月前的状态文件（JSON 插件安装索引、`credentials/oauth.json`、旧 tasks / flows / plugin-state SQLite）**不导入、原样留着**：Doctor 只对插件安装索引与 `credentials/oauth.json` 打一行「left unchanged」警告，不拒绝、不中止，其余不提示（近乎静默）。桥接期间 Gateway 保持停止，不在桥接版本上运行；第二段用 `npm install -g`，不用 `openclaw update`（9.5 起跳的托管更新在 9.7 之前每次都回滚，25.4）。前置 C 第 18 项的标记须在第一段 Doctor 之前加好。**第十七次评估 28.4 追加**：11.5 的「Upgrading very old versions」仍指名 2026.9.5，但开头新增「当前 Doctor 可直接迁移 7 月前的 cron 任务、Voice Wake 设置、会话绑定与 OAuth 凭据，这些 JSON 格式不需要中转版本」，其余退役格式与配置键仍须过桥；另，上游文档对若干格式指的是 **2026.9.7** 而不是 9.5，其中包括我方工作区使用的嵌套布局 `<workspace>/.openclaw/workspace-state.json`（7.2 的命令会显示它是否存在）——桥接版本取 9.5 还是 9.7，开窗前按 28.5 第 4 条实跑定档，定档前不执行 7.3
- [ ] **前置 C · 默认行为审计**（第八次评估 19.4，**须在首次启动前完成**）：目标 ≥8.1 时，以下 **18 项默认变更**（8.1 的 7 项 = 6 项自主行为 + 1 项并发假设；8.2/9.2 追加 3 项会话可见性 / 跨 agent 访问 / 并发编排，第九次评估 20.5；9.3 追加 2 项递归委派 / 更新自动推理修复，第十次评估 21.4；**9.4 零新增**，两项候选经 dist 源码核实为门控/opt-in 登记不入，第十一次评估 22.4；**9.5 追加 1 项跨 provider 消息默认开**（`message` 在 PA 白名单内）+ 第 7 项并发假设原位加注 `cpus × 4`，第十二次评估 23.4；**9.6 追加 1 项 Tool Search 默认开**（预防性：dist 门控显示我方路由不触发，但上游文档宣称更宽默认，第十三次评估 24.4）；**9.7 追加 1 项 Discord 默认接收其他 bot 的消息**（预防性：当前 `groupPolicy` 空白名单下不触发，但保护来自运营配置而非代码门控，第十四次评估 25.4）；**10.1 / 10.5 追加 3 项** owner-conversation 自动修复回合 / exec 空输出完成事件 / 多 agent 入站兜底改变（第十五次评估 26.4；前两项此前评估漏核，见 26.4 更正）默认为开/生效，其中 12 项直接踩我们已立案的血案机制，逐项决定关闭或显式接受（另有 1 项开窗前全量基线，见第一个子项）：
  - [ ] **（第十五次评估 26.4 追加·开窗前必做）** 全量基线：目标版本确定后，对 4.27 → 目标版本跑一次 26.4 的 docs 默认值对比（PREV=2026.4.27），逐条核实 ★ 候选并把新发现补进本清单。逐版本增量已漏过两次（26.4 更正）；2026-10-20 实测 4.27 → 10.5 为 1,669 条（★ 431 条），故不在 hold 期间提前做
  - [ ] Grounded dreaming（后台 LLM 记忆整合，#114819）→ 对应 `dream_quota_blast_radius_case`
  - [ ] Owner-directed ambient heartbeat（#121988）→ 对应 `heartbeat_md_pa_self_silencing_case`（**第十七次评估 28.4 改写，目标 ≥11.5 适用**：heartbeat 机制在 11.5 退役，Doctor 把有显式 heartbeat 配置的 agent 转成一条普通自动化任务「Proactive check (<agentId>)」——默认启用、每 30 分钟、在该 agent 主会话里跑一个回合、结果投递 owner 私聊，原 heartbeat 的重复抑制与无路由跳过取消；按 26.6 的实跑记录，桥接版本的 Doctor 会给 `agents.defaults.heartbeat` 写入 `agentId`，于是 PA 所在的 agent 会得到这条任务。不想要 → 在**第二段 Doctor 之前**给 `agents.defaults.heartbeat` 加 `"every": "0m"`，任务以停用状态创建，升级后用 7.4 的命令核对；想保留 → 不加，并接受新的投递语义。读码结论，两段串联未实跑，开窗前按 28.5 第 4 条实跑定档）
  - [ ] Session reset default 变更（无 reset policy 时跨闲置/跨天保留会话，#111140）→ 对应 `pa_alert_contamination_case`
  - [ ] Personal conversation recall（Active Memory 开启时默认召回同 agent 私聊上下文，#110597）→ 同上下文污染家族
  - [ ] Automatic self-learning 自动应用技能（#115576）
  - [ ] Skill Workshop 无额外批准提示（#107690，`skills.workshop.approvalPolicy: "pending"` 可找回审批门）（**第十七次评估 28.4 更正**：`approvalPolicy` / `maxPending` 至迟在 11.3 已不被读取，11.5 的 Doctor 按退役键处理；目标 ≥11.5 时改用 `skills.workshop.autonomous.mode`：`"off"` 关闭后台审查、未用技能清理与 skill diet，`"propose"` 让后台审查只存草稿，缺省 `"auto"`）
  - [ ] CPU-scaled foreground concurrency 8–16（#114047）→ 与我方 12 工具 / 200KB / 单 adapter 链路假设的负载核对（**9.5 放大，#147423**：`defaultAgentMaxConcurrent` 由 `min(16, max(8, cpus))` 改为 `max(8, cpus × 4)`，16 上限退役，Mac Mini 10 核 → 40；同一旋钮原位加注不新增项，第十二次评估 23.4）
  - [ ] **（第九次评估 20.5 追加）** Session visibility default（8.2，#133469，Related #133456：同 agent 非沙箱会话默认互见，含 retained cron sessions；`tools.sessions.visibility: tree|self` 收窄）→ 对应 `pa_alert_contamination_case` 家族（cron 会话与 PA main 会话默认互见）
  - [ ] **（第九次评估 20.5 追加）** Cross-agent session access（9.2，#136755：session tools 默认 all-session visibility + agent-to-agent 访问默认开；`tools.sessions.visibility: agent|self` 收窄）→ 同上 + WhatsApp 入站跨 agent 路由边界（unfinished [9]）
  - [ ] **（第九次评估 20.5 追加）** Swarm 并发 sub-agent 编排默认开（9.2，#136514/#138056，Related #136472）→ 对应 `dream_quota_blast_radius_case`（并发 LLM 消费经 proxy→adapter 链）+ 与 #114047 并发假设叠加
  - [ ] **（第十次评估 21.4 追加）** Recursive delegation（9.3，#138059：bounded 递归子会话生成默认开，保留 depth/concurrency 上限）→ 对应 `dream_quota_blast_radius_case`（子 agent 再生子 agent，并发树状放大）+ 与 Swarm #136514 / #114047 三层叠加
  - [ ] **（第十次评估 21.4 追加）** Bounded update repair（9.3，#139495：候选验证失败时用已配置推理自动进入修复阶段）→ 同成本放大面（update 路径无人值守 LLM 调用经 adapter 计费；升级时段恰是 provider 链最不稳时段，V37.9.220 同型）（**9.4 部分缓解，不撤项**：auto triage 启动 coding agent 前需操作者确认 + verified rollback follow-up 保持 opt-in，#143767 家族 Related #139714，第十一次评估 22.4；候选验证失败后「用已配置推理进入修复阶段」本身仍在）
  - [ ] **（第十二次评估 23.4 追加）** Cross-provider messaging default（9.5，#149875：`tools.message.crossContext.allowAcrossProviders` 默认 false → true，9.5 内置 docs「Upgrades adopt this default when the setting is omitted」；`message` 在 PA 白名单 16 工具内）→ 首次启动前显式 `tools.message.crossContext.allowAcrossProviders: false`（可同时 `allowWithinProvider: false` 限定当前绑定会话）→ 对应 `pa_alert_contamination_case` 跨通道家族 + MR-14 通道边界（WhatsApp 告警走 Discord 是我方设计的单向路由，不是让 PA 自由跨通道投递）
  - [ ] **（第十三次评估 24.4 追加·预防性）** Tool Search default（9.6，#154068/#154005：changelog「enable structured Tool Search by default for embedded and Copilot runs when unset」+ 内置 docs「structured `tools` surface is on by default for OpenClaw runs」；但 dist `resolveAgentToolSearchRuntimeConfig` 只在 `model.toolSearchMode === "tools"` 时注入，而该值仅由 Ollama/LM Studio provider policy 或 provider 配置 `localService` 设出，我方 `qwen-local` 自定义 provider 两者皆无 = 代码层面不触发）→ 首次启动前显式 `tools.toolSearch: false`（文档与代码不一致时按代价不对称取安全方向：若触发，Gateway 会把 schema 换成 `tool_search`/`tool_describe`/`tool_call`，而 `proxy_filters.ALLOWED_TOOLS` 16 项白名单不含这三个名字 → 被剥离 → PA 工具静默失能 = fail-plausible；显式 false 在不触发时是 no-op）
  - [ ] **（第十四次评估 25.4 追加·预防性）** Discord bot-authored messages default（9.7，#157091：`allowBots` 省略时由「丢弃其他 bot 的消息」改为「接收」——dist `@openclaw/discord` 9.6 `allowBotsSetting === true ? "all" : "off"` → 9.7 `allowBots ?? true`；仍受既有频道访问 / mention 规则约束，bot-pair 循环保护默认开）→ 首次启动前显式 `channels.discord.allowBots: false`（当前配置下不触发：自身 bot 消息恒被丢弃——`author.id === botUserId`，故 `notify.sh` 推送不会回灌；guild 消息被 `groupPolicy=allowlist` + 空 `groupAllowFrom` 先行拦截，见第十五节升级实录。但这层保护来自**运营配置状态而非代码门控**，任何一次给 PA 开 guild 频道都会解除它，届时同频道其他 bot（告警 / 集成）的消息进入 PA 上下文 = `pa_alert_contamination_case` 家族；显式 false 在不触发时是 no-op）
  - [ ] **（第十五次评估 26.4 追加）** Owner-conversation automation repair（10.1 代码起即在 / 10.5 changelog #161007 / #162702 / #162772：PA 从对话建的 openclaw cron 任务失败达告警阈值时，Gateway 向其 owner 会话——即 PA 主会话——发修复请求，「as an ordinary agent turn」在该会话的 transcript / workspace / 工具策略下运行，可以修改 workspace 里的脚本或说明文件，回复走 WhatsApp；10.5 扩到一次性任务终态失败；`cron` 在 PA 白名单 16 工具内）→ 首次启动前显式 `cron.failureAlert.enabled: false`（我方告警走 system crontab + job_watchdog + notify，不依赖 OpenClaw cron 告警，关闭没有代价），并用 7.2 的命令确认没有任务自带 per-job `failureAlert` 对象（它会重新打开）→ 对应 `pa_alert_contamination_case`（失败信息以回合形式进入 PA 上下文）+ `heartbeat_md_pa_self_silencing_case`（PA 自主改写 workspace 文件）
  - [ ] **（第十五次评估 26.4 追加）** Exec empty-success completion events（`tools.exec.notifyOnExitEmptySuccess`：4.27 默认 false → 10.x 聊天通道未设置时为 true，10.2 与 10.5 逐字相同；10.5 起完成事件按普通回合处理、不再经 heartbeat 唤醒；同包 schema 帮助文字仍写 default false，以代码为准；`exec` 在 PA 白名单）→ 首次启动前显式 `tools.exec.notifyOnExitEmptySuccess: false`（恢复 4.27 语义：只有有输出或失败的后台命令才唤醒 PA）
  - [ ] **（第十五次评估 26.4 追加，26.6 dev 实跑定档）** Multi-agent unbound inbound routing → **首次启动前、且在运行任何一段 Doctor 之前**，在 `agents.list` 里给 PA 所在的 agent 加 `"default": true`（现状 = research；4.27 下零行为变化：`resolveDefaultAgentId` 取 `defaults[0] ?? agents[0]`，research 本就是 agents.list 第一个，可提前做）。依据（26.6：dev 用 9.5 / 10.5 的真 Doctor 对同形配置实跑，路由与工作区用 10.5 自带函数计算）：不加标记时结果取决于升级路径——**经桥接版本（前置 D，上游对 7 月前安装的要求）**：9.5 的 Doctor 不保留 agents.list 顺序，把 `systemAgent` / `heartbeat` 设为 `main` 且不补 WhatsApp binding → 10.5 下 WhatsApp 入站落到 `main`，`main` 的工作区是 `~/.openclaw/workspace-main`（SOUL.md 与 kb_inject 写的 CLAUDE.md 都在 `~/.openclaw/workspace`）= PA 静默换身份、丢会话；直跳：Doctor 按 agents.list 顺序把 binding 补给 research，但 `systemAgent` / `heartbeat` 仍归 `main`；不跑 Doctor：`AgentSelectionRequiredError`，消息不分发。加标记后两条路径都把 systemAgent / heartbeat / talk / authInheritance 与 binding `{"agentId": "research", "match": {"channel": "whatsapp", "accountId": "*"}}` 写给 research，工作区固定为 `~/.openclaw/workspace`（7.4 核对）。只加 binding 不够：它不覆盖 systemAgent / heartbeat，桥接时这两项仍归 `main`。改选 `main` 属 unfinished [9] 的 PA 行为变更（4.27 下即改变路由与工作区），不与升级捆绑 → 对应 `heartbeat_md_pa_self_silencing_case`（PA 对用户静默）。**2026-10-20 已在 Mac Mini 加上并核对**（先备份 `openclaw.json`，7.2 命令输出 `agent: research default: True`，ops / main 不变，bindings 仍为空，Gateway `/health` 200）；勾选留到开窗当天，届时用 7.2 命令再核一次标记仍在

### 7.1 升级前备份（5 分钟）

先记录当前版本（**7.5 回滚依赖这个文件，不要跳过**），再做配置与全量状态备份。目标 ≥6.x 时
SQLite 迁移含 cleanup，**必须有全量 `~/.openclaw` 快照**，仅备份 json 不足以回滚。

```bash
openclaw --version > ~/upgrade_before_version.txt
cat ~/upgrade_before_version.txt
```

```bash
cp ~/.openclaw/openclaw.json ~/.openclaw/openclaw.json.bak-$(date +%Y%m%d)
cp ~/.openclaw/cron/jobs.json ~/.openclaw/cron/jobs.json.bak-$(date +%Y%m%d)
cp -r ~/.openclaw/workspace/.openclaw/ ~/openclaw_workspace_backup_$(date +%Y%m%d)/
```

```bash
tar -czf ~/openclaw_full_snapshot_$(date +%Y%m%d).tar.gz -C ~ .openclaw
ls -lh ~/openclaw_full_snapshot_$(date +%Y%m%d).tar.gz
```

目标 ≥8.1 时另有官方 SQLite 快照（`openclaw backup sqlite`，#105718，create/list/verify/restore）——
它属于**新版能力**，升级前的旧版没有，因此上面的 tar 全量快照仍是回滚的唯一依据。

### 7.2 升级前检查（3 分钟）

```bash
bash ~/openclaw-model-bridge/check_upgrade.sh
bash ~/openclaw-model-bridge/preflight_check.sh --full
openclaw doctor
```

```bash
node -v
npm view openclaw@<目标版本> engines.node
```

`node -v` 必须落在 `engines.node` 输出的区间内（前置 A）。

目标 ≥10.1 时另记录 WhatsApp 凭据当前布局：10.1 起 Doctor 会把 legacy 共享根（`~/.openclaw/credentials` 根目录）下的 Baileys 凭据文件迁到 `credentials/whatsapp/default/`（见 25.7）。升级前先看清凭据在哪一层，7.4 才能判断迁移是否发生、是否完整：

```bash
ls -la ~/.openclaw/credentials
ls -la ~/.openclaw/credentials/whatsapp/default
```

目标 ≥10.10 时另记录 WhatsApp 群组策略现状（27.7：Doctor `allowFrom → groupAllowFrom` 复制的前置读数；`groupPolicy: disabled` 时 11.1+ 的 Doctor 跳过复制）：

```bash
python3 -c "import json,os;c=json.load(open(os.path.expanduser('~/.openclaw/openclaw.json')));w=(c.get('channels') or {}).get('whatsapp') or {};print('groupPolicy:',w.get('groupPolicy'),'groupAllowFrom:',w.get('groupAllowFrom'),'allowFrom:',len(w.get('allowFrom') or []))"
```

目标 ≥11.3 时另记录各模型行的输出上限现状（27.8：11.3 起未写 `maxTokens` 的模型行默认输出上限由 8192 升到 32768；显式写了的行不受影响）。我方 `qwen-local` 行记录为 `maxTokens: 8192`，这条命令确认 Mac Mini 实际配置与记录一致；若某行显示 `maxTokens: None` 且 provider 级也为 None，升级后该行的上限会变，先按 7.4 的说明补上再启动：

```bash
python3 -c "import json,os;c=json.load(open(os.path.expanduser('~/.openclaw/openclaw.json')));p=(c.get('models') or {}).get('providers') or {};print('providers:',len(p));[print('provider:',k,'providerMaxTokens:',(v or {}).get('maxTokens'),'| model:',m.get('id'),'contextWindow:',m.get('contextWindow'),'maxTokens:',m.get('maxTokens')) for k,v in p.items() for m in ((v or {}).get('models') or []) if isinstance(m,dict)]"
```

目标 ≥11.5 时另记录 heartbeat 配置、工作区 `HEARTBEAT.md` 与嵌套 `workspace-state.json` 的现状（28.4：11.5 起 heartbeat 配置键退役，Doctor 把它转成自动化任务并把 `HEARTBEAT.md` 的内容导入任务的 scratch 后归档原文件；嵌套 `workspace-state.json` 布局关系到桥接版本取 9.5 还是 9.7）。4.27 上预期 `defaults.heartbeat: null`、各 agent `heartbeat: null`；`HEARTBEAT.md` 有内容时先看清内容再升级，它会成为新任务的检查清单：

```bash
python3 -c "import json,os;c=json.load(open(os.path.expanduser('~/.openclaw/openclaw.json')));a=c.get('agents') or {};print('defaults.heartbeat:',json.dumps((a.get('defaults') or {}).get('heartbeat'),ensure_ascii=False));[print('agent:',x.get('id'),'heartbeat:',json.dumps(x.get('heartbeat'),ensure_ascii=False)) for x in (a.get('list') or []) if isinstance(x,dict)];p=os.path.expanduser('~/.openclaw/workspace/HEARTBEAT.md');print('HEARTBEAT.md:',(str(os.path.getsize(p))+' bytes') if os.path.exists(p) else 'absent');print('nested workspace-state:',os.path.exists(os.path.expanduser('~/.openclaw/workspace/.openclaw/workspace-state.json')))"
```

目标 ≥10.1 时另记录 agents / bindings 与 openclaw cron 任务的现状（前置 C 第 16、18 项，26.4）。第一条看 agents.list 有没有恰好一个 `default: true`、有没有 `systemAgent` 和 WhatsApp binding——都没有时，结果取决于升级路径（前置 C 第 18 项、26.6）：经桥接版本 → WhatsApp 落到 `main` 且工作区换成 `workspace-main`；直跳 → 留在 research 但 systemAgent / heartbeat 归 `main`；不跑 Doctor → 不分发。加好第 18 项的标记后这一条应显示 `agent: research default: True`；第二条列出 PA 建过的 openclaw cron 任务，看 `delivery` 为 announce 且带 session 的任务（repair 的对象）与自带 `failureAlert` 对象的任务（会绕过全局关闭）：

```bash
python3 -c "import json,os;c=json.load(open(os.path.expanduser('~/.openclaw/openclaw.json')));a=c.get('agents') or {};print('ownership:',a.get('ownership'));print('systemAgent:',(a.get('defaults') or {}).get('systemAgent'));[print('agent:',x.get('id'),'default:',x.get('default')) for x in (a.get('list') or []) if isinstance(x,dict)];print('bindings:',json.dumps(c.get('bindings') or [],ensure_ascii=False))"
```

```bash
python3 -c "import json,os;p=os.path.expanduser('~/.openclaw/cron/jobs.json');d=json.load(open(p)) if os.path.exists(p) else [];j=d.get('jobs',[]) if isinstance(d,dict) else d;print('jobs:',len(j));[print(x.get('id'),'|',x.get('name'),'| enabled:',x.get('enabled'),'| delivery:',(x.get('delivery') or {}).get('mode'),'| failureAlert:',x.get('failureAlert'),'| session:',x.get('sessionKey') or (x.get('owner') or {}).get('sessionKey')) for x in j if isinstance(x,dict)]"
```

### 7.3 执行升级（5 分钟）

```bash
openclaw gateway stop 2>/dev/null || true
lsof -ti :18789 2>/dev/null | xargs kill 2>/dev/null || true
```

先按前置 D 过桥接版本（Gateway 保持停止，`<桥接版本>` 取目标版本自带升级文档里指名的版本，10.5 时为 2026.9.5）：

```bash
npm install -g openclaw@<桥接版本>
openclaw --version
```

```bash
openclaw doctor --fix
```

确认版本输出是桥接版本、Doctor 导入了需要的 task / flow / plugin / channel 状态；有失败或冲突的导入先解决再继续（Doctor 只为已启用的通道导入通道状态）。npm 12 或 npm 11.16+ 时，两段的 install 都加 `--allow-scripts=openclaw`（上游文档写法；11.15 及更早不加）。然后升目标版本：

```bash
npm install -g openclaw@<目标版本>
openclaw --version
```

```bash
openclaw doctor --fix
```

`doctor --fix` 会做 legacy config 迁移 + 外部 channel 插件安装（M1 后 WhatsApp/Discord 不在核心包内，
需网络安装，ClawHub 限流史见第二节条件 2）+ 目标 ≥8.1 时的 OpenProse 移除与 OpenAI route 迁移。

```bash
bash ~/restart.sh
```

### 7.4 升级后验证（10 分钟）

```bash
openclaw --version
curl -s http://localhost:18789/health
curl -s http://localhost:5002/health
curl -s http://localhost:5001/v1/models
```

```bash
openclaw message send --channel discord -t "user:$DISCORD_TARGET" -m "升级验证 $(openclaw --version)"
openclaw message send --channel whatsapp -t "$OPENCLAW_PHONE" -m "升级验证 $(openclaw --version)"
```

```bash
bash ~/openclaw-model-bridge/preflight_check.sh --full
bash ~/openclaw-model-bridge/job_smoke_test.sh
openclaw channels status --probe
```

手动业务验证（原则 #13，单测不能替代）：WhatsApp 发消息确认 PA 正常回复 → 发图片确认多模态路由 →
触发 search_kb 确认混合检索。目标 ≥8.1 时另需复核前置 C 全部默认开关（项数以 7.0 清单为准）是否按决定生效。目标 ≥9.7 时另核对 proxy 日志里 Gateway 发来的 `max_tokens` 实际值与 `finish_reason=length` 比例——9.7 对 OpenAI 兼容代理端点按剩余上下文收紧完成 token（#85889），而我方 adapter 原样透传 `max_tokens`，长会话回复可能被截短（第十四次评估 25.4）。

目标 ≥10.1 时另核对 `doctor --fix` 输出里的 WhatsApp 凭据迁移行（25.7）：迁移成功会列出移动的文件与 `.migrated` 备份路径；出现「canonical credentials differ」「unmatched auth files」「requires offline Doctor repair」一类告警时，Doctor 会把两套凭据都保留、不自动选择——按告警选定 `authDir` 后再重跑 Doctor，**不要删除任何一套**（凭据丢失 = 重新链接撞设备限流 408，见 7.5）。结论以 `openclaw channels status --probe` 显示 WhatsApp linked 且实际收发正常为准。

目标 ≥10.2 时另核对 Runtime 行迁移（26.4）：新会话第一回合后看当天对话日志里有多少条带迁移过来的 `Runtime:` 行。输出非 0 = 这一行随用户原话进了 KB 对话捕获，先改 proxy `_capture_conversation_turn` 剥除尾部的 `Runtime:` 行，再依赖 kb_harvest_chat 的对话精华；同时确认 WhatsApp 入站落在前置 C 第 18 项决定的 agent 上。

```bash
grep -cE "Runtime: (name|agent|session|host)=" ~/.kb/conversations/$(date +%Y%m%d).jsonl
```

目标 ≥10.1 时另核对两段 Doctor 写入的 agent 归属（前置 C 第 18 项、前置 D，26.6）：应显示 `systemAgent: research heartbeat: research`、research 的 workspace 为 `~/.openclaw/workspace` 的绝对路径、有一行 `binding: research {"channel": "whatsapp", "accountId": "*"}`。出现 `systemAgent: main` 或没有 WhatsApp binding = 第 18 项的标记没在第一段 Doctor 前加上，Gateway 先不要启动：

```bash
python3 -c "import json,os;c=json.load(open(os.path.expanduser('~/.openclaw/openclaw.json')));a=c.get('agents') or {};d=a.get('defaults') or {};print('ownership:',a.get('ownership'));print('systemAgent:',(d.get('systemAgent') or {}).get('agentId'),'heartbeat:',(d.get('heartbeat') or {}).get('agentId'));[print('agent:',k,'workspace:',(v or {}).get('workspace')) for k,v in (a.get('entries') or {}).items()];[print('binding:',b.get('agentId'),json.dumps(b.get('match'),ensure_ascii=False)) for b in (c.get('bindings') or []) if isinstance(b,dict)]"
```

目标 ≥10.10 时另核对 `doctor --fix` 输出里的 WhatsApp 群组白名单行（27.7）：10.10 起 whatsapp 的 Doctor 能力位 `groupAllowFromFallbackToAllowFrom` 为 true，Doctor 会把 `channels.whatsapp.allowFrom` 复制进缺失的 `groupAllowFrom`（11.1 起显式 `[]` 保留、`groupPolicy: "disabled"` 跳过；运行时自 4.27 起本就按 `groupAllowFrom ?? allowFrom` 回退，复制只是物化既有行为）。我方记录 `groupPolicy: "disabled"` → 预期**不出现**该复制行；若出现「groupAllowFrom … copied from allowFrom」类输出 = 实际 `groupPolicy` 不是 disabled 或走了 10.10 的旧 Doctor，先用 7.2 的只读命令核实再决定是否保留。

目标 ≥11.3 时另核对 `doctor --fix` 输出里的「Saved model output caps」提示（27.8）：11.3 起没有作者值、provider 值或目录值的模型行，默认输出上限是 32768（上下文窗口低于 65,536 时取一半，下限 8192），此前是 8192。我方 `qwen-local` 行显式写了 `maxTokens: 8192` → 运行时不变，Doctor 会就这一行报一条信息级提示（check id `core/doctor/legacy-output-cap`，列出模型与 8192），不提出修复、不改写配置。**不要按提示删掉 `maxTokens`**：删掉后 Gateway 发来的 `max_tokens` 上限升到 32768，而 adapter 原样透传（见上文 ≥9.7 条目），输出长度、时延与成本的上界随之放大四倍——要不要放大是一次独立决策，不随升级顺带发生。若 7.2 的命令显示该行没有 `maxTokens`（与仓库记录不符），首次启动前补上 8192。

目标 ≥11.5 时另核对 heartbeat 转换的结果（前置 C 第 3 项、28.4）：第二段 Doctor 之后 `agents.defaults.heartbeat` 与各 agent 的 `heartbeat` 键应已被删除（上面 ≥10.1 那条归属核对命令此时显示 `heartbeat: None` 属预期，`systemAgent` 与 binding 两项照常核对）；用下面第一条命令列出全部自动化任务，找名为「Proactive check (research)」的那条，确认它的启用状态与前置 C 第 3 项的决定一致——决定关闭而它显示启用时，先 `openclaw automations disable <job-id>` 再启动 Gateway。Gateway 运行一小时后用第二条命令看当天对话日志里有没有主动检查的提示词；输出非 0 = 这些回合被 proxy 当成用户对话捕获进了 KB，先在 `_capture_conversation_turn` 里排除再依赖对话精华：

```bash
openclaw automations list --all
```

```bash
grep -c "Review your automation scratch checklist" ~/.kb/conversations/$(date +%Y%m%d).jsonl
```

### 7.5 回滚（视目标版本，**可能有损**）

> 🔴 **「30 秒无损回滚」自 6.x 起不再成立**（第六次评估 17.4）。SQLite 状态迁移含 cleanup：
> 回滚到旧版后，旧版读不回已迁移的 cron/auth 状态，凭据丢失会让 WhatsApp 重新链接撞设备限流（408）。
> 目标 ≥6.x 时回滚 = **恢复 7.1 的全量快照 + 丢弃升级窗口内产生的新状态**，不是无损操作。
> 8.1 侧的 newer-database-state fence（#132916/#133081）保护方向是**向前**（新版遇到更新 schema 不 restart-loop），
> 回滚方向不受它保护。

回滚版本从 7.1 记录的文件读回，**不硬编码**：

```bash
openclaw gateway stop 2>/dev/null || true
lsof -ti :18789 2>/dev/null | xargs kill 2>/dev/null || true
```

```bash
PREV=$(tr -d ' \t\n' < ~/upgrade_before_version.txt)
echo "$PREV"
npm install -g "openclaw@$PREV"
```

若 `~/upgrade_before_version.txt` 不存在或内容不是版本号，**停下人工确认**，不要猜测版本。

```bash
cp ~/.openclaw/openclaw.json.bak-$(date +%Y%m%d) ~/.openclaw/openclaw.json
```

目标 ≥6.x 时改为恢复全量快照（先把当前目录挪走保留取证）：

```bash
mv ~/.openclaw ~/.openclaw.failed-$(date +%Y%m%d%H%M)
tar -xzf ~/openclaw_full_snapshot_$(date +%Y%m%d).tar.gz -C ~
```

```bash
bash ~/restart.sh
curl -s http://localhost:5002/health
openclaw message send --channel discord -t "user:$DISCORD_TARGET" -m "回滚完成 $(openclaw --version)"
```

## 八、综合评估

> ⚠️ **2026-04 时点快照，勿作当前判断依据**。本节的收益/风险/建议（含选项 A/B/C = hold / 升 4.2 / 升 4.1）
> 是首次评估时的判断；此后 4.27 已于 2026-06-11 升级完成，且第六/七/八次评估的方案 A/B/C 是**另一套语义**
> （A=hold / B=中间版本 / C=现升最新）。**当前判断以最新评估节（第二十八节；第十六次见第二十七节）为准**，本节仅作历史留档。

### 升级收益
1. **WhatsApp 稳定性提升**：bundled sidecar + crash fix + timestamp
2. **Plugin 兼容性改善**：restrictive allowlist 下仍可加载
3. **跟进上游**：缩小版本差距（3.13 → 4.x），减少未来升级跨度

### 升级风险
1. **🟡 config 兼容性**：legacy key validation 变严格，需 `openclaw doctor --fix`
2. **🟡 #59265 bug**：Agent actions 不可见（需确认是否已修复）
3. **🟡 Plugin SDK 变更**：旧接口废弃，可能影响 channel 加载
4. **🟢 API 兼容性**：OpenAI-compatible API 格式不太可能变

### 建议

| 选项 | 描述 | 推荐度 |
|------|------|--------|
| **A. 继续 hold（更新阻塞原因）** | 等 #59265 修复 + trusted-proxy 确认 | ⭐⭐⭐⭐⭐ 推荐 |
| **B. 升级到 v2026.4.2** | 最新版，但 #59265 在 macOS 已确认复现 | ⭐⭐ |
| **C. 升级到 v2026.4.1** | 有 #59265 + 未修的 deps 问题 | ⭐ |

**推荐方案 A**：继续 hold，但更新阻塞原因。理由：
- **#59265（agent actions 不可见）在 v2026.4.2 macOS 上已确认复现**，无修复，无 workaround
- `trusted-proxy` auth 变更可能中断 Proxy→Gateway 链路，需先研究确认
- 原 hold 条件（WhatsApp sidecar）已满足，但出现了新的阻塞
- 版本差距确实在增大，但功能稳定性优先于版本跟进

**新 hold 条件**：
1. #59265 关闭或确认不影响 WhatsApp + macOS + 自定义 provider
2. `trusted-proxy` auth 变更对 localhost proxy 链路的影响确认
3. 目标版本至少 v2026.4.10+（#59265 修复版本）

**下次检查时机**：每周一 `check_upgrade.sh` + 关注 #59265 进展

---

## 十、二次评估记录（2026-04-10）

### 背景

上游从 v2026.4.2 推进到 **v2026.4.9**（7 个新版本），重新评估阻塞条件。

### 阻塞条件复查

| 阻塞项 | v2026.4.2 时 | v2026.4.9 时 | 结论 |
|--------|-------------|-------------|------|
| **#59265: Agent actions 不可见** | OPEN | **仍 OPEN**（最后更新 2026-04-03，一周无动静） | 硬阻塞未解除 |
| **trusted-proxy auth 变更** | 未验证 | v2026.4.8 有 proxy 相关变更（Slack outbound），但非 localhost trust 问题 | 未解除 |
| **新增：v2026.4.5 config alias 移除** | — | legacy config aliases 移除（有 `doctor --fix` 迁移路径） | 新增中风险 |

### v2026.4.3~4.9 关键变更（与我们相关）

| 版本 | 变更 | 影响 |
|------|------|------|
| v2026.4.5 | **Legacy config aliases 移除**（breaking） | 中：升级前需 `openclaw doctor --fix` |
| v2026.4.8 | HTTP(S) proxy 支持 Socket Mode WebSocket；trusted env-proxy 模式 | 低：Slack 相关，不影响我们 |
| v2026.4.9 | `providerAuthAliases`（provider 声明 auth 别名共享）；Memory/Dreaming 改进 | 低：长期有价值但非紧急 |
| v2026.4.3~4.9 | **#59265 未出现在任何版本 fix 列表中** | 确认未修复 |

### 二次评估结论

**继续 hold，理由不变且更充分**：
1. #59265 经过 7 个版本仍未修复，说明是深层 bug，短期不会解决
2. 版本跨度从 6 个增加到 11 个中间版本，升级风险反而更大
3. v2026.4.5 新增 config breaking change，增加一个迁移步骤
4. 当前 v2026.3.13-1 运行稳定（718 tests pass，三层服务 ok）
5. 无功能缺失或 bug 驱动升级

**下次检查**：关注 #59265 状态变化（`curl -s https://api.github.com/repos/openclaw/openclaw/issues/59265 | python3 -c "import json,sys; d=json.load(sys.stdin); print(f'#{d[\"number\"]}: {d[\"state\"]}')"）

---

## 十一、三次评估记录（2026-04-29，实证版）

### 背景

上游从 v2026.4.9 (4/10) 推进到 **v2026.4.26**（2026-04-28 发布，最新稳定版），共 19 个 stable 版本（4/1 ~ 4/28），加上 beta 链 30+ 个中间版本。距上次评估 19 天，距 V37.8.15 (4/16 changelog) 评估 13 天。

**本次评估方法升级**：从"按节奏推断"升级到"实证调查"——通过 WebFetch 直接拉 GitHub issue 页 / release notes / open bugs list，得到事实数据后再评估。

### 上游版本演进（v2026.4.9 → v2026.4.26）

| 版本 | 日期 | 备注 |
|------|------|------|
| v2026.4.5 | 2026-04-06 | （legacy config alias 移除，已在二次评估覆盖） |
| v2026.4.7 / 4.7-1 | 2026-04-08 | minor releases |
| v2026.4.8 | 2026-04-08 | （HTTP proxy 改进，已在二次评估覆盖） |
| v2026.4.9 / 4.9-beta.1 | 2026-04-09 | （二次评估末点） |
| v2026.4.25-beta.1~9 | 2026-04-26 | beta 链 |
| v2026.4.26-beta.1 | 2026-04-27 | beta |
| **v2026.4.26** | **2026-04-28** | **最新稳定版** |

> 注：v2026.4.10~24 区间 npm registry 未列出 stable 版本（仅 4.25-beta 系列），从 4.9 直接跳到 4.25/4.26。

### 实证发现（用户授权 WebFetch 后）

#### 发现 1：#59265 已 closed at 4/25，但 **NO FIX EVIDENCE**

| 数据点 | 来源 | 结论 |
|---|---|---|
| state | issue page + search results 双确认 | closed as "completed" at 2026-04-25 |
| Development sidebar | issue page 直接拉取 | **"No branches or pull requests"** |
| Relationships | issue page 直接拉取 | **"None yet"** |
| v2026.4.26 changelog | 完整拉取 ~150 个 fix item | **无一处提及 #59265** |
| v2026.4.25 changelog | release notes（部分截断） | 可见部分**无 #59265 引用** |

**判断**：closed 可能是 reporter 自助/maintainer 标 stale/相关 PR 间接修复但未明确归功——**不是有据可查的 verified fix**。按"理解再动手"原则 #28，**没有 PR 证据不能假设修复有效**。

#### 发现 2：v2026.4.26 引入新硬阻塞 #73358（直接 dealbreaker）

> 标题：*v2026.4.26 ships `coding-agent` skill + `codex` provider with `openai/gpt-5.5` as silent default — breaks stacks without OpenAI configured*

| 维度 | 详情 |
|---|---|
| 状态 | issue 已 closed (报告 + workaround 完成) |
| 行为 | v2026.4.26 silently 启用 `coding-agent` skill + `codex` provider，silent default 调 `openai/gpt-5.5` |
| 症状 | Gateway 启动正常，但 "every chat lane fails before reply" 报 `No API key found for provider 'openai'` |
| **直接命中我们** | qwen-local + gemini fallback，**无 OpenAI key** → 升级即 WhatsApp PA 全断 |
| workaround | 手动 (1) 删 `models.json` 中 `codex` provider (2) strip OpenAI entries from catalog (3) 显式 `coding-agent` disable (4) 重启 Gateway |
| 严重度 | feature-blocking（Gateway 起来但所有对话失败） |

#### 发现 3：v2026.4.26 其他可能影响我们的变更（≥150 fix item 中筛出）

- **#40024 Local models**：custom providers with only `baseUrl` defaulted to Chat Completions adapter — 我们的 qwen-local 路由策略可能改变
- **#59681 Agents/sessions_spawn**：解析 bare model alias 改用 target agent runtime default provider — 可能影响 Multi-Agent
- **plugin manifests 重构**：pre-runtime model-id normalization 移到 plugin manifests — 可能影响 qwen-local 注册方式
- **trusted-proxy auth**：本次 release notes **未提及修改**，所以二次评估提出的 v2026.3.31 影响**仍未做 localhost 兼容性验证**

#### 发现 4：上游 open bugs 中有 5+ critical/regression 级

`#46531 gateway crash-loop` / `#46733 opus 4.6 broken` / `#46637 reasoning_content JSON parse` / `#46786 elevated.enabled breaks exec` / `#47487 tool restrictions not enforced` —— 上游本身在持续产生 regression bugs，"升级到 latest" ≠ "升级到 stable"。

### 阻塞条件复查（实证后）

| 阻塞项 | 二次评估时（v2026.4.9） | 三次评估时（v2026.4.26） | 结论 |
|--------|------------------------|--------------------------|------|
| **#59265: Agent actions 不可见** | OPEN（v2026.4.2 macOS 复现） | **closed at 4/25 but no PR / no release notes mention** | **状态变了实质未变**——不能基于 GitHub status label 升级 |
| **trusted-proxy auth 变更** | 未做 localhost 链路验证 | **仍未做验证**（v2026.4.26 无相关变更） | 未解除 |
| **v2026.4.5 legacy config alias 移除** | 新增中风险 | 仍生效（升级时仍需 `openclaw doctor --fix`） | 未解除 |
| **新增：#73358 OpenAI silent default** | — | **v2026.4.26 引入，直接命中我们的 qwen-local + 无 OpenAI key 配置** | **新硬阻塞，直接 dealbreaker** |

### 三次评估结论：**继续 hold，但理由完全不同了**

实证后 hold 理由比早上的推断版本**更强**：
1. **#59265 closed 但无 verified fix** — V37.8.15 教训反向适用："上游 status 变化 ≠ 实质修复"
2. **#73358 是新硬阻塞** — 升级 v2026.4.26 即业务中断，未来即使决定升级也必须先在 dev/shadow 环境验证 workaround
3. **跨度未减小** — 30+ 中间版本 + ~150 fix 累积破坏面巨大
4. **上游 regression 风险** — "latest" 不等于 "stable"，5+ 个 critical open bugs 证明持续动荡

---

## 十二、Tripwire 决策框架（V37.9.22 引入）

### 12.1 战略矛盾

- **不升级风险**：版本债务持续累积（30+ → 50+ → 无限），未来某天必须升级时跨度太大失败概率指数上升
- **升级风险**：每个时点都有当时具体的 dealbreaker（如今天的 #73358）
- **以前的方法**："看到新版本就评估" → 容易陷入"是否升级"的二元决策疲劳

### 12.2 新方法：Tripwire-Based Upgrade Trigger

不再"是否升级"二元决策，**预先声明 6 条触发条件**，0/6 触发时自动 hold，任一触发时启动正式评估流程（不是立即升级，是"正式评估 → 选定目标版本 → dev 验证 → 维护窗口切换"）。

| # | Tripwire | 自动化 | 阈值 | 触发后行为 |
|---|---|---|---|---|
| 1 | **时间上限** | ✅ | 距上次正式评估 ≥ 180 天 | 启动正式评估 |
| 2 | **版本差距** | ✅ | 上游 stable 版本差 ≥ 50 个（2026-10-20 起只数主线 minor stable；2026-11-20 起阈值 75，见 28.6） | 启动正式评估（2026-11-19 节奏规则后：只在调阈值与接受每周告警之间选） |
| 3 | **EOL 信号** | ✅ | latest release notes 含 "v2026.3 / EOL / deprecated v2026 / no longer supported" | 立即启动正式评估 |
| 4 | **WhatsApp plugin 破坏性变更** | ✅ | latest release notes 的 "Breaking" section 含 whatsapp 提及 | 立即启动正式评估 |
| 5 | **CVE 命中** | ⚠️ 半自动 | `~/.openclaw_cve_alert` 文件存在（人工写入） | 立即启动正式评估 |
| 6 | **业务痛点** | ⚠️ 半自动 | `~/.openclaw_pain_point` 文件存在（人工写入） | 启动正式评估 |

**实现**：`check_upgrade.sh` V37.9.22 重写，每周一 cron 运行，6 条全部状态可见（不静默吞 — V37.3 INV-GOV-001 同款），任一触发推送告警但不自动升级。

### 12.3 升级路径选项对比（如未来某天 tripwire 触发）

| 方案 | 跨度 | 风险 | 工程成本 | 适用场景 |
|---|---|---|---|---|
| **A. 完全 hold** | 0 | 0 | 0 | 已被 tripwire 否决（仅初始默认状态） |
| **B. 直跳 latest + workaround** | 大 | 高（多 dealbreaker 累积 + workaround 在 dev 难验证） | 中 | 不推荐 |
| **C. 阶梯到中间稳定版** | 中 | 中（避主 dealbreaker 但仍多 breaking change） | 中 | 时间不紧迫且能找到"刚好避开" dealbreaker 的版本 |
| **D. 先建 shadow 演练机制再决定** | — | 0 | 高（需 docker / Mac Mini 副本 + 流量复制） | 跨度极大或多 dealbreaker 时 |
| **F. 等下一稳定窗口（推荐 default）** | 中 | 低 | 低 | 等上游修当前 dealbreaker（如 v2026.4.27+ 修 #73358） |

### 12.4 选定的下次升级路径模板（条件式）

**当 tripwire 触发，按以下顺序判断**：

1. **检查当前 latest 是否有 dealbreaker**（如今天的 #73358）
   - 有 → 选 **方案 C**（阶梯到 dealbreaker 引入前的最近稳定版，如 v2026.4.23）或 **方案 F**（等修复）
   - 无 → 进入第 2 步
2. **检查跨度**
   - ≥ 30 中间版本 → **方案 D**（shadow 演练）
   - < 30 → **方案 C** 直接升级
3. **检查 #59265 是否有 verified fix**
   - 有 → 减一个风险点
   - 无 → 升级前必须备好回滚预案 + WhatsApp 立即可用性验证

### 12.5 触发后的标准流程

1. `check_upgrade.sh` 输出 tripwire 状态 + 启动正式评估提示
2. 阅读本文档第十二节决策矩阵选定方案
3. 在非生产环境（dev 或 Mac Mini 临时副本）dry-run
4. 跑 `preflight_check.sh --full` + `job_smoke_test.sh` + WhatsApp E2E
5. 通过后选维护窗口（深夜 + 用户在线）切换 + 30 秒回滚预案
6. 升级成功后更新 `LAST_EVAL_DATE` 至升级日期（重置时间 tripwire）

### 12.6 下次定期检查

- **每周一 cron**：`check_upgrade.sh` 自动跑，0/6 触发时静默通过
- **任一 tripwire 触发**：脚本退出码 1，通过 cron 失败邮件 / WhatsApp 推送告警
- **180 天硬性上限**（~ 2026-10-26）：即使 0/6 触发，时间 tripwire 自动触发启动正式评估

---

## 十三、第四次评估记录（2026-05-05，Tripwire 框架首次复评）

### 13.1 背景

上游从 v2026.4.26（4/28）推进到 **v2026.5.3-1**（2026-05-04，最新稳定版），7 天内推出 5 个新 stable + 主版本号从 4.x 跳到 **5.x**。距三次评估 6 天。

**重要澄清**：5.x **不是 semver major bump**，是**日历版本号**（年.月.patch）—— 5 月到了自然跳 5.x，**不暗示架构性破坏变更**。

**评估方法**：本次首次跑 V37.9.22 Tripwire 框架自动判定 + 实证 WebFetch 关键 release notes，对比三次评估时的阻塞条件矩阵。

### 13.2 上游版本演进（v2026.4.26 → v2026.5.3-1）

| 版本 | 日期 | 关键内容 |
|------|------|---------|
| v2026.4.27 | 2026-04-29 | **🔥 修复 #73358** — release notes 显式写："require explicit `skills.entries.coding-agent.enabled` before exposing the bundled coding-agent skill, so installs with Codex on PATH but no OpenAI auth do not silently offer Codex delegation" |
| v2026.4.29 | 2026-04-30 | **⚠️ 新破坏性变更**："Security/tools: configured tool sections (`tools.exec`, `tools.fs`) no longer implicitly widen restrictive profiles" — restrictive profile 用户必须显式 `alsoAllow` |
| v2026.5.2 | 2026-05-03 | 大量改进：plugin manifest `contracts.tools` 强制为工具注册的 ownership 契约；thread-binding toggle 迁移（`threadBindings.spawnSessions` 替代 split toggles，有 `doctor --fix` 自动迁移）；Codex native runtime 标准化（无 silent default） |
| v2026.5.3 | 2026-05-04 | 性能优化（lazy-loading / defer timers / startup path trimming）+ 插件加固 + macOS LaunchAgent upgrade recovery + ~70 fixes |
| v2026.5.3-1 | 2026-05-04 | hotfix：plugin install scanner 误判官方 bundled 修复 |

### 13.3 Tripwire 状态（dev 环境跑 `bash check_upgrade.sh`）

```
✅ [1/6] 时间上限: 6/180 天 (剩 174 天)
✅ [2/6] 版本差距: 34/50 stable (剩 16)
✅ [3/6] EOL 信号: latest release 未检出
✅ [4/6] WhatsApp 破坏性: latest release 未检出
✅ [5/6] CVE: 无人工标记
✅ [6/6] 业务痛点: 无人工标记

结论: ✅ 继续 hold (0/6 tripwire 触发)
```

**自动化判定：继续 hold**。但人工实证仍要做（验证自动化是否漏报）。

### 13.4 阻塞条件复查（实证 vs 三次评估）

| 阻塞项 | 三次评估时（4/29） | 四次评估时（5/5） | 变化 |
|--------|----|----|----|
| **#73358 codex/gpt-5.5 silent default** | 硬阻塞 dealbreaker | **✅ v2026.4.27 release notes 显式修复** — 这是 verified fix evidence（不像 #59265 只 closed but no PR） | 🟢 **解除** |
| **#59265 Agent actions 不可见** | closed but no PR / no fix evidence | **仍无 PR / 无版本 fix mention**（本次 WebFetch 再确认 issue page "No branches or pull requests" + 后续版本 release notes 无引用） | ⚪ 无变化 |
| **trusted-proxy auth**（v2026.3.31） | 未做 localhost 验证 | v2026.4.29 进一步收紧（IPv6 ULA opt-in）；仍未验证我们 localhost 链路 | ⚪ 无变化 |
| **v2026.4.5 legacy config alias 移除** | 中风险 | 仍生效；v2026.5.2 新增 thread-binding toggle 迁移（有 `doctor --fix` 自动） | ⚪ 不变 |
| **新增：v2026.4.29 `tools.exec`/`tools.fs` 不再隐式扩展 restrictive profile** | — | 我们的 proxy_filters 工具白名单可能依赖 OpenClaw 的 tool-section 暴露机制，需在 dev/shadow 验证升级后 12 工具集是否仍可见 | 🟡 **新中风险** |
| **新增：v2026.5.2 plugin manifest `contracts.tools`** | — | 强制 manifest ownership 契约 — 可能影响 qwen-local provider 的注册路径（adapter.py 启动时如何向 Gateway 注册） | 🟡 **新中风险** |
| **跨度** | 19 stable | **34 stable**（+15） | 🔴 增大 |

### 13.5 战略局面变化

**4/29 三次评估时**：hold "indefinitely"——`#73358` 不修就不能升，没有时间表。

**5/5 四次评估时**：hold "tactically"——核心 dealbreaker 已修，**升级路径变得明朗**：
1. 等 5.x 沉淀 4-8 周（~2026-06-15）让社区验证 v2026.5.x 的 70+ 修复
2. 届时阶梯升至 **v2026.4.27 或 v2026.4.29**（已修 #73358，避开 5.x 早期 churn）
3. 升级前 dev 验证两个新中风险点（tools.exec 白名单 + plugin manifest contracts）
4. 同步重新评估 #59265 是否有 verified fix（如仍无 PR + 无版本 mention，准备 WhatsApp 立即可用性回滚预案）

### 13.6 升级路径选项对比（实证后更新）

| 方案 | 跨度 | 风险 | 工程成本 | 推荐度 |
|------|------|------|--------|--------|
| **A. 立即升 v2026.5.3-1 latest** | 34 stable | 高（5.x 仅 4 天稳定期 + 两个新 breaking 未验证 + 累积 churn） | 中 | ⭐ |
| **B. 阶梯升 v2026.4.27**（含 #73358 fix 的最早稳定） | 19 stable | 中（避 4.29/5.x 累积变更，但 4.27 也仅 6 天稳定期） | 中 | ⭐⭐⭐ |
| **C. 继续 hold 等 5.x 沉淀**（推荐） | 0 | 0 | 0 | ⭐⭐⭐⭐⭐ |
| **D. shadow 演练** | — | 0 | 高 | ⭐⭐ |

### 13.7 第四次评估结论：**继续 hold（推荐方案 C），但战略路径已开**

**Hold 理由（与四次评估前不同）**：
1. **不是因为 dealbreaker 不修**（已修），而是**因为社区验证不充分**（5.x 仅 4 天 stable）
2. **两个新中风险点**（tools.exec + plugin manifest）需要先在 dev 验证
3. **跨度 34 stable** 意味着升级时累积 breaking 面巨大，不应在缺验证证据时仓促升
4. **Tripwire 0/6 触发** 表示无外部强制因素，可以从容选时机

**下次评估时机**：
- **硬性触发**：任一 tripwire 跳红（每周一 cron 自动）
- **软性触发**：~2026-06-15（4-8 周观察期到达；届时 5.x 已 6 周稳定，社区验证累积充分）
- **本次 LAST_EVAL_DATE 更新到 2026-05-05**（重置时间 tripwire 计数）

### 13.8 元价值

本次评估是 V37.9.22 Tripwire 框架首次"复评"实践，验证了 framework 的核心承诺：
- ✅ **不再陷入"看到新版本就评估"的二元决策疲劳**（自动 hold + 人工实证补充）
- ✅ **方法论从"按节奏推断"升级到"实证调查"**（WebFetch 直接拉 release notes）
- ✅ **决策矩阵让 hold 理由透明可追溯**（不是模糊的"先等等"，而是具体到哪个 dealbreaker、哪个 breaking change、跨度多少）
- 🟡 **未来 framework 可优化**：tripwire 当前未自动检测"上游已修复阻塞 bug"信号（如 #73358 修复检测），需 v37.9.x 后续迭代加 tripwire #7（关键 bug fix 检测）作为正向触发

### 13.9 推荐升级时间表（2026-05-05 制定）

#### 13.9.1 时间轴

```
今日 5/5  ─┬── 今天    Tripwire 0/6  → 自动 hold
          │
          │  软性观察期 (4-8 周让 5.x 沉淀，社区验证累积)
          │
~5/26-6/2 ┼── 预计 tripwire #2 (版本差距 50) 自动触发
          │   → 强制启动第五次评估，但不一定升级
          │
6/15 周一 ┼── 软目标：第五次评估检查点
          │   bash check_upgrade.sh + 实证 WebFetch v2026.5.x release notes
          │
6/15-6/19 ─── 评估通过则做升级前 dev 验证（2-4 小时工作量）
          │   • 验证 tools.exec/tools.fs 不破坏 12 工具集
          │   • 验证 plugin manifest contracts.tools 不破坏 qwen-local 注册
          │   • 备份 openclaw.json + 准备 30 秒 rollback 预案
          │
6/20 周六 ◀── 升级窗口 10:00-12:00 HKT
          │
6/30      ─── 8 周保守上限（如 6/20 评估不通过顺延）
```

#### 13.9.2 推荐升级日期：**2026-06-20（周六）10:00-12:00 HKT**

**为什么是 6/20 周六上午 10-12 点**：

| 维度 | 选择理由 |
|------|---------|
| **6/20 而非 6/15** | 6/15 是评估检查点不是升级日；评估通过后还需 4-5 天 dev 验证两个新中风险点 + 准备回滚预案 |
| **周六而非周五** | 周五晚需熬夜 + 周六补救时间充足；如出严重问题，整个周末都可用于排查/回滚，不影响工作日 |
| **10:00 而非凌晨** | 早上 cron 批次（07:30 finance_news / 09:30 ACL / 10:00 ontology_sources 第一波）已基本跑完；用户清醒可监控 |
| **避开 12 点后** | 12-22 点是用户日常 WhatsApp 使用窗口，应让升级在用户活跃前完成 + 验证稳定 |
| **距 22:00 kb_evening 有 10h 缓冲** | 出问题有充裕时间回滚到原状态，不影响晚间核心 job |

#### 13.9.3 触发条件（必须四个 gate 全过才执行）

升级前最后清单（按 7.4/7.5 节 SOP 执行）：

| Gate | 检查项 | 不通过的处理 |
|------|--------|-------------|
| **G1** | 5.x 收敛证据：v2026.5.x 周稳定版次数 ≤ 1（不再每天 hotfix） | 不通过 → 顺延 1 周到 6/27 重评 |
| **G2** | #59265 验证修复：issue 有 PR + 某版本 release notes 显式 mention（双证据） | 不通过 → 升级目标降级为 v2026.4.27（避开 #59265 风险）；备好 WhatsApp 立即可用性 E2E |
| **G3** | tools.exec/tools.fs：dev 跑 `bash ~/preflight_check.sh --full` 升级模拟环境后 12 工具集仍可见 | 不通过 → 在 openclaw.json 显式加 `alsoAllow` 配置后重测 |
| **G4** | plugin manifest contracts.tools：dev 验证 qwen-local 注册路径不被新 ownership 契约破坏 | 不通过 → 修改 adapter.py 注册逻辑后 dev 重测 |

#### 13.9.4 升级目标版本选择（6/15 当时决策）

| 候选版本 | 选择条件 |
|---------|---------|
| **v2026.4.27**（最早含 #73358 fix） | **首选** — 届时已 7 周稳定期 + 跨度仅 19 stable + 避开 4.29/5.x 累积变更 |
| **v2026.5.3 / 5.4+**（届时最新 stable） | 备选 — 仅当 G1+G2+G3+G4 全过且社区 6 周内无 5.x dealbreaker 报告时 |
| **当时其他稳定版** | 兜底 — 如 v2026.4.27 反而出现晚发现 bug |

#### 13.9.5 元规则

- **6/15 之前**：每周一 cron 自动跑 `check_upgrade.sh`，任一 tripwire 跳红立即评估
- **6/15 当天**：人工运行第五次评估流程，更新此推荐时间表
- **6/15-6/19 之间**：dev 完成两个新中风险点的兼容性验证
- **6/20 升级窗口**：执行升级 + 立即更新 `LAST_EVAL_DATE` → `2026-06-20`（重置 180 天硬性上限到 2026-12-17）

#### 13.9.6 置信度声明

- 🟢 **6/20 是合理时间点**（中等置信度 70%）— 假设 5.x 在 6 周内稳定且无新 dealbreaker
- 🟡 **可能延后到 6/27 或 7/4**（30% 概率）— 如果 5.x 持续高频迭代或出现新硬阻塞
- 🔴 **不太可能提前**（< 5%）— 5.x 仅 4 天稳定期就升级风险太高，不建议

#### 13.9.7 顺延决策树

如 6/20 升级窗口被推迟，按以下决策树选下一窗口：

```
6/20 评估不通过
  ├─ 单 Gate 失败 (G1/G2/G3/G4 任一)
  │   └─ 顺延 1 周 → 6/27 周六 10:00 HKT 重评
  │
  ├─ 多 Gate 失败 + 5.x 仍高频迭代
  │   └─ 顺延 2 周 → 7/4 周六 10:00 HKT 重评 (届时 9 周观察期)
  │
  ├─ 5.x 出现新 dealbreaker
  │   └─ 降级目标版本到 v2026.4.27 或更早稳定，6/27 重评
  │
  └─ 任何 tripwire 触发 → 立即评估不等待
```

**硬上限**：2026-10-26（180 天 tripwire 自动触发），无论如何届时必须正式评估并选定升级或更新理由继续 hold。

---

## 九、升级后文档更新清单

升级成功后需同步更新：
- [ ] `docs/config.md` 第 5 行：版本号 + hold 状态
- [ ] `CLAUDE.md`：版本引用
- [ ] `SOUL.md`：Gateway 版本字段
- [ ] `status.json`：constraints 中的 Gateway hold 条件
- [ ] `upgrade_openclaw.sh`：确认脚本与新版本兼容
- [ ] `check_upgrade.sh`：更新 hold 逻辑（如不再需要）

---

## 十四、第五次评估记录（2026-06-08，当前数据实证 + 用户决策继续 hold）

> 触发：用户主动要求"充分评估升级风险（已推迟 3 个月）"。本次用 WebFetch 实证当前上游状态
> （上次评估 2026-05-05 已一个月，数据需刷新）。结论：**继续 hold 到文档 6/20 时间表（用户决策）**。

### 14.1 "3 个月推迟"裁决：有理有据，非拖延

核心阻塞是 **#73358**（无 OpenAI key 时 bundled Codex skill silent default → PA 业务静默中断），
直到 **v2026.4.27（2026-04-29）才修复**。在此之前任何升级都导致业务中断 → 3 个月 hold 是
evidence-driven 非 procrastination。4/29 后战略路径才打开。

### 14.2 当前上游状态（WebFetch 实证 github.com/openclaw/openclaw/releases）

| 项 | 5/5 第四次评估 | 6/8 本次第五次 | 变化 |
|----|----------------|----------------|------|
| 最新稳定版 | v2026.5.3-1 | **v2026.6.1**（6/3 发布） | ↑ +N |
| 预发布 | — | v2026.6.5-beta.2 / 6.2-beta.1 等 | — |
| 版本差距 tripwire（50 stable） | 未触发 | **likely 已触发**（文档预测 ~5/26-6/2，3.13→6.1 跨度更大） | 🚨 |
| #73358 dealbreaker | ✅ v4.27 修复 | ✅ 无变化 | — |
| #59265 Agent 不可见 | ⚪ closed 无 PR / 无 fix | **WebFetch 再确认仍 closed 无 PR / 无 fix evidence**（last update 4/1） | — |
| **6.x SQLite migration**（file-based → SQLite state） | N/A | 🟡 **新 breaking**（可能影响 Gateway state 备份 / session 存储 / openclaw_backup.sh） | 新增 |
| **6.x plugin 安装策略大改**（dangerous-code scanner → operator install policy） | N/A | 🟡 **新 breaking**（plugin 验证模型变更） | 新增 |

### 14.3 关键洞察：保守目标 v2026.4.27 更有理

瞄准 **v2026.4.27**（最早含 #73358 fix）可**避开全部** 4.29/5.x/6.x breaking：
tools.exec/fs restrictive profile（4.29）+ plugin manifest contracts.tools（5.2）+
**SQLite migration（6.x）+ plugin policy overhaul（6.x）**。6.x 又加 2 个 breaking →
保守目标 v2026.4.27 比 5/5 时更有理（升级到最新 6.1 风险面更大）。

### 14.4 v2026.4.27 升级风险矩阵（本次刷新）

- 🟢 **已解除**：WhatsApp plugin（条件 1 满足）/ #73358（4.27 修复）/ API 兼容（OpenAI 格式不变）
- 🟡 **中风险（须 Mac Mini 验证，3.13→4.27 跨度 19 stable）**：(1) config 迁移 `openclaw doctor --fix`（legacy key 验证变严）(2) trusted-proxy auth 变更（v2026.3.31，影响 Gateway→Proxy:5002）(3) Exec 安全加固（v2026.3.31，我们 12 工具白名单）
- ⚪ **最大残留风险**：**#59265 Agent actions 不可见**（G2 门不通过 — closed 无 verified fix）。若 4.27 含此 bug，PA(Wei) WhatsApp 回复可能不可见。**自动检查抓不到，只能 WhatsApp E2E 观察 + 30 秒回滚**。这是 13.9.1 G2 失败的文档化路径（目标降级 v4.27 + WhatsApp 立即可用性 E2E 就绪）。

### 14.5 第五次评估结论：**继续 hold 到 6/20 时间表（用户决策）**

本次评估（当前数据）**全面确认文档化方案 C + 时间表**：
1. 目标 **v2026.4.27** 确认（G2 门 #59265 失败 → 降级目标，避开全部 4.29/5.x/6.x breaking）。
2. v2026.4.27 已 ~40 天稳定期（4/29 发布），远超 6/20 的"soak"假设 → 技术上已成熟。
3. 用户看完整风险画面后选**继续 hold 到文档 6/20 时间表**（保守纪律，weekend 回滚窗口 + 6/15 最终前置验证）。
4. 风险特性**可验证 + 可恢复**（备份 + doctor --fix + WhatsApp/Discord E2E + 30 秒回滚），但执行是 Mac Mini SSH 操作（禁 AI 执行，自杀悖论）。

**已知 framework gap（V37.9.22 登记）**：版本差距 tripwire likely 触发后每周一 cron 会持续告警，
但我们已评估 + 决策 hold → 6/20 前的 Monday 告警是预期噪声（acknowledged）。未来可加 tripwire #7
（关键 bug fix 检测）或"已评估决策 hold 期间静默告警"逻辑。

### 14.6 待办（6/15-6/20，用户 Mac Mini）

- **6/15 最终前置验证**：跑 `bash check_upgrade.sh`（看 tripwire 状态）+ WebFetch 确认 #59265 / 6.x 无新 dealbreaker + dev 侧审查 proxy_filters 工具白名单 against v3.31 exec 加固。
- **~6/20 升级**：按第七节 SOP（备份 → 升 v2026.4.27 → `doctor --fix` → **强制 WhatsApp E2E（PA 回复可见性，#59265 验证）** → 双通道推送验证 → 不可见立即回滚）。
- 升级成功后按第九节清单更新 docs/config.md + CLAUDE.md + SOUL.md + status.json + LAST_EVAL_DATE。

> 本次 LAST_EVAL_DATE 更新到 **2026-06-08**（第五次评估已做，重置时间 tripwire 计数）。

---

## 第十五节：6/15 最终前置验证（2026-06-11 提前执行，V37.9.136）

> 用户指示提前执行 6/15 前置验证以为 ArXiv 论文 session 清场。按 14.6 三步执行 + 实证数据。

### 15.1 验证结果：✅ GO（v2026.4.27，6/20 周六 10:00-12:00 HKT 窗口维持）

| 验证项 | 数据（2026-06-11 实证） | 结论 |
|--------|------------------------|------|
| Tripwire | `check_upgrade.sh` 0/6 触发（版本差距 48/50 接近但未触发） | ✅ |
| #59265 Agent 不可见 | GitHub API 实证：仍 closed (4/25) **无 PR / 无 fix commit / 无 milestone**，最后活动 4/28 | G2 不通过 → 按 13.9.3 决策树**目标维持 v2026.4.27** + 升级后强制 WhatsApp E2E |
| v2026.4.27 健康度 | npm registry：published 2026-04-29，**未 deprecated**，43 天稳定期，邻近版本 (4.25/4.26/4.29) 均未 deprecated | ✅ 无 post-release 负面信号 |
| v2026.4.27 notes 复核 | WebFetch 实证：**确认含 #73358 fix**（"require explicit skills.entries.coding-agent.enabled … do not silently offer Codex delegation"） | ✅ dealbreaker fix 在内 |
| 6.x 动态 | 最新 stable v2026.6.5 (6/9)；SQLite auth/session migration 在 6.6-beta train 反复 deferred；6 月仅 2 stable vs 5 月 15（频率收敛但大迁移在路上） | ✅ 避开 6.x 决策仍正确 |
| G3 (tools.exec/tools.fs) | v2026.4.29 引入，4.27 路径**不适用** | N/A |
| G4 (plugin manifest contracts.tools) | v2026.5.2 引入，4.27 路径**不适用** | N/A |
| rotateBytes deprecated (4.27 行为变更) | grep 全配置文档无 `session.maintenance.rotateBytes` 使用 | ✅ 无影响 |

### 15.2 v2026.4.27 notes 新发现的 2 个升级日验证项（追加到第七节 SOP 执行清单）

1. **WhatsApp plugin 自动加载**：4.27 含 plugin manifest-first 重构（"Plugin startup now requires explicit
   `activation.onStartup` declarations; implicit sidecar loading deprecated"）。我们的 WhatsApp plugin
   是 4/10 自动安装的 sidecar 形态——升级后必须验证 plugin 仍自动加载（`openclaw doctor` + 既有
   WhatsApp E2E 强制步骤已覆盖，此处显式登记防漏）。**若 plugin 不加载 → 给 plugin manifest 加
   activation.onStartup 声明后重启，仍不行立即回滚。**
2. **Discord 回复默认 private（4.27 行为变更）**：我们走 `openclaw message send --channel-id` 显式发送
   不受影响（该变更针对 agent 隐式回复），升级后观察第一次 cron 双通道推送确认 Discord 到达。

### 15.4 升级实录（2026-06-11 12:30-12:50 HKT — 当日完成，提前 9 天）

前置验证 GO 后用户决策当日升级（原第七节 SOP 前置条件即"工作日白天，确保能快速回滚"；
6/20 周六是后来加的保守层，其周末补救价值在 30 秒回滚面前有限；当日升级另有 Claude 在线
实时协助的优势）。完整时间线：

| 时间 | 步骤 | 结果 |
|------|------|------|
| 12:27 | 备份 openclaw.json + 版本记录 (2026.3.13) | ✅ |
| 12:33 | `npm install -g openclaw@2026.4.27` | ✅ 12s, 2026.4.27 (cbc2ba0) |
| 12:35 | `openclaw doctor --fix` | ✅ legacy config 迁移 (web.search→brave plugin / discord.streaming→mode) + 12 bundled plugin deps 安装 (baileys/carbon/...) + sessions canonicalize + 10 orphan transcripts 归档 (可逆 rename) + plugin registry 71/116, **0 errors** |
| 12:40 | `bash ~/restart.sh` | ✅ adapter/proxy kickstart + gateway launchd + 健康验证 2×3s |
| 12:41 | `channels status --probe` | ✅ **WhatsApp linked+connected (15.2 验证项 1: manifest-first 自动加载通过, auth 保留)** + Discord connected |
| 12:42 | WhatsApp send #1 | ⚠️ gateway timeout 10s — plugin 首次调用按需 staging baileys+jimp (4.27 机制) |
| 12:44 | WhatsApp send #2 | ✅ Message ID 3EB0...（staging 完成后即通）+ Discord send ✅ (15.2 验证项 2) |
| 12:47 | **真人 E2E**: 用户 WhatsApp 问 PA | ✅ **PA 回复完整可见 — #59265 未复现, 最大残留风险解除** |
| 12:49 | `preflight_check.sh --full` | ✅ **85 通过 / 0 失败 / 1 警告 (KB 索引 lag) / SLO 全部达标** (p95 警告随窗口冲刷自愈) |

回滚未触发。操作教训：(a) zsh 不吃 `#` 注释行（粘贴命令需去注释）(b) `doctor | tail` 管道
吞交互提示导致看似挂起 — doctor 必须不接管道直跑 (c) upgrade_openclaw.sh 原用 `@latest`
是隐患（会拉到 2026.6.x），已改为强制显式版本参数 (V37.9.138)。

观察项（非阻塞）：Discord groupPolicy=allowlist + groupAllowFrom 空的新警告（我们不收
群组入站，无影响）；#48703 hotfix 在 4.27 上游已含修复，restart.sh sed 补丁冗余但幂等
无害，移除登记 follow-up；openclaw_config_to_runtime convergence spec 下次 --full 跑时
declared version 字段随 doctor 重写的 openclaw.json 变化，如报 drift 属预期（alert_only_permanent）。

### 15.3 LAST_EVAL_DATE 更新

本次前置验证（人工 + 实证）将 LAST_EVAL_DATE 更新到 **2026-06-11**。6/20 升级窗口前无需再评估
（除非 tripwire 跳红 / 上游出新 dealbreaker）。

---

## 第十六节：2026-07-02 上游情报收集（unfinished [5](c) 兑现 + [9] Option A 复核，V37.9.225）

> 方法注记：dev 沙箱 api.github.com 对 session 外仓库被代理拦截，本节改用 **npm registry tarball 实证**
> （registry.npmjs.org 可达）：提取 CHANGELOG.md + dist zod-schema + whatsapp connection-controller
> 源码直接验证 —— 代码即事实，比 release notes 转述更权威。无升级动作（tripwire 不自动升级）。

### 16.1 上游版本状态

- dist-tags：latest = **2026.6.11**（2026-06-30 发布）/ beta = 2026.7.1-beta.1（2026-07-02）。
- 自第五次评估（6/8，当时上游 2026.6.1）以来 stable 节奏恢复：6.6 → 6.8 → 6.9 → 6.10 → 6.11。
- SQLite 迁移机制**仍在活跃改动**（6.11 含 #95857 "Fix SQLite user version guardrail allowlist" +
  #95916 node:sqlite guidance）→ hold 决策登记的 6.x migration 风险面仍真实，维持 hold。

### 16.2 CLI 冷调用/plugin staging 修复定位（V37.9.145 回归的上游收敛点）

2026.6.11 changelog（覆盖 v2026.6.10..HEAD，308 PRs，即全部为 6/24-6/30 窗口合并）含三个直接命中：

| PR | 内容 | 对应本地症状 |
|----|------|-------------|
| #93356 | fix(plugins): cache plugin setup registry to kill the **/models CPU storm** | 冷调用 ~40s user CPU（V37.9.145 定性） |
| #93919 | perf(plugins): cache existence probes within **bundle manifest scan** | plugin staging 反复扫描（V37.9.156 (b)） |
| #89628 | Speed up precomputed command **help startup** | CLI 冷启动面 |

**这些 PR 在 6.10→6.11 窗口合并 → 构造上不可能在 4.27（4 月底 cut）里** → 冷调用缓解在 4.27 上
仍靠 notify.sh 重试+队列（V37.9.145 已闭合丢失面，现状可接受）；根治随未来升级到 ≥2026.6.11 获得。
这是未来升级评估时 6.x 收益侧的新增筹码（与 6.x SQLite/plugin breaking 成本侧对冲）。

### 16.3 #56365 已 closed（PR #73580）+ 4.27/6.11 schema 对比实证

- **#56365（makeWASocket config passthrough）已 closed，经 PR #73580 修复**：暴露 Baileys socket
  timing（`defaultQueryTimeoutMs` / `keepAliveIntervalMs` / `connectTimeoutMs`）与 proxy `agent`。
- tarball schema 实证：`web.whatsapp.{keepAliveIntervalMs, connectTimeoutMs, defaultQueryTimeoutMs}`
  在 **2026.6.11 schema 存在、2026.4.27 schema 不存在** → socket timing 透传需升级 6.x 才可用。

### 16.4 🔴 V37.9.180 Option A「证伪」修正：4.27 本就有 web.reconnect（路径错误误判）

- 4.27 `zod-schema-CxqiRMUZ.js` 实证：**顶层** `web.reconnect.{initialMs, maxMs, factor, jitter,
  maxAttempts}`（strict）存在。
- 消费方实证：`extensions/whatsapp/connection-controller` 的 `resolveReconnectPolicy(cfg)` 读
  `cfg.web?.reconnect`，merge 进 `DEFAULT_RECONNECT_POLICY {initialMs:2000, maxMs:30000,
  factor:1.8, jitter:0.25, maxAttempts:12}` —— 默认 12 与 V37.9.162 血案日志「Retry 1/12」吻合。
- **V37.9.180 的结论「4.27 strict schema 拒绝该键」是路径错误**：当时试的
  `channels.whatsapp.web.reconnect.maxAttempts`（channels.whatsapp 下无 web 键 → 被 strict 拒绝），
  正确路径是**顶层** `web.reconnect.*`。Option A（重连风暴限制）在已安装 4.27 上今天即可配置。
- 对症分析：血案是 6h 风暴 = 多轮 12-attempt 循环，`maxAttempts` 默认已 12 → 真正杠杆是**拉长退避**
  （`maxMs` 30s → 300s+ 降低风暴请求密度一个量级）；风暴中断后频道退出由 V37.9.162 wa_channel_status
  检测 + Discord escalation 兜底（MR-14）。
- 🔴 Mac Mini 验证项（用户执行）：`openclaw config set web.reconnect.maxMs 300000` → 确认 config set
  接受（schema 验证即证明）→ 重启后 `openclaw config get web.reconnect` 确认 canonicalize 保留
  （V37.9.180 教训：手改 openclaw.json 会被剥，必须走 config set）→ 后续重连日志观察退避拉长。

---

## 第十七节：第六次评估（2026-07-04，用户主动要求「深入评估 4.27 能否无损稳定继续升级」——仅评估，零升级动作）

> 方法：npm packument 全量分析 + **5 个版本 tarball 实证**（4.29 / 5.2 / 5.28 / 6.1 / 6.11 的
> CHANGELOG + dist 源码 grep，V37.9.225 同款「代码即事实」）+ WebFetch 补齐 6.5-6.10 窗口
> release notes + **全仓 Gateway 依赖面审计**（CLI 解析点 / 状态文件 / schema 假设 / dist grep）。
> Tripwire 机械状态 0/6（时间 23/180 天，版本差距 23/50 stable）——本次为用户主动评估。

### 17.1 一句话结论

**4.27 → 6.11 不是「无损」升级——是一次含三个结构性迁移的升级，且其中一个（状态 SQLite 化）
在 6.11 仍处进行中；最关键的质变是「30 秒无损回滚」安全网退化为「有损回滚」（SQLite 单向门）。
推荐继续 hold，设收敛判据（17.6），待上游迁移弧线完成后再开升级窗口。**

### 17.2 上游现状（2026-07-04 实证）

- dist-tags：latest = **2026.6.11**（6/30）/ beta = 2026.7.1-beta.1（7/2）。4.27 → 6.11 跨度 **23 个 stable**（2 个月）。
- **发版节奏未收敛**：6 月 7 个 stable（6.1/6.5/6.6/6.8/6.9/6.10/6.11）≈ 周更 —— 原 G1 收敛 gate（周稳定版 ≤1）**不通过**。
- **Node 引擎门槛**：4.27 要求 ≥22.14 → 5.12 提升 22.16+（node:sqlite statement metadata API 依赖）→ 6.x 要求 **≥22.19**（packument engines 实证）。Mac Mini 当前 node 版本未知 = 新增前置条件。
- 4.27 未被 deprecate，仍可安全停留。

### 17.3 三个结构性迁移（4.27 → 6.11 必然经过）

| # | 迁移 | 实证 | 对我们的含义 |
|---|------|------|-------------|
| **M1** | **WhatsApp/Discord 插件外部化**（5.2 起核心包移除，5.12 正式外部化 + Baileys rc9→rc11） | tarball 目录实证：4.29 whatsapp=77 文件 → 5.2 起 = 0；6.11 dist 引用外部包 `@openclaw/whatsapp`；6.11 仍在继续外部化更多插件（#95683） | 升级后频道插件须经 doctor/update 修复机制从 npm/ClawHub 下载安装 = **网络依赖 + ClawHub 429 历史（#54446）**。修复机制本身有 bug 史：#82533/#82813「升级后 Discord 频道消失」真实发生过，5.17 才修（"repair configured externalized plugin installs during legacy 2026.4.x upgrades"——好消息是 4.x→6.x 跳变路径被显式支持并硬化过） |
| **M2** | **状态 SQLite 渐进迁移（6.1-6.11 进行中，未完成）** | 6.1: inbound queues/plugin ledger/iMessage state；6.5: **cron store（doctor preflight 自动迁 legacy cron JSON→SQLite）+ auth profiles(#89102) + session metadata(#91322)**；6.6: auth 迁移 verify-before-**cleanup**(#91740)；6.8: cron.status 改报 SQLite 路径**退役 jobs.json**；6.9: default-agent auth 补迁(#93156)；6.11: guardrail 仍在修（#95857/#95916）+ **session accessors 正在 refactor（#96182/#96204）**。**sessions.json 在 6.11 仍是会话存储**（dist 实证 `agents/<agent>/sessions/sessions.json`）= 迁移弧线走到中段 | (a) 我们的 openclaw-scheduled cron job 要穿越 jobs.json→SQLite 迁移 (b) **auth（含频道凭据）迁 SQLite 且迁移含 cleanup 步骤** = 回滚单向门（17.4）(c) `openclaw_backup.sh` 的 backup create 对 SQLite 文件的覆盖语义未实证 |
| **M3** | **Gateway HTTP/WebSocket 内部栈整体替换**（5.12 正式 Breaking：managed interception → Proxyline） | 5.28 累积 changelog「### Breaking」段原文（唯一正式 Breaking，另一条 BlueBubbles 移除与我们无关） | Gateway→Tool Proxy(:5002) 的通路底层实现整体更换（上游声明保留 loopback routing policy）——对我们最重要的一条数据通路，只能 E2E 验证无法预先排除 |

### 17.4 🔴 质变：回滚不再无损（与 3.13→4.27 那次的最大区别）

上次升级的安全网是「30 秒回滚」（npm 降级 + 恢复 config）。本次 6.x 的 doctor 会把 cron store、
auth profiles 迁入 SQLite 且**迁移含 cleanup**（#91740 "verify SQLite auth migration before cleanup"
措辞实证）。回滚到 4.27 后旧版本读 file-based 状态 → **cron jobs / auth（含 WhatsApp 凭据）可能
回不去**。若凭据丢失 → WhatsApp 重新扫码链接 → 撞 2026-06-16 设备链接限流（408）血案类风险 →
最坏情况 WhatsApp 瘫数天。**缓解**：升级前对整个 `~/.openclaw/` 做完整 tar 快照（不只 backup create），
回滚 = npm 降级 + 恢复快照（升级窗口期间产生的新状态丢弃）——可控，但已不是「无损」。

### 17.5 风险矩阵（依赖面审计 × 上游变更交叉）

**🔴 高（可能业务中断，只能 E2E 确认）**
- **R1 WhatsApp 频道穿越升级**：M1 安装步（网络/429）× Baileys rc9→rc11+ 跳变（creds 若失效须重链 → 408 风险）× M2 auth SQLite 迁移，三重叠加。收益侧同样在这里（17.6 B2）。
- **R2 weixin 第三方插件**：好消息 = `@tencent-weixin/openclaw-weixin@2.4.3` **在官方外部 catalog**（5.12 era changelog 实证），6.x 认识它；坏消息 = 4.27 时代安装的版本在 6.11 plugin SDK/manifest contract 下能否直接加载未知 + 6.8 有 untrusted-external-plugin 警告机制 + 若被迫升插件版本，其 contextToken/48h 窗口投递语义可能变化 → notify.sh weixin 分支假设失效。
- **R3 notify.sh 冷调用超时签名判定**（notify.sh:89-91，全系统推送最高频解析点）：4.27 quirk 在 6.11 被根治（#93356/#93919/#89628）→ 签名可能消失（良性）或语义反转（漏投/重复投）。升级日必须 E2E。

**🟡 中（可验证可恢复）**
- **R4 CLI 输出/退出码解析面**：`wa_channel_status.py` 解析 channels status 自由文本（FAIL-OPEN——格式变 → 静默失明回到 7h 盲区）；6.8 CLI usage-error 退出码重分类；6.9 cron list 输出改版；check_upgrade.sh plugins install 输出 grep。
- **R5 openclaw.json 多跳 doctor 迁移**：一次跳 23 stable 的迁移链（含 6.5 cron preflight 迁移）；已知内部漂移（install 写 `providers.qwen` vs health_check 读 `models.providers.qwen-local`）会在 doctor 下暴露。
- **R6 preflight #48703 dist grep**（preflight_check.sh:592-608）：dist chunk 结构必变 → 检查失效，升级日须同步改。
- **R7 Node ≥22.19 前置**：Mac Mini node 版本待确认；不足则先升 Node（又一变动源，launchd plist 路径）。
- **R8 工具注入契约**（proxy_filters ALLOWED_TOOLS/CLEAN_SCHEMAS）：4.29 tools.exec/fs restrictive profile + 6.10 trusted tool policy enforcement——工具名/schema 若变，白名单**静默丢工具** → PA 无声失能（fail-plausible 类，测试抓不到，只能 WhatsApp E2E）。

**🟢 收益侧（升级动机，诚实登记）**
- **B1** 根治 4.27 CLI 冷调用回归（当前每条推送靠 notify.sh 重试兜底 + preflight warn hack）。
- **B2** WhatsApp 可靠性大幅增强：socket-timing 透传（#73580 keys 仅 ≥6.x）+ 6.9 preserve auth on terminal disconnects + 6.11 Baileys group reliability/durable reply targets——正对我们的 Baileys 重连封禁风险面。
- **B3** cron 可靠性（transient rate-limit retry / malformed job 容忍）+ doctor 增强（**#94148 非交互 --fix 不再自动重启 gateway**——对我们的升级 SOP 是利好）。
- **B4** 版本差距的复利成本：每晚一个月，未来跳变风险 +N。

### 17.6 结论与建议：**继续 hold，设三条收敛判据（数据驱动开窗，非日历驱动）**

- **方案 A（推荐）**：hold 4.27。同时满足以下三条时开升级窗口：
  1. **SQLite 迁移弧线收敛**：连续 2 个 stable 的 changelog 无 session-store/SQLite 迁移类 PR（当前 6.11 还在 refactor session accessors = 明确未收敛；beta 2026.7.1 已在跑，弧线可能数周内完成）；
  2. **发版节奏收敛**：周稳定版 ≤1（原 G1，当前 ≈ 周更不通过）；
  3. **Mac Mini node ≥22.19 预先就位**（可提前独立完成，与升级解耦）。
- **方案 B（不推荐）**：升到中间版本（5.x/6.1-6.10）——任何 ≥5.2 版本都吃下 M1+M3 两个最大 breaking，却拿不到 6.11 的冷调用修复与 SQLite guardrail 修复 = 成本全担收益不全拿。**若升，4.27→当时最新 stable 一步到位是唯一合理跳法**。
- **方案 C（用户若决定现在升）**：第七节 SOP 基础上增补前置——`node -v` ≥22.19 / **全量 `~/.openclaw/` tar 快照**（回滚唯一可靠恢复源，17.4）/ 升级前试 `openclaw plugins install whatsapp` 确认 ClawHub 通畅 / doctor --fix 后 channels status 确认 whatsapp+discord+openclaw-weixin 三频道 / `wa_channel_status.py` 对新版 channels status 输出真跑一次解析验证 / notify.sh 三通道 E2E / preflight #48703 检查预期失效登记 / **WhatsApp E2E 含图片+search_kb**（R8 静默丢工具验证）。回滚 = npm 降级 + 恢复 tar 快照（有损：窗口期新状态丢弃）。

**LAST_EVAL_DATE 更新至 2026-07-04**（第六次评估完成，重置时间 tripwire）。下次触发 = 任一 tripwire
跳红，或 17.6 判据 1（SQLite 弧线收敛信号）出现——每周一 check_upgrade.sh cron 照常监控，发现
2026.7.x stable 发布时顺手核对其 changelog 是否仍含 session/SQLite 迁移 PR 即可完成判据 1 的跟踪。

---

## 第十八节：第七次评估（2026-07-20，2026.7.1 stable 发布触发判据跟踪）

> 触发：第六次评估（17.6）结尾预设的跟踪点——「发现 2026.7.x stable 发布时顺手核对其 changelog
> 是否仍含 session/SQLite 迁移 PR」。2026.7.1 stable 于 2026-07-13 发布（自 07-04 第六次评估以来
> 唯一新 minor stable），到期核对三条收敛判据。方法：npm tarball 实证（`npm pack openclaw@2026.7.1`
> → 全量 CHANGELOG grep，V37.9.225/244 同款「代码即事实」）+ engines 门槛跨版本对比。Tripwire
> 机械状态仍 0/6（时间 16/180 天，版本差距 31/50 stable——check_upgrade.sh 字典序粗略计数含 patch，
> 脚本自注「粗略」；minor stable 精确计数见 18.2）——本次为判据到期跟踪。

### 18.1 一句话结论

**继续 hold，且理由较第六次更强：三条收敛判据无一满足——判据 1（SQLite/session 弧线收敛）在 7.1
明确未收敛反而深化（4+ 新 session-accessor refactor PR）；判据 3（Node 门槛）因 SQLite WAL 数据损坏
安全被再度收紧成「版本区间黑名单」（M2 单向门风险加深的直接证据）。仅判据 2（发版节奏）出现部分改善。**

### 18.2 上游现状（2026-07-20 实证）

- dist-tags：latest = **2026.7.1-2**（07-18，patch）/ minor stable = **2026.7.1**（07-13）/ beta = 2026.7.2-beta.3（07-18）。4.27 → 7.1 **minor stable 跨度 24**（第六次 23 + 7.1；check_upgrade.sh 字典序粗略计数报 31/50 含 patch 与字典序误差，两口径均远低于 50 tripwire）。
- 自 07-04 以来发版：7.1（07-13 minor）→ 7.1-1（07-18 patch）→ 7.1-2（07-18 patch）；beta 侧 7.2-beta.1/2/3（07-15/17/18）= 7.2 在 beta 阶段。
- 4.27 仍未被 deprecate，可安全停留。

### 18.3 三条收敛判据逐一核对

| 判据 | 第六次（07-04）状态 | 第七次（07-20）实证 | 判定 |
|------|-------------------|-------------------|------|
| **① SQLite/session 弧线收敛**（连续 2 stable 无 session-store/SQLite 迁移 PR） | 6.11 仍在 refactor session accessors（#96182/#96204）= 未收敛 | **7.1 仍密集 refactor**：#101178（session-accessor boundary guard 加 debt ratchet）/ #101179（route new session store bypasses through accessor）/ #101180（move inbound meta+goals+delivery reads behind accessor）/ #101688（route chat transcript injection through accessor）+ SQLite state 处理 #100827/#101375/#89597 + legacy-state 迁移收尾 #104529/#102780/#103157/#103281 | ❌ **未满足**，弧线深化非收尾 |
| **② 发版节奏 ≤1/周** | 6 月 7 stable ≈ 周更，不通过 | 6.11（06-30）→ 7.1（07-13）间隔 **13 天**（明显放缓）；但 7.1 后同日两 patch（7.1-1/7.1-2）= 混合信号；4 周窗口 minor 3 个（6.10/6.11/7.1）≈ 1/周边界 | 🟡 **部分改善**，边界未稳定 |
| **③ Mac Mini node ≥22.19 就位** | 6.11 要求 ≥22.19（新前置） | **7.1 门槛再升**：`>=22.22.3 <23 \|\| >=24.15.0 <25 \|\| >=25.9.0`（**区间黑名单**，排除 node 23.x 全部 + 24.0–24.14 + 25.0–25.8）。根因 = **PR #106065「SQLite WAL safety: reject runtimes vulnerable to WAL corruption」**——7.1 直接拒绝有 WAL 数据损坏漏洞的 node 运行时 | 🔴 **门槛升级 + 语义变化**，Mac Mini node 必须落在 7.1 接受区间内 |

engines.node 演进实证：4.27=`>=22.14.0` / 6.11=`>=22.19.0` / **7.1=`>=22.22.3 <23 || >=24.15.0 <25 || >=25.9.0`**。

### 18.4 🔴 判据 3 语义质变：Node 门槛从「最低版本」变为「SQLite 安全区间」

第六次评估的 R7（Node 前置）此前是「≥22.19 单调抬高」。7.1 把它变成**区间黑名单**且根因是 SQLite WAL
数据损坏安全（#106065 + #1739 "reject runtimes vulnerable to WAL corruption"）。含义两条：(a) Mac Mini
升级前不能只确认「node 够新」，必须确认 node 版本**落在 7.1 接受的具体区间内**（跑在 23.x 或 24.0–24.14
会被直接拒绝安装）；(b) 这个约束会**持续演进**——未来版本会继续 reject 新发现的 WAL 漏洞运行时，node 升级与
Gateway 升级从此耦合。这是第六次评估 M2「SQLite 单向门」风险的直接加深：连底层 node 运行时都被 SQLite 状态层
的数据完整性要求绑定了。

### 18.5 收益侧新增（诚实登记，但不改变结论）

7.1 有若干条对我们直接有利（登记，为未来升级窗口的收益侧累积）：
- **launchd 友好**：Gateway crash-loop recovery + `EX_CONFIG` fatal-config 退出码 → systemd/launchd 停止 restart flapping（对我们 launchd 管理 adapter/proxy/Gateway 有利）。
- **SSE 解析健壮化**（#96503）：识别被误标为 JSON 的 event stream 不再重复加 `data:` 前缀 → 与我们 tool_proxy 的 SSE 转换路径同源关切。
- **WhatsApp 重连 rate-limit 缓解**：delivery recovery pacing（#101118/#101058，outage backlog 不再突发撞 channel rate limit）+ outbound pre-connect recovery（#101024/#100979，connect/DNS 失败原子清除 stale send evidence）→ 正对 #9 Baileys 重连封禁 + notify.sh 重复投递关切。
- **诚实边界**：这些收益仍**不抵**判据 1 未收敛 + 判据 3 门槛硬化的结构性风险（升到 ≥5.2 吃全部 M1+M3 breaking + SQLite 单向门 + node 区间约束），方案 B（中间版本）依旧不推荐。

### 18.6 结论与建议：**继续 hold，判据全未满足**

- **方案 A（推荐，不变）**：hold 4.27。三条收敛判据核对结果 ❌🟡🔴——判据 1 未收敛（session accessor
  refactor 弧线在 7.1 深化）+ 判据 3 门槛因 SQLite WAL 安全再升级。开升级窗口的条件未到。
- **下次跟踪点**：2026.7.2 stable 发布时核对——若 7.2 **无** session-accessor/SQLite-migration PR，则判据 1
  的「连续 2 stable」计数从 7.2 起步（需 7.2 + 7.3 两个都干净才满足）；同时核对 7.2 的 engines.node 区间是否
  稳定。判据 3 的 Mac Mini 侧动作（`node -v` 确认落在接受区间）可独立提前完成，与升级解耦。
- **方案 B/C 不变**（见 17.6）：中间版本不推荐；若用户决定现升，方案 C 前置清单基础上**增补 node 区间确认**
  （不只 `node -v ≥22.19`，须确认落在 `>=22.22.3 <23 || >=24.15.0 <25 || >=25.9.0`）。

**LAST_EVAL_DATE 更新至 2026-07-20**（第七次评估完成，重置时间 tripwire）。下次触发 = 任一 tripwire
跳红，或 2026.7.2 stable 发布时的判据 1 跟踪。

---

*本文档为评估报告，不执行任何升级操作。升级决策由用户做出。*

## 第十九节：第八次评估（2026-09-01，2026.8.1 stable 发布触发判据跟踪）

> 触发：第七次评估（18.6）预设的跟踪点是「2026.7.2 stable 发布时核对判据 1」。**2026.7.2 从未 stable**
> ——它走完 beta.1→beta.7（07-15 → 08-02）后被放弃，上游直接跳到 **2026.8.1**（2026-08-31 stable，
> 自 07-13 的 7.1 以来唯一新 minor stable）。按原则 #1「有新版本对比决策条件是否变化」，到期核对三条
> 收敛判据。方法沿用 V37.9.225/244/267「代码即事实」：`npm pack openclaw@2026.8.1` → 全量 CHANGELOG
> grep + tarball 目录实证 + engines 跨版本对比 + **npm 元数据实证外部插件 peer floor**（本次新增维度）。
> Tripwire 机械状态 0/6（时间 43/180 天，版本差距 29/50——字典序粗略计数；精确 minor stable 见 19.2）。

### 19.1 一句话结论

**继续 hold，但卡点首次收敛到单一判据。② 发版节奏首次满足；③ Node 区间**已于 2026-07-24 满足**
（用户 `brew upgrade node` 25.6.1 → **26.5.0**，落在 8.1 接受区间 `>=25.9.0`（无上界），且 4.27-on-node26
兼容已受控验证）；**唯一未满足的是判据 ①**——session-accessor refactor 子弧线确已在 8.1 收尾，但 SQLite
状态迁移弧线不仅未收敛反而**扩面**（8.1 把团队凭据这类新状态搬进 SQLite）。同时本次新增两项此前评估没有的判断依据：🔴 **第四类风险「默认自主
行为扩张」**（8.1 把 6 项自主行为设为默认开，其中 3 项直接踩我们已立案的血案机制）+ 🔴 **持有成本首次可量化**
（外部插件生态已把 4.27 钉在旧版本上，weixin 插件落后 4 版 / 71 天）。**

### 19.2 上游现状（2026-09-01 实证）

- dist-tags：latest = **2026.8.1**（08-31）/ beta = 2026.9.1-beta.1（08-28）/ extended-stable = 2026.6.34（08-04）/ alpha = 2026.5.19-alpha.1。
- **2026.7.2 从未发布 stable**：beta.1→beta.7 跑了 18 天（07-15 → 08-02）后被放弃，变更并入 8.1。第七次评估把它设为跟踪点，实际由 8.1 承接。
- 4.27 → 8.1 **精确 26 个 minor stable**（其中 6.33/6.34 属 extended-stable 维护线，主线 minor = 24）；check_upgrade.sh 字典序粗略计数报 29/50，两口径均远低于 50 tripwire。
- **4.27 仍未被 deprecate**（`npm view openclaw@2026.4.27 deprecated` 空），可安全停留；发布于 2026-04-29，至今 125 天。
- engines.node：**8.1 与 7.1 逐字相同** = `>=22.22.3 <23 || >=24.15.0 <25 || >=25.9.0`（未再收紧）。

### 19.3 三条收敛判据逐一核对

| 判据 | 第七次（07-20）状态 | 第八次（09-01）实证 | 判定 |
|------|-------------------|-------------------|------|
| **① SQLite/session 弧线收敛**（连续 2 stable 无 session-store/SQLite 迁移 PR） | 7.1 密集 session-accessor refactor（#101178/#101179/#101180/#101688）+ SQLite state + legacy-state 迁移 = 未收敛 | **局部改善**：accessor refactor 家族在 8.1 changelog **完全消失**（该子弧线看似收尾）。**但主弧线扩面**：① 新状态入 SQLite——shared credential store 把团队 secret/env 搬进 SQLite（#121559/#121724/#126088）② session 历史迁移 #127241/#131527/#131276（"migrate long histories without exhausting the heap"）③ schema 迁移校验 #105583（"accepting supported additive-migration layouts"）④ WAL 数据损坏修复两条 #132844（split-brain cleanup 损坏 DB）/ #120597（virtiofs·9p 上 WAL 损坏）⑤ 启动期 doctor 迁移 #132135 ⑥ SQLite terminal session recovery（transcript mtime 入 agent DB + doctor import 保留 legacy mtime）⑦ restart sentinel 报 SQLite 读写与 legacy-file cleanup 失败 #106385。另有**两条新 breaking 迁移**：OpenProse 插件移除 #128494 + OpenAI route migration（codex/* → openai/*，**明文 touches stored sessions**） | ❌ **未满足**，「连续 2 stable 干净」计数仍为 0 |
| **② 发版节奏 ≤1/周** | 6.11→7.1 间隔 13 天放缓，但同日两 patch = 混合信号，边界未稳定 | **首次明确满足**：7.1（07-13）→ 8.1（08-31）间隔 **49 天**，期间主线仅 2 个 patch（7.1-1/7.1-2，07-18）+ 维护线 2 个（6.33/6.34）。4 周窗口（08-04→08-31）= 2 stable ≈ **0.5/周**；7 周窗口（07-13→08-31）= 5 stable ≈ **0.71/周**。对比 6 月 7 stable ≈ 周更。且 7.2 攒进 8.1 而非小步 stable = 节奏收敛的结构性证据 | ✅ **满足**（首次） |
| **③ Mac Mini node 落在接受区间** | 7.1 收紧为区间黑名单（根因 SQLite WAL 安全 #106065） | 两侧都已到位：**上游侧** 8.1 门槛未再收紧（engines 与 7.1 逐字相同）；**我方侧已于 2026-07-24 满足**——用户 `brew upgrade node` 25.6.1 → **26.5.0**，落在第三区间 `>=25.9.0`（无上界），同日 restart.sh 二次验证 4.27-on-node26 三服务健康 + gateway 200 | ✅ **满足**（升级窗口开时仍须按当时 stable 的 engines 重核一次，见 7.0 前置 A——上游有加区间黑名单先例） |

### 19.4 🔴 新增第四类风险：默认自主行为扩张（前三次评估均不存在的维度）

第六/七次评估聚焦「状态迁移 / breaking / node 门槛」三类。8.1 引入一个**性质不同的新风险**：它不只改变状态
存储，还**改变 agent 的默认自主程度**——而其中 3 项恰好踩在我们已立案的血案机制上：

| 8.1 默认变更 | 机制 | 对应我方血案 / 约束 |
|---|---|---|
| **Grounded dreaming 默认开**（#114819，model-backed 后台记忆整合 + Dream Diary） | 后台自发 LLM 调用，经 proxy→adapter→provider 链 | 🔴 `dream_quota_blast_radius_case.md`（V37.2：30+ LLM 调用 × 后端宕机 → Gemini 配额耗尽 → 跨 job 垃圾推送）。Gateway 一起来就开始后台消费，配额/成本非零 |
| **Owner-directed ambient heartbeat 默认开**（#121988，ambient heartbeat 告警发 owner DM） | heartbeat 机制默认投递 | 🔴 `heartbeat_md_pa_self_silencing_case.md`（V37.8.16：HEARTBEAT.md 触发 heartbeat 机制 → PA 对所有消息回 HEARTBEAT_OK → 13h 完全静默） |
| **Session reset default 变更**（#111140，无 reset policy 时跨闲置/跨天保留会话） | 会话生命周期假设变化 | 🔴 `pa_alert_contamination_case.md`（V37.4.3 告警经 sessions.json 污染对话上下文）+ 我方硬纪律「PA 行为变更后必须清空 session + 重启 Gateway + WhatsApp 实测」 |
| **Automatic self-learning 默认开**（#115576，自动应用 scanner-approved 技能） | 自主变更自身能力面 | 与纲领反目标「enforcement 永久 human-approval」相悖，需显式关闭 |
| **Skill Workshop approvals 默认无额外批准提示**（#107690，agent 自发 apply/reject/quarantine） | 同上 | 同上（`skills.workshop.approvalPolicy: "pending"` 可 opt-in 找回审批门） |
| **Personal conversation recall 默认开**（#110597，Active Memory 开启时默认召回同 agent 私聊上下文） | 上下文注入面扩大 | 同 `pa_alert_contamination_case` 家族（上下文污染） |
| **CPU-scaled foreground concurrency 8–16**（#114047） | 默认并发按 CPU 核数放大 | 我方链路假设：12 工具上限 / 200KB 请求体 / 单 adapter 单 proxy；Mac Mini 上默认 8–16 并发是新负载假设 |

**性质与缓解**：每项都有显式 disable/opt-out，因此不是「不可升」，而是**升级 SOP 必须新增一个环节**——
「默认行为审计与显式关闭清单」（7 项，见 7.0 前置 C），且必须在**首次启动前**完成（否则 Gateway 起来即开始后台 LLM 消费 +
自动应用技能）。这条对我们的意义大于对普通用户：我们三个血案案例正好覆盖其中三项机制，等于上游把我们
花了三次事故才关掉的东西默认打开了。

### 19.5 🔴 持有成本首次可量化：外部插件生态版本锁

前七次评估的持有成本一直是定性的（"版本差距复利"）。本次首次拿到**机器可验证的量化证据**：

- **weixin 插件已把我们钉死**：`@tencent-weixin/openclaw-weixin` 的 `peerDependencies.openclaw` 在
  **2.4.5（2026-06-22）** 从 `>=2026.3.22` 抬到 **`>=2026.5.12`**。我们的 4.27 < 5.12 → 可用上限停在
  **2.4.4（2026-05-22）**。而 **2.4.8 于 2026-09-01（今天）发布** = 插件在活跃维护，我们**落后 4 个版本 / 71 天**，
  且此后所有 weixin 修复都拿不到。诚实边界：peerDependencies 是声明不是硬阻断（npm 可 `--force`），
  但维护者已声明与 <5.12 不兼容，强装属无支持路径。
- **官方 channel 插件与 core 锁步**：`@openclaw/whatsapp@2026.8.1` 与 `@openclaw/discord@2026.8.1` 均声明
  `peerDependencies: { openclaw: '>=2026.8.1' }`，且版本序列自 `2026.5.1-beta.1` 起**逐 core 版本发布**
  （112 个版本）。含义两条：(a) M1 外部化之后 core 与 channel 插件必须**同版本移动**，不能单独 pin
  → **方案 B（升到中间版本）比第六次评估时更不可取**；(b) 升级时 channel 插件版本由 core 版本决定，
  升级失败回滚也要把插件一起回退。
- tarball 目录实证 M1 仍成立：8.1 包内 whatsapp 相关文件仅剩 `dist/config-doctor/whatsapp.js`、
  `control-ui/plugin-art/whatsapp.webp`、`doctor-whatsapp-responsiveness-*.js` 与 2 份 docs——**无插件实现**
  （对比 4.27 的 77 个 whatsapp 文件），R1「升级须经 doctor/update 网络安装外部插件」的风险不变。

### 19.6 收益侧新增（诚实登记，不改变结论）

8.1 有几条对我们**直接**有利，登记以累积未来开窗时的收益侧：

- 🔴 **`OPENCLAW_SUPERVISOR_MODE=external`**（#109162/#119846/#121069）：让外部 supervisor 拥有 Gateway
  重启、服务生命周期与更新，**不与原生服务管理竞争**。这正对我们 launchd 单一管理者不变式
  （V37.9.12.1 双管理血案 → V37.9.13 restart.sh 收编 `launchctl kickstart`）——上游首次提供官方的
  「我不管进程，你管」开关。这是本次收益侧最有价值的一条。
- **`openclaw backup sqlite`**（#105718）：create / list / verify / restore 紧凑的全局与 per-agent 数据库快照。
  第六次评估登记过「`backup create` 对 SQLite 的覆盖语义未实证」——8.1 给了专门的快照+校验+恢复 CLI，
  **升级前快照这一缓解手段实质增强**（但见下条的方向性限制）。
- **Newer database state fence**（#132916/#133081）：安装版 Gateway 遇到**更新的 schema** 时停止 restart loop、
  拒绝竞争性 shared-state schema 变更、用 unhealthy readiness 围栏隔离不兼容缓存状态。**部分缓解 M2**，
  但**保护方向向前不向后**——回滚到 4.27 时，4.27 里没有这套 fence，所以「升级后回滚」的单向门性质不变。
- **HTTP API failures**（#133275）：agent 失败与整体超时在 Chat Completions/Responses 里报 error，**包括已发出
  部分内容的流**。与我们 fail-plausible 关切同源（部分流之后的失败不再被吞成成功）。
- **Session settings 并发安全**（#124471）：不同进程并发写 settings 不再互相覆盖；读缺失 settings 无文件系统副作用。
- WhatsApp：未匹配附件保留（#131672）、QR 登录与改账号动作限制在 owning operator（#129381）。
- **诚实边界**：这些收益仍**不抵**判据 ① 未满足 + 19.4 新增的默认自主行为风险 + 19.5 的 M1 锁步约束。

### 19.7 结论与建议：**继续 hold（判据 ② 首次满足，① 未满足，③ 待我方确认）**

- **方案 A（推荐，不变）**：hold 4.27。判据核对 **❌✅✅** —— ②③ 均已满足，**卡点首次收敛到判据 ① 一条**。
  但 ① 恰是三条里权重最高的（它直接决定回滚单向门的严重程度），且 8.1 **新增状态入 SQLite** 说明迁移弧线
  在扩面而非收尾。**含义**：一旦 ① 满足（连续 2 个 stable 干净），升级窗口即可开——届时不再有其他判据阻挡，
  只需走 7.0 的三项前置（A node 区间重核 / B 插件锁步 / C 默认行为审计）。
- **下次跟踪点（更新）**：
  1. **2026.9.1 stable 发布时核对判据 ①**（beta.1 已于 08-28 发布）。**核对必须走 19.8 的协议**（自带防空转
     门槛），不要裸 grep——beta.1 的提前读数已证明裸 grep 会给出假绿。若 9.1 的 changelog **无** SQLite/session
     迁移类 PR，则「连续 2 stable 干净」计数从 9.1 起步为 1，**仍需再一个干净 stable** 才满足。
  2. **判据 ③ 已绿，无需再跟踪**（2026-07-24 node 26.5.0 落在 `>=25.9.0`）。仅在真正开升级窗口时，
     按**当时** stable 的 `engines.node` 重核一次（7.0 前置 A）——上游有加区间黑名单的先例。
  3. **新增跟踪项**：19.5 的持有成本是**单调递增**的——每次评估重新测一次 weixin 插件落后版本数/天数，
     作为「继续 hold 的代价」的量化输入（本次基线：落后 4 版 / 71 天）。
- **方案 B（中间版本）：本次证据下更不可取**——19.5 证明 core 与 channel 插件锁步发布，停在中间版本等于
  同时锁死 core 与两个 channel 插件的版本，收益不全拿而成本全担。
- **方案 C（若用户决定现升）**：在第六次评估 17.6 前置清单 + 第七次 node 区间确认之上，**新增第三项前置**——
  **19.4 的默认行为审计清单**（7 项默认变更须在首次启动前显式关闭或确认可接受，落地为 7.0 前置 C），否则 Gateway 起来即
  开始后台 LLM 消费与自动技能应用。

**LAST_EVAL_DATE 更新至 2026-09-01**（第八次评估完成，重置时间 tripwire）。下次触发 = 任一 tripwire 跳红，
或 2026.9.1 stable 发布时的判据 ① 跟踪（走 19.8 协议）。

### 19.8 判据 ① 提前读数（2026.9.1-beta.1）与核对协议

> 同日追加。既然判据 ① 是唯一卡点，先对已发布的 `2026.9.1-beta.1`（08-28）做一次提前读数——
> **结论是「不可判」，不是「干净」**，而得出这个结论的过程本身暴露了核对方法的一个假绿陷阱，
> 故一并把方法固化成带防空转门槛的协议。

**读数结果：`VERDICT=N/A_NO_CONTENT`（判据 ① 在 beta.1 上不可判）**

`sqlite` / `migrat` / `session store` 在 9.1-beta.1 的 changelog 里计数**全为 0**——但这不是干净，
是**内容还没写**：该 changelog 自述「2 in-range PRs + 1,518 retained seed-only PRs」，
其 `### Complete contribution record` 段的 1,520 条目**全是无描述的裸 PR 行**，叙述段只有 17 条。
三个版本对照：

| 版本 | 有语义条目 | sqlite | migrat | 判定 |
|------|-----------|--------|--------|------|
| 2026.7.1 stable | **1719**（叙述 183 + 带描述 PR 1536） | 12 | 15 | 可判 → ❌ 不干净 |
| 2026.8.1 stable | **506**（叙述 506 + 带描述 PR 0） | 13 | 19 | 可判 → ❌ 不干净 |
| **2026.9.1-beta.1** | **17**（叙述 17 + 带描述 PR **0**，裸 PR 行 1520） | 0 | 0 | ⚠️ **不可判** |

**这是一次典型的假绿**：一个返回 0 的 grep 读起来像「上游终于收敛了」，实际含义是「还没有数据」。
与 V37.9.288「搜索坏了 ≠ 没搜到」/ V37.9.310「缺工具伪装成否定结果」/ V37.9.322「跑不动 ≠ 没问题」
同族；而这里的误判方向是**最贵的那一个**——假绿会让判据 ① 计数错误 +1，进而提前开升级窗口。

**方法学修正（设计协议时第二次自我证伪）**：最初想用「只数叙述段（Highlights/Changes/Fixes）」作内容
门槛与扫描范围，实测被 7.1 否决——7.1 的 session-accessor 证据（#101178 "add debt ratchet to the
session-accessor boundary guard" / #101179 "route new session store bypasses through the accessor"）
恰恰住在 **Complete contribution record 段且带描述**（叙述段只有 sqlite=2/migrat=3，全文 12/15）。
故协议固定为两条：**扫描范围 = 整份 changelog**；**内容门槛 = 叙述条目 + 带描述 PR 条目**
（裸 PR 行与仅 Thanks/Related/Fixes/Closes 的条目不计入）。

**判据 ① 核对协议（下次 stable 发布时照此执行，替换目标版本号）**

```bash
WORK=$(mktemp -d) && cd "$WORK" && npm pack openclaw@2026.9.3 >/dev/null 2>&1 && python3 - <<'PYCHK'
import re, sys, tarfile, glob
cl = tarfile.open(sorted(glob.glob("openclaw-*.tgz"))[-1]).extractfile("package/CHANGELOG.md").read().decode("utf-8", "replace")
i = cl.find("### Complete contribution record")
narr = cl[:i] if i > 0 else cl
narrative = len([l for l in narr.splitlines() if l.startswith("- **")])
pr = [l for l in cl.splitlines() if l.startswith("- **PR #")]
described = len([l for l in pr if re.match(r"^- \*\*PR #\d+\*\*\s+(?!Thanks\b|Related\b|Fixes\b|Closes\b)\S", l)])
semantic = narrative + described
inline_pr = len(set(re.findall(r"#(\d{4,7})", narr)))
print(f"semantic_entries={semantic} narrative={narrative} described_pr={described} bare_pr={len(pr)-described} inline_pr_refs={inline_pr}")
if semantic < 100 and inline_pr < 50:
    print("VERDICT=N/A_NO_CONTENT  judgement-1 not decidable: changelog semantic content too thin")
    sys.exit(3)
hits = re.findall(r"(?im)^.*(?:sqlite|migrat|session store|session accessor|legacy state).*$", cl)
print(f"migration_hits={len(hits)}")
for h in hits[:25]:
    print("  " + h.strip()[:160])
print("VERDICT=" + ("CLEAN" if not hits else "DIRTY"))
sys.exit(0 if not hits else 2)
PYCHK
```

退出码：`0` = CLEAN（判据①连续计数 +1）/ `2` = DIRTY（计数归零）/ `3` = 不可判
（**不得计入任何一侧**，等内容填充后重跑）。

**门槛 `100` 的依据与诚实边界**：三个实测点——真 stable 的语义条目是 **506**（8.1）与 **1719**（7.1），
beta 骨架是 **17**；100 在两者之间有 5× 以上余量。只有 3 个数据点，故取**保守方向**：宁可多判一次
「不可判」再等 stable，也绝不接受假绿开窗。若未来某个真 stable 的语义条目低于 100 而内容确实完整，
按实测数据下调门槛并在此登记，不要为了让它通过而绕过门槛。

**修订（2026-09-06，第九次评估，兑现上一段预留的分支）**：9.1 / 9.2 两个真 stable 的语义条目分别为
**77 / 69**（叙述段改成合并叙事段落 + 行内 `(#PR)` 引用，贡献记录段退化为无标题裸 PR 行 1195 / 1247），
而它们的内容完整——9.1 叙述段行内引用 **924** 个唯一 PR，多于 8.1 的 802。原门槛把两个完整的 stable 判成
不可判 = **计量单位错了 ≠ 内容不够**（V37.9.288「搜索坏了 ≠ 没搜到」同族，这次坏的是尺子）；若不修，
新格式下判据 ① 永远无法推进。修订：协议块新增 `inline_pr_refs`（叙述段内唯一 `#PR` 引用数，与 bullet 粒度无关），
不可判条件改为 `semantic < 100 and inline_pr < 50`。六点实测（叙述条目 / 带描述 PR / 裸 PR / 语义量 / 行内引用）：
7.1 = 183 / 1536 / 0 / 1719 / 291，8.1 = 506 / 0 / 0 / 506 / 802，8.2 = 119 / 784 / 0 / 903 / 419，
**beta.1 = 17 / 0 / 1520 / 17 / 10（仍不可判）**，**9.1 = 77 / 0 / 1195 / 77 / 924（可判 → DIRTY 11）**，
**9.2 = 69 / 0 / 1247 / 69 / 143（可判 → DIRTY 4）**。门槛 50 的依据：骨架 10 vs 最小真 stable 143，取 50 使两侧
余量均 ≥ 2.9×；6 个数据点仍少，方向保守；历史判定零变化。完整表见第二十节 20.4。

**刻意不把这段做成仓库脚本**（日落法）：核对每 6–8 周一次、由 session 手动执行，一个自带门槛的可复制
命令块已足够；做成常驻脚本要付出新文件 + FILE_MAP + 部署 + 自身守卫的代价，而它退役不了任何东西。
守卫改为钉住本协议的两个要害（整份扫描 + 防空转门槛），防止未来有人把它简化回裸 grep。

**修订（2026-10-05，2026.9.8 追加读数——兑现「低于门槛而内容完整」预留分支的第二种形态）**：9.8 是一个 **35 PR 的 hotfix 规模 stable**
（changelog 自述「35 in-range PRs + 0 retained seed-only PRs」+「No intentional capability changes; this release is a focused reliability and
recovery hotfix」），协议六点读数 = 叙述 12 / 带描述 PR 0 / 裸 PR 35 / 语义量 12 / 行内引用 16 → 按现门槛 **rc=3 不可判**。但它既不是 beta 骨架
（内容已完整），也不是格式变更（尺子没坏），而是协议未预见的第三种形态：**完整但很小**。不能靠再降门槛解决——降到能容纳 12/16 就无法与 beta
骨架（17/10）区分。修订为显式分支：**changelog 自述 in-range PR < 100 且 retained seed-only = 0 且自述无 capability 变更 → 判为 hotfix 规模
stable，判据 ① 改按内容直判**：迁移关键词命中 → DIRTY，连续干净计数归零（本次命中 2：「tolerate transient SQLite contention」「refuse unsafe
Windows 2026.9.4 schema transitions」→ ❌）；**无命中 → 记 N/A_HOTFIX，不计入连续干净计数**（一个不含迁移 PR 的 hotfix 不能证明弧线收尾，
样本不够；误判方向仍取最贵的那侧保守）。协议代码块本身不改（守卫钉住的两个要害不动），本分支由执行者按 changelog 自述数字手工判定并在 20.4 表登记。
---

## 第二十节：第九次评估（2026-09-06，2026.8.2 / 9.1 / 9.2 三个 stable 触发判据跟踪）

> 触发：第八次评估（19.7）预设的跟踪点是「2026.9.1 stable 发布时核对判据 ①（走 19.8 协议）」。
> 自 09-01 起上游 5 天内发布 **三个 stable**：2026.8.2（09-01）、2026.9.1（09-03）、2026.9.2（09-05）。
> 按原则 #1「有新版本对比决策条件是否变化」，到期核对三条收敛判据。方法沿用「代码即事实」：
> `npm pack` 六个版本（7.1 / 8.1 / 8.2 / 9.1-beta.1 / 9.1 / 9.2）→ 19.8 协议逐版本核对 + PR 号集合对账 +
> engines 跨版本对比 + npm 元数据复测插件 peer floor。Tripwire 机械状态 0/6（dev 跑：时间 5/180 天，
> 版本差距 32/50 字典序粗略计数；精确 minor stable 见 20.2）。

### 20.1 一句话结论

**继续 hold。判据 ❌🔴✅：① 三个新 stable 逐一 DIRTY，连续干净计数仍为 0；② 由上次的 ✅ 退回——
6 天内 4 个 stable；③ 不变。** 本次两个新事实：(a) 上游 changelog **换了格式**，19.8 协议按旧格式标定的
内容门槛把两个内容完整的真 stable 判成「不可判」——按协议自带的重标定分支加了一个与格式无关的量（20.4），
修订后 9.1/9.2 可判且均 DIRTY；(b) **第四类风险（默认自主行为扩张）继续增长 3 项**——8.2 同 agent 会话默认
互见、9.2 跨 agent 会话访问默认开、9.2 Swarm 并发 sub-agent 默认开，已追加进 7.0 前置 C（7 → 10 项）。

### 20.2 上游现状（2026-09-06 实证）

- dist-tags：latest = **2026.9.2**（09-05）/ beta = 2026.9.1（指向已 stable 的 9.1，暂无 9.3 beta）/ extended-stable = 2026.6.34（08-04）。
- 发布序列：8.1（08-31）→ 8.2（09-01）→ 9.1（09-03）→ 9.2（09-05）。**6 天 4 个 stable**。
- **9.1 是真新工作，不是 8.x 的重切**：叙述段行内引用 924 个唯一 PR，与 8.1（802）/ 8.2（419）零重叠，其中 739 个
  编号高于 8.2 的最高引用（#134591）；9.2 的 143 个引用有 109 个高于 9.1 的最高引用。上游 PR 编号 08-31 → 09-05
  从 #133454 推进到 #139153（≈ 1,000/天）。
- 4.27 → 9.2 精确 **29 个 minor stable**（含 6.33/6.34 维护线；主线 27）；tripwire 字典序粗略计数 32/50。
- **4.27 仍未被 deprecate**（`npm view openclaw@2026.4.27 deprecated` 空）；发布于 2026-04-29，至今 130 天。
- engines.node：**9.1 与 9.2 均与 8.1 逐字相同** = `>=22.22.3 <23 || >=24.15.0 <25 || >=25.9.0`。

### 20.3 三条收敛判据逐一核对

| 判据 | 第八次（09-01）状态 | 第九次（09-06）实证 | 判定 |
|------|-------------------|-------------------|------|
| **① SQLite/session 弧线收敛**（连续 2 stable 无 session-store/SQLite 迁移 PR） | ❌ 8.1 新状态入 SQLite（shared credential store）+ session 历史迁移，计数 0 | **8.2（可判，语义量 903）→ DIRTY 36 命中**：「stop incomplete session migrations before claiming success」(#134025/#134228) / 「Migration safety: coordinate automatic agent-database maintenance… check migration readiness」(#133563/#133982) / PR #133627 streamline SQLite schema comparison / #133858 preserve valid jobs during SQLite migration / #133831 docs correct SQLite downgrade restore guidance / Legacy state validation。**9.1（修订协议可判，行内 924 PR）→ DIRTY 11 命中**，其中直接命中弧线：「Upgrade data safety: identical session event replays migrate cleanly, nested session writes keep their order, **schema-17 session repair is atomic**」(#134568/#131456/#134272…) / 「Shared credential migration: interrupted migrations recover, stranded credentials are restored…」(#134952/#135346…) / 「diagnostics… read-only work off the SQLite writer lifecycle」 / 「MCP lint finishes when SQLite is busy」 / 「Doctor converges: incomplete exec-approvals migrations fail loudly」；另「Sessions store and CLI selectors: strict transcript appends work without a storePath, configured transcript stores are honored」(#136201…) 不在协议正则内但同属 session store 演进。**9.2（可判，行内 143 PR）→ DIRTY 4 命中**：「Doctor database diagnostics: report the concrete SQLite error for a stable malformed database」(#139136) / Doctor 迁移 legacy multi-agent roster (#138837) / Telegram Doctor migration (#137860) / Plugin SDK context aliases「Migrate to」。**意图级读数**：9.2 只剩 1 条真 SQLite 命中（malformed DB 诊断）= 弧线信号在变弱；但协议是预注册的「任一命中即 DIRTY」，不因「命中变少」提前算干净——那正是 19.8 要防的 motivated reasoning。**弧线新事实**：session store 已入 SQLite 且到 **schema 17**（8.1 迁移 → 9.1 修原子性），第六次评估 M2 的「session store 未迁」已变成「已迁、在加固」，回滚单向门自此覆盖 sessions | ❌ **未满足**，计数 0（8.2/9.1/9.2 全 DIRTY） |
| **② 发版节奏 ≤1/周** | ✅ 7.1→8.1 间隔 49 天，4 周窗口 0.5/周 | 8.1（08-31）→ 8.2（09-01）→ 9.1（09-03）→ 9.2（09-05）：**1 周窗口 4 个 stable**；4 周窗口（08-09 → 09-06）= 4 = 1.0/周，恰在边界。且 8.2/9.1 各携 400/900+ 个 PR，不是补丁。**可能解释（假设，未证实）**：7.2 弃 beta → 8.1 滑到月末 → 积压冲刷；若成立，9.2 之后应重新拉开间隔。**决定性数据 = 下一个 stable 的发布间隔** | 🔴 **由 ✅ 退回未满足**（本周 4 个） |
| **③ Mac Mini node 落在接受区间** | ✅ node 26.5.0 ∈ `>=25.9.0` | 9.1/9.2 engines 与 8.1 逐字相同，未再收紧 | ✅ **满足**（开窗时按当时 stable 重核，7.0 前置 A） |

### 20.4 changelog 格式变更与 19.8 协议重标定（本次方法学收获）

19.8 原协议按「叙述条目 + 带描述 PR 条目」计内容量，门槛 100。它按 7.1 / 8.1 / beta.1 三点标定，
其中「叙述条目」隐含假设是**一 PR 一条**。9.1/9.2 把格式换成「合并叙事段落 + 行内 (#PR) 引用」，
贡献记录段退化为无标题裸 PR 行：

| 版本 | 叙述条目 | 带描述 PR | 裸 PR | 协议语义量 | 叙述段行内唯一 PR 引用 | 原协议 | 修订后 |
|------|---------|----------|-------|-----------|---------------------|--------|--------|
| 2026.7.1 | 183 | 1536 | 0 | 1719 | 291 | 可判 | 可判 → ❌ DIRTY(28) |
| 2026.8.1 | 506 | 0 | 0 | 506 | 802 | 可判 | 可判 → ❌ DIRTY(24) |
| 2026.8.2 | 119 | 784 | 0 | 903 | 419 | 可判 | 可判 → ❌ DIRTY(36) |
| 2026.9.1-beta.1 | 17 | 0 | 1520 | 17 | **10** | 不可判 | 不可判（骨架，两量皆低） |
| 2026.9.1 | 77 | 0 | 1195 | **77** | **924** | ⚠️ 不可判 | 可判 → ❌ DIRTY(11) |
| 2026.9.2 | 69 | 0 | 1247 | **69** | **143** | ⚠️ 不可判 | 可判 → ❌ DIRTY(4) |
| **2026.9.3**（第十次评估追加） | 203 | 0 | 1843 | 203 | 859 | 可判 | 可判 → ❌ DIRTY(16) |
| **2026.9.4**（第十一次评估追加） | 59 | 0 | 1174 | **59** | **331** | ⚠️ 不可判 | 可判（仅行内引用过门槛）→ ❌ DIRTY(9) |
| **2026.9.5**（第十二次评估追加） | 54 | 0 | 4245 | **54** | **217** | ⚠️ 不可判 | 可判（仅行内引用过门槛）→ ❌ DIRTY(2) |
| **2026.9.6**（第十三次评估追加） | **0** | 0 | 2674 | **0** | **651** | ⚠️ 不可判 | 可判（仅行内引用过门槛；叙述 bullet 形态再换）→ ❌ DIRTY(7) |
| **2026.9.7**（第十四次评估追加） | **9** | 0 | 2923 | **9** | **1675** | ⚠️ 不可判 | 可判（仅行内引用过门槛；`- **` 只在弃用段出现）→ ❌ DIRTY(20) |
| **2026.9.8**（2026-10-05 追加读数） | **12** | 0 | 35 | **12** | **16** | ⚠️ 不可判 | hotfix 规模 stable（自述 35 in-range + 0 seed-only + 无 capability 变更）→ 19.8 本日修订分支内容直判 → ❌ DIRTY(2) |
| **2026.9.9**（2026-10-12 追加读数） | **10** | 0 | 14 | **10** | **15** | ⚠️ 不可判 | hotfix 规模（自述 14 in-range + 0 seed-only；另自述启用 Codex GPT-6.1 Sol，分支适用有边际）→ 内容直判 → ❌ DIRTY(1)；分支不适用则 rc=3 不计入，计数同样不 +1 |
| **2026.10.1**（2026-10-12 追加读数） | **32** | 0 | 396 | **32** | **225** | ⚠️ 不可判 | 可判（仅行内引用过门槛）→ ❌ DIRTY(28) |
| **2026.10.2**（2026-10-12 追加读数） | **6** | 0 | 85 | **6** | **82** | ⚠️ 不可判 | 可判（仅行内引用过门槛）→ ❌ DIRTY(1) |
| **2026.10.3**（第十五次评估追加） | **0** | 0 | 79 | **0** | **72** | ⚠️ 不可判 | 可判（仅行内引用过门槛）→ ❌ DIRTY(4) |
| **2026.10.4**（第十五次评估追加） | **0** | 0 | 61 | **0** | **47** | ⚠️ 不可判 | 修订后仍不可判；hotfix 规模（自述 61 in-range + 0 seed-only + 无新功能与配置变更，三条件全满足）→ 内容直判 → ❌ DIRTY(1) |
| **2026.10.5**（第十五次评估追加） | **206** | 0 | 1985 | **206** | **1222** | 可判 | 可判 → ❌ DIRTY(21) |
| **2026.10.6**（第十六次评估追加） | **21** | 0 | 293 | **21** | **73** | ⚠️ 不可判 | 可判（仅行内引用过门槛；自述 293 in-range + 0 seed-only，hotfix 分支不适用）→ ❌ DIRTY(4) |
| **2026.10.7**（第十六次评估追加） | **13** | 1 | 69 | **14** | **62** | ⚠️ 不可判 | 可判（仅行内引用过门槛；自述 49 in-range + 21 retained seed-only → hotfix 分支三条件之一不满足，且无需该分支）→ ❌ DIRTY(1) |
| **2026.10.8**（2026-11-02 追加读数） | **28** | 0 | 162 | **28** | **167** | ⚠️ 不可判 | 可判（仅行内引用过门槛；自述 162 in-range + 0 seed-only，hotfix 分支不适用）→ ❌ DIRTY(2) |
| **2026.10.9**（2026-11-02 追加读数） | **0** | 0 | 48 | **0** | **33** | ⚠️ 不可判 | 修订后仍不可判（叙述段为无粗体 `- ` 形态，与 9.6 同，读数归 0；按 bullet 实数 18 也低于门槛）；hotfix 规模（自述 48 in-range + 0 seed-only + 自述「maintenance release」；Highlights 含 `tools.fs.workspaceOnly` 作用面扩展不在我方面上，分支适用有边际）→ 内容直判 → ❌ DIRTY(2)；分支不适用则 rc=3 不计入，计数同样不 +1 |
| **2026.10.10**（2026-11-09 追加读数） | **0** | 0 | 3019 | **0** | **319** | ⚠️ 不可判 | 可判（仅行内引用过门槛；叙述段无粗体 bullet 47 条读数归 0；自述 3,018 in-range + 1 seed-only，hotfix 分支不适用）→ ❌ DIRTY(3) |
| **2026.11.1**（2026-11-09 追加读数） | **0** | 0 | 78 | **0** | **154** | ⚠️ 不可判 | 可判（仅行内引用过门槛；自述 78 in-range + 0 seed-only 但带 Changes 新能力段，hotfix 分支「无 capability 变更」不满足且无需该分支）→ ❌ DIRTY(4) |
| **2026.11.2**（2026-11-09 追加读数） | **21** | 42 | 73 | **63** | **114** | ⚠️ 不可判 | 可判（两量皆过门槛；42 条 described_pr 实为「Authored by」归属行，真实叙述 21；自述 115 in-range + 0 seed-only，hotfix 分支不适用）→ **✅ CLEAN(0)**，连续干净计数 0 → 1 |
| **2026.11.3**（2026-11-11 追加读数） | **20** | 10 | 24 | **30** | **34** | ⚠️ 不可判 | 修订后仍不可判（两量皆低于门槛；10 条 described_pr 全是「Authored by」/「Related」归属行，真实叙述 20）；hotfix 规模（自述 34 in-range + 0 seed-only + Changes 段「No new configuration options or features」，三条件全满足）→ 内容直判 0 命中 → **N/A_HOTFIX，不计入任一侧**，连续干净计数仍 1/2 |
| **2026.11.4**（第十七次评估追加） | **71** | 22 | 77 | **93** | **122** | ⚠️ 不可判 | 可判（仅行内引用过门槛；自述 99 in-range + 0 seed-only 但带 Changes 新能力段，hotfix 分支不适用）→ ❌ DIRTY(2)，连续干净计数由 1 归零 |
| **2026.11.5**（第十七次评估追加） | **47** | 56 | 295 | **103** | **136** | 可判 | 可判（两量皆过门槛；自述 351 in-range + 0 seed-only）→ ❌ DIRTY(3) |
| **2026.11.6**（2026-11-20 机械读数） | **17** | 52 | 137 | **69** | **33** | ⚠️ 不可判 | 修订后仍不可判（两量皆低于门槛；52 条 described_pr 全是「Authored by」归属行，真实叙述 17）；自述 189 in-range + 0 seed-only → hotfix 分支不适用 → **rc=3，不计入任一侧**，连续干净计数仍 0/2（整份迁移关键词 0 命中，但不可判优先，不记 CLEAN） |
| **2026.11.7**（2026-11-27 机械读数） | **39** | 93 | 297 | **132** | **125** | 可判 | 可判（两量皆过门槛；93 条 described_pr 全是「Authored by」归属行，真实叙述 39；自述 390 in-range + 0 seed-only）→ ❌ DIRTY(2) |
| **2026.11.8**（2026-11-27 机械读数） | **103** | 33 | 195 | **136** | **305** | 可判 | 可判（两量皆过门槛；叙述 103 条里 40 条是新增「Upcoming deprecations」清单行，真实叙述 63；自述 228 in-range + 0 seed-only）→ ❌ DIRTY(41)：清单外 1 条、清单内 40 条 |
| **2026.11.9**（2026-11-27 机械读数） | **50** | 3 | 12 | **53** | **13** | ⚠️ 不可判 | 修订后仍不可判（两量皆低于门槛；叙述 50 条里 40 条是弃用期限清单行）；hotfix 规模（自述 15 in-range + 0 seed-only + Changes 段只有一句「maintenance release」，三条件全满足）→ 内容直判 40 命中、全部在弃用期限清单内 → DIRTY；不走该分支则 **rc=3，不计入任一侧**；两种记法连续干净计数都是 0/2 |
| **2026.11.10**（2026-11-27 机械读数） | **57** | 1795 | 5013 | **1852** | **233** | 可判 | 可判（两量皆过门槛；1795 条 described_pr 全是「Authored by」归属行，真实叙述 57；自述 6,808 in-range + 0 seed-only）→ ❌ DIRTY(46)：清单外 5 条、清单内 41 条 |
| **2026.11.11**（2026-12-04 机械读数） | **8** | 0 | 7 | **8** | **8** | ⚠️ 不可判 | 修订后仍不可判（两量皆低于门槛）；hotfix 规模（自述 7 in-range + 0 seed-only + Changes 段只有一句「maintenance release」，三条件全满足）→ 内容直判 41 命中 → ❌ DIRTY，41 条全部在弃用期限清单里、清单外 0 条；不走该分支则 rc=3 不计入任一侧，两种记法计数都不加一 |
| **2026.11.12**（2026-12-04 机械读数） | **38** | 8 | 85 | **46** | **134** | ⚠️ 不可判 | 可判（仅行内引用过门槛；自述 93 in-range + 0 seed-only）→ ❌ DIRTY(44)：44 条全部在弃用期限清单里，清单外 0 条——第一个只因清单读成 DIRTY 的可判版本 |
| **2026.11.13**（2026-12-04 机械读数） | **75** | 29 | 540 | **104** | **363** | 可判 | 可判（两量皆过门槛；自述 569 in-range + 0 seed-only）→ ❌ DIRTY(45)：清单外 2 条、清单内 43 条 |
| **2026.12.1**（2026-12-04 机械读数） | **14** | 21 | 816 | **35** | **32** | ⚠️ 不可判 | 修订后仍不可判（两量皆低于门槛）；自述 837 in-range + 0 seed-only → hotfix 分支不适用 → **rc=3，不计入任一侧**；整份迁移关键词 0 命中，但不可判优先，不记 CLEAN；本版起没有弃用期限清单小节 |
| **2026.12.2**（2026-12-04 机械读数） | **12** | 2 | 35 | **14** | **33** | ⚠️ 不可判 | 修订后仍不可判（两量皆低于门槛）；自述 37 in-range + 0 seed-only，但 Changes 段有一条界面改动，hotfix 分支是否适用有边际：适用则内容直判 1 命中 → ❌ DIRTY，不适用则 rc=3 不计入任一侧，两种记法计数都不加一 |

9.1 的叙述段行内引用 924 个唯一 PR，**多于 8.1 的 802**——内容完整，只是粒度从 bullet 变成段落。原协议对它判
「不可判」是**计量单位错了 ≠ 内容不够**：与 V37.9.288「搜索坏了 ≠ 没搜到」同族，只是这次坏的是尺子。若不重标定，
新格式下的每个 stable 都会被判不可判 → 判据 ① 永远无法推进 = 协议死锁（一种反向的假信号：「不可判 ≠ 不干净」
同样是误读）。19.8 写下时就预留了这条分支：「真 stable 低于门槛而内容完整 → 按实测数据下调门槛并登记」。
**修订**（协议块已就地更新，19.8）：增加 `inline_pr_refs` = 叙述段内唯一 `#PR` 引用数（与 bullet 粒度无关），
不可判条件改为 `semantic < 100 and inline_pr < 50`。六点实测下所有真 stable 可判、beta 骨架仍不可判、
历史判定零变化。门槛 50 的依据：骨架 10 vs 最小真 stable 143，取 50 使两侧余量均 ≥ 2.9×；6 个数据点仍少，
方向保守。

### 20.5 第四类风险续增 + 持有成本复测 + 收益侧新增

**默认自主行为扩张（19.4 家族）新增 3 项**，已落成 7.0 前置 C 第 8–10 项：

| 版本 · 默认变更 | 机制 | 对应我方血案 / 约束 |
|---|---|---|
| **8.2 Session visibility default**（#133469，Related #133456）：同 agent 的非沙箱会话默认互见，**含 retained cron sessions** | 跨会话上下文暴露面扩大 | 🔴 `pa_alert_contamination_case.md` 家族——我方 openclaw cron 会话与 PA main 会话默认互见；收窄开关 `tools.sessions.visibility: tree \| self` |
| **9.2 Cross-agent session access**（#136755）：session tools 默认 all-session visibility + 普通 agent-to-agent 访问默认开 | 跨 agent（main / ops / research）会话默认互访 | 同上，且放大 unfinished [9]「WhatsApp 入站被路由到 research agent」的边界问题；收窄开关 `tools.sessions.visibility: agent \| self` |
| **9.2 Swarm enabled by default**（#136514/#138056，Related #136472）：并发 sub-agent 编排默认开（显式 opt-out 保留） | 并发 LLM 消费经我方 proxy→adapter 链 | 🔴 `dream_quota_blast_radius_case.md` 家族（并发调用 × 后端故障 → 配额/成本放大）+ 与 19.4 的 CPU-scaled concurrency（#114047）叠加，冲击 12 工具 / 200KB / 单 adapter 假设；我方 sessions_spawn 子 agent 委派 V35 起 deferred |

**持有成本复测（19.7 跟踪项 3）**：weixin 插件 2.4.8（09-01）peer `>=2026.5.12` 不变；4.27 可用上限仍 2.4.4（05-22）。
落后 **3 个已发布版本**（2.4.5 / 2.4.6 / 2.4.8——**更正第八次的「4 版」：2.4.7 从未发布**）/ **76 天**（自 2.4.5 于 06-22）。
官方 channel 插件锁步再证：`@openclaw/whatsapp@2026.9.2` peer `>=2026.9.2`。**Plugin SDK 退役进入实施**：8.2 列出
5 条 import 路径的移除目标为 2026-09-01，9.2 再宣布 context aliases 自 09-08 起可移除——第三方插件（weixin）对
未来目标版本的兼容性风险上升，7.0 前置 B 的权重随之上升。

**收益侧新增（诚实登记，不改变结论）**：
- **`openclaw update` 失败自动回滚 npm candidate + 保留配置与 secret refs**（9.1，#135462/#134490/#134865…）：**升级失败态**有了自动回滚；升级**成功后**再回滚仍是单向门（M2 性质不变）。
- **启动韧性**（9.1，#132186/#135773/#134704…）：malformed legacy cron rows 隔离而非阻塞启动；migration warnings 降级运行而非拒启。
- **`cron.skipMissedJobs`**（9.1，#135071）：启动时跳过错过的周期任务——与 V37.8.13 Gateway 宕 9h 后的 missed-job 语义直接相关；**`channels.<id>.enabled: false` 不再加载该 channel 插件**（9.1，#136211）——与我方 WhatsApp 408 期间禁用通道的做法同源。
- **Fallback and retries**（9.1，#134980/#134219/#134281/#135844）：Gateway 侧 model fallback 不再在 session 持 turn claim 时轮询全部 provider；瞬态 LLM 重试单一 failover owner——位于我方 adapter 链之上的一层。
- **Secrets**（9.1，#134940）：`config.get` 不再返回未脱敏的 pre-migration 快照。**WhatsApp**（9.1，#127959）：quote cache miss 时改发无引用回复，气泡不再空白。
- **9.2**：settings 免重启生效（#138112/#137790/#137412…）/ 回复在 Gateway 重启后恢复（#138071/#137606…）/ **备份拒收损坏归档头**（#137718，与我方 V37.9.314(h) verify_archive 同源关切）/ 自动更新保留 active settings 与 default-agent ownership（#138837）。
- 模型面：9.1 加 Anthropic Fable 5.1 元数据、9.2 加 GPT-6 Astra——对我方无直接影响（模型接入走 adapter 不走 Gateway）。
- **诚实边界**：以上仍不抵 ① 未满足 + ② 退回 + 3 项新默认行为；且 20.4 显示上游正在**加速**而非收敛。

### 20.6 结论与建议：**继续 hold（判据 ❌🔴✅）**

- **方案 A（推荐，不变）**：hold 4.27。与第八次相比卡点从一条变回两条（① + ②），且 ① 的证据链在 8.2/9.1
  两个大版本里都很密（session 迁移安全、schema-17 session repair、shared credential migration）。
- **下次跟踪点**：
  1. **下一个 stable（9.3 或 10.1）发布时**：(a) 走 19.8 **修订后**协议核对 ①（新格式已可判）；(b) 记发布间隔判 ②——
     若与 9.2 间隔 ≥ 14 天，「积压冲刷」假设成立，② 回 ✅；若 < 7 天，② 持续未满足，节奏回到第六次评估时的状态。
  2. **19.5 持有成本**每次复测（weixin 落后版本数 / 天数；本次 3 版 / 76 天）。
  3. **判据 ③** 仅在真正开窗时按当时 stable 的 `engines.node` 重核（7.0 前置 A）。
  4. 20.5 的 3 项默认行为已入 7.0 前置 C；未来 stable 若再加默认自主行为，继续追加（评估节 → SOP 的跨节契约有守卫）。
- **方案 B（中间版本）**：仍不可取（19.5 锁步结论未变，且 9.x 已把 Plugin SDK 退役落地——停在中间版本会同时锁死 core、
  两个 channel 插件与第三方 weixin 插件的可用区间）。
- **方案 C（若用户决定现升）**：在 7.0 三项前置之上，前置 C 现为 10 项，须在首次启动前逐项关闭或显式接受。

**LAST_EVAL_DATE 更新至 2026-09-06**（第九次评估完成，重置时间 tripwire）。下次触发 = 任一 tripwire 跳红，
或下一个 stable 发布时的判据 ①/② 跟踪（① 走 19.8 修订后协议）。

---

## 第二十一节：第十次评估（2026-09-09，2026.9.3 stable 触发判据跟踪——第九次评估 20.6 预设的「下一个 stable」到期）

> 触发：第九次评估（20.6）预设的跟踪点是「下一个 stable（9.3 或 10.1）发布时：走 19.8 修订后协议核对 ①，
> 并以其与 9.2 的发布间隔定性 ②」。上游于 **2026-09-08 发布 2026.9.3**，与 9.2（09-05）间隔 **3 天** → 到期。
> 方法沿用「代码即事实」：`npm pack` 9.2 / 9.3 → 19.8 修订后协议 + PR 号集合对账 + engines 跨版本对比 +
> npm 元数据复测插件 peer floor。Tripwire 机械状态 0/6（dev 跑：时间 3/180 天，版本差距 33/50 字典序粗略计数；
> 精确 minor stable 见 21.2；[3/6][4/6] 在 dev 因 GitHub API 不可达为 NA，周一 09:10 Mac Mini cron 为 ✅）。

### 21.1 一句话结论

**继续 hold。判据 ❌🔴✅ 与第九次相同，且三条各自都有新证据：① 9.3 可判 → DIRTY 16，连续干净计数仍为 0；
② 9.2→9.3 间隔 3 天，落在 20.6 预注册的「< 7 天 = 持续未满足」分支，「积压冲刷」假设被证伪；③ 9.3 把
`engines.node` 收紧为 `>=24.16.0 <25 || >=26.1.0`（退出 Node 22 / 25 全部与 24.0–24.15 / 26.0），理由是
「防止 SQLite 文本截断」——Mac Mini node 26.5.0 仍在区间，但这是 Node↔SQLite 耦合第二次收紧（第一次 = 7.1 的 WAL 黑名单）。**
第四类风险再增 2 项默认自主行为（递归子会话默认开 + 更新失败自动用推理修复），已追加进 7.0 前置 C（10 → 12 项）。

### 21.2 上游现状（2026-09-09 实证）

- dist-tags：latest = **2026.9.3**（09-08 13:06Z）/ beta = 2026.9.1（未动）/ extended-stable = 2026.6.34（08-04）。
- 发布序列：8.1（08-31）→ 8.2（09-01）→ 9.1（09-03）→ 9.2（09-05）→ **9.3（09-08）**。**9 天 5 个 stable**。
- **9.3 是真新工作，不是 9.2 的重切**：叙述段行内引用 **859** 个唯一 PR，与 9.2 的 143 个**零重叠**，其中 634 个编号高于
  9.2 的最高引用（#139136）；最高引用推进到 #141654。上游 PR 编号 09-05 → 09-08 推进 ≈ 2,500，≈ 830/天。
- 4.27 → 9.3 精确 **30 个 minor stable**（含 6.33/6.34 维护线；主线 28）；tripwire 字典序粗略计数 33/50。
- **4.27 仍未被 deprecate**（`npm view openclaw@2026.4.27 deprecated` 空）；发布于 2026-04-29，至今 133 天。
- engines.node：**9.3 = `>=24.16.0 <25 || >=26.1.0`**（8.1/8.2/9.1/9.2 均为 `>=22.22.3 <23 || >=24.15.0 <25 || >=25.9.0`，9.3 首次变更）。

### 21.3 三条收敛判据逐一核对

| 判据 | 第九次（09-06）状态 | 第十次（09-09）实证 | 判定 |
|------|-------------------|-------------------|------|
| **① SQLite/session 弧线收敛**（连续 2 stable 无 session-store/SQLite 迁移 PR） | ❌ 8.2/9.1/9.2 逐一 DIRTY，计数 0 | **9.3（修订协议可判：语义量 203 / 行内 859）→ DIRTY 16 命中**：「Breaking — Node runtime … Upgrade Node before OpenClaw to prevent **SQLite text truncation**」(#140672) / 「Upgrade continuity: support 2026.9.2-driven shared-state-only upgrades by **deferring publication of the new schema version**」/ 「Portable state: open agent state on **SQLite builds without extension support**」(#139415/#139487) / 「Gateway maintenance and restart: stop restart loops when **migration** or required maintenance blocks startup」/ 「Setup recovery: **migrate legacy workspace setup**」/ 「Long conversations: release prepared **SQLite** statements with their database」/ 「Memory search: cancellable batched scan when **SQLite extensions are unavailable**」/ 「Safer updates: support eligible 2026.9.2 **migrations**」(#138839/#141109…)。弧线在 9.3 从「schema 加固」延伸到「运行时本身必须换代才能保住 SQLite 数据完整性」 | ❌ **未满足**（计数仍 0） |
| **② 发版节奏 ≤1/周** | 🔴 6 天 4 个 stable，「积压冲刷」假设待下一间隔定性 | 9.2（09-05）→ 9.3（09-08）**间隔 3 天**，且 9.3 携 859 个新 PR 不是补丁。20.6 预注册分支：「< 7 天 → 持续未满足，节奏回到第六次评估时的状态」——命中。4 周窗口（08-12 → 09-09）= 5 个 stable = **1.25/周**。**「7.2 弃 beta → 8.1 滑月末 → 积压冲刷」假设证伪**：冲刷后仍 3 天一版 | 🔴 **持续未满足** |
| **③ Mac Mini node 落在接受区间** | ✅ 26.5.0 ∈ `>=25.9.0` | 9.3 engines 收紧为 `>=24.16.0 <25 \|\| >=26.1.0`：**Node 22.x / 25.x 全部退出**，24.x 须 ≥24.16、26.x 须 ≥26.1。26.5.0 ∈ `>=26.1.0` 仍满足。**语义变化**：第七次评估记录的「区间黑名单」是为 WAL 损坏；本次是为「SQLite 文本截断」再收一次——Node 版本与 Gateway 版本的耦合由 SQLite 状态层驱动，已是第二次。若未来 Mac Mini 升 Node 到 27.x，需先核 engines 是否接受 | ✅ **满足**（开窗时按当时 stable 重核，7.0 前置 A 已同步 9.3 区间） |

### 21.4 判据 ① 协议七点实测 + 第四类风险续增 + 持有成本复测 + 收益侧

**19.8 修订后协议对 9.3 的读数**（补进 20.4 六点表作第七点）：

| 版本 | 叙述条目 | 带描述 PR | 裸 PR | 协议语义量 | 叙述段行内唯一 PR 引用 | 判定 |
|------|---------|----------|-------|-----------|---------------------|------|
| **2026.9.3** | 203 | 0 | 1843 | **203** | **859** | 可判（两量皆过门槛）→ ❌ DIRTY(16) |

9.3 changelog 回到「叙述条目 ≥ 100」一侧（203），说明 9.1/9.2 的 77/69 并非新常态而是两次较薄的 stable；
修订后协议在两种粒度下都可判，门槛不动。**9.3 的 changelog 文件只含 9.3 自身一节**（2073 行，无历史段），与 9.2 同形。

**默认自主行为扩张（19.4 家族）新增 2 项**，已落成 7.0 前置 C 第 11–12 项：

| 版本 · 默认变更 | 机制 | 对应我方血案 / 约束 |
|---|---|---|
| **9.3 Recursive delegation**（#138059）：bounded 递归子会话生成**默认开**（保留 depth / concurrency 上限与沙箱限制） | 子 agent 可再生子 agent，并发 LLM 消费树状放大 | 🔴 `dream_quota_blast_radius_case.md` 家族，与 9.2 Swarm（#136514）+ 19.4 CPU-scaled concurrency（#114047）三层叠加；我方 sessions_spawn 委派 V35 起 deferred，12 工具 / 200KB / 单 adapter 链假设未按树状并发核过 |
| **9.3 Bounded update repair**（#139495）：候选验证失败时**用已配置的推理**在一次性 rehearsal 状态里自动进入修复阶段（独立验证通过才激活；需改配置的项报给操作者） | `openclaw update` 路径上无人值守的 LLM 调用（经我方 adapter → provider 计费） | 🔴 同 `dream_quota_blast_radius_case` 成本放大面；且升级时段正是 provider 链最可能不稳的时段（V37.9.220 reasoning-primary 事故同型） |

另有两项默认面变更**登记但不入前置 C**（非自主 LLM 行为）：CLI agents 默认出现在新会话模型选择器（#139459，`gateway.cliAgents.enabled: false` 可关）；
Gateway secret 设置默认生成本地 token（#141511/#141514）。

**持有成本复测（19.7 跟踪项 3）**：weixin 插件最新已发布 2.4.8（09-01）+ 2.4.9-beta.0，peer `>=2026.5.12` 不变；4.27 可用上限仍 2.4.4。
落后 **3 个已发布版本 / 79 天**（自 2.4.5 于 06-22）。官方 channel 插件锁步再证：`@openclaw/whatsapp@2026.9.3` peer `>=2026.9.3`。
**Plugin SDK 继续拆**：9.3 一版携 **4 条 Breaking SDK 变更**（execution-policy / approval / SDK aliases / 目录与搜索结果回调）+ context aliases 移除窗口
**2026-09-08 已到**（本版仍导出，下版即可移除）——第三方 weixin 插件对未来目标版本的兼容风险再升，7.0 前置 B 权重继续上升。

**收益侧新增（诚实登记，不改变结论）**：
- **Safer updates**（#138839/#141109/#141175/#141562）：core 与插件变更先在隔离 candidate 状态 rehearse 再激活；abandoned update 记录可恢复且不停健康 Gateway——与 9.1 的失败态回滚（#135462）合起来，**升级失败面**的保护已比较完整；升级**成功后**回滚仍是单向门（M2 性质不变）。
- **Gateway maintenance and restart**：普通失败重启前台可恢复，迁移/维护阻塞时**停止 restart loop**（与我方 launchd KeepAlive 单一管理者语义相容，V37.9.13）。
- **Memory search**：可选 embedding 起不来时保留关键词检索（与我方 search_kb 混合检索 V30.5 / V37.9.288「检索坏了 ≠ 没搜到」同源关切）。
- **Runtime diagnostics**：数据库写入失败原因与阶段（integrity / index-validation）有界脱敏上报；**Prometheus runtime identity**（#139280）可核验部署所服务的构建——对我方 V37.9.325「快照抓错日志路径」类问题是上游侧的可观测补强。
- 模型面：无与我方直接相关变更（模型接入走 adapter）。
- **诚实边界**：以上仍不抵 ① 连续第四个 DIRTY + ② 冲刷假设证伪 + ③ 耦合二次收紧 + 2 项新默认自主行为；上游发布密度 9 天 5 版仍在加速。

### 21.5 结论与建议：**继续 hold（判据 ❌🔴✅）**

- **方案 A（推荐，不变）**：hold 4.27。与第九次相比结论未变但证据更硬：② 的「积压冲刷」假设是上次唯一给节奏留的乐观口子，本次被 3 天间隔关掉；③ 首次在 8.x/9.x 线内变动，方向是收紧。
- **下次跟踪点**：
  1. **下一个 stable 发布时**：(a) 走 19.8 **修订后**协议核对 ①（9.3 已证两种 changelog 粒度均可判）；(b) 记与 9.3（09-08）的间隔判 ②——本次不再预设「冲刷」类解释，只看数字：≥ 14 天 → ✅，< 7 天 → 🔴，之间 → 🟡 待再一个点。
  2. **判据 ③** 每次 stable 复核 `engines.node` 是否再变（9.3 已证「不变」不可假设）；Mac Mini 若升 Node 先核当时 stable 区间。
  3. **19.5 持有成本**每次复测（本次 3 版 / 79 天；weixin 2.4.9 若转 stable 且抬 peer floor，记录）。
  4. 21.4 的 2 项默认行为已入 7.0 前置 C（现 12 项）；context aliases 若在下版真移除，前置 B 加一条「weixin 插件是否已迁移 `MsgContext.Channel*` 路径」的核对。
- **方案 B（中间版本）**：仍不可取（锁步未变；9.3 的 4 条 Breaking SDK 变更让「停在 9.2」也要承担插件 SDK 的分叉）。
- **方案 C（若用户决定现升）**：在 7.0 三项前置之上，前置 A 用 9.3 区间、前置 C 现为 12 项，须在首次启动前逐项关闭或显式接受。

**LAST_EVAL_DATE 更新至 2026-09-09**（第十次评估完成，重置时间 tripwire）。下次触发 = 任一 tripwire 跳红，
或下一个 stable 发布时的判据 ①/②/③ 跟踪（① 走 19.8 修订后协议）。

---

## 第二十二节：第十一次评估（2026-09-13，2026.9.4 stable 触发判据跟踪——第十次评估 21.5 预设的「下一个 stable」到期）

> 触发：第十次评估（21.5）预设的跟踪点是「下一个 stable 发布时：走 19.8 修订后协议核对 ①，记与 9.3（09-08）的
> 间隔判 ②（≥14 天 → ✅ / <7 天 → 🔴 / 之间 → 🟡），并复核 `engines.node` ③」。上游于 **2026-09-11 02:44Z 发布
> 2026.9.4**，与 9.3（09-08 13:06Z）间隔 **2 天 13.6 小时（日历 3 天）** → 到期，周日开工按原则 #1 触发。
> 方法沿用「代码即事实」：`npm pack` 9.2 / 9.3 / 9.4 → 19.8 修订后协议 + PR 号集合对账 + engines 跨版本对比 +
> **dist 源码核实两项候选默认行为的门控条件** + npm 元数据复测插件 peer floor。Tripwire 机械状态 0/6（dev 跑：时间
> 4/180 天，版本差距 35/50 stable tag 计数含 -N patch；精确 minor stable 见 22.2；[3/6][4/6] 在 dev 因 GitHub API
> 不可达为 NA，周一 09:10 Mac Mini cron 为 ✅）。

### 22.1 一句话结论

**继续 hold。判据 ❌🔴✅ 与第十次相同，但两条的性质变了：① 9.4 可判 → DIRTY 9，连续干净计数仍为 0，且上游在 9.4
的 changelog 里**自己写下了单向门**（「Changed database schemas … block automatic rollback … Use a verified backup
before migration-bearing upgrades」）= 第六次评估 17.4 的判断被上游文档追认；② 9.3→9.4 间隔再次 3 天——连续两个
3 天间隔，节奏从「冲刷」变成「稳态」，据此本节预注册一条**评估节奏的日落规则**（22.5）；③ 9.4 的 `engines.node`
与 9.3 逐字相同，26.5.0 仍在区间。** 第四类风险本次**零新增**（两项候选经 dist 源码核实均为门控/opt-in），
前置 C 保持 12 项；第 12 项（更新自动推理修复 #139495）被 9.4 部分缓解，原位加注不撤项。

### 22.2 上游现状（2026-09-13 实证）

- dist-tags：latest = **2026.9.4**（09-11 02:44Z）/ **beta = 2026.9.4**（beta 指针与 latest 重合，前方无预发布可预读）/
  extended-stable = **2026.6.35**（09-10，6.34 → 6.35，维护线仍在发版）。
- 发布序列：8.1（08-31）→ 8.2（09-01）→ 9.1（09-03）→ 9.2（09-05）→ 9.3（09-08）→ **9.4（09-11）**。**12 天 6 个 stable**；
  4 周窗口（08-16 → 09-13）6 个 = **1.5/周**（第十次为 1.25/周）。
- **9.4 是真新工作，不是 9.3 的重切**：叙述段行内引用 **331** 个唯一 PR，与 9.3 的 859 个**零重叠**，其中 251 个编号高于
  9.3 的最高引用（#141654）；最高引用推进到 #144402。全文 PR 引用 9.4 = 1391 / 9.3 = 2321，交集仅 10（Related 交叉引用）。
- 4.27 → 9.4 精确 **32 个 minor stable**（含 6.33/6.34/6.35 维护线；主线 29）；tripwire 版本差距计数 35/50。
- **4.27 仍未被 deprecate**（`npm view openclaw@2026.4.27 deprecated` 空）；发布于 2026-04-29，至今 137 天。
- engines.node：**9.4 = `>=24.16.0 <25 || >=26.1.0`，与 9.3 逐字相同**（9.3 首次收紧后本版未再动）。

### 22.3 三条收敛判据逐一核对

| 判据 | 第十次（09-09）状态 | 第十一次（09-13）实证 | 判定 |
|------|-------------------|-------------------|------|
| **① SQLite/session 弧线收敛**（连续 2 stable 无 session-store/SQLite 迁移 PR） | ❌ 9.3 DIRTY 16，计数 0 | **9.4（修订协议可判：语义量 59 / 行内 331，仅靠行内引用过门槛）→ DIRTY 9 命中**：「Rollback and recovery: … **Changed database schemas, incompatible new databases** … block automatic rollback; … Use a verified backup before **migration-bearing upgrades**」(#140339) / 「Recover from compatible failed updates: … **database migrations still require a verified pre-update backup**」(#140339) / 「Migration recovery: … explain hard-linked **session migration** refusals … Retain legacy Codex assistant messages during **session SQLite import**」(#143202/#143141/#143195…) / 「Doctor and authentication: keep saved authentication profiles aligned during **migration**」(#142839…) / 「Workspace and backup safety: tolerate a disappearing live **SQLite sidecar** after its database is snapshotted」(#143899) / 「Runtime and state diagnostics: preserve the selected Bun **SQLite** library in managed services … **Schema-drift** failures name the repair path」(#143464…) / 「Plugin updates: avoid false Memory Core **migration** refusals」(#143190)；另 2 条命中为 Plugin SDK 迁移措辞（#143238/#142708，非状态层）。弧线形态在 9.4 从「加新状态入 SQLite」转为「迁移失败恢复 + 回滚边界」——**上游把 M2 单向门写成了正式文档**：schema 变更的升级不支持自动回滚，只认升级前的 verified backup | ❌ **未满足**（计数仍 0，连续第五个 DIRTY） |
| **② 发版节奏 ≤1/周** | 🔴 9.2→9.3 间隔 3 天，「积压冲刷」假设证伪 | 9.3（09-08）→ 9.4（09-11）**间隔 3 天**（精确 2 天 13.6 小时），且 9.4 携 331 个新 PR 不是补丁。21.5 预注册分支「< 7 天 → 🔴」命中。**连续两个 3 天间隔** + 12 天 6 个 stable + 4 周窗 1.5/周（上次 1.25）= 节奏不是在收敛而是在稳态化；beta 指针与 latest 重合说明上游不再用 beta 通道预热，stable 直出 | 🔴 **持续未满足**（本节据此预注册节奏日落规则，见 22.5） |
| **③ Mac Mini node 落在接受区间** | ✅ 26.5.0 ∈ `>=26.1.0`（9.3 收紧后） | 9.4 engines **与 9.3 逐字相同** `>=24.16.0 <25 \|\| >=26.1.0`，26.5.0 仍满足。**新增一个核对面**：9.4 的升级路径自身会动 Node——「Node runtime recovery: offer a Node.js update when the CLI runtime is incompatible」(#142742/#143344)、「re-execute the CLI under an available supported Node runtime before refusing to start」(#143464…)、「Update handoff and restart: … **replace unsupported service Node runtimes**」(#142195…#144031)——即 updater 可能替换 launchd 托管服务所用的 Node 运行时。Mac Mini 26.5.0 在区间不会触发，但已写进 7.0 前置 A：升级后核实 plist/服务实际执行的 node 未被 updater 换走（V37.9.13 单一管理者语义） | ✅ **满足**（区间未变；前置 A 加一条升级后核对） |

### 22.4 判据 ① 协议第八点实测 + 第四类风险核实（零新增）+ 持有成本复测 + 收益侧

**19.8 修订后协议对 9.4 的读数**（补进 20.4 表作第八点）：

| 版本 | 叙述条目 | 带描述 PR | 裸 PR | 协议语义量 | 叙述段行内唯一 PR 引用 | 判定 |
|------|---------|----------|-------|-----------|---------------------|------|
| **2026.9.4** | 59 | 0 | 1174 | **59** | **331** | 可判（叙述 59 < 100，**仅靠行内引用 331 ≥ 50 过门槛**）→ ❌ DIRTY(9) |

9.4 的叙述条目回到 9.1/9.2 的薄形态（59，八个数据点中最薄的真 stable），9.3 的 203 是例外而非新常态——
**若无第九次评估的行内引用分支，本版会被原协议误判为不可判**，这是修订后协议第三次救场（9.1 / 9.2 / 9.4）。
行内引用 331 对门槛 50 的余量 6.6×，骨架 beta.1 的 10 仍远低于门槛；门槛两侧余量均充足，**不动**。

**第四类风险（19.4 家族）：9.4 零新增默认自主 LLM 行为，前置 C 保持 12 项。** 两项候选按 dist 源码核实门控后**登记但不入前置 C**：

| 9.4 候选 | dist 实证 | 结论 |
|---|---|---|
| **Cloud ready workers**（#143227/#143372/#143410）：默认 reserve 1 个 ready worker / profile，Gateway 级上限 4，「Ready workers incur provider running-machine charges until deleted」 | 目标值仅在存在**已配置 cloud provider 的 worker profile** 时非零：`profile.provider === record.providerId ? profile.readyWorkers ?? DEFAULT_READY_WORKERS : 0`；Mac Mini 无任何云后端配置 | 云机默认成本非 LLM 自主行为，且在我方部署结构上不触发 → **登记不入**。若未来配置 cloud workers，`cloudWorkers.profiles.<id>.readyWorkers` / `preparedPool.maxTotal` 置 0 |
| **Command review**（#141987/#142279）：「automatic command reviewer」按对话上下文 allow/deny/escalate | 模型驱动的 `ExecAutoReviewer` / `createModelExecAutoReviewer` 在 **9.2 / 9.3 dist 已各存在 14 处**（非 9.4 新增），9.4 只是给它加上下文；门控 `autoReview: defaults?.mode === "auto"`，exec approvals 默认 `autoReview: false` | 既有 opt-in 机制的增强，非新默认 → **登记不入**。⚠️ 若我方未来把 exec approvals 设为 `auto`，每条命令一次 LLM 审查经 adapter 计费，届时归入前置 C 成本放大面 |

另有 Skill learning「open learning from past work in a normal session」(#142909) 为 UI 入口非默认触发，不入。
**前置 C 第 12 项（9.3 Bounded update repair #139495）被 9.4 部分缓解**：「require confirmation before automatic
triage launches a coding agent; verified rollback follow-up actions remain **opt-in**」(#143767 家族，Related #139714)
——auto triage 启动 coding agent 前需操作者确认，但候选验证失败后的「用已配置推理进入修复阶段」本身仍在 → 原位加注，**不撤项**。

**持有成本复测（19.7 跟踪项 3）**：weixin 插件最新已发布仍为 2.4.8（09-01），2.4.9-beta.0（09-08）未转 stable，peer `>=2026.5.12`
不变；4.27 可用上限仍 2.4.4，落后 **3 个已发布版本 / 83 天**（自 2.4.5 于 06-22）。官方 channel 插件锁步再证：
`@openclaw/whatsapp@2026.9.4` 与 `@openclaw/discord@2026.9.4` peer 均 `>=2026.9.4`。**Plugin SDK**：21.5 第 4 点的触发条件
未满足——`sdk-untrusted-context-identifier-aliases` 到期日（09-08）已过但 9.4 明写 **`removal-pending`**（等插件 reader
迁移验证 + 显式 breaking 接受，#142708），前置 B 本次不加 `MsgContext.Channel*` 核对；**新增一条弃用**：
`agent-harness-credential-prompt-string-argument`（09-09 起弃用，旧签名支持至 **2026-11-30**，#143238）→ 前置 B 加注：
第三方插件（weixin）若调用 `buildCredentialSafetyPrompt` 须已迁移到 `{ controlToolsAvailable }`。

**收益侧新增（诚实登记，不改变结论）**：
- **Rollback and recovery**（#140339）：schema-neutral 的更新失败可自动恢复到保留的旧包 + 旧配置 + 旧服务并复验；**但明写
  schema 变更 / 不兼容新库 / 操作者中途改配置三者任一即阻断自动回滚**，只认 migration-bearing 升级前的 verified backup。
  4.27 → 9.x 必然 migration-bearing → 自动回滚**不适用**，7.1 全量快照仍是唯一回滚依据（与 7.5 一致，无需改 SOP）。
- **`OPENCLAW_CONFIG_READONLY=1`**（#140719）：阻止 OpenClaw 改写部署管理的配置（setup / Doctor 修复 / 插件变更 / 更新均遵守），
  运行时状态不受影响——对我方 FILE_MAP 管理 `openclaw.json` + 第六次评估 R5「doctor 多跳迁移改写配置」是正向工具；
  但 doctor `--fix` 迁移需要写配置，**升级窗口内不能开**，升级完成后可评估常驻。
- **Node runtime recovery**（#142742/#143344）+ CLI 在可用的受支持 Node 下重执行（#143464…）：判据 ③ 的失败面从「硬拒启动」
  变为「提供修复路径」，但同时带来 22.3 ③ 登记的 updater 换 Node 核对面。
- **Update handoff and restart**（#142195…#144031）：「keep older updaters and Git installs upgrading from 2026.9.1 able to
  restart the Gateway; accept shipped 2026.9.2/2026.9.3 service handoffs」= **9.2 / 9.3 的更新链自身有缺陷，9.4 才修**——
  3 天一版的节奏在 update 路径上留下缺陷，是「方案 B 中间版本」不可取的又一实证（中间 stable 的更新链不稳）。
- **Gateway responsiveness**（#143332…）：冷历史规划 / 完整性检查 / 归档裁剪移出主线程——与 V37.9.325「挂起服务」关切同源。
- **WhatsApp**：安全修复时保留群组 allowlist（#142589）；出站响应前缀不再混入入站消息（#138819 等）——后者与我方 PA 回声 /
  上下文污染家族（V37.4.3）同源的上游侧修复。
- **Session retention**（#143285/#142505/#142482）：磁盘压力解除后停止过度清理、保护中的历史不被清——M2 侧数据安全补强。
- 模型面：Anthropic prompt-cache 复用 / Kimi 配额耗尽按限流处理——我方模型走 adapter，不受影响。
- **诚实边界**：以上仍不抵 ① 连续第五个 DIRTY + 上游文档追认单向门 + ② 连续两个 3 天间隔（稳态化）；持有成本继续累积。

### 22.5 结论与建议：**继续 hold（判据 ❌🔴✅）+ 预注册评估节奏的日落规则**

- **方案 A（推荐，不变）**：hold 4.27。与第十次相比结论未变，证据性质变了两处：① 单向门不再是我方推断而是上游文档；
  ② 节奏不是回摆而是稳态。
- **🔴 评估节奏日落规则（本节预注册，日落法 #34 自适用）**：上游 3 天一版而三条判据状态不变时，每个 stable 都新开一节评估
  是「评估机器跟着上游节奏空转」= 复杂度源。规则：**下一个 stable 若 ① 仍 DIRTY 且 ② 间隔 < 7 天且 ③ 区间不变（= 三项与本节
  完全相同），只在本节末尾追加一段「22.6 追加读数」记录协议读数 + 间隔 + engines，并同步文档头「上游 latest」，不新开评估节、
  不重置 LAST_EVAL_DATE（正式评估日期保持 09-13）**；任一判据状态变化（① CLEAN / ② ≥7 天 / ③ 区间变动）或出现新默认自主行为
  才新开评估节。追加读数仍必须走 19.8 修订后协议（不得简化为裸 grep）。
- **下次跟踪点**：
  1. **下一个 stable 发布时**：(a) 走 19.8 **修订后**协议核对 ①（9.4 已证叙述薄形态下行内引用分支是唯一可判路径）；
     (b) 记与 9.4（09-11 02:44Z）的间隔判 ②——≥ 14 天 → ✅，< 7 天 → 🔴，之间 → 🟡；(c) `engines.node` 复核 ③；
     (d) 按上一条日落规则决定「追加段」还是「新开节」。
  2. **判据 ③ 新核对面**：Mac Mini 若升 Node 先核当时 stable 区间；真开窗时按前置 A 升级后核实服务 Node 未被 updater 替换。
  3. **19.5 持有成本**每次复测（本次 3 版 / 83 天；weixin 2.4.9 转 stable 与 peer floor 变化记录；context aliases 若真移除 →
     前置 B 加 `MsgContext.Channel*` 核对；credential-prompt 弃用 11-30 到期后 weixin 插件兼容性记录）。
  4. 前置 C 保持 12 项，第 12 项已加 9.4 缓解注记（#143767 家族）。
- **方案 B（中间版本）**：仍不可取（锁步 9.4 再证；9.2/9.3 的更新链缺陷在 9.4 才修 = 停在中间版本要承担更不稳的 update 路径）。
- **方案 C（若用户决定现升）**：在 7.0 三项前置之上，前置 A 用 9.4 区间（= 9.3）+ 升级后 Node 运行时核对、前置 B 加 credential-prompt
  弃用核对、前置 C 现为 12 项；且升级为 migration-bearing，**自动回滚不适用，7.1 全量快照必做**。

**LAST_EVAL_DATE 更新至 2026-09-13**（第十一次评估完成，重置时间 tripwire）。下次触发 = 任一 tripwire 跳红，
或下一个 stable 发布时的判据 ①/②/③ 跟踪（① 走 19.8 修订后协议；三项全同则按日落规则追加读数不新开节）。

---

## 第二十三节：第十二次评估（2026-09-22，2026.9.5 stable 触发判据跟踪——第十一次评估 22.5 预设的「下一个 stable」到期，且判据 ② 状态变化 → 按日落规则新开节而非追加读数）

> 触发：第十一次评估（22.5）预设的跟踪点是「下一个 stable 发布时：走 19.8 修订后协议核对 ①，记与 9.4（09-11 02:44Z）的
> 间隔判 ②（≥14 天 → ✅ / <7 天 → 🔴 / 之间 → 🟡），复核 `engines.node` ③，再按日落规则决定追加段还是新开节」。上游于
> **2026-09-19 01:14Z 发布 2026.9.5**，与 9.4 间隔 **7 天 22 小时 30 分（7.94 天）** → 落在预注册的「之间 → 🟡」带，
> 判据 ② 由 🔴 变 🟡 = **「任一判据状态变化」条件命中，按 22.5 日落规则新开本节**（非追加读数）；同时 9.5 带来一项
> **新默认自主行为**（跨 provider 消息默认开，见 23.4），两个新开条件同时满足。周二开工按原则 #1 触发。
> 方法沿用「代码即事实」：`npm pack` 9.4（复测基线）/ 9.5 → 19.8 修订后协议 + PR 号集合对账 + engines 跨版本对比 +
> **dist 源码逐项核实三项候选默认行为的门控**（9.4 与 9.5 两份 dist 对照，看默认值是否真的翻转）+ 9.5 内置 docs 复核 +
> npm 元数据复测插件 peer floor。Tripwire 机械状态 0/6（dev 跑：时间 9/180 天，**版本差距 39/50**，[3/6][4/6] 在 dev
> 因 GitHub API 不可达为 NA，周一 09:10 Mac Mini cron 为 ✅）。

### 23.1 一句话结论

**继续 hold。判据 ❌🟡✅：① 9.5 可判 → DIRTY 2，连续干净计数仍为 0（连续第六个 DIRTY），且 Highlights 首条就是
「Doctor preserves session history and repeated-repair state, finishes upgrades with invalid retained histories」= session
历史仍在迁移/修复弧线内；② 9.4→9.5 间隔 7.94 天，是 7.1→8.1（49 天）以来第一个 ≥7 天的间隔，按预注册规则记 🟡——但
🟡 不是 ✅：4 周滚动窗（08-25 → 09-22）主线 7 个 stable = 1.75/周（第十一次为 1.5/周），外加维护线 4 个 tag，滚动节奏
仍远高于「≤1/周」；③ 9.5 的 `engines.node` 与 9.4/9.3 逐字相同，26.5.0 仍在区间。** 第四类风险本次 **+1 项**（前置 C
12 → 13）：`tools.message.crossContext.allowAcrossProviders` 默认由 false 翻为 true（#149875），而 `message` 在 PA 的
16 工具白名单内——这是第四类风险登记以来**第一个直接落在 PA 白名单工具上的默认翻转**；并发假设放大（前置 C 第 7 项原位
加注，`cpus × 4` 且 16 上限退役，#147423）；一项候选（Daybreak cyberFailover）经 dist 核实只对 OpenAI 原生错误码触发，
登记不入。另预注册：tripwire [2/6] 版本差距 39/50 按当前节奏约 4 周内触发（23.5）。

### 23.2 上游现状（2026-09-22 实证）

- dist-tags：latest = **2026.9.5**（09-19 01:14Z）/ **beta = 2026.9.5**（仍与 latest 重合，无预发布可预读）/
  extended-stable = **2026.7.35**（09-21）——**维护线自 6.35（09-10）后跳到 7.x**：7.33（09-18）/ 7.34（09-20）/ 7.35（09-21）
  四天三版，6.x 线自 6.35 起再无发布 = 上游把 extended-stable 指针整体上移了一条 minor 线。
- 发布序列：9.4（09-11）→ **9.5（09-19）**，间隔 **7 天 22 小时 30 分（7.94 天）**。4 周窗（08-25 → 09-22）主线 **7 个 stable**
  （8.1 / 8.2 / 9.1 / 9.2 / 9.3 / 9.4 / 9.5）= **1.75/周**（第十一次 4 周窗 1.5/周），另有维护线 4 个 tag（6.35 / 7.33 / 7.34 / 7.35）。
- **9.5 是真新工作，不是 9.4 的重切**：叙述段行内引用 **217** 个唯一 PR，与 9.4 的 331 个**零重叠**，其中 181 个编号高于
  9.4 的最高引用（#144402）；最高引用推进到 **#151977**（8 天推进约 7,500 个 PR 号）。全文 PR 引用 9.5 = 4918 / 9.4 = 1391，
  交集 22（Related 交叉引用）。贡献记录段自述「**4,245 in-range PRs**」（9.4 为 1,174）= 单版本 PR 量约 3.6×。
- 4.27 → 9.5 精确 **36 个 minor stable**（含维护线 6.33/6.34/6.35/7.33/7.34/7.35，主线 30）；tripwire 版本差距计数 **39/50**
  （含 -N patch 与维护线 tag，剩 11）。
- **4.27 仍未被 deprecate**（`npm view openclaw@2026.4.27 deprecated` 空）；发布于 2026-04-29，至今 146 天。
- engines.node：**9.5 = `>=24.16.0 <25 || >=26.1.0`，与 9.4 / 9.3 逐字相同**。

### 23.3 三条收敛判据逐一核对

| 判据 | 第十一次（09-13）状态 | 第十二次（09-22）实证 | 判定 |
|------|-------------------|-------------------|------|
| **① SQLite/session 弧线收敛**（连续 2 stable 无 session-store/SQLite 迁移 PR） | ❌ 9.4 DIRTY 9，计数 0 | **9.5（修订协议可判：语义量 54 / 行内 217，仅靠行内引用过门槛）→ DIRTY 2 命中**：「**Update and Doctor recovery:** preserve shared **WAL** after a refused restore, unblock **shared-state repair** for July upgrades, and avoid false pending **migrations** for bundled runtimes」(#149918/#149753/#149653) = SQLite/状态迁移家族真命中；「**Plugin SDK migration — Gateway V2**」= SDK 层 API 迁移（node-session imports 的传输能力收窄）而非状态迁移，但协议是预注册的「任一命中即 DIRTY」，**不做事后区分**（那正是 19.8 要防的 motivated reasoning）。**弧线新事实**：Highlights 首条「Safer upgrades and retained history: Doctor **preserves session history and repeated-repair state**, finishes upgrades with **invalid retained histories**」(#149741…#149760) 不匹配协议关键词但同属 M2——session 历史在升级/修复路径上仍是活跃工作面 | ❌ **仍未满足**（计数仍 0，连续第六个 DIRTY） |
| **② 发版节奏 ≤1/周** | 🔴 9.3→9.4 间隔 3 天，连续两个 3 天间隔 | 9.4（09-11 02:44Z）→ 9.5（09-19 01:14Z）**间隔 7.94 天**，22.5 预注册分支「7–14 天之间 → 🟡」命中——是 7.1→8.1（49 天）以来第一个 ≥7 天间隔，且 9.5 携 217 个新 PR 不是补丁。**但滚动窗口没跟上**：4 周窗主线 7 个 stable = **1.75/周**（比第十一次的 1.5/周还高，因 8.1/8.2 进窗），外加维护线 4 个 tag 四天三版；beta 指针仍与 latest 重合。单点间隔与滚动速率给出相反读数——**按预注册规则记 🟡**（规则先于数据），但明确 🟡 ≠ ✅ | 🟡 **部分改善，未满足**（状态由 🔴 变 🟡 = 本节新开的触发条件之一） |
| **③ Mac Mini node 落在接受区间** | ✅ 26.5.0 ∈ `>=26.1.0`（9.4 = 9.3 区间） | 9.5 engines **与 9.4 / 9.3 逐字相同** `>=24.16.0 <25 \|\| >=26.1.0`，26.5.0 仍满足。前置 A 的「升级后核实服务 Node 未被 updater 替换」核对面在 9.5 有新证据：「Legacy updater handoffs: keep the Node runner resolver independent of candidate runtime imports」+「Managed-service updates: fix service environment refresh failures when upgrading from 2026.9.4 to 2026.9.5 with `openclaw update`」(#151977) = updater 仍在动服务运行时/环境 | ✅ **满足**（区间三版未变；前置 A 只加 9.5 逐字同注记） |

### 23.4 判据 ① 协议第九点实测 + 第四类风险核实（+1 项）+ 持有成本复测 + 收益侧

**19.8 修订后协议对 9.5 的读数**（补进 20.4 表作第九点）：

| 版本 | 叙述条目 | 带描述 PR | 裸 PR | 协议语义量 | 叙述段行内唯一 PR 引用 | 判定 |
|------|---------|----------|-------|-----------|---------------------|------|
| **2026.9.5** | 54 | 0 | **4245** | **54** | **217** | 可判（叙述 54 < 100，**仅靠行内引用 217 ≥ 50 过门槛**）→ ❌ DIRTY(2) |

9.5 的叙述条目 54 是九个数据点里最薄的真 stable（9.4 为 59），裸 PR 行却是最厚的 4245（9.4 为 1174）——上游把 8 天的工作
压进 54 条合并叙事段落。**修订协议第四次救场**（9.1 / 9.2 / 9.4 / 9.5）；行内引用 217 对门槛 50 的余量 4.3×（9.4 为 6.6×，
仍远高于骨架 beta.1 的 10），门槛**不动**。9.4 复测读数与第十一次记录逐字一致（59 / 0 / 1174 / 59 / 331 → DIRTY 9），协议自身无漂移。

**第四类风险（19.4 家族）：9.5 新增 1 项默认自主行为（前置 C 12 → 13），1 项并发假设放大（第 7 项原位加注），1 项候选登记不入。**
三项候选按 9.4 与 9.5 两份 dist 对照核实（看默认值是否真的翻转，而不是看 changelog 措辞）：

| 9.5 候选 | dist 实证（9.4 → 9.5） | 结论 |
|---|---|---|
| **Cross-provider messaging by default**（#149875，「allow cross-provider messaging by default」） | 9.4：`allowAcrossProviders = messageConfig?.crossContext?.allowAcrossProviders === true`（帮助文案「default: false」）→ 9.5：`!== false`（「Allow sends across different providers (default: true). Set false to block cross-provider messaging.」）。9.5 内置 docs 明写「**Upgrades adopt this default when the setting is omitted**」——我方 `openclaw.json` 从未设过该键 = 升级即翻转。`message` 工具在 PA 白名单 16 工具内（`proxy_filters.ALLOWED_TOOLS` / `tool_ontology.yaml` 一致）→ 升级后 PA 的 `message` 动作默认可跨 provider（WhatsApp ↔ Discord）投递 | **入前置 C 第 13 项**：首次启动前显式 `tools.message.crossContext.allowAcrossProviders: false`（可同时 `allowWithinProvider: false` 把 guarded message 动作限定在当前绑定会话）→ 对应 `pa_alert_contamination_case` 跨通道家族 + MR-14（告警链/通道边界：WhatsApp 的告警走 Discord 是**我方**设计的单向路由，不是让 PA 自由跨通道） |
| **Agent 并发上限 cpus × 4**（#147423，「default parallel-session capacity to four runs per available CPU」） | 9.4：`defaultAgentMaxConcurrent = Math.min(MAX_AGENT_MAX_CONCURRENT=16, Math.max(MIN_AGENT_MAX_CONCURRENT=8, availableParallelism))` = 8–16；9.5：`Math.max(8, availableParallelism * AGENT_RUNS_PER_CPU=4)`，**16 上限退役**（Mac Mini 10 核 → 40） | 与前置 C 第 7 项（#114047）是**同一个旋钮**（`defaultAgentMaxConcurrent`）→ **原位加注不新增项**（一物一形）；与 12 工具 / 200KB / 单 adapter 链假设的负载核对权重上升，且与 Swarm #136514 / 递归委派 #138059 叠加为四层 |
| **Daybreak cyberFailover**（#143761/#145291/#147146，「retry supported cyber-refused turns on Daybreak」） | `agents.defaults.embeddedAgent.cyberFailover.mode` 默认 `auto`（「Enable automatic escalation ("auto", default) or keep provider refusals terminal ("off")」），**但触发条件是** `acceptedClassification.code === "OPENAI_CYBER_POLICY_REFUSAL"`（来自 OpenAI Codex/Responses 的 `cyber_policy` 错误码） | 我方模型全部经 adapter（自建 OpenAI 兼容端点 + 13 provider），不产生该错误码 → 结构上不触发 → **登记不入**（若未来接 OpenAI 原生 provider 再评估；届时它是一次跨模型自动重试 = 成本 + 语义漂移面） |

另三项按同一尺子核过不入：Live plugin management（#145484…，免重启安装/重载插件）与 Hot policy changes（#146100…）是能力非默认自主行为；
Subagent continuation「resume tasks after output-limited tool calls」的 `resumeSubagentRun` 在 9.4 dist 已存在，非 9.5 新默认。

**持有成本复测（19.7 跟踪项 3）**：weixin 插件 **2.4.9 已于 09-17 转 stable**（第十一次时仍是 2.4.9-beta.0），peer `>=2026.5.12` 不变；
4.27 可用上限仍 2.4.4，落后 **4 个已发布版本（2.4.5 / 2.4.6 / 2.4.8 / 2.4.9）/ 92 天**（自 2.4.5 于 06-22；2.4.7 从未发布）。官方 channel
插件锁步再证：`@openclaw/whatsapp@2026.9.5` 与 `@openclaw/discord@2026.9.5` peer 均 `>=2026.9.5`。**Plugin SDK**：9.5 新增
**Gateway V2 传输迁移**——Gateway handler / node-session imports 改为如实暴露 WebSocket / framed / HTTP polling 三种能力，WebSocket-only
操作前须 narrow `node.client.webSocket`（framed 操作 narrow `node.client.socket`），node wire protocol 不变 → 前置 B 加注：第三方插件
（weixin）若直接消费 Gateway handler / node-session imports 须已按 `/plugins/sdk-migration/compatibility-policy#gateway-node-transport-sdk-v2`
迁移；context aliases 仍 `removal-pending`（9.5 未提移除）；credential-prompt 弃用 11-30 到期不变。

**收益侧新增（诚实登记，不改变结论）**：
- **Safer upgrades and retained history**（#149741 / #149956 / #148901 / #149308 / #149823 / #149760）：Doctor 保留 session 历史与重复修复状态、
  带无效保留历史也能完成升级、**不再反复 stall/stop 一个仍在启动中的 Gateway**——最后一条与 V37.8.13 宕 9h / V37.9.308 bootstrap 守卫同源。
- **Service upgrades**（#149686）：「preserve Gateway authentication when reinstalling legacy services」——**直接对准第六次评估 R1**
  （WhatsApp auth 穿越升级）；但它说的是 Gateway 自身认证非 WhatsApp 设备链接凭据，R1 的 M1 安装步 × Baileys 跳变 × M2 auth 迁移三重叠加不变。
- **Update and Doctor recovery**（#149753）：「unblock shared-state repair for **July** upgrades」= 从 7.x 起跳的多跳升级修复路径——说明多跳
  升级的状态修复正在按起跳版本逐段补，4.27 起跳是否在覆盖范围内**未证**（方案 C 的 R5 多跳 doctor 迁移风险不变）。
- **Managed-service updates**（#151977）：「fix service environment refresh failures when upgrading from 2026.9.4 to 2026.9.5 with `openclaw update`」
  = **连续两个 stable 之间的 update 路径缺陷再次在下一版才修**（第十一次已记 9.2/9.3 → 9.4 同款）→ 方案 B 中间版本第三次再证不可取。
- **Identity and authorization**（#138579）：「stop inferring forwarded sender identity from message text」——与 V37.4.3 回声/上下文污染家族同源的
  上游侧修复（消息正文不再被当身份来源）。
- **Large-history responsiveness**（#149749 / #149853 / #149901 / #149754 / #149704）：大会话读取不阻塞 Gateway、记忆索引发布不阻塞——与
  V37.9.325「挂起服务」关切同源。
- **Live plugin management**：M1 插件外部化后的安装/重载可免重启——缩小升级窗口内插件安装步的操作面（但 4.27→9.5 首次安装仍走 doctor/update）。
- **诚实边界**：以上仍不抵 ① 连续第六个 DIRTY + 第四类风险首次直接落在 PA 白名单工具上 + 4 周窗 1.75/周；持有成本继续累积
  （weixin 落后 4 版、插件 SDK 又多一层迁移）。

### 23.5 结论与建议：**继续 hold（判据 ❌🟡✅）+ 预注册 tripwire [2/6] 触发日的处置**

- **方案 A（推荐，不变）**：hold 4.27。判据 ② 由 🔴 变 🟡 是本节新开的原因（22.5 日落规则「任一判据状态变化」），不是结论变化的
  原因——🟡 是单点间隔读数，滚动窗仍 1.75/周；① 连续第六个 DIRTY；第四类风险 +1 且首次直接命中 PA 白名单工具。
- **🔴 预注册：tripwire [2/6] 版本差距将在约 4 周内触发**（39/50，剩 11；4 周窗主线 7 + 维护线 4 = 11 个 tag，-N patch 另计）。
  触发日的处置**现在写死**，避免届时在告警压力下临场决定：(a) 触发 = 持有成本的已知维度越线（19.7 已量化），**不是**判据 ①/②/③ 的新信息；
  当日按本节判据走一次正式评估（新开节或追加读数按 22.5 日落规则）。(b) 若仍 hold，当日须决定版本差距计数的口径——当前计数含 -N patch
  与维护线 tag（39），而本文档自己的精确口径是主线 minor stable（30）；两种口径对「落后多少」的读数差 30%。**留触发日按当时数据决定**
  是改口径、调阈值（`OPENCLAW_VERSION_GAP_TRIPWIRE` env）还是接受每周告警作持有成本的可见性——本节不预先改机器（日落法 #34），
  只把三个选项与各自代价写在这里：改口径 = 让 tripwire 与文档一物一形；调阈值 = 静音一条真信号（V37.9.300 告警疲劳家族的反面）；
  接受每周告警 = 用噪声换可见性。
- **下次跟踪点**：
  1. **下一个 stable 发布时**：(a) 走 19.8 **修订后**协议核对 ①（9.5 再证叙述薄形态下行内引用分支是唯一可判路径）；
     (b) 记与 9.5（09-19 01:14Z）的间隔判 ②——≥ 14 天 → ✅，< 7 天 → 🔴，之间 → 🟡；**同时记 4 周窗滚动速率**（单点间隔与滚动速率
     相反时以预注册规则记状态、以滚动速率写结论）；(c) `engines.node` 复核 ③；(d) 按 22.5 日落规则决定「追加段」还是「新开节」
     （三项全同 = ① 仍 DIRTY 且 ② 仍 🟡 且 ③ 区间不变 → 只在本节末追加「23.6 追加读数」，不新开评估节、不重置 LAST_EVAL_DATE；
     追加读数仍走 19.8 协议，不得简化为裸 grep）。
  2. **判据 ③ 核对面**：升级路径动 Node/服务环境的证据在 9.5 又添一条（#151977）；真开窗时按前置 A 升级后核实服务 Node 与 plist 环境未被 updater 替换。
  3. **19.5 持有成本**每次复测（本次 4 版 / 92 天；weixin peer floor 若上调记录；Gateway V2 传输迁移对 weixin 插件的影响待其发版说明；
     credential-prompt 弃用 11-30 到期后记录）。
  4. 前置 C 现为 13 项（第 13 项 #149875 跨 provider 消息默认开；第 7 项 #114047 已加 9.5 `cpus × 4` 注记）。
- **方案 B（中间版本）**：仍不可取（锁步 9.5 再证；9.4→9.5 的 update 路径缺陷在 9.5 才修，第三次同款）。
- **方案 C（若用户决定现升）**：在 7.0 三项前置之上，前置 A 用 9.5 区间（= 9.4 = 9.3）+ 升级后 Node/服务环境核对、前置 B 加 Gateway V2
  传输迁移核对、前置 C 现为 13 项（第 13 项须在首次启动前显式关闭，否则 PA 的 `message` 工具升级即可跨通道投递）；升级为 migration-bearing，
  **自动回滚不适用，7.1 全量快照必做**。

**LAST_EVAL_DATE 更新至 2026-09-22**（第十二次评估完成，重置时间 tripwire）。下次触发 = 任一 tripwire 跳红（[2/6] 预计约 4 周内，
处置已在本节预注册），或下一个 stable 发布时的判据 ①/②/③ 跟踪（① 走 19.8 修订后协议；三项全同则按日落规则追加读数不新开节）。

---

---

## 第二十四节：第十三次评估（2026-09-24，2026.9.6 stable 触发判据跟踪——第十二次评估 23.5 预设的「下一个 stable」到期，且判据 ② 状态变化 → 按日落规则新开节而非追加读数）

> 触发：23.5 预设的跟踪点是「下一个 stable 发布时：走 19.8 修订后协议核对 ①，记与 9.5（09-19 01:14Z）的间隔判 ②，
> 同时记 4 周窗滚动速率，复核 `engines.node` ③，再按日落规则决定追加段还是新开节」。上游于 **2026-09-23 23:07Z 发布
> 2026.9.6**，与 9.5 间隔 **4 天 21 小时 52 分（4.91 天）** → 落在预注册的「< 7 天 → 🔴」带，判据 ② 由 🟡 回到 🔴 =
> **「任一判据状态变化」条件命中，按 22.5 日落规则新开本节**（23.5 写明的追加条件是「② 仍 🟡」，本次不满足）。周四开工按原则 #1 触发。
> 方法：`npm pack` 9.5（对照）/ 9.6 → 19.8 修订后协议 + engines 跨版本对比 + **dist 源码对照两份核实 Tool Search 默认的门控**
> + 9.6 内置 docs 复核 + npm 元数据复测插件 peer floor + dev 跑 check_upgrade.sh（tripwire 0/6：时间 2/180，**版本差距 40/50**，
> [3/6][4/6] 在 dev 因 GitHub API 不可达为 NA）。

### 24.1 一句话结论

**继续 hold。判据 ❌🔴✅：① 9.6 可判 → DIRTY 7，连续干净计数仍为 0（连续第七个 DIRTY）；② 9.5→9.6 间隔 4.91 天，按预注册规则由 🟡
回到 🔴，且 4 周窗主线 8 个 stable = 2.0/周（历次最高）——第十二次的 🟡 是单点读数，本次证实滚动节奏没有放缓；③ `engines.node` 与
9.5 / 9.4 / 9.3 逐字相同。** 第四类风险候选 3 项，**1 项作预防性进前置 C（13 → 14）**：Tool Search 默认开（#154068）——changelog 与内置 docs
宣称「embedded runs 未设即开」，但 dist 门控显示它只对 Ollama / LM Studio / `localService` 路由生效，我方自定义 provider 不触发；
**文档与代码不一致时按代价不对称取安全方向**（若真触发，proxy 白名单会剥掉 `tool_search`/`tool_call` → PA 静默失能），显式关闭在不触发时是 no-op。
另 2 项（Desktop sharing / Telegram 批处理）与我方部署面无关，登记不入。

### 24.2 上游现状（2026-09-24 实证）

- dist-tags：latest = **2026.9.6**（09-23 23:07Z）/ beta = **2026.9.6**（仍与 latest 重合）/ extended-stable = **2026.7.35**（未动）。
- 发布序列：9.5（09-19）→ **9.6（09-23）**，间隔 **4.91 天**。4 周窗（08-27 → 09-24）主线 **8 个 stable**
  （8.1 / 8.2 / 9.1 / 9.2 / 9.3 / 9.4 / 9.5 / 9.6）= **2.0/周**（第十二次 1.75/周），另有维护线 4 个 tag（6.35 / 7.33 / 7.34 / 7.35）。
- 贡献记录段自述「**2,674 in-range PRs**」（9.5 为 4,245）；叙述段行内唯一 PR 引用 **651**。
- 4.27 → 9.6 精确 **37 个 minor stable**（含维护线 6 个，主线 31）；tripwire 版本差距计数 **40/50**（剩 10）。
- **4.27 仍未被 deprecate**；发布于 2026-04-29，至今 148 天。
- engines.node：**9.6 = `>=24.16.0 <25 || >=26.1.0`，与 9.5 / 9.4 / 9.3 逐字相同**。

### 24.3 三条收敛判据逐一核对

| 判据 | 第十二次（09-22）状态 | 第十三次（09-24）实证 | 判定 |
|------|------------------|-----------------|------|
| **① SQLite/session 弧线收敛** | ❌ 9.5 DIRTY 2 | 9.6 协议可判（仅行内引用 651 过门槛）→ **DIRTY 7**：「Older-state upgrades: complete schema migrations when updating from 2026.9.2」(#153657) / 「Migration recovery: let verified session migrations finish despite pending plugins」/ 「Update completion: preserve successful results during concurrent SQLite writes」/ 「Updates: finish updates after shared state migrations, keep the canonical handoff database path」/ Doctor 的 session SQLite recovery 与 orphaned SQLite history 保留（#155752）。**多跳升级的状态修复继续按起跳版本逐段补**（本次补 9.2 起跳）——4.27 起跳是否被覆盖仍无证据 | ❌ **计数仍 0**（连续第七个 DIRTY） |
| **② 发版节奏 ≤1/周** | 🟡 9.4→9.5 间隔 7.94 天 | 9.5→9.6 间隔 **4.91 天**；4 周窗主线 **2.0/周**，历次最高 | 🔴 **由 🟡 回到 🔴**（本节新开的触发条件） |
| **③ Node 区间确认** | ✅ | 9.6 engines 与 9.5 / 9.4 / 9.3 **逐字相同**，Mac Mini 26.5.0 仍在区间；9.6 继续修 updater 的 Node 安装路径（#145335/#152973）= 升级后 Node/服务环境核对仍必要 | ✅ |

### 24.4 判据 ① 协议第十点 + 第四类风险核实（+1 项预防性）+ 持有成本 + 收益侧

**19.8 协议第十点**：叙述段 bullet 形态再次变化——9.6 的 Highlights/Changes/Fixes 条目写成 `- Updates: …` 而非 `- **…`，
协议的「叙述条目」计数归 **0**，贡献记录段 2,674 行全为裸 PR；**仅靠行内引用 651 过门槛**可判（第五次由行内引用分支救场：
9.1 / 9.2 / 9.4 / 9.5 / 9.6）。门槛不动；行已追加进 20.4 表。**诚实登记**：「叙述条目」这把尺子在 9.x 线上已连续失效，
协议可判性现在实际完全依赖行内引用分支——若上游再去掉行内 `(#PR)`，协议会整体判「不可判」，届时按 19.8 自带的重标定分支处理，不绕过门槛。

**第四类风险候选（dist 核实门控后判定）**：

| 候选 | 上游声明 | dist 实证 | 结论 |
|------|---------|----------|------|
| Tool Search 默认开（#154068/#154005） | changelog「enable structured Tool Search by default for embedded and Copilot runs when unset」；docs/tools/tool-search.md「structured `tools` surface is on by default for OpenClaw runs」 | `resolveAgentToolSearchRuntimeConfig` 仅在 `model.toolSearchMode === "tools"`（或 local-model lean）时注入 `{enabled:true, mode:"tools"}`；`toolSearchMode` 仅由 provider policy hook（dist 中实现者只有 ollama / lmstudio，且 ollama 对 hosted 路由返回 false）或 provider 配置 `localService` 设出。我方 `qwen-local` 为自定义 OpenAI 兼容 provider，两者皆无 → **不触发**。9.5 同函数门控逻辑相同（仅去掉 `!runtimeConfig` 短路） | **入前置 C 第 14 项（预防性）**：文档与代码不一致，且一旦触发代价是 PA 静默失能（`tool_search`/`tool_describe`/`tool_call` 不在 `proxy_filters.ALLOWED_TOOLS`）；显式 `tools.toolSearch: false` 不触发时 no-op |
| Desktop sharing 默认开（#153359） | Mac/Tauri 桌面 app 设置 | 仅桌面 app；我方不运行桌面 app | 登记不入 |
| Telegram 突发文本 300 ms 批处理默认（#155842） | Telegram 通道 | 我方无 Telegram 通道 | 登记不入 |

**持有成本复测**：weixin 最新仍 **2.4.9**（09-17），peer 仍 `>=2026.5.12` → 4.27 上限 2.4.4，落后 **4 个已发布版本 / 94 天**；
`@openclaw/whatsapp@2026.9.6` + `@openclaw/discord@2026.9.6` peer `>=2026.9.6` 锁步再证；4.27 仍未 deprecate。

**收益侧（诚实登记，不改结论）**：Restart recovery 恢复滞留会话 + Node 重启时保留进行中工作（#153243 等，与 V37.8.13 宕机恢复同源）/
Update completion 在并发 SQLite 写入下保留成功结果 / Gateway responsiveness 继续把 session-list、transcript 工作移出主线程 /
Update 拒绝时点名被占用的安装目标（#155692）。**「complete schema migrations when updating from 2026.9.2」= 9.2 起跳的升级链自身有缺陷、
9.6 才补 → 方案 B（中间版本）第四次再证不可取。**

### 24.5 结论与建议：**继续 hold（判据 ❌🔴✅）+ 前置 C 第 14 项预防性加入**

- **方案 A（推荐，不变）**：hold 4.27。判据 ② 由 🟡 回到 🔴 是本节新开的原因，不是结论变化的原因——第十二次的 🟡 已注明是单点读数，
  本次滚动速率 2.0/周直接证实节奏未收敛。
- **tripwire [2/6]**：40/50，剩 10；按 4 周窗主线 8 + 维护线 4 的节奏约 3 周内触发。**触发日处置沿用 23.5 预注册**（改口径 / 调阈值 /
  接受每周告警三选一，当日按数据决定），本节不重写、不预先改机器。
- **下次跟踪点**：
  1. **下一个 stable 发布时**：(a) 走 19.8 **修订后**协议核对 ①（行内引用分支现为唯一可判路径，见 24.4 诚实登记）；
     (b) 记与 9.6（09-23 23:07Z）的间隔判 ②——≥ 14 天 → ✅，< 7 天 → 🔴，之间 → 🟡，**同时记 4 周窗滚动速率**；
     (c) `engines.node` 复核 ③；(d) 按 22.5 日落规则决定「追加段」还是「新开节」
     （三项全同 = ① 仍 DIRTY 且 ② 仍 🔴 且 ③ 区间不变，且无新默认自主行为 → 只在本节末追加「24.6 追加读数」，不新开评估节、
     不重置 LAST_EVAL_DATE；追加读数仍走 19.8 协议，不得简化为裸 grep）。
  2. **Tool Search 门控复核**：下一个 stable 复查 `resolveAgentToolSearchRuntimeConfig` 与 `toolSearchMode` 来源——若门控放宽到
     自定义 provider，前置 C 第 14 项由「预防性」升为「必须」，并在 changelog 登记实际触发条件。
  3. **19.5 持有成本**每次复测（本次 4 版 / 94 天；credential-prompt 弃用 11-30 到期后记录 weixin 兼容性）。
  4. 前置 C 现为 14 项。
- **方案 B（中间版本）**：仍不可取（锁步 9.6 再证；9.2 起跳的 schema 迁移缺陷在 9.6 才补）。
- **方案 C（若用户决定现升）**：在 7.0 三项前置之上，前置 A 用 9.6 区间（= 9.5 = 9.4 = 9.3）+ 升级后 Node/服务环境核对、前置 C 现为 14 项
  （第 13 项跨 provider 消息与第 14 项 Tool Search 须在首次启动前显式关闭）；升级为 migration-bearing，**自动回滚不适用，7.1 全量快照必做**。

**LAST_EVAL_DATE 更新至 2026-09-24**（第十三次评估完成，重置时间 tripwire）。下次触发 = 任一 tripwire 跳红（[2/6] 预计约 3 周内，
处置沿用 23.5 预注册），或下一个 stable 发布时的判据 ①/②/③ 跟踪（① 走 19.8 修订后协议；三项全同则按日落规则追加读数不新开节）。

---

## 第二十五节：第十四次评估（2026-10-02，2026.9.7 stable 触发判据跟踪——第十三次评估 24.5 预设的「下一个 stable」到期，且出现 dist 实证的新默认自主行为 → 按日落规则新开节而非追加读数）

> 触发：24.5 预设的跟踪点是「下一个 stable 发布时：走 19.8 修订后协议核对 ①，记与 9.6（09-23 23:07Z）的间隔判 ②，
> 同时记 4 周窗滚动速率，复核 `engines.node` ③，再按日落规则决定追加段还是新开节」，并另列「下一个 stable 复查 Tool Search 门控」。
> 上游于 **2026-09-30 03:38Z 发布 2026.9.7**，与 9.6 间隔 **6 天 4 小时 31 分（6.19 天）**。三条判据的状态与第十三次**完全相同**（❌🔴✅），
> 按 24.5 字面规则本应只追加「24.6 追加读数」；但追加条件的最后一项是「且无新默认自主行为」，而 9.7 的 Discord `allowBots`
> 默认翻转（#157091）经 dist 源码对照确认是**代码级翻转**、且落在我方推送主通道上 → **该条件不满足，按规则新开本节**。周五开工按原则 #1 触发。
> 方法：`npm pack` 9.6（对照）/ 9.7 → 19.8 修订后协议 + engines 跨版本对比 + **dist 源码对照三处**（`@openclaw/discord` 9.6 vs 9.7 的
> `allowBots` 门控、9.7 的 Tool Search 门控复查、weixin 2.4.9 的 SDK 子路径引用）+ npm 元数据复测 peer floor 与 deprecate 状态。

### 25.1 一句话结论

**继续 hold。判据 ❌🔴✅（与第十三次逐项相同）：① 9.7 可判 → DIRTY 20，连续干净计数仍为 0（连续第八个 DIRTY）；② 9.6→9.7 间隔
6.19 天仍 < 7 天 → 🔴，4 周窗主线滚动速率回落到 1.5/周但属单点读数、不改判；③ `engines.node` 五版逐字相同。** 本节新开的原因是第四类风险
**+1（预防性）**：Discord 在 `allowBots` 省略时由「丢弃其他 bot 的消息」改为「接收」（#157091，dist 9.6 `allowBots === true` → 9.7
`allowBots ?? true`）——我方当前配置下不触发（自身 bot 消息恒被丢弃 + guild 消息被 `groupPolicy` 空白名单先行拦截），但这层保护来自
运营配置状态而非代码门控，按代价不对称取安全方向 → **前置 C 14 → 15**。另一项新事实进前置 B：weixin 2.4.9 仍引用 9.7 列为 removal-pending
的三个 SDK 子路径。

### 25.2 上游现状（2026-10-02 实证）

- dist-tags：latest = **2026.9.7**（09-30 03:38Z）/ beta = **2026.9.7**（仍与 latest 重合）/ extended-stable = **2026.8.34**（由 7.35 上移，维护线整体跳到 8.x）。
- 发布序列：9.6（09-23）→ **9.7（09-30）**，间隔 **6.19 天**。4 周窗（09-04 → 10-02）主线 **6 个 stable**（9.2 / 9.3 / 9.4 / 9.5 / 9.6 / 9.7）
  = **1.5/周**（第十三次 2.0/周），维护线 **6 个 tag**（6.35 / 7.33 / 7.34 / 7.35 / 8.33 / 8.34）；合计 12 个 tag / 4 周。
- 贡献记录段裸 PR 行 **2,923**；叙述段行内唯一 PR 引用 **1,675**（9.6 为 651）。
- 4.27 → 9.7 精确 **40 个 minor stable**（含维护线 8 个，主线 32）；tripwire 版本差距计数 **43/50**（剩 7）。
- **4.27 仍未被 deprecate**；发布于 2026-04-29，至今 156 天。
- engines.node：**9.7 = `>=24.16.0 <25 || >=26.1.0`，与 9.6 / 9.5 / 9.4 / 9.3 逐字相同**。

### 25.3 三条收敛判据逐一核对

| 判据 | 第十三次（09-24）状态 | 第十四次（10-02）实证 | 判定 |
|------|------------------|-----------------|------|
| **① SQLite/session 弧线收敛** | ❌ 9.6 DIRTY 7 | 9.7 协议可判（叙述 9 / 行内 1,675，仍靠行内引用分支）→ **DIRTY 20**（其中 16 条直接命中 SQLite / schema / database）：「Update safety: updates now back up every state and agent database before migrations and restore them on rollback」(#158163) / 「Upgrades from 2026.9.5: managed updates no longer always roll back with a stack overflow, Windows updates finish after state migration instead of stranding the new schema」/ 「Older installs: Doctor … migrates every agent database before repairs open it, resumes schema repair after an interrupted …」/ 「State migrations: complete legacy identity migration」(#157690/#159835) / 「Session history migration: … retire legacy transcripts SQLite already supersedes」/ 「Database contention」「Database reliability」。**迁移弧线不但没收尾，9.7 的 Highlights 头两条都是迁移安全** | ❌ **计数仍 0**（连续第八个 DIRTY） |
| **② 发版节奏 ≤1/周** | 🔴 9.5→9.6 间隔 4.91 天，4 周窗 2.0/周 | 9.6→9.7 间隔 **6.19 天**；4 周窗主线 **1.5/周**（回落），但维护线同期 6 个 tag 且整体上移到 8.x | 🔴 **状态不变**（< 7 天）。1.5/周 的回落是单点读数——第十二次的 🟡 就是单点读数、两天后被 2.0/周 推翻（V37.9.354 → V37.9.360），不据此改判 |
| **③ Node 区间确认** | ✅ | 9.7 engines 与 9.6 / 9.5 / 9.4 / 9.3 **逐字相同**（五版未变），Mac Mini 26.5.0 仍在区间 | ✅ |

### 25.4 第四类风险核实（+1 项预防性）+ 前置 B 新事实 + 协议第十一点 + 持有成本 + 收益侧

**19.8 协议第十一点**：9.7 叙述条目 **9**（`- **` 形态只在弃用段出现）/ 带描述 PR **0** / 裸 PR **2,923** / 行内引用 **1,675** → 可判
（第六次由行内引用分支救场：9.1 / 9.2 / 9.4 / 9.5 / 9.6 / 9.7）。门槛不动；行已追加进 20.4 表。

**第四类风险候选（dist 核实后判定）**：

| 候选 | 上游声明 | dist 实证 | 结论 |
|------|---------|----------|------|
| Discord / Slack 默认接收 bot 消息（#157091） | 「accept bot-authored messages by default when `allowBots` is omitted, still subject to existing access and mention rules」 | `@openclaw/discord` preflight：9.6 `allowBotsSetting === true ? "all" : "off"`（省略 = 丢弃）→ 9.7 `params.discordConfig?.allowBots ?? true`（省略 = 接收）= **代码级翻转**。同函数紧接一行 `author.id === params.botUserId` 恒丢弃自身消息（故 `notify.sh` 经本 bot 发出的推送**不会回灌**）；之后的频道访问检查 `resolveDiscordPreflightChannelAccess(groupPolicy …)` 对所有作者生效，我方 `groupPolicy=allowlist` + 空 `groupAllowFrom`（第十五节升级实录的已知警告）会先行拦下 guild 消息；bot-pair 循环保护默认开 | **入前置 C 第 15 项（预防性）**：当前配置下不触发，但保护来自**运营配置状态**（任何一次给 PA 开 guild 频道都会解除它），而不是代码门控；一旦解除，同频道其他 bot（告警 / 集成）的消息即进入 PA 上下文 = `pa_alert_contamination_case` 家族。显式 `channels.discord.allowBots: false` 在不触发时是 no-op |
| Chat-driven setup（#158120 / #157447 / #157947） | owner 可在聊天里直接交 API key / 配置改动 / 技能编辑，agent「stop refusing or arguing over ordinary requested work」，仍由 tool policy / sandbox / approvals 决定是否确认 | prompt 层语气变化 + 经 Gateway 配置面执行；Gateway 配置工具不在 `proxy_filters.ALLOWED_TOOLS`（16 项）。`exec` / `write` / `edit` 在白名单，PA 本就能改文件 = 风险面未新增，语气由 SOUL.md 约束 | 登记不入；升级当日 WhatsApp 实测时顺带看 PA 对「改配置」类请求是否变得不加确认（原则 #13） |
| Voice 只读查询不再口头确认（#159548 / #159474 / #156151） | Talk / Discord voice / FaceTime / Twilio | 仅语音通道 | 我方无语音通道 → 登记不入 |
| Headless nodes 默认开启自动更新（#160790） | 「headless nodes with default plugins activate automatic updates」 | 作用于 `nodeHost.autoUpdate`（9.6 已有该配置面），即 node host | 我方只运行 Gateway、不运行 node host → 登记不入 |

**Tool Search 门控复查（24.5 跟踪点 2）**：9.7 的 `resolveAgentToolSearchRuntimeConfig` 函数头与 9.6 **逐字相同**（仍只在
`model.toolSearchMode === "tools"` 或 local-model lean 时注入）→ 门控未放宽，前置 C 第 14 项维持「预防性」。

**集成面登记（非自主行为，不入前置 C，进 7.4 升级后验证）**：「Provider compatibility: clamp completion tokens to the remaining context
window on proxy-style OpenAI-compatible endpoints」（#85889）——我方 `qwen-local` 正是指向 :5002 的 OpenAI 兼容代理，而 adapter
原样透传 Gateway 给出的 `max_tokens`（缺省才补 4096）→ 升级后长会话的 `max_tokens` 可能被按「上下文窗口 − prompt」收紧。判定条件位于
压缩 worker bundle 内，本次未追踪到 → 不在 dev 下结论，改为升级当日核对 proxy 日志里的 `max_tokens` 实际值与 `finish_reason=length` 比例。

**前置 B 新事实（dist 实证）**：9.7「Upcoming deprecations」把 `openclaw/plugin-sdk/config-runtime`、`channel-message`、`infra-runtime`
列为 **removal pending after 2026-10-01**，并写明「removal-pending entries stay until supported external plugin migration is verified」。
weixin **2.4.9**（仍为 latest）的包内 import 统计：`infra-runtime` **4 处** / `config-runtime` **1** / `channel-message` **1** = 三个都在用。
含义：现在不会断（上游等外部插件迁移），但**真移除的那个版本之后，未迁移的 weixin 插件会加载失败**——升级时须核对目标版本是否已移除这三个子路径、
weixin 是否已发迁移版本。

**持有成本复测**：weixin 最新仍 **2.4.9**（09-17），peer 仍 `>=2026.5.12` → 4.27 上限 2.4.4，落后 **4 个已发布版本 / 102 天**；
`@openclaw/whatsapp@2026.9.7` + `@openclaw/discord@2026.9.7` peer `>=2026.9.7` 锁步再证；4.27 仍未 deprecate（156 天）。

**收益侧（诚实登记，不改结论）**：
- **Update safety（#158163）**：更新前备份每一个 state / agent 数据库、回滚时恢复、快照清理失败时在 schema 变更前停下——上游第一次把
  「升级前快照」做进更新路径。**但对我们的单向门帮助有限（推断，未 dist 实证）**：4.27 的状态仍是迁移前的文件形态，这项备份保护的是
  「数据库 → 数据库」的 schema 迁移，而 4.27 → 9.x 的第一跳是「文件 → 数据库」；回到 4.27 需要的是迁移前的文件。另，我方 SOP 走
  `npm install -g` + `doctor`，不是托管的 `openclaw update` 路径，该路径是否同样快照未核实 → **7.1 全量 tar 快照仍是唯一回滚依据，不因本项降为可选**。
- 「Older installs: Doctor recovers retained plugin sources that blocked Gateway startup after long upgrade jumps」——直接对准长跳升级（4.27 正是长跳）。
- 「Upgrades from 2026.9.5: managed updates no longer always roll back with a stack overflow」= 9.5 起跳的托管更新在 9.7 之前**每次都回滚**
  → **方案 B（中间版本）第五次再证不可取**。
- 「macOS keeps saved Gateway runtime pins instead of replacing them automatically」——与前置 A「核实服务 Node 未被 updater 替换」同向缓解；
  前置 A 的核对仍保留（以实测为准）。
- Restart continuity（进行中的 worker turn 跨 Gateway 重启存活，与 V37.8.13 宕机恢复同源）/ Gateway responsiveness 继续把工作移出主线程。

### 25.5 结论与建议：**继续 hold（判据 ❌🔴✅）+ 前置 C 第 15 项 + 前置 B weixin SDK 子路径核对 + 预注册「新默认自主行为」判定口径**

- **方案 A（推荐，不变）**：hold 4.27。三条判据与第十三次逐项相同；本节新开是为了把一项新默认行为和一项新插件兼容事实落进 SOP，不是结论变化。
- **🔴「新默认自主行为」判定口径（本节预注册，消除 22.5 / 24.5 措辞歧义，日落法 #34 自适用）**：日落规则的追加条件里「无新默认自主行为」
  须按以下口径判定——**同时满足**才算「出现」并触发新开节：(a) **dist 源码核实的代码级默认翻转**（只有文档宣称、代码未变不算；24.4 的
  Tool Search 属此类）；(b) **落在我方实际使用的面**（WhatsApp / Discord / weixin / PA 白名单工具 / cron / session / provider 链）。只满足 (a)
  而不在我方面上的（Cloud workers / Desktop / Telegram / Voice / node host）**登记不入、不触发新开节**。按此口径，本节由 #157091 触发
  （代码级 `?? true` + Discord 是我方推送主通道）。
- **tripwire [2/6]**：43/50，剩 7；4 周窗合计 12 个 tag = 3/周 → 约 2–3 周内（预计 10-19 或 10-26 周一 09:10 的运行）触发。
  **触发日处置沿用 23.5 预注册**（改口径 / 调阈值 / 接受每周告警三选一，当日按数据决定），本节不重写、不预先改机器。
- **下次跟踪点**：
  1. **下一个 stable 发布时**：(a) 走 19.8 **修订后**协议核对 ①（行内引用分支仍是唯一可判路径）；(b) 记与 9.7（09-30 03:38Z）的间隔判 ②——
     ≥ 14 天 → ✅，< 7 天 → 🔴，之间 → 🟡，**同时记 4 周窗滚动速率**；(c) `engines.node` 复核 ③；(d) 按 22.5 日落规则 + 本节预注册的
     判定口径决定「追加段」还是「新开节」（三项全同 = ① 仍 DIRTY 且 ② 仍 🔴 且 ③ 区间不变，且按本节口径无新默认自主行为 → 只在本节末追加
     「25.6 追加读数」，不新开评估节、不重置 LAST_EVAL_DATE；追加读数仍走 19.8 协议，不得简化为裸 grep）。
  2. **weixin SDK 子路径**：每个 stable 复查三个 removal-pending 子路径是否真被移除、weixin 是否发了迁移版本（命令见前置 B）。
  3. **Discord / Tool Search 门控**：下一个 stable 复查 `allowBots` 默认值与 `resolveAgentToolSearchRuntimeConfig`；若后者门控放宽到
     自定义 provider，第 14 项由「预防性」升为「必须」。
  4. **19.5 持有成本**每次复测（本次 4 版 / 102 天；credential-prompt 弃用 11-30 到期后记录 weixin 兼容性）。
  5. 前置 C 现为 15 项。
- **方案 B（中间版本）**：仍不可取（锁步 9.7 再证；9.5 起跳的托管更新在 9.7 之前每次都回滚）。
- **方案 C（若用户决定现升）**：在 7.0 三项前置之上，前置 A 用 9.7 区间（= 9.6 = 9.5 = 9.4 = 9.3）+ 升级后 Node/服务环境核对；前置 B 加 weixin
  SDK 子路径核对；前置 C 现为 15 项（第 13 / 14 / 15 项须在首次启动前显式关闭）；7.4 加 `max_tokens` 核对；升级为 migration-bearing，
  **自动回滚不适用，7.1 全量快照必做**。

**LAST_EVAL_DATE 更新至 2026-10-02**（第十四次评估完成，重置时间 tripwire）。下次触发 = 任一 tripwire 跳红（[2/6] 预计约 2–3 周内，
处置沿用 23.5 预注册），或下一个 stable 发布时的判据 ①/②/③ 跟踪（① 走 19.8 修订后协议；三项全同且按本节口径无新默认自主行为则追加读数不新开节）。

### 25.6 追加读数（2026-10-05，2026.9.8 stable——25.5 预设「下一个 stable」到期；三项判据全同且无新默认自主行为 → 按日落规则追加、不新开节、不重置 LAST_EVAL_DATE）

> 触发：2026.9.8 于 2026-10-03 02:08Z 发布为 latest（beta 指针同步 9.8；extended-stable 由 8.34 上移 8.35）。按 25.5 跟踪点 1 的 (a)–(d) 执行；
> 方法沿用「代码即事实」：`npm pack` 9.7 / 9.8 + `@openclaw/discord@2026.9.8` → 19.8 协议 + dist 函数体对照 + engines + npm 元数据。

- **(a) 判据 ①**：走 19.8 修订后协议——六点读数 叙述 12 / 带描述 PR 0 / 裸 PR 35 / 语义量 12 / 行内引用 16 → 按门槛不可判；按 19.8 本日追加的
  「hotfix 规模 stable」分支（自述「35 in-range PRs + 0 retained seed-only」+「No intentional capability changes」）内容直判 → **DIRTY 2**
  （「tolerate transient SQLite contention」/「refuse unsafe Windows 2026.9.4 schema transitions」= Update/Doctor 弧线仍在加固）→ ❌，连续干净
  计数仍 0（连续第九个不干净的 stable）。
- **(b) 判据 ②**：9.7（09-30 03:38Z）→ 9.8（10-03 02:08Z）间隔 **2.94 天** → 🔴 状态不变；4 周窗（09-07 → 10-05）主线 6 个 stable（9.3–9.8）
  = 1.5/周，维护线 7 个 tag（6.35 / 7.33 / 7.34 / 7.35 / 8.33 / 8.34 / 8.35），合计 13 个 tag / 4 周 ≈ 3.25/周（第十四次为 12 个）。
- **(c) 判据 ③**：9.8 `engines.node` = `>=24.16.0 <25 || >=26.1.0`，与 9.7 / 9.6 / 9.5 / 9.4 / 9.3 **逐字相同（六版未变）**，Mac Mini 26.5.0 仍在区间 → ✅。
- **(d) 新默认自主行为（按 25.5 预注册口径 (a)×(b)）**：9.8 自述「No intentional capability changes; this release is a focused reliability and
  recovery hotfix」；dist 核实 `resolveAgentToolSearchRuntimeConfig` 函数体 9.7 ↔ 9.8 **逐字节相同（564 字符）**，`@openclaw/discord@2026.9.8` 仍
  `allowBots ?? true`（第 15 项继续成立，无新翻转）；Highlights 六条全部落在 Update/Doctor 恢复、容器内 Gateway 单实例、Anthropic 后台命令 turn、
  Codex、Windows、Telegram/Sandbox——无一项是落在我方面上的代码级默认翻转 → **无新默认自主行为** → 日落规则四条件全满足 → 本节追加读数。
- **weixin SDK 子路径（跟踪点 2）**：9.8 `package.json` `exports` 仍导出 `./plugin-sdk/config-runtime` / `./plugin-sdk/channel-message` /
  `./plugin-sdk/infra-runtime`（三个 removal-pending 子路径均未真移除）；weixin 最新仍 2.4.9（09-17），peer `>=2026.5.12` 不变 → 前置 B 核对项状态不变。
- **持有成本 / tripwire**：4.27 → 9.8 精确 **42 个 minor stable**（主线 9.x 8 个）；check_upgrade dev 实跑 **[2/6] 45/50（剩 5）**，按 4 周窗 13 tag 的
  节奏预计 **10-12 或 10-19 周一 09:10 的运行触发**（较 25.5 估计的「2–3 周」略提前），处置沿用 23.5 预注册、不预先改机器；4.27 仍未 deprecate（发布 159 天）。
- **收益侧登记（不改结论）**：9.8 修的是 9.x 更新链/Doctor 自身（维护租约在瞬态 SQLite 争用下保留、Windows 9.4 schema 迁移拒绝不安全转换、Telegram
  退役绑定只归档已核实为空的、容器内防止重复 Gateway）= 方案 B 第六次再证：中间版本的更新链仍在被后一版修。
- **结论**：继续 hold（❌🔴✅ 与第十四次相同）；**LAST_EVAL_DATE 保持 2026-10-02**；下次跟踪点同 25.5（下一个 stable 发布时核对 ①②③ + 口径；
  hotfix 规模 stable 按 19.8 本日修订分支判 ①；tripwire [2/6] 触发日按 23.5 处置）。

### 25.7 追加读数（2026-10-12，2026.9.9 / 2026.10.1 / 2026.10.2 三个 stable——25.5 预设「下一个 stable」到期；三项判据全同且按 25.5 口径无新默认自主行为 → 按日落规则追加、不新开节、不重置 LAST_EVAL_DATE）

> 触发：9.8 之后 9 天内连发三个 stable：**2026.9.9**（10-08 09:38Z，hotfix）/ **2026.10.1**（10-10 22:45Z，新 minor 线，396 个 PR）/
> **2026.10.2**（10-12 05:28Z，Highlights 首条是修 10.1 自己的升级路径）。周一开工按原则 #1 触发，按 25.5 跟踪点 1 的 (a)–(d) 对三版逐一执行。
> 方法沿用「代码即事实」：`npm pack` 9.8（对照）/ 9.9 / 10.1 / 10.2 + `@openclaw/ai`、`@openclaw/discord`、`@openclaw/whatsapp` 的 9.8 与 10.2 +
> `@tencent-weixin/openclaw-weixin` 2.4.9 与 2.4.10 → 19.8 协议 + dist 函数体对照 + engines + npm 元数据。

- **(a) 判据 ①**（三版六点读数已追加进 20.4 表）：
  - **9.9**：叙述 10 / 带描述 PR 0 / 裸 PR 14 / 语义量 10 / 行内引用 15 → 按门槛不可判；自述「14 in-range PRs + 0 retained seed-only PRs」+
    「No intentional capability changes beyond enabling the already-advertised GPT-6.1 Sol model on the managed Codex runtime」。hotfix 分支是否适用有一处边际
    （自述含一项 Codex 能力变更，不在我方面上）；**结论不依赖这个选择**：适用 → 内容直判命中 1（「bind session creation to the physical SQLite store identity」）→ DIRTY；
    不适用 → rc=3 不可判、不计入任一侧。两种情况下连续干净计数都不会 +1。
  - **10.1**：叙述 32 / 0 / 396 / 32 / 225 → 可判（仅行内引用过门槛）→ **DIRTY 28**：「imported retained session receipts and legacy entry state before
    SQLite migration」/「recovered interrupted database workers and Doctor migrations」/「migrated unscoped WhatsApp credentials through Doctor」/
    「migrated embedding caches in bounded batches」；弃用段 14 项到达移除目标日（文案仍标 removal-pending）、8 项开始告警。
  - **10.2**：6 / 0 / 85 / 6 / 82 → 可判 → **DIRTY 1**（「the SQLite worker launch error hidden behind a TypeError」）。
  - → ❌，连续干净计数仍 0（9.9 / 10.1 / 10.2 = 连续第十至十二个不干净的 stable）。
- **(b) 判据 ②**：9.8 → 9.9 **5.31 天** / 9.9 → 10.1 **2.55 天** / 10.1 → 10.2 **1.28 天** → 🔴 状态不变；4 周窗（09-14 → 10-12）主线 7 个 stable
  （9.5 / 9.6 / 9.7 / 9.8 / 9.9 / 10.1 / 10.2）= **1.75/周**，维护线 6 个 tag（7.33–7.35 / 8.33–8.35），合计 13 个 tag / 4 周（与 25.6 同）。
- **(c) 判据 ③**：9.9 / 10.1 / 10.2 的 `engines.node` 均为 `>=24.16.0 <25 || >=26.1.0`，与 9.3 起**九版逐字相同**（9.3–9.9 七版 + 10.1 / 10.2）；Mac Mini 26.5.0 仍在区间 → ✅。
- **(d) 新默认自主行为（按 25.5 预注册口径 (a)×(b)）**：

| 候选 | 上游声明 | dist 实证 | 结论 |
|------|---------|----------|------|
| Provider-native compaction 默认（10.2，#168164） | 「Defaulted OpenAI and Anthropic API-key routes to provider-native compaction」 | `@openclaw/ai@2026.10.2` 的 `resolveOpenAIResponsesServerCompactionPlan` 只在 `allowsResponsesStore` 且 `provider === "openai"`（或显式 `responsesServerCompaction: true`）时开启；`resolveAnthropicServerCompactionPlan` 只在 `api === "anthropic-messages"` 且直连 Anthropic 时开启。我方 `qwen-local` 是指向 :5002 的 `openai-completions` 自定义 provider，两条门控都不经过 | 不在我方面上 → 登记不入 |
| Migrated existing agents to local Claws（10.1，#162329） | 「Migrated existing agents to local Claws」 | `claws migrate` 只从 `claws-cli` / `claws-migrate-cli` 两个 CLI 入口调用（无 Doctor、无启动路径调用方），执行前要求确认；整个命令面受 `OPENCLAW_EXPERIMENTAL_CLAWS=1` 门控（docs/cli/claws.md：「Claws are experimental」） | 手动命令 + 实验开关，非默认 → 登记不入 |
| Sealed immutable installation generations（10.1，#163799 / #164306） | 「Adopted sealed immutable installation generations with activation and recovery support」 | docs/reference/team-immutable-update-design.md：由 `openclaw update` 下的显式 adoption 子命令启用，activation 需要 cgroup v2 与 native systemd | macOS launchd + `npm install -g` 路径不经过 → 登记不入 |
| 插件独立 state 与 ingress 队列（10.1，#165063） | 「without changing trust requirements for privileged capabilities」 | 隔离边界调整，不是自主行为 | 登记不入 |

  复查（25.5 跟踪点 3）：`resolveAgentToolSearchRuntimeConfig` 在 10.2 与 9.8 **逐字节相同（564 字符）** → 前置 C 第 14 项维持预防性；
  `@openclaw/discord@2026.10.2` 仍为 `allowBots ?? true` → 第 15 项继续成立。→ **无新默认自主行为** → 日落规则四条件全满足 → 本节追加读数。

- **前置 B 跟踪点兑现（25.5 跟踪点 2）**：**10.1 真删除了三个 removal-pending 子路径**——`package.json` 的 `exports` 不再有 `./plugin-sdk/config-runtime` /
  `channel-message` / `infra-runtime`，`dist/plugin-sdk/` 下对应的 `.js` 也已不存在（同版另删 `command-auth` / `channel-lifecycle` / `channel-reply-pipeline` /
  `discord` / `telegram-account`；9.8 → 10.1 共删 8 个导出、零新增）。10.1 的弃用段并没有把这三项写成「已移除」——**changelog 说 removal-pending，包里已经没有了**，
  判断以包内容为准、不以文案为准（与 24.4 Tool Search「文档宣称 ≠ 代码行为」同族，方向相反）。weixin **2.4.10**（10-11 01:02Z，10.1 发布后约 2 小时）是迁移版本：
  改为导入 `channel-outbound` / `channel-ingress-runtime` / `config-mutation` / `temp-path`，只在 `ERR_PACKAGE_PATH_NOT_EXPORTED` 时回退旧 `channel-message`；
  其全部 `openclaw/plugin-sdk/*` 导入在 10.2 与 9.8 的 exports 中均可解析，而 2.4.9 在 10.2 上缺 4 个子路径（`channel-message` / `command-auth` / `config-runtime` /
  `infra-runtime`）。→ 前置 B 原位加注：**目标 ≥10.1 时 weixin 须 ≥2.4.10，且与 core 在同一升级窗口安装**。peer 仍 `>=2026.5.12`。
- **集成面登记（非自主行为，进 SOP）**：10.1「migrated unscoped WhatsApp credentials through Doctor」——`@openclaw/whatsapp@2026.10.2` 的 doctor contract
  把 legacy 共享根（`resolveOAuthDir` = `~/.openclaw/credentials`）下的 Baileys 凭据文件移入 `credentials/whatsapp/default/`，保留 `.migrated` 备份；
  两套凭据不一致或不完整时两套都保留并告警，不自动选择。我方 4.27 的凭据实际在哪一层 dev 无法核实（原则 #33）→ 7.2 加升级前布局记录、7.4 加 Doctor 输出核对。
  凭据是第六次评估 R1 的核心面（丢失 = 重新链接撞设备限流 408），故写进 SOP 而不是只在本节登记。
- **持有成本 / tripwire**：4.27 → 10.2 精确 **45 个 minor stable**（主线 36 / 维护线 9）；weixin 最新 **2.4.10**，4.27 上限仍是 2.4.4 → 落后 **5 个已发布版本 / 112 天**
  （2.4.7 从未发布）；`@openclaw/whatsapp` 与 `@openclaw/discord` 2026.10.2 peer `>=2026.10.2`，锁步再证；4.27 仍未 deprecate（发布 166 天）。check_upgrade
  dev 实跑 **[2/6] 48/50（剩 2）**——今日 09:10 那次运行时 10.2 尚未发布，计数应为 47。按 4 周窗 13 个 tag 的节奏，**预计 10-19 周一 09:10 的运行触发**。
  触发日处置沿用 23.5 预注册（改口径 / 调阈值 / 接受每周告警，三选一），本节不预先改机器，只把当日要用的读数先备好：tripwire 计数 48（含 3 个 -N patch 与
  9 个维护线 tag）/ 不含 -N 的 stable 45 / 主线 minor 36——若选「改口径」改为主线 minor，按 1.75/周约 8 周后才到 50。
- **收益侧登记（不改结论）**：10.2「Updates from 2026.10.1: the first upgrade from stable 2026.10.1 now completes cleanly」= 10.1 自己的升级链在 10.2 才修好 →
  **方案 B（中间版本）第七次再证不可取**；10.1「restored stop, restart, and update on macOS Monterey when launchctl denies PID domains」与「stopped slow macOS
  Gateway startup after reboot from triggering repeated restarts」与 V37.8.13 宕机恢复同源；10.2 的跨 chunk 凭据遮蔽与 Anthropic 前缀缓存稳定对我方 provider 链无直接收益。
- **结论**：继续 hold（❌🔴✅ 与第十四次相同）；**LAST_EVAL_DATE 保持 2026-10-02**；下次跟踪点同 25.5（下一个 stable 发布时核对 ①②③ + 口径；hotfix 规模
  stable 按 19.8 修订分支判 ①）+ **tripwire [2/6] 触发日（预计 10-19）按 23.5 处置**。

---

## 第二十六节：第十五次评估（2026-10-20，tripwire [2/6] 触发日 + 2026.10.3 / 10.4 / 10.5 三个 stable——23.5 预注册的触发日处置与 25.5 预设「下一个 stable」同日到期；dist 实证 owner-conversation automation repair 默认开 = 新默认自主行为 → 按日落规则新开节）

> 触发：10-19 周一 09:10 的 check_upgrade 运行时，现行口径版本差距已是 **52 / 50**（25.7 之后新增 10.3 / 10.4 / 9.33 / 10.5 四个 stable）→ tripwire [2/6] 触发；
> 同时 25.5 跟踪点 1 预设的「下一个 stable」已到。周二开工按 23.5 预注册处置：(a) 先按判据走一次正式评估，(b) 若仍 hold 当日决定计数口径。
> 方法沿用「代码即事实」：`npm pack` 10.2（对照）/ 10.3 / 10.4 / 10.5 / 9.33 + 10.1 / 9.9 / 9.8 / 9.7 / 4.27（追溯）+ `@openclaw/ai` 10.2 与 10.5 +
> `@openclaw/discord`、`@openclaw/whatsapp` 10.5 → 19.8 协议 + dist 函数体对照 + engines + npm 元数据 + **本节新增的 docs 默认值增量对比**（26.4）。

### 26.1 一句话结论

**继续 hold**（判据 ❌🔴✅ 与第十四次逐项相同）。新开节不是因为判据变化，而是两件事：
(1) tripwire [2/6] 触发日，按 23.5 预注册三选一，用户选「改口径」——计数改为主线 minor stable，读数 52 → 39；
(2) dist 实证的新默认自主行为：**owner-conversation automation repair 默认开**，而 `cron` 在 PA 白名单内，PA 从 WhatsApp 对话建的 openclaw cron 任务失败时，
Gateway 会往 PA 主会话注入一个修复回合。另附一处对 25.7 的**更正**：这段代码自 10.1 起就在，只是 10.1 的 changelog 一个字没写，25.7 的候选只从 changelog 生成，因此漏掉。

### 26.2 上游现状（2026-10-20 实证）

- latest **2026.10.5**（10-18 21:16Z；1,985 个 in-range PR，contribution record 范围是 `8ea8bb11..2c823ccb` 而非 `v2026.10.4..`，即一条较长开发线的合入）；
  **2026.10.3**（10-13 13:43Z，79 个 PR，Highlights 前五条全是 update / Doctor 自身修复）；**2026.10.4**（10-15 23:58Z，61 个 PR，自述「Stability patch for 2026.10.3
  with no new features or configuration changes」）。
- beta 指针 **2026.10.10-beta.2**（10-19）；extended-stable 由 8.35 上移到 **9.33**（10-15 10:05Z，范围 `v2026.9.9..`）= 维护线整体换到 9.x。
- `@openclaw/whatsapp` / `@openclaw/discord` 2026.10.5 peer `>=2026.10.5`，锁步再证；`@tencent-weixin/openclaw-weixin` 仍 **2.4.10**（10-11），peer `>=2026.5.12`。
- 4.27 仍未 deprecate（2026-04-29 发布，174 天）。

### 26.3 三条收敛判据逐一核对

- **判据 ①**（三版六点读数已追加进 20.4 表）：
  - **10.3**：叙述 0 / 带描述 PR 0 / 裸 PR 79 / 语义量 0 / 行内引用 72 → 可判（仅行内引用过门槛）→ **DIRTY 4**：「honor Windows permissions for SQLite recovery snapshots」/
    「route migrated-no-rollback failures to `openclaw update repair`」/「clear repaired migration warnings」/「unblock repairs while data migrations are pending」。
  - **10.4**：0 / 0 / 61 / 0 / 47 → 修订后门槛仍不可判（47 < 50）；19.8 hotfix 分支**三个条件全满足**（自述 61 in-range + 0 retained seed-only +
    「no new features or configuration changes」，没有 9.9 那样的边际）→ 内容直判命中 1（「candidate validation no longer amplifies private SQLite snapshots on live
    installs, older drivers stop reading candidate-migrated state」）→ **DIRTY 1**。
  - **10.5**：206 / 0 / 1985 / 206 / 1222 → 原门槛即可判 → **DIRTY 21**：「Faster, lighter Gateway … far less SQLite work per turn」/「SQLite deadlocks and stalls」/
    「Doctor migrations: commit transcript archive migration per batch, preserve SQLite files and markerless legacy cron ownership」/「Doctor data safety: Doctor refuses
    retired state before migrating the database」。
  - → ❌，连续干净计数仍 0（10.3 / 10.4 / 10.5 = 连续第十三至十五个不干净的 stable）。维护线 9.33 的协议读数 21 / 0 / 65 / 21 / 53 → 可判、0 命中；按历次惯例判据 ①
    只看主线（维护线是给旧 minor 的回补，不能证明主弧线收尾），登记不计入。
- **判据 ②**：10.2 → 10.3 **1.34 天** / 10.3 → 10.4 **2.43 天** / 10.4 → 10.5 **2.89 天** → 🔴 状态不变；4 周窗（09-22 → 10-20）主线 9 个 stable
  （9.6 / 9.7 / 9.8 / 9.9 / 10.1 / 10.2 / 10.3 / 10.4 / 10.5）= **2.25/周**（历次最高，25.7 为 1.75/周），维护线 4 个 tag（8.33 / 8.34 / 8.35 / 9.33），合计 13 个 tag / 4 周。
- **判据 ③**：10.3 / 10.4 / 10.5 的 `engines.node` 均为 `>=24.16.0 <25 || >=26.1.0`，与 9.3 起**十二版逐字相同**（9.3–9.9 七版 + 10.1–10.5 五版）；Mac Mini 26.5.0 仍在区间 → ✅。

### 26.4 新默认行为核实（+3 项）+ 一处更正 + 候选来源补 docs 对比 + 集成面 + 持有成本 + 收益侧

按 25.5 预注册口径（(a) dist 源码核实的代码级默认翻转 × (b) 落在我方实际使用的面）逐项核实。候选来自 changelog **与** 26.4 新增的 docs 默认值对比的并集：

| 候选 | 来源 | dist 实证 | 结论 |
|------|------|----------|------|
| Owner-conversation automation repair（10.5 Changes「Automation repair」，#161007 / #162702 / #162772） | 10.5 changelog；10.1 起自带 docs「Repair is on by default」 | `failure-alerts` 模块 10.1 起有 `failure-repair` 分支（9.9 / 9.8 / 9.7 没有）：任务有 owner 会话 + announce 模式 + 非 command 任务 + 失败达阈值 → 向 owner 会话发修复请求，「as an ordinary agent turn」在该会话的 transcript / workspace / 工具策略下运行，可以修改 workspace 里的脚本或说明文件，回复走该会话路由；10.5 扩到一次性任务终态失败。全局 `cron.failureAlert.enabled: false` → `resolveFailureAlert` 返回 null，repair 分支不进（per-job `failureAlert` 对象会重新打开） | (a)+(b)：`cron` 在 PA 白名单 16 工具内，PA 从对话建的任务 owner 会话就是 PA 主会话 → **前置 C 第 16 项** |
| Exec 空输出成功的完成事件（`tools.exec.notifyOnExitEmptySuccess`） | 10.5 docs「Defaults to true for chat channels」 | 4.27 只在显式 `true` 时开（默认 false）；10.2 与 10.5 的 `resolveNotifyOnExitEmptySuccess` 逐字相同：未设置时 `normalizeChatChannelId(messageProvider) !== null` → 聊天通道默认 true。10.5 同时把完成事件由「system event + heartbeat 唤醒」改为「session event 按普通回合处理」。同包 schema 帮助文字仍写「default: false」——以代码为准 | (a)+(b)：`exec` 在 PA 白名单，WhatsApp 是聊天通道 → **前置 C 第 17 项**（显式 false 恢复 4.27 语义） |
| 多 agent 入站无 binding 时不再取第一个 agent（10.5 docs concepts/multi-agent.md） | docs | 4.27 `resolveDefaultAgentId` = `agents.find(a => a.default) ?? agents[0]`；10.x `resolveAgentRoute` 兜底 = 恰好一个 `default: true` → 唯一 agent → 否则抛 `AgentSelectionRequiredError`（消息不分发，报错提示加 channel-wide binding）；10.2 与 10.5 路由模块逻辑相同。Doctor 对「多 agent、无 owner」的旧配置自动填 `agents.defaults.systemAgent.agentId`：唯一的 `default: true`，否则 `main`（**26.6 实跑补全**：直跳时 Doctor 另按 agents.list 顺序把 binding 补给第一个 agent，经桥接版本时不补；以 26.6 表为准） | (a)+(b)：我方多 agent 且 WhatsApp 无显式 binding，4.27 现落在 agents.list 第一个（unfinished [9] 记录为 research）→ **前置 C 第 18 项** |
| cua-computer 默认加载 Gateway policy（10.5 docs） | docs | macOS 的默认集成依赖 app-owned daemon（Mac app）；我方 npm 全局 + launchd，未装 app | 不在我方面上 → 登记不入 |
| Discord / Telegram 默认 `progress` 流式草稿（#166861 / #168032） | changelog + docs | 只作用于 Discord 上的 agent 会话；我方 Discord 只做 notify 推送，guild 入站被 `groupPolicy=allowlist` + 空 `groupAllowFrom` 拦截 | 不在我方面上且非自主行为 → 登记不入 |
| 自定义 `openai-completions` + `reasoning: true` 默认发 `reasoning_effort`；loopback 端点请求 `stream_options.include_usage` | docs | adapter.py 以白名单重建请求体（model / messages / max_tokens / temperature / tools / tool_choice / stream），两个字段都被丢弃 | 对我方无效 → 登记不入（判断依据由守卫钉住） |

复查（25.5 跟踪点 3）：`resolveAgentToolSearchRuntimeConfig` 在 10.5 与 10.2 **逐字节相同** → 前置 C 第 14 项维持预防性；`@openclaw/discord@2026.10.5` 仍为 `allowBots ?? true` → 第 15 项继续成立。

**更正（25.7）**：候选 1 的代码自 10.1 起就在，10.1 自带 docs 已写「Repair is on by default」，但 10.1 的 changelog 没有写；25.7 的候选只从 changelog 生成，所以漏掉。
候选 2 同类（4.27 → 10.2 之间某版翻转，10.2 → 10.5 两版相同，历次评估都没有覆盖）。这是第三种方向的「文档 ≠ 代码」：24.4 是文档说开、代码没开；25.7 是 changelog 说待移除、
包里已经删了；这次是代码先发、changelog 后写。25.7 的结论（「无新默认自主行为」）就 10.1 而言不成立，此处如实更正，不改写 25.7 原文。

**方法补丁：候选来源加 docs 默认值增量对比**。两版自带 docs 逐文件对比，只取新增行里含「by default / defaults to / default: true」的句子，落在我方面上的加 ★。
实测 9.9 → 10.1 产出 60 条（★ 23），漏掉的 repair 就在 ★ 里；10.2 → 10.5 产出 75 条（★ 23）。命令块（替换 PREV / TARGET 后整段粘贴）：

```bash
PREV=2026.10.2 && TARGET=2026.10.5 && WORK=$(mktemp -d) && cd "$WORK" && npm pack openclaw@$PREV openclaw@$TARGET >/dev/null 2>&1 && PREV=$PREV TARGET=$TARGET python3 - <<'PYDOC'
import os, re, sys, tarfile
def docs(v):
    t = tarfile.open(f"openclaw-{v}.tgz")
    return {m.name[13:]: t.extractfile(m).read().decode("utf-8", "replace").splitlines() for m in t.getmembers() if m.isfile() and m.name.startswith("package/docs/") and m.name.endswith(".md")}
old, new = docs(os.environ["PREV"]), docs(os.environ["TARGET"])
pat = re.compile(r"(?i)\b(on by default|enabled by default|by default|defaults? to|default:\s*`?(true|on|enabled))")
ours = re.compile(r"(?i)whatsapp|discord|weixin|\bcron\b|automation|heartbeat|\bexec\b|message tool|binding|openai-completions|custom provider|\bsession")
hits = [(n, l.strip()) for n, ls in sorted(new.items()) for l in ls if l not in set(old.get(n, [])) and pat.search(l)]
mine = [h for h in hits if ours.search(h[0] + " " + h[1])]
print(f"docs_files prev={len(old)} target={len(new)} added_default_lines={len(hits)} on_our_surface={len(mine)}")
for n, l in hits:
    print(("★ " if ours.search(n + " " + l) else "  ") + f"{n}: {l[:160]}")
if not old or not new:
    print("VERDICT=N/A_NO_DOCS")
    sys.exit(3)
PYDOC
```

退出码：`0` = 正常输出候选 / `3` = 某一版没有自带 docs（不可判）。输出只是线索，入不入前置 C 仍按 25.5 口径做 dist 核实。**诚实边界**：只能抓到「docs 写了」的翻转；
代码改了、changelog 与 docs 都不写的翻转仍然抓不到。刻意不做成仓库脚本，理由同 19.8（每次 stable 一次手工执行，自带的命令块已经足够）。

**全量基线（开窗前必做，现在不做）**：逐版本增量已经漏过两次，开窗前须对 4.27 → 目标版本做一次全量 docs 默认值对比（上面命令块的 PREV 改为 2026.4.27）。
2026-10-20 实测 4.27 → 10.5 为 **1,669** 条（★ 431 条；docs 由 470 个文件扩到 1,291 个，绝大多数是重写而不是行为变化）——不是一次评估能核完的量，
且目标版本随上游继续移动，现在核完、开窗时还得重做。故登记为前置 C 的第一个子项，目标版本确定后执行。

**集成面登记（进 SOP 7.4，非自主行为）**：目标版本里 system prompt 的 `## Runtime` 行（agent / session / host / repo / os / node / model / channel / capabilities）
被包在 `OPENCLAW-RELOCATABLE-BOUNDARY` 标记内（`@openclaw/ai` 注释：「Producer-delimited Runtime facts; instructions must remain outside this region」）；
对没有 cacheControl 的 openai-completions 端点，`relocateNonBehavioralRegion` 会把这一行从 system 消息挪到 system 之后的**第一条 user 消息末尾**
（10.2 与 10.5 逐字节相同；4.27 没有这对标记，Runtime 行留在 system 角色）。对我方有两处接缝：
(1) proxy `_capture_conversation_turn` 取**最后一条** user 消息、只剥 `System:` / `Conversation info` 开头的前缀——会话第一回合时首条就是最新，`Runtime:` 行会随用户原话写进
`~/.kb/conversations/`，再经 kb_harvest_chat 进 KB（dmScope 默认 `main` 时 session 字段为 `agent:main:main`，不含手机号；我方实际配置 dev 无法核实）；
(2) `truncate_messages` 超预算时最先丢最旧的非 system 消息，长会话里 Runtime 行最先被丢。两处都只在升级后出现 → 写进 7.4 核对，确认发生后再改 proxy 捕获，
不预先改代码（日落法 #34：不为尚不存在的问题加机制）。

**持有成本 / tripwire**：4.27 → 10.5 精确 **52** 个 stable（现行口径）/ 不含 -N **49** / 主线 minor **39**（维护线 10：6.33–6.35 / 7.33–7.35 / 8.33–8.35 / 9.33；
-N patch 3：5.3-1 / 7.1-1 / 7.1-2）；weixin 4.27 上限仍是 2.4.4，落后 **5 个已发布版本 / 120 天**（2.4.5 于 06-22 把 peer 抬到 `>=2026.5.12`；2.4.7 从未发布）；
whatsapp / discord 锁步再证；4.27 未 deprecate 174 天。

**收益侧登记（不改结论）**：10.3 Highlights 前五条都在修 update / Doctor 自身（卡住的更新、回滚、Doctor 修复时破坏数据）→ **方案 B（中间版本）第八次再证不可取**；
10.4「The Gateway keeps running after the computer sleeps or the system clock jumps」（#170790）与 Mac Mini 睡眠问题（V37.9.327 pmset）同源；10.5 把会话、历史读取移到 worker 线程。

### 26.5 结论与建议：**继续 hold（判据 ❌🔴✅）+ tripwire 计数改为主线口径 + 前置 C 15 → 18**

- **方案 A（推荐，不变）**：hold 4.27。三条判据与第十四次逐项相同；本节新开是为了把一个触发日决定和三项新默认行为落进 SOP，不是结论变化。
- **tripwire [2/6] 触发日处置（23.5 预注册，用户 2026-10-20 选「改口径」）**：check_upgrade.sh 改为只数主线 minor stable，-N patch 与维护线 tag 分桶列出、不计入触发。
  维护线判据 = 第三段 ≥ `MAINT_PATCH_MIN` = 32：维护线实测编号 33–35；主线曾用日序编号（4.29 / 5.28 已出现，理论上限 31），后改为顺序编号（7.1 / 9.9 / 10.5）——
  32 在两种编号下都不会误分（阈值取 30 会在上游回到日序编号时把 5.30 / 5.31 误判为维护线）。触发日三种口径读数：现行 **52** / 不含 -N **49** / 主线 **39**（剩 11）。
  按 4 周窗主线 2.25/周，约 5 周后（11 月下旬）再次触发，届时是主线口径下的真信号，按本节判据再走一次评估。另两个选项未选：调阈值 = 静音一条真信号；接受每周告警 = 每周推一条不带新信息的告警。
- **下次跟踪点**：
  1. **下一个 stable 发布时**：(a) 走 19.8 修订后协议核对 ①；(b) 记与 10.5（10-18 21:16Z）的间隔判 ②（≥ 14 天 → ✅，< 7 天 → 🔴，之间 → 🟡），同时记 4 周窗滚动速率；
     (c) `engines.node` 复核 ③；(d) **候选来源 = changelog 候选 ∪ 26.4 docs 默认值增量对比的 ★ 候选**，再按 25.5 口径 dist 核实；按 22.5 日落规则决定追加段还是新开节
     （三项全同且无新默认自主行为 → 只在本节末追加「26.7 追加读数」（26.6 = 同日实跑定档），不新开评估节、不重置 LAST_EVAL_DATE；追加读数仍走 19.8 协议，不得简化为裸 grep）。
  2. **weixin SDK 子路径**（前置 B）：复查 10.x 是否继续删导出、weixin 是否需要新的迁移版本。
  3. **Discord / Tool Search 门控**：复查 `allowBots` 默认值与 `resolveAgentToolSearchRuntimeConfig`。
  4. **19.5 持有成本**每次复测（本次 5 版 / 120 天；credential-prompt 弃用 11-30 到期后记录）。
  5. 前置 C 现为 **18 项 + 1 项开窗前全量基线**。
- **方案 B（中间版本）**：仍不可取（第八次再证，见 26.4 收益侧）。前置 D 的桥接版本只过不停（Gateway 不在其上运行），不是方案 B。
- **方案 C（若用户决定现升）**：**两段式（前置 D，26.6）**；前置 A 区间同 9.3；前置 B weixin ≥2.4.10 且同一升级窗口安装；前置 C 18 项 + 开窗前全量基线（第 16 / 17 / 18 项须在首次启动前设置或决定）；
  7.2 记录 agents / bindings 与 openclaw cron 任务现状；7.4 加 Runtime 行核对；升级为 migration-bearing，**自动回滚不适用，7.1 全量快照必做**。

**LAST_EVAL_DATE 更新至 2026-10-20**（第十五次评估完成，重置时间 tripwire）。下次触发 = 任一 tripwire 跳红（[2/6] 按主线口径预计 11 月下旬），
或下一个 stable 发布时的判据 ①/②/③ 跟踪（① 走 19.8 修订后协议；三项全同且按 25.5 口径无新默认自主行为则追加读数不新开节）。

### 26.6 同日实跑定档：两段式升级路径 + 多 agent 归属（2026-10-20，Mac Mini 实测驱动，不是追加读数）

**触发**：同日用户在 Mac Mini 跑了 7.2 的两条只读命令。agents.list = research / ops / main，三个都没有 `default` 标记，没有 `systemAgent`，`bindings` 为空，`ownership` 未设；
openclaw cron 只有 1 个任务 `session-cleanup-daily`（`enabled: False`、`delivery: announce`、无 session；v22 起已迁到 system crontab，docs/config.md 登记）。
为判断第 18 项在这份配置上的真实结果，读 10.5 的 Doctor 源码时撞见第二件事：升级路径本身有要求，此前十五次评估都没核到。本节两件事都以 **dev 实跑** 为准，不以读码为准。

**1. 第 16 项当前没有对象**：owner-conversation repair 只作用于启用且带 owner 会话的 openclaw cron 任务；现存唯一任务两样都不满足。
仍保留为预防性前置——PA 随时可以从 WhatsApp 新建任务（`cron` 在 PA 白名单）。

**2. 上游要求 7 月前的安装先过桥接版本（→ 前置 D）**

| 版本 | 自带 `docs/install/updating.md`「Upgrading very old versions」 | Doctor 拒绝代码 |
|------|------|------|
| 9.4 / 9.5 / 9.6 | 无此节 | 无 |
| 9.7 / 9.8 / 9.9 | 有：「older than **June** 2026 → upgrade to 2026.9.5 first」 | 有：退役**状态格式**（state-migrations / auth-profile-repair / active-memory 的拒绝文案「Run openclaw doctor --fix on 2026.9.5 before upgrading to latest」） |
| 10.1 / 10.2 / 10.5 | 有：改为「older than **July** 2026」 | 退役**配置键**改为拒绝（`retired-config-formats`：「Config contains retired pre-July-2026 settings」，桥接版本 2026.9.5，含 Discord voice / guild 子键时为 2026.9.7）；退役状态文件不再拒绝，插件安装索引与 `credentials/oauth.json` 只打一行「left unchanged」警告 |

上游原文（10.5）：「OpenClaw supports migrations from formats written by shipped releases on or after July 1, 2026」；对退役状态文件「Current releases leave those retired state files untouched」。
4.27 发布于 2026-04-27 → 适用。直跳的风险分两半：退役配置键会被拒绝并指向桥接版本（响亮）；退役状态文件不导入、原样留着，Doctor 只对其中两类（插件安装索引、`credentials/oauth.json`）在大段输出里打一行警告，不拒绝、不中止，其余（旧 tasks / flows / plugin-state SQLite、6 月前插件 JSON 状态）按上游文档原样留着——后一半就是要求两段式的原因。
桥接配方：Gateway 停止 → 装桥接版本 → `doctor --fix` → 确认导入结果 → 装目标版本 → `doctor --fix` → 启动；第二段用 `npm install -g` 而不是 `openclaw update`（9.5 起跳的托管更新在 9.7 之前每次都回滚，25.4）。
dev 实跑另见：两段 Doctor 各自按网络安装同版本的 `@openclaw/whatsapp`（第一段 2026.9.5，第二段升到 2026.10.5），即前置 B 的官方插件锁步由 Doctor 自动处理；第三方 weixin 不在其中，前置 B 原文不变。

- **与方案 B 的关系**：方案 B 是「停在中间版本运行」，否决理由（插件锁步、中间版本更新链不稳）不受影响；桥接版本只过不停，Gateway 不在其上运行。方案 C 须改为两段式（26.5 已加注）。
- **为什么漏了四次**（第十四次评估 9.7、25.6 的 9.8、25.7 的 9.9 / 10.1 / 10.2、第十五次的 10.3 / 10.4 / 10.5）：这一节不是默认行为翻转，changelog 的 Highlights 也不写——两路候选来源（changelog / docs 默认值增量对比）都覆盖不到。
  **方法补丁**：每次评估另把目标版本的升级路径文档整份与上一版对比（`docs/install/updating*.md`、`docs/gateway/doctor/*.md`、`docs/cli/doctor/*.md`），不只取「by default」句。
  这类文档描述的是升级动作本身，任何改动都直接改变 7.x SOP，不需要先判断是否「落在我方面上」。

**3. 多 agent 归属：dev 实跑结果（→ 第 18 项定档）**

方法：dev 装 Node 24.16（官方 tarball，SHA256 核对）+ openclaw 9.5 / 10.5（各自 prefix，`--ignore-scripts`）；fixture 与 Mac Mini 同形（agents.list research / ops / main 无标记 + qwen-local provider + whatsapp 启用），
`HOME` 指向 fixture 跑真 `openclaw doctor --fix --non-interactive`；WhatsApp 入站路由与工作区用 10.5 自带的 `resolveAgentRoute` / `resolveAgentWorkspaceDir` 计算。

| 路径 | Doctor 写入 | WhatsApp 入站 → | 该 agent 的工作区 |
|------|------|------|------|
| 经桥接（9.5 → 10.5），不加标记 | systemAgent / heartbeat = **main**，无 binding | **main**（matchedBy: default） | `~/.openclaw/workspace-main` |
| 经桥接，research 加 `default: true` | systemAgent / heartbeat / authInheritance / talk = research，binding whatsapp `*` → research | research（binding.channel） | `~/.openclaw/workspace` |
| 直跳 10.5，不加标记 | systemAgent / heartbeat = main；binding whatsapp `*` → research；authInheritance / talk = research | research（binding.channel） | `~/.openclaw/workspace` |
| 直跳 10.5，加标记 | 全部 = research | research | `~/.openclaw/workspace` |
| 不跑 Doctor | — | `AgentSelectionRequiredError`（不分发） | research 改用 `~/.openclaw/workspace-research` |

机制（与实跑一致）：9.5 的 Doctor 只在有 `default: true` 时才认定旧 owner，否则只固定第一个 agent 的工作区、盖上 `ownership: explicit`；随后 `runtime.legacy-system-agent-owner` 迁移按「唯一标记，否则 `main`」设 systemAgent / heartbeat。
10.5 直跳时多一步：写配置时按 agents.list 顺序认定第一个 agent 为旧 owner 并补 channel-wide binding——但这一步对 `ownership: explicit` 的配置不生效，所以经桥接后不会再补。
4.27 侧：`resolveDefaultAgentId` = `defaults[0] ?? agents[0]`，schema 接受 `default: boolean` → 给 research 加标记在 4.27 下路由与工作区都不变。

- **结论**：第 18 项的动作从「加 binding」改为「首次 Doctor 前给 research 加 `default: true`」——这是 Doctor 文档写明的保留路径，一个标记同时覆盖入站路由、systemAgent、heartbeat 与工作区；只加 binding 时桥接仍把 systemAgent / heartbeat 交给 `main`。7.4 加归属核对命令。
- **更正**：26.4 表与第 18 项初稿只写了 systemAgent 的 `main` 兜底，没有区分直跳与桥接，且给的动作（加 binding）不完整；以本表为准（26.4 表行已加注，不改写其余内容）。
  同日核对途中还有一次反向误读：曾以为 10.5 的「按顺序认定 owner」会让 Doctor 保留 research，实跑经桥接路径证伪——读码给出的是单条路径，实跑才能看到两段 Doctor 串起来的结果。
- **诚实边界**：fixture 只含 agents / models / whatsapp 的最小配置。Mac Mini 的真实配置若给 agent 写了 `workspace` 或设了 `agents.defaults.workspace`，工作区结果以 7.4 的核对为准；
  我方配置里有没有退役配置键、`~/.openclaw` 下有没有退役状态文件，dev 不可知——前者由第二段 Doctor 拒绝报出，后者由第一段 Doctor 导入，两段的输出都要看。
- **已执行**：同日用户在 Mac Mini 备份 `openclaw.json` 后给 research 加了 `default: true`，7.2 命令复核 `agent: research default: True`、其余两个 agent 与 bindings 不变，Gateway `/health` 200。4.27 下路由与工作区不变，故不需要重启或清 session。
- **不改的**：LAST_EVAL_DATE 仍为 2026-10-20；判据与 26.5 的 hold 结论不变；下一次追加读数的位置改为 26.7。

---

## 第二十七节：第十六次评估（2026-10-27，2026.10.6 / 10.7 两个 stable 触发判据跟踪——第十五次评估 26.5 预设「下一个 stable」到期，且判据 ③ 由 ✅ 变 ❌（10.6 起 engines 收紧为 `>=24.22.1 <25 || >=26.12.1`，Mac Mini 26.5.0 落到区间外）= 日落规则「任一判据状态变化」→ 新开节而非追加读数）

> 触发：周二开工核对上游，10.5（10-18）之后又发 **2026.10.6**（10-22）/ **2026.10.7**（10-24）两个主线 stable + 维护线 9.34（10-24）→ 26.5 跟踪点 1 到期。
> 方法沿用「代码即事实」：`npm pack` 10.5（对照）/ 10.6 / 10.7 / 9.34 / 4.27（追溯）+ `@openclaw/ai`、`@openclaw/discord` 10.5 与 10.7 + `@openclaw/whatsapp` 10.7 + weixin 2.4.10 →
> 19.8 协议 + dist 函数体对照（构建产物的哈希后缀归一化后逐函数比较，不比文件名）+ engines + npm 元数据 + 26.4 docs 默认值增量对比 + 26.6 升级路径文档整份对比 + nodejs.org 发布索引。

### 27.1 一句话结论

**继续 hold（判据 ❌🔴❌）**。新开节的唯一原因是判据 ③ 的状态变化：10.6 起 `engines.node` 由 9.3 以来十二版逐字相同的 `>=24.16.0 <25 || >=26.1.0`
收紧为 **`>=24.22.1 <25 || >=26.12.1`**，Mac Mini 的 Node **26.5.0**（2026-07-24 `brew upgrade node` 所得）落到区间外——③ 的我方侧由 ✅ 变 ❌。
这次收紧的根因**不是 SQLite**（前两次 7.1 WAL 损坏 / 9.3 文本截断都是 Node↔SQLite 耦合），而是 **Node 2026-10 安全发布**：上游 changelog 写明
24.22.1 / 26.12.1「reject TLS chains signed with the compromised certificate keys addressed in the October 2026 Node.js security releases」（#179992），
node-compatibility.md 写明是「the public keys compromised in the October 2026 eMudhra incident」；nodejs.org 发布索引 v24.22.1（2026-10-20）/ v26.12.1（2026-10-21）均标 security。
执行点有三处，不只是 package.json 的声明：10.6+ 的启动守卫 `assertSupportedRuntime`（10.7 dist 原文「openclaw requires Node >=24.22.1 <25, or >=26.12.1.」）、
Gateway 运行时选择（node-compatibility.md「Startup and Gateway runtime selection also enforce the release floors above」）、以及 `openclaw update` 在旧 Node 上的预检拒绝
（「refuses with recovery guidance before installing on an older Node instead of breaking the running install」）。
**动作不等开窗**：Node 安全修复本身就该做（27.5），做完后 ③ 回 ✅。4.27 自身的启动守卫只要求 `>=22.14.0`（4.27 dist 实读），26.12.1 对 4.27 可接受，与 07-24 同款走 restart.sh 验证。

### 27.2 上游现状（2026-10-27 实证）

- latest **2026.10.7**（10-24 07:36Z；自述 49 in-range + 21 retained seed-only = 70 PR；Changes 仅「Google models: add Gemini 4 Argon support」#171852）；
  **2026.10.6**（10-22 12:44Z；293 in-range + 0 seed-only；自述「This patch release contains focused reliability fixes only; it does not introduce new user-facing features」）。
- beta 指针 **2026.10.10-beta.3**（10-21）；extended-stable **2026.9.34**（10-24 11:17Z）。
- `@openclaw/whatsapp` / `@openclaw/discord` 2026.10.7 peer `>=2026.10.7`，锁步再证；`@tencent-weixin/openclaw-weixin` 仍 **2.4.10**（10-11），peer `>=2026.5.12`。
- 4.27 仍未 deprecate（2026-04-29 发布，180 天）。
- Node 侧：nodejs.org 发布索引 v26.12.1（2026-10-21，security）/ v24.22.1（2026-10-20，security）；Mac Mini 26.5.0 发布于 2026-07-08。

### 27.3 三条收敛判据逐一核对

- **判据 ①**（两版六点读数已追加进 20.4 表）：
  - **10.6**：叙述 21 / 带描述 PR 0 / 裸 PR 293 / 语义量 21 / 行内引用 73 → 可判（仅行内引用过门槛）→ **DIRTY 4**：「Data-preserving migrations and backups: Doctor and migration paths now
    refuse malformed or lossy workspace imports … keep deeply nested SQLite backups」/「Windows state and updates: … hide SQLite helper windows during update work」/
    「Doctor and managed plugins: … clear resolved migration warnings」/「SQLite correctness: preserve transaction outcomes when warning handlers throw, settle peer closes after shared-worker refusal」。
    自述 293 in-range ≥ 100 → 19.8 hotfix 分支不适用。
  - **10.7**：13 / 1 / 69 / 14 / 62 → 可判（仅行内引用过门槛）→ **DIRTY 1**：「Safer update activation and recovery: … Windows deep or 8.3 state paths no longer abort onboarding or migration」。
    自述 49 in-range + **21 retained seed-only** → hotfix 分支三条件之一不满足；且行内引用已过门槛，分支无需讨论，结论不依赖分支。
  - → ❌，连续干净计数仍 0（10.6 / 10.7 = 连续第十六至十七个不干净的 stable）。维护线 9.34 协议读数 21 / 0 / 0 / 21 / 23 → 不可判；按历次惯例判据 ① 只看主线，维护线登记不计入。
- **判据 ②**：10.5 → 10.6 **3.64 天** / 10.6 → 10.7 **1.79 天** → 🔴 状态不变；4 周窗（09-29 → 10-27）主线 10 个 stable
  （9.7 / 9.8 / 9.9 / 10.1 / 10.2 / 10.3 / 10.4 / 10.5 / 10.6 / 10.7）= **2.5/周**（历次最高，26.3 为 2.25/周），维护线 4 个 tag（8.34 / 8.35 / 9.33 / 9.34），合计 14 个 tag / 4 周。
- **判据 ③**：10.6 / 10.7 的 `engines.node` = **`>=24.22.1 <25 || >=26.12.1`**（10.5 仍为 `>=24.16.0 <25 || >=26.1.0`；9.3 起十二版相同的区间在 10.6 变动）；
  **Mac Mini 26.5.0 < 26.12.1 → 区间外 → ❌**（由 ✅ 变）。上游侧与我方侧分开记：上游是第三次收紧 Node（7.1 WAL / 9.3 文本截断 / 10.6 证书信任），前两次我方都在区间内，这次不在。
  执行点：package.json `engines` + 启动守卫 `assertSupportedRuntime` + Gateway 运行时选择 + `openclaw update` 预检（上游 changelog #179992 与 node-compatibility.md 10.7 版）。

### 27.4 新默认行为核实（零新增）+ 升级路径文档对比 + 前置 B 复查 + 持有成本 + 收益侧

候选来源 = changelog ∪ 26.4 docs 默认值增量对比。10.5 → 10.7 的 docs 对比只产出 **4** 条新增默认值句（★ 1）；changelog 侧 10.6 自述无新功能、10.7 Changes 仅 Gemini 4 Argon。按 25.5 口径逐项核实：

| 候选 | 来源 | dist 实证 | 结论 |
|------|------|----------|------|
| session 工具 `action: "stop"`（concepts/session-tool.md，★） | docs | 新增的是一个动作能力，不是默认翻转；PA 白名单里的会话工具名 `sessions_spawn` / `sessions_send` / `sessions_history` 在 10.7 dist 仍存在（33 个文件引用 `sessions_spawn`，与 10.5 同），白名单不受影响 | 非默认自主行为 → 登记不入 |
| Telegram DNS 结果顺序 / TTS 超时默认 / `install-cli.sh` 默认 Node 24.22.1 | docs | 前两项不在我方面上；第三项是安装器默认，与判据 ③ 同源 | 登记不入 |
| Gemini 4 Argon（10.7 唯一 Changes，#171852） | changelog | 新模型支持，非默认行为 | 登记不入 |

复查（26.5 跟踪点 3，10.5 ↔ 10.7 哈希后缀归一化后逐函数比较）：`resolveAgentToolSearchRuntimeConfig` 逐字相同 → 第 14 项维持预防性；`@openclaw/discord@2026.10.7` 的 `allowBots` 12 处函数体逐字相同 → 第 15 项继续成立；
`allowAcrossProviders`（13 处）、`failure-repair` 分支与 `resolveFailureAlert`、`resolveNotifyOnExitEmptySuccess`、`resolveAgentRoute` 均逐字相同 → 第 13 / 16 / 17 / 18 项结论不变；
`@openclaw/ai` 10.5 ↔ 10.7 的 `relocateNonBehavioralRegion` 与 `OPENCLAW-RELOCATABLE-BOUNDARY` 逐字相同 → 7.4 Runtime 行核对不变。**无新默认自主行为，前置 C 保持 18 项 + 1 项开窗前全量基线。**

**升级路径文档整份对比（26.6 方法补丁首次执行，10.5 → 10.7）**：`docs/install/updating.md`「Upgrading very old versions」**桥接版本未变（2026.9.5）**，前置 D 不变；该文件新增「Update implementation contract」段（更新须尽力完成、候选 helper 用绝对 `TMPDIR`）+ Node 行 24.16+/26.1+ → 24.22.1+/26.12.1+ + pnpm 改用安装自己的 pnpm home。
`docs/gateway/doctor/running.md` 新增「可在更新后不先启动 Gateway 就跑 Doctor」+ 迁移默认走高效完整性检查（整库 `quick_check` + 被改写表全检），`openclaw doctor --fix --full-integrity-check` 可全表检查；
`docs/cli/doctor/sqlite-maintenance.md` 新增 `openclaw update status` 复核历史 transcript 发现；`docs/gateway/doctor/config-migrations.md` 空的 `plugins.installs: {}` 作退役键由 Doctor 删除。
这些都是升级动作内部细节，不改前置 D 的两段配方；`--full-integrity-check` 是可选参数非前置，登记在此、开窗时由执行者决定是否加（代价是时间），不改 7.3。

**前置 B 复查**：10.5 → 10.7 `exports` **零删除**、+1（`./plugin-sdk/path-existence-runtime`）；weixin 2.4.10 的 15 个 `openclaw/plugin-sdk/*` 引用里，`channel-message` 只在 `ERR_PACKAGE_PATH_NOT_EXPORTED` 回退分支（`src/messaging/typing.ts`），
`channel-runtime` / `infra-runtime` 只出现在其 CHANGELOG，其余 12 个在 10.7 的 exports 中全部可解析 → 前置 B 不变。

**持有成本 / tripwire**：4.27 → 10.7 共 **55** 个 stable（主线 minor **41** / 维护线 11：6.33–6.35 / 7.33–7.35 / 8.33–8.35 / 9.33 / 9.34 / -N patch 3）；check_upgrade dev 实跑 **[2/6] 41/50 主线 stable（剩 9）**，按 2.5/周约 3–4 周后（11 月下旬）触发，与 26.5 预估一致；
weixin 4.27 上限仍 2.4.4，落后 **5 个已发布版本 / 127 天**；whatsapp / discord 锁步再证；4.27 未 deprecate 180 天。
**新成本形态**：hold 期间我方 Node 不受 OpenClaw 的 engines 管束——4.27 的守卫只要 `>=22.14.0`，Node 的安全发布不会以「OpenClaw 拒绝启动」的形式提醒我们，Node 安全更新须自管（这次是上游 changelog 先于我方发现）。

**收益侧登记（不改结论）**：10.6「`openclaw update` refuses … before installing on an older Node instead of breaking the running install」= 升级失败面保护再增一项（成功后仍单向门）；
10.6 继续修 update / Doctor 自身（「package swaps now refuse unsafe service states」「retain staging evidence when restore inspection fails」）→ **方案 B（中间版本）第九次再证不可取**；
10.6「Channel delivery correctness: WhatsApp retries and stickers … no longer lose or duplicate messages」（#142434）是消息重试不是建连重试，与我方 10-20 / 10-24 两次建连阶段终止（`whatsapp_405_setup_failure_terminal_case.md` 及其追记）无关，建连阶段 12 次重试仍是 7.1 起的既有收益；
10.7「Gateway logging: prevent a deleted or stale temporary log directory from wedging the Gateway at full CPU during date rollover」（#160433）与 V37.9.325 挂起服务家族同源。

### 27.5 结论与建议：**继续 hold（判据 ❌🔴❌）+ Node 安全更新不等开窗**

- **方案 A（推荐，不变）**：hold 4.27。判据 ① / ② 与第十五次相同；③ 的变化是我方侧的动作项，不是上游收敛信号。
- **Mac Mini 动作（本周内，不等开窗）**：`brew upgrade node` → `node -v` ≥ 26.12.1 → `bash ~/openclaw-model-bridge/restart.sh` → 三服务健康（与 2026-07-24 25.6.1 → 26.5.0 同款验证）。
  4.27 启动守卫 `>=22.14.0` 接受 26.12.1；launchd plist 走 `/opt/homebrew/bin/node` 符号链接，brew 升级后自动指向新版本（7.0 前置 A 的「服务实际执行的 node」核对同样适用）。
  做完后 ③ 回 ✅，开窗时不再有 Node 这道硬门（10.6+ 启动守卫在 26.5.0 上会直接拒绝启动）。核对命令（在 dev 用假 `node` 两向跑过，守卫同样跑）：

```bash
node -v | python3 -c 'import sys,re; v=tuple(int(x) for x in re.match(r"v?(\d+)\.(\d+)\.(\d+)", sys.stdin.read().strip()).groups()); ok=(24,22,1)<=v<(25,0,0) or v>=(26,12,1); print(("在区间" if ok else "区间外"), "node", ".".join(map(str,v)), "floor >=24.22.1 <25 || >=26.12.1"); sys.exit(0 if ok else 1)'
```

- **下次跟踪点**：
  1. **下一个 stable 发布时**：(a) 走 19.8 修订后协议核对 ①；(b) 记与 10.7（10-24 07:36Z）的间隔判 ②（≥ 14 天 → ✅，< 7 天 → 🔴，之间 → 🟡），同时记 4 周窗滚动速率；
     (c) `engines.node` 复核 ③，**且记 Mac Mini 实际 `node -v` 是否 ≥ 26.12.1**（③ 现在有上游、我方两半，任一半未满足即 ❌）；
     (d) 候选来源 = changelog 候选 ∪ 26.4 docs 默认值增量对比的 ★ 候选 ∪ 26.6 升级路径文档整份对比，再按 25.5 口径 dist 核实；按 22.5 日落规则决定追加段还是新开节
     （三项全同且无新默认自主行为 → 只在本节末追加「27.6 追加读数」，不新开评估节、不重置 LAST_EVAL_DATE；追加读数仍走 19.8 协议，不得简化为裸 grep）。
  2. **weixin SDK 子路径**（前置 B）：复查 10.x 是否继续删导出、weixin 是否需要新的迁移版本。
  3. **Discord / Tool Search 门控**：复查 `allowBots` 默认值与 `resolveAgentToolSearchRuntimeConfig`。
  4. **19.5 持有成本**每次复测（本次 5 版 / 127 天；credential-prompt 弃用 11-30 到期后记录）。
  5. 前置 C 仍为 **18 项 + 1 项开窗前全量基线**。
- **方案 B（中间版本）**：仍不可取（第九次再证，见 27.4 收益侧）。
- **方案 C（若用户决定现升）**：**先升 Node 到 ≥26.12.1（10.6+ 启动守卫硬门）** → 两段式（前置 D，26.6）；前置 A 区间以 10.6+ 为准；前置 B weixin ≥2.4.10 且同一升级窗口安装；
  前置 C 18 项 + 开窗前全量基线；7.2 / 7.4 核对不变；升级为 migration-bearing，**自动回滚不适用，7.1 全量快照必做**。

**LAST_EVAL_DATE 更新至 2026-10-27**（第十六次评估完成，重置时间 tripwire）。下次触发 = 任一 tripwire 跳红（[2/6] 按主线口径 41/50 预计 11 月下旬），
或下一个 stable 发布时的判据 ①/②/③ 跟踪（① 走 19.8 修订后协议；三项全同且按 25.5 口径无新默认自主行为则追加读数不新开节）。

**同日后记（2026-10-27，Mac Mini 实测，不是追加读数）**：用户执行 `brew upgrade node`（26.5.0 → 26.12.1_1），27.5 的核对命令实测输出「在区间 node 26.12.1」，`restart.sh` 三服务健康（Adapter / Tool Proxy 各 1×2s 即 200，Gateway 2×3s 后 200；输出里的「HTTP 000000」是 V37.9.374 已登记的 curl 失败码拼接显示瑕疵，不影响判定）。**判据 ③ 的我方侧自此回 ✅**；上游侧仍按本节跟踪点在每个 stable 复核 `engines.node`。结论「继续 hold」不变，LAST_EVAL_DATE 不变，前置 A 已加注。

### 27.6 追加读数（2026-11-02，2026.10.8 / 2026.10.9 两个 stable——27.5 预设「下一个 stable」到期；三项判据与本节 10-27 后记记录的状态全同且按 25.5 口径无新默认自主行为 → 按日落规则追加、不新开节、不重置 LAST_EVAL_DATE）

> 触发：周一开工按原则 #1 核对上游，10.7 之后 5 天内又发两个主线 stable：**2026.10.8**（10-27 11:24Z，第十六次评估当日下午；自述「162 in-range PRs + 0 retained seed-only PRs」）/
> **2026.10.9**（10-29 15:46Z；自述「48 in-range PRs + 0 retained seed-only PRs」+「This maintenance release focuses on security dependency patches, recovery, data preservation, and reliability fixes」）；
> 维护线 **9.35**（10-27 01:59Z）/ **9.36**（10-29 19:40Z，extended-stable 指针）；beta 指针 2026.10.10-beta.5（10-30）。按 27.5 跟踪点 1 的 (a)–(d) 与 2–5 逐项执行。
> 方法沿用「代码即事实」：`npm pack` 10.7（对照）/ 10.8 / 10.9 / 9.36 + `@openclaw/discord`、`@openclaw/ai` 的 10.7 与 10.9 → 19.8 协议 + dist 函数体对照（哈希后缀归一化后逐函数比较）+ engines + npm 元数据 + 26.4 docs 默认值增量对比 + 26.6 升级路径文档整份对比。

- **(a) 判据 ①**（两版六点读数已追加进 20.4 表）：
  - **10.8**：叙述 28 / 带描述 PR 0 / 裸 PR 162 / 语义量 28 / 行内引用 167 → 可判（仅行内引用过门槛）→ **DIRTY 2**：「Startup and database resilience: startup work no longer inherits a closed SQLite reader scope … transient lock contention during agent database startup is retried」（#182615 / #182446）/
    「Sessions and storage: relative session stores resolve against the state directory, sessions archive through symlinked state paths … background plugin work keeps its SQLite reader」（#182444 等）。自述 162 in-range ≥ 100 → hotfix 分支不适用。
  - **10.9**：0 / 0 / 48 / 0 / 33 → 两量皆低于门槛 → 按协议 rc=3 不可判。叙述段是无粗体的 `- ` bullet（与 9.6 的形态变更同族），协议的叙述条目读数归 0；即使按 bullet 实数（Highlights 7 + Fixes 11 = 18）计也低于 100，结论不受计数形态影响。
    hotfix 规模分支：自述 48 in-range ✓ / 0 seed-only ✓ / 自述「maintenance release」——但 Highlights 含一项作用面扩展「Apply `tools.fs.workspaceOnly` to Gateway-built tools」（#185094；我方 `openclaw.json` 未设该键，仓库文档零引用，不在我方面上），分支是否适用有一处边际（与 25.7 的 9.9 同形）；
    **结论不依赖这个选择**：适用 → 内容直判命中 2（「Recover intact agent databases and stale full-text indexes after SQLite tokenizer changes, including update snapshots」#176234 / #176220 / #176833 / #181206 与「Migrate large transcript archives without exceeding Node.js string limits」#170853 / #170847）→ DIRTY；不适用 → rc=3 不计入任一侧。两种情况下连续干净计数都不会 +1。
  - → ❌，连续干净计数仍 0（10.8 = 连续第十八个不干净的 stable；10.9 按内容直判为第十九个，分支不适用则不计入，计数同样不 +1）。维护线 9.36 协议读数 13 / 0 / 28 / 13 / 22 → 不可判；按历次惯例判据 ① 只看主线，维护线登记不计入。
- **(b) 判据 ②**：10.7 → 10.8 **3.16 天** / 10.8 → 10.9 **2.18 天** → 🔴 状态不变；4 周窗（10-05 → 11-02）主线 10 个 stable（9.9 / 10.1 / 10.2 / 10.3 / 10.4 / 10.5 / 10.6 / 10.7 / 10.8 / 10.9）= **2.5/周**（与第十六次同，历次最高），维护线 4 个 tag（9.33 / 9.34 / 9.35 / 9.36），合计 14 个 tag / 4 周。
- **(c) 判据 ③**：10.8 / 10.9 的 `engines.node` 均为 `>=24.22.1 <25 || >=26.12.1`，与 10.6 / 10.7 逐字同（上游侧未再收紧）；启动守卫 `assertSupportedRuntime` 函数体 10.7 ↔ 10.9 逐字同；Mac Mini 实际 `node -v` = 26.12.1（2026-10-27 后记）在区间 → 上游、我方两半皆在区间，③ 读 ✅。
  相对 27.5 正文的 ❌，变化是我方 10-27 的 Node 升级动作（非上游信号），已在本节后记登记；**本次读数相对后记记录的状态无变化**——这是本次走「追加读数」而非新开节的依据之一（日落规则比对的是最近记录的状态，不是正文时点）。
- **(d) 新默认自主行为（按 25.5 预注册口径 (a)×(b)）**：候选来源 = changelog ∪ 26.4 docs 默认值增量对比 ∪ 26.6 升级路径文档整份对比。10.7 → 10.9 的 docs 对比产出 **4** 条新增默认值句（★ 1）；changelog 侧 10.8 Changes 仅「Fresh OpenAI setup: first-run model metadata no longer restricts the model picker to one model」（#175945），10.9 Changes 自述维护版。逐项核实：

| 候选 | 来源 | dist / 配置实证 | 结论 |
|------|------|----------|------|
| Control UI 离线重连：两个 heartbeat 间隔（默认 60 秒）后判离线（web/control-ui/offline-and-reconnect.md，★ 因含 heartbeat 命中我方面正则） | docs | Control UI 浏览器端重连提示，与 agent heartbeat 机制无关；我方不用 Control UI 作推送面 | 非自主行为 → 登记不入 |
| Moonshot K3.1 refs 推理默认 `high`（providers/moonshot.md）+ 10.8「Kimi K3.1 Pro gets the K3 thinking and video controls」 | docs + changelog | Gateway 内置 moonshot provider 的默认；我方 Kimi K3 走 adapter 的 `kimi_k3` 槽位（ai-tokenhub），不经 Gateway provider | 不在我方面上 → 登记不入 |
| Anthropic 某项「off by default」（providers/anthropic.md）/ cli-backends「Managed turns expose no Claude-native tools by default」 | docs | 与我方 provider 链无关（adapter 直连，不经 Gateway Anthropic / Claude CLI 后端） | 登记不入 |
| 10.9 `tools.fs.workspaceOnly` 作用面扩展到 Gateway-built tools（#185094） | changelog | 只在显式设置该键时生效；我方 `openclaw.json` 未设（仓库文档零引用） | 不在我方面上 → 登记不入 |
| 10.8「exec allowlist mode requires approval for `test -v` operand expansion」（#180880） | changelog | 只在 exec approvals allowlist 模式下生效；是收紧（多一次审批）而非自主行为 | 登记不入 |

  复查（27.5 跟踪点 3，10.7 ↔ 10.9 哈希后缀归一化后逐函数比较）：`resolveAgentToolSearchRuntimeConfig` 逐字同 → 第 14 项维持预防性；`@openclaw/discord@2026.10.9` 的 `allowBots` 17 处片段逐字同 → 第 15 项继续成立；
  `allowAcrossProviders`（74 处）、`failure-repair` 分支（5 处）与 `resolveFailureAlert`、`resolveNotifyOnExitEmptySuccess`、`resolveAgentRoute` 均逐字同 → 第 13 / 16 / 17 / 18 项结论不变；`@openclaw/ai` 10.7 ↔ 10.9 的 `relocateNonBehavioralRegion` 与 `OPENCLAW-RELOCATABLE-BOUNDARY` 逐字同 → 7.4 Runtime 行核对不变。
  → **无新默认自主行为，前置 C 保持 18 项 + 1 项开窗前全量基线** → 日落规则四条件全满足 → 本节追加读数。
- **升级路径文档整份对比（26.6，10.7 → 10.9）**：`docs/install/updating.md`「Upgrading very old versions」**桥接版本未变（2026.9.5）**，前置 D 不变。新增段落全是升级动作内部细节，不改 7.x 两段配方：停机快照容忍只读 SQLite 探针（`-shm` 私有重建）/ macOS 按 service label 调和被删 plist 的 launchd 注册 / updater 停 LaunchAgent 时等 launchd 进程与 Gateway 子进程都退出再继续（即 10.8 Highlights「the macOS updater waits for the serving Gateway to release its databases before Doctor runs」）/
  channel 停摆在 core readiness 验证后降为 warning（`/readyz` 分报 `coreReady`，`openclaw channels status --probe` 排查）/ pnpm 10 与 11 两种 shim 都支持 / 包校验对多出的执行位只 warn / **外部重装（含 Homebrew 换 Node 后重装 OpenClaw）改变安装根时，Gateway 启动自动修复 managed plugin host links**（10.9+ 才有；我方 10-27 `brew upgrade node` 后 4.27 三服务健康已验证，不受影响；开窗日若在新 Node 下重装目标版本这一条会自动跑，7.4 的插件可用性核对保留）/
  FTS 索引在 SQLite tokenizer 变化后视为可接受并允许一次自动启动修复（失败则隔离，`openclaw doctor --fix` 重建）。
  `docs/gateway/doctor/state-migrations.md`：缺表重建后 Doctor 自动恢复匹配的 agent 数据库（须有 rollback 备份与归属元数据，中间经历过升级不取消资格）+ 媒体 / 历史指令归档逐条 JSONL 解码（即 10.9「Migrate large transcript archives …」）+ SIGHUP 也可取消修复批次；
  `docs/gateway/doctor/config-migrations.md`：Codex 插件 `codex-native-assignment-repair` 在 `doctor --fix` 与更新时 Doctor 运行（我方无 Codex，不适用）+ 未知 / 畸形 ownership 与 bindings 在修复时保留并出 recoverable warning（与第 18 项 `default: true` 标记的 7.4 归属核对同面，既有）；
  `docs/cli/doctor/sqlite-maintenance.md`：session `inspect` / `validate` 只读模式可在 Gateway 运行时执行（不取维护锁）+ transcript 校验认 Doctor 的 legacy 标题归一化；`docs/cli/doctor/running.md`：Doctor 逐 agent 检查且 plugin 元数据有界。
- **前置 B 复查**（27.5 跟踪点 2）：10.7 → 10.9 `exports` **零删除零新增**（347 项）；weixin 仍 **2.4.10**（10-11），peer `>=2026.5.12` → 前置 B 不变（27.4 的 `ERR_PACKAGE_PATH_NOT_EXPORTED` 回退分支结论沿用，不必重跑 weixin 导入核对）。
- **持有成本 / tripwire**（27.5 跟踪点 4）：4.27 → 10.9 共 **59** 个 stable（主线 minor **43** / 维护线 13：6.33–6.35 / 7.33–7.35 / 8.33–8.35 / 9.33–9.36 / -N patch 3）；check_upgrade dev 实跑 **[2/6] 43/50 主线 stable（剩 7）**，按 2.5/周约 3 周后（预计 **11-23** 周一 09:10 的运行）触发，与 27.4「11 月下旬」预估一致，处置沿用 23.5 预注册，**不预先改机器**；
  weixin 4.27 上限仍 2.4.4，落后 **5 个已发布版本 / 133 天**；`@openclaw/whatsapp` / `@openclaw/discord` 2026.10.9 peer `>=2026.10.9` 锁步再证；4.27 仍未 deprecate（发布 187 天）；credential-prompt 弃用 11-30 到期后记录（未到）。
- **收益侧登记（不改结论）**：10.8 Highlights 首条「an ordinary post-update Doctor failure restarts the Gateway instead of leaving it stopped, an orphaned maintenance worker no longer blocks every CLI command and Gateway start」+ 10.9「Make failed update rollbacks safe: … npm rollbacks retry transient Windows denials and report the exact move that restores a bootable install instead of stranding the package root」= 升级**失败面**保护再增两项（成功后仍单向门）；
  两版 Highlights 仍以修 update / Doctor 自身为主（10.9 首条是依赖安全补丁）→ **方案 B（中间版本）第十次再证不可取**；10.8「delayed `sessions_send` replies are no longer cut at 4,096 characters」是 PA 白名单工具的修复非默认变更（4.27 是否有此截断未取证，登记为开窗后 7.4 顺带看）；
  10.8「macOS recovers a loaded launchd registration whose plist was deleted」与 V37.9.13 单一管理者同面；10.8「Security hardening: … the secret egress proxy rejects distrusted eMudhra chains」与判据 ③ 的 Node 安全事件同源；10.8「cron cleanup keeps live child sessions」/「heartbeat loops stop when background commands finish」与 heartbeat_md / dream_quota 家族同源。
- **19.8 协议观察（不改协议）**：10.9 的叙述段是无粗体 bullet，协议的叙述条目计数给 0（9.6 起第二次出现）；本次两量皆低于门槛走 hotfix 分支，结论不受影响，故不改协议代码块（守卫钉住的两个要害不动）。若未来某个 ≥100 PR 的真 stable 同时用无粗体 bullet **且**行内引用 < 50，才需要把 bullet 计数扩到 `- ` 形态——届时按实测登记。
- **结论**：继续 hold（❌🔴✅，与本节 10-27 后记记录的状态相同；27.5 正文的 ❌🔴❌ 是 Node 升级前的时点）；**LAST_EVAL_DATE 保持 2026-10-27**；下次跟踪点同 27.5（下一个 stable 发布时核对 ①②③ + 口径；hotfix 规模 stable 按 19.8 修订分支判 ①；③ 两半都记）+ **tripwire [2/6] 预计 11-23 前后触发按 23.5 处置**。下一次追加读数的位置为 27.7。

### 27.7 追加读数（2026-11-09，2026.10.10 / 2026.11.1 / 2026.11.2 三个 stable——27.6 预设「下一个 stable」到期；三项判据的状态符号与 27.6 全同（❌🔴✅）且按 25.5 口径无新默认自主行为 → 按日落规则追加、不新开节、不重置 LAST_EVAL_DATE；判据 ① 的连续干净计数首次由 0 变 1）

> 触发：周一开工按原则 #1 核对上游（同日另有 08:30 watchdog 告警 triage，V37.9.379），10.9 之后 10 天内发三个主线 stable：**2026.10.10**（11-03 02:26Z，自述「3,018 in-range PRs + 1 retained seed-only PR」，10.10-beta.1–beta.5 跑了约一周的大版本）/ **2026.11.1**（11-05 09:41Z，**新 minor 线**，自述「78 in-range PRs + 0 retained seed-only PRs」，带 Changes 新能力段）/ **2026.11.2**（11-08 09:48Z，自述「115 in-range PRs + 0 retained seed-only PRs」）；
> 维护线 9.36 不变（extended-stable 指针）；beta 指针 **2026.11.5-beta.1**（11-04，跳过 11.3 / 11.4 编号）。按 27.5 跟踪点 1 的 (a)–(d) 与 2–5 逐项执行。
> 方法沿用「代码即事实」：`npm pack` 10.9（对照）/ 10.10 / 11.1 / 11.2 + `@openclaw/discord`、`@openclaw/ai`、`@openclaw/whatsapp` 的 10.9 与 11.2 + weixin 2.4.10 + 4.27 核心（核 WhatsApp 群组 allowlist 的 4.27 运行时语义）→ 19.8 协议 + dist 函数体对照（哈希后缀归一化）+ engines + exports + npm 元数据 + 26.4 docs 默认值增量对比 + 26.6 升级路径文档整份对比。机械采集由一个只读子 agent 执行（tarball 内容只经 `python3 -I` / grep / diff 读取、零执行、仓库零改动）并产出 731 行读数报告，判定由本节完成。

- **(a) 判据 ①**（三版六点读数已追加进 20.4 表）：
  - **10.10**：叙述 0 / 带描述 PR 0 / 裸 PR 3019 / 语义量 0 / 行内引用 **319** → 可判（仅行内引用过门槛；叙述段仍是无粗体 `- ` bullet 47 条，与 9.6 / 10.9 同形，读数归 0）→ **DIRTY 3**：「Database engine: PostgreSQL stores can survive backups and updates, with shared state-engine selection, schema-drift checks, **migrations**, and an experimental Workboard store」（#170828 / #172265 / #171962 / #169214）/
    「Updates: … preserve source updates through late imports and maintenance repair … and retire externally supervised **migration** originals」（#187215 等 15 个 PR）/「Backup and state: verify `.db` **SQLite** files through snapshots, restore older hardlink archives」（#148857 / #173070 / #178585）。自述 3,018 in-range ≥ 100 → hotfix 分支不适用。
  - **11.1**：0 / 0 / 78 / 0 / **154** → 可判（仅行内引用过门槛）→ **DIRTY 4**：「parent sessions receive child approvals even with a custom **session store**」（#189827）/「Update startup and **migration**: recover with retained worker indexes, avoid crashes in automatic **migration** recovery from 2026.10.7–2026.10.9」（#189023 / #189713 / #191495 / #181715）/
    「Doctor **migrations**: … return failure rather than success when required work was skipped」（#187443 / #190665 / #187192 / #186305）/「relative **session stores** resolve against the active state directory, and Doctor merges legacy misplaced stores with backups while preserving conflicting conversations and refusing unsafe retirement」（#187639 / #182444 / #181554 / #180414 / #179089）。自述 78 in-range 但带 Changes 新能力段（Claude CLI `managedNativeTools` / Anthropic workspace ID / Gemini Interactions / Bedrock Mantle）→ 19.8 hotfix 分支「自述无 capability 变更」不满足；行内引用本就过门槛，分支问题不影响结论。
  - **11.2**：21 / 42 / 73 / 63 / **114** → 可判（两量皆过门槛；叙述段回到粗体 `- **` bullet）→ **CLEAN 0 命中，exit 0 —— 19.8 协议建立（2026-09-01）以来第一个 CLEAN 的主线 stable**。自述 115 in-range ≥ 100 → hotfix 分支不适用。
  - → 状态符号仍 **❌**（判据 ① 要求连续 2 个干净 stable），但**连续干净计数由 0 变 1**（11.2）；10.10 / 11.1 分别是连续第十九、第二十个不干净的 stable，11.2 起重新起算 → 连续干净计数 **1/2**。两条协议观察（不改协议）：
    (i) 11.2 贡献记录段出现新归属形态 `- **PR #191318** Authored by @steipete.`（42 条），`Authored` 不在协议排除列表（Thanks / Related / Fixes / Closes）→ 被计入 described_pr，真实叙述条目 21；可判性不受影响（行内引用 114 独立过门槛）；只有未来某版只靠这类归属行过 semantic 门槛时才需把 `Authored` 加进排除列表，届时按实测登记。
    (ii) **协议外更宽扫描（非判据，如实登记）**：11.2 含「recover transient schema-lease conflicts」（#193452 / #191882，Gateway availability 段）、「Worker and database lifecycle: … resume reconciliation after database seals, … detect held database aliases before maintenance」（#174735 等）、「preserve database ownership when reserving worktree capacity or recording authentication failures」（#192537 / #189901）、「retain running sessions in the selected store」（#176745）、「Update diagnostics: … retain run watching and database-restoration warnings」——都是 database / Doctor / update 面上的修复，但**均不匹配预注册正则**（无 sqlite / migrat / session store / session accessor / legacy state 字样）。
    按协议 CLEAN 就是 CLEAN：判据预注册的意义正是不在数据到达后改尺子——既不为凑 CLEAN 放宽，也不为否定 CLEAN 收紧。这里如实登记，留给下一 stable 若再 CLEAN 时的正式评估一并判断「弧线收尾」是否只是关键词换了面。
- **(b) 判据 ②**：10.9 → 10.10 **4.44 天** / 10.10 → 11.1 **2.30 天** / 11.1 → 11.2 **3.00 天** → 🔴 状态不变；4 周窗（10-12 → 11-09）主线 **11 个 stable = 2.75/周**（10.2 落在窗口首日 05:28Z；去掉则 10 = 2.5/周，与 27.6 持平）——历次最高，维护线 4 个 tag（9.33–9.36），合计 15 tag / 4 周。上游刚开 11.x 线即 3 天一版，节奏无收敛迹象。
- **(c) 判据 ③**：**上游侧变化（放宽）**——10.10 / 11.1 / 11.2 的 `engines.node` 由 10.6–10.9 的 `>=24.22.1 <25 || >=26.12.1` **回到 `>=24.16.0 <25 || >=26.1.0`**（9.3–10.5 的区间）；dist：`NODE_RELEASE_FLOORS` 同步放宽为 24.16.0 / 26.1.0，**新增非阻塞 `NODE_SECURITY_RELEASE_FLOORS = 24.22.1 / 26.12.1`** + 新函数 `recordNodeSecurityWarning`（注释「Records a nonblocking Node security recommendation as a passing preflight step」，step 名 `node-security-patch`，exitCode 0 + warnings）；
  判定函数 `isSupportedOpenClawNodeVersion` / `runtimeSatisfies` 三版逐字同；启动守卫 `assertSupportedRuntime` 10.9 ↔ 10.10（= 11.1 = 11.2）有差异但**不涉区间**（`recoverNodeRuntime` 后改抛 `ExitError`、`exit` 回调改抛 ExitError、Bun 文案 1.4 → 1.4.4）。上游自述：10.10 Highlights「**Node compatibility: installs and updates work again on Node `>=24.16.0 <25 || >=26.1.0`; Node 24.22.1 or 26.12.1 remains the security recommendation**」（#186589 / #187516）；11.2 `docs/install/updating.md`「Node 24.22.1+/26.12.1+ is strongly recommended for security; older compatible releases warn without blocking the update」。
  = 27.3 判定的「硬门」在两个版本后被上游自己降为**推荐**（10.10 用词是 work *again*，推断 10.6 的下限把一部分用户挡在了更新之外）。Mac Mini 26.12.1（10-27 后记）同时在旧区间、新区间与安全推荐档内 → ③ 读 ✅，状态不变；**我方侧不回退 Node**——不因上游放宽而回退（26.12.1 本就是安全推荐档，10-27 的升级动作仍正确）。前置 A 已原位加注。
- **(d) 新默认自主行为（按 25.5 预注册口径 (a)×(b)）**：候选来源 = changelog 候选 ∪ 26.4 docs 默认值增量对比的 ★ 候选 ∪ 26.6 升级路径文档整份对比。10.9 → 11.2 的 docs 对比产出 **133** 条新增默认值句（docs 文件 1291 → 1318，★ **35**），每条按 10.9 同文件最相似行分 reword / new 再 dist 核实；changelog 侧三版 Highlights / Changes 逐条摘录。逐项核实：

| 候选 | 来源 | dist / 配置实证 | 结论 |
|------|------|----------|------|
| **Doctor `allowFrom → groupAllowFrom` 复制**（11.1 起 `docs/gateway/doctor/config-migrations.md` 新章节「Group allowlist fallback」；11.1 Fixes「explicitly empty group allowlists remain empty instead of being repopulated」#191523 / #174787） | 26.6 docs 对比 + changelog | `maybeRepairGroupAllowFromFallback` / `migrateRecord` **10.9 已在**（10.9 = 10.10 逐字同），**11.1 收紧**（「已有」判据由 `normalizeAllowFrom(groupAllowFrom).length > 0` 改为 `Array.isArray(groupAllowFrom)` = 显式 `[]` 不再被覆盖；新增 `groupPolicy === "disabled"` 则跳过）；门控能力位 `groupAllowFromFallbackToAllowFrom: true` 的通道 10.9 仅 msteams，**10.10 起 msteams + whatsapp**（外部插件目录声明），discord 三版 false。运行时语义：`@openclaw/whatsapp` 10.9 / 11.2 与 **4.27 核心内置 whatsapp** 的群组 allowlist 解析都是 `groupAllowFrom ?? (非空 allowFrom) ?? []` → 自 4.27 起运行时就在回退，Doctor 复制 = **把既有运行时回退物化进配置**，不是行为翻转；我方仓库记录 `channels.whatsapp.groupPolicy: "disabled"` 且无 `groupAllowFrom`（11.1+ 直接跳过；若经 10.10 的旧 migrateRecord 会写入 `groupAllowFrom = allowFrom`，但 groupPolicy disabled 下群组不处理，无运行时效果） | 代码级变化 ✓ 且落在 WhatsApp 面 ✓，但方向是**收紧 + 物化既有回退**，非新默认**自主**行为 → 登记不入前置 C；**7.2 加只读命令、7.4 加 Doctor 输出核对**（Mac Mini 实际 `groupPolicy` 以 7.2 命令为准） |
| `failure-repair` 片段 10.9 5 处 → 11.2 7 处 | dist 对照 | 门控 `resolveFailureAlert` + `hasFailureRepairOwner` **逐字同**；变化在 `requestFailureRepair`（新增 `repairAtMs` / `lifecycleGeneration` + `recordSettlement()` 结算记录，带 `assertCurrent`「Cron failure-repair owner retired」守卫）/ `dispatchCronNotification`（改 async）/ `runGatewayCronFailureRepair`（timeout + detached continuation）= 执行可靠性，非触发条件 | 第 16 项结论不变 → 登记不入 |
| `session.communication.send / receive`（`concepts/session-tool.md` / `config-agents/sessions.md`，三值 always / ask / never） | docs ★ | 10.9 dist 0 处 → 11.2 6 处，解析 `?? "always"`；docs 自述「Both directions default to Always to preserve existing behavior」 | 11.2 新增偏好、默认值 = 既有行为 → 登记不入 |
| `qualityGuard` / safeguard compaction 默认开（`heartbeat-compaction-and-streaming.md` / `compaction.md`） | docs ★ | `qualityGuardCfg?.enabled ?? true` **10.9 dist 已在**（三文件同），属更早增量——本次未追溯首次出现的版本，如实登记 | 本增量无变化 → 登记不入 |
| Cron「missed slots with stale stored next-run times are no longer dropped」（#179928） | 10.10 Highlights | 10.9 docs 已写该行为（`cron.skipMissedJobs` 例外）= 修 bug 让已文档化行为生效；我方 openclaw cron 仅 1 个已禁用任务（26.6） | cron 面修复、当前无对象 → 登记不入 |
| Gemini Flash「use Interactions by default on the official API-key endpoint while custom proxies retain their existing default」（11.1）/ Claude CLI `managedNativeTools`「the default remains off」（11.1）/ PostgreSQL「experimental」opt-in / Plugin runtime control / MCP events trigger automations / `sessions_send` 线程目标（10.10）/ Optional diagnostic content capture（11.2） | changelog | Gateway 内置 provider 面或 opt-in 能力；我方 `qwen-local` openai-completions 自定义 provider 不在门控路径；PA 白名单工具 `sessions_send` 新增可选参数非默认翻转 | 不在我方面上 / 非默认翻转 → 登记不入 |
| 其余 ★：Discord streaming 默认 `off`（措辞重写，插件 schema 文案两版逐字同）/ `triggers.enabled` 默认 true（`!== false` 两版同形）/ exec sandboxing off（4.27 亦 off）/ session tools 默认 all + agent-to-agent（9.2 既有，前置 C 已含）/ 子代理 `visible: true` durable mode（`=== true` 两版同）/ cloud workers ×6 / Control UI ×5 / node host / team gateway / SDK `profileAccess: "required"`（weixin 不注册 gateway methods） | docs ★ | 措辞重写、既有默认或不在我方面上 | 登记不入 |

  复查（27.5 跟踪点 3，10.9 ↔ 11.2 哈希后缀归一化后逐函数比较）：`resolveAgentToolSearchRuntimeConfig` 逐字同（门控仍 `toolSearchMode !== "tools"` 返回原 config → 第 14 项维持预防性）；`@openclaw/discord@2026.11.2` 的 `allowBots` 17 处片段逐字同 → 第 15 项继续成立；`allowAcrossProviders`（14 处）、`resolveFailureAlert`、`resolveNotifyOnExitEmptySuccess`、`resolveAgentRoute` 逐字同 → 第 13 / 16 / 17 / 18 项结论不变；`@openclaw/ai` 10.9 ↔ 11.2 的 `relocateNonBehavioralRegion` 与 `OPENCLAW-RELOCATABLE-BOUNDARY` 逐字同 → 7.4 Runtime 行核对不变。
  → **无新默认自主行为，前置 C 保持 18 项 + 1 项开窗前全量基线** → 日落规则四条件全满足 → 本节追加读数（① 计数 0 → 1 不是状态符号变化；若下一 stable 再 CLEAN，① 变 ✅ = 状态变化 → 新开节做开窗前正式评估）。
- **升级路径文档整份对比（26.6，10.9 → 11.2）**：`docs/install/updating.md`「Upgrading very old versions」**桥接版本未变（2026.9.5）**（memory index 走 2026.9.7 亦未变），前置 D 不变；该节 Node 行改为上文的「推荐」措辞。新增段全是更新动作内部细节，不改 7.x 两段配方：standalone 构建拒绝包管理器 / git 更新、同一 database-generation 内复用已验证 digest、retained verifier 改以本地 HTTP readiness + build identity 验活、**Linux managed updates 在独立 user service + slice 里跑**（launchd 无关）、Git checkout 替换前保留运行中 runtime generation；macOS launchd 注册调和 / updater 等 Gateway 子进程退出 / 执行位只 warn 三段**移位非删除**。
  **🔴 27.6 登记的四条 10.9 文档事实在 11.2 已不成立（两处收回、两处删除）**：`docs/cli/doctor/sqlite-maintenance.md`「inspect / validate 可在 Gateway 运行时执行、不取维护锁」→ 11.2「**Explicit SQLite maintenance runs offline, with the Gateway stopped**」；`docs/cli/doctor/state-migrations.md`（27.6 写成 `docs/gateway/doctor/` 路径有误，实际在 `docs/cli/doctor/`）的取消信号去掉 SIGHUP（只剩 SIGINT / SIGTERM）；updating.md 的 FTS tokenizer「一次自动启动修复」段与 `docs/gateway/doctor/running.md` 的 `--full-integrity-check` 段在 11.2 全部 docs 中消失（flag 是否仍有效未在 dist 核实，开窗日 7.3 若要用先 `openclaw doctor --help` 确认）。
  新增：legacy JSON / JSONL 里畸形 UTF-8 **原样保留不导入**、Doctor 报告受影响源（= 11.1「malformed UTF-8 legacy imports are rejected instead of replacing original content」）；`docs/cli/doctor/running.md`「If final validation still finds invalid config or required migrations left deferred, **Doctor exits `1`** … **a completion report does not mean repairs succeeded**」（= 11.1「return failure rather than success when required work was skipped」，与本项目原则 #36-4 同向——7.3 两段 Doctor 的退出码从此可当判据）；`config-migrations.md` 另新增 Cloud setup secret migration / Direct Ollama Cloud routing（我方无 cloud workers、无 ollama provider，不触发）；`state-and-sessions.md` 未完成的 agent 删除在更新期间保持数据库 ownership。
  → 升级路径文档**每个 stable 都要整份重比**，不能沿用上次结论——这是 26.6 方法补丁第三次执行就抓到的事实：上一次读数里的四条「新增」两周后就有两条被上游收回、两条被删。
- **前置 B 复查**（27.5 跟踪点 2）：`exports` 10.9 → 10.10 **+5 / −1**（新增 `cli-state-owner` / `codex-client-version-runtime` / `database-engine-runtime` / `database-engine-worker-runtime` / `gateway-ingress`；**删 `path-existence-runtime`**——27.4 记它 10.5 → 10.7 新增，10.10 即删，weixin 不引用），10.10 → 11.1 → 11.2 零变化，总数 347 → **351**；三个 removal-pending 子路径（`config-runtime` / `channel-message` / `infra-runtime`）仍不在 exports（10.1 已删）；weixin 仍 **2.4.10**（10-11），peer `>=2026.5.12`，包内 13 个 SDK 导入对 10.9 与 11.2 均 12/13 可解析（`channel-message` 仅 `ERR_PACKAGE_PATH_NOT_EXPORTED` 回退分支），不引用被删的 `path-existence-runtime` → **前置 B 不变**（目标 ≥10.1 须与 core 同窗口装 weixin ≥2.4.10）。
- **持有成本 / tripwire**（27.5 跟踪点 4）：4.27 → 11.2 共 **62** 个 stable（主线 minor **46** / 维护线 13：6.33–6.35 / 7.33–7.35 / 8.33–8.35 / 9.33–9.36 / -N patch 3：5.3-1 / 7.1-1 / 7.1-2；主线按线 4.x 1 / 5.x 14 / 6.x 7 / 7.x 1 / 8.x 2 / 9.x 9 / 10.x 10 / 11.x 2）；check_upgrade dev 实跑 **[2/6] 46/50 主线 stable（剩 4）**，按 2.75/周约 1.5 周补足——**11-16 或 11-23 周一 09:10 的运行大概率触发**（27.6 预估 11-23），处置沿用 23.5 预注册，**不预先改机器**；[1/6] 13/180；
  weixin 4.27 上限仍 2.4.4，落后 **5 个已发布版本 / 140 天**（自 2.4.5 06-22 起）；`@openclaw/whatsapp` / `@openclaw/discord` 2026.11.2 peer `>=2026.11.2` 锁步再证；4.27 仍未 deprecate（`npm view openclaw deprecated` 空，发布 194 天）；credential-prompt 弃用 11-30 未到期（三版 changelog 均无 deprecation / removal 章节）。
- **收益侧登记（不改结论）**：11.1「avoid crashes in automatic migration recovery from 2026.10.7–2026.10.9」+ 11.2「avoid update self-fencing and interrupted-update hangs」= 中间版本 10.7–10.9 的更新链缺陷在 11.1 / 11.2 才修 → **方案 B（中间版本）第十一次再证不可取**；11.1 Doctor「return failure rather than success when required work was skipped」= 升级失败面保护再增（成功后仍单向门）；11.2「**recover WhatsApp identity lookup**」（#187637，Account-safe delivery）与 WhatsApp 身份 / 凭据面相邻（4.27 是否有该缺陷未取证，登记为开窗后 7.4 顺带看）；11.1「restart the Gateway after updating」（emSign ECC G3 根证书拒绝，#179249）与判据 ③ 的 Node 安全事件同源；11.2「repair macOS service recovery when Trash access is denied」与 V37.9.13 单一管理者同面；10.10「keep stopped dreaming jobs stopped」/ 11.2「Preserve reminders that mention heartbeat polls」与 dream_quota / heartbeat_md 家族同源；11.1「session tool definitions stay stable across turns, including … heartbeats」；11.2 Highlights 首条「Keep configuration secrets, conversation content, tool errors, and channel payloads out of diagnostic logs」与 V37.9.325 incident_snapshot 面相邻。
- **19.8 协议观察（不改协议）**：11.2 的叙述段回到粗体 bullet，但贡献记录段新出现「Authored by」归属行形态（见 (a)(i)）；10.10 / 11.1 叙述段仍为无粗体 bullet（第三、四次出现），三版结论均不受影响，协议代码块不动（守卫钉住的两个要害不动）。
- **结论**：继续 hold（❌🔴✅，状态符号与 27.6 全同；**判据 ① 连续干净计数 1/2**）；**LAST_EVAL_DATE 保持 2026-10-27**；下次跟踪点同 27.5，另加两条：(i) **下一个 stable 若 19.8 协议再 CLEAN → 判据 ① 满足 = 状态变化 → 新开第二十八节做开窗前正式评估**——届时须按 25.5 口径对 11.x 线做从 10.9 起的默认自主行为**全量**核实（不再增量），并把 (a)(ii) 登记的协议外 database / Doctor 面修复放进「弧线是否真收尾」的判断；若 DIRTY → 计数归零，照常追加读数；(ii) ③ 的上游侧区间已放宽为推荐，Mac Mini 26.12.1 不动，开窗当天仍按目标版本 `engines.node` 实测。**tripwire [2/6] 46/50 预计 11-16 或 11-23 触发，按 23.5 处置。** 下一次追加读数的位置为 27.8。

### 27.8 追加读数（2026-11-11，2026.11.3 一个 stable——27.7 预设「下一个 stable」到期；三项判据的状态符号与 27.7 全同（❌🔴✅）且按 25.5 口径无新默认自主行为 → 按日落规则追加、不新开节、不重置 LAST_EVAL_DATE；11.3 是 hotfix 规模，判据 ① 记 N/A_HOTFIX、不计入任一侧，连续干净计数仍 1/2）

> 触发：周三开工按原则 #1 核对上游，11.2 之后 2.34 天发 **2026.11.3**（11-10 17:59Z，自述「34 in-range PRs + 0 retained seed-only PRs」，`### Changes` 段全文只有一句「No new configuration options or features.」）；
> 维护线同日发 **9.37**（11-10 20:16Z，extended-stable 指针 9.36 → 9.37，按惯例不计入）；beta 指针仍 2026.11.5-beta.1（11-04）。27.7 给这个跟踪点写了两个分支：再 CLEAN → 新开第二十八节做开窗前正式评估；DIRTY → 计数归零照常追加。11.3 两个都不是（见 (a)）。
> 方法沿用「代码即事实」：`npm pack` 11.2（对照）/ 11.3 + `@openclaw/discord`、`@openclaw/ai`、`@openclaw/whatsapp` 的 11.2 与 11.3 + weixin 2.4.10 → 19.8 协议 + dist 函数体对照（哈希后缀归一化）+ engines + exports + npm 元数据 + 26.4 docs 默认值增量对比 + 26.6 升级路径文档整份对比 + check_upgrade dev 实跑。tarball 内容只经 `python3 -I` 读取、零执行。

- **(a) 判据 ①**（六点读数已追加进 20.4 表）：叙述 20 / 带描述 PR 10 / 裸 PR 24 / 语义量 30 / 行内引用 **34** → 两量皆低于门槛（100 / 50）→ 协议 **rc=3 不可判**。它不是 beta 骨架（内容完整）也不是格式变更（粗体 bullet 形态与 11.2 相同），是 2026-10-05 修订预见的第三种形态「完整但很小」→ 走 19.8 hotfix 分支：
  自述 in-range **34 < 100** ✓、retained seed-only **0** ✓、自述无 capability 变更 ✓（Changes 段「No new configuration options or features」）——三条件全满足且无边际（9.9 / 10.9 两次适用有边际）→ 改按内容直判：迁移关键词（sqlite / migrat / session store / session accessor / legacy state）在整份 changelog **0 命中** → 按预注册规则记 **N/A_HOTFIX，不计入连续干净计数**。
  → 状态符号仍 **❌**，**连续干净计数仍 1/2**（11.2 的 1 保留，11.3 不加不减）。三点说明：
  (i) **结论不依赖分支是否适用**：不走 hotfix 分支时读数是 rc=3，同样不计入任一侧；两条路都到「不计入」。
  (ii) **这是 hotfix 分支「无命中」一支的第一次实际使用**，也是它被写下来要防的那种情形：一个 34 PR、零迁移关键词的版本若被读成第二个 CLEAN，判据 ① 就满足、窗口就开了，而它提供的证据只是「这 34 个 PR 里没有迁移」——规则写于 10-05（9.8 那次命中了关键词，没用到这一支），今天按原文执行，不因为它恰好挡在开窗前而重新解释。
  (iii) **协议外更宽扫描（非判据，如实登记）**：11.3 的 Fixes 有「Scheduled jobs: handle queued cron storage failures without exiting the Gateway」（#175678）、「Updates: let profile-backed updates recognize their own maintenance lock and preserve cancellation when ledger writes are deferred」（#177792 / #187998）、「Update recovery: recover safely when the initial package-presence check times out … retaining rollback to the original package」（#181906）；随包 `docs/install/updating.md` 新增三段写的是 SQLite header 探测超时、Doctor 数据库 ownership 释放、updater 进程死亡后的恢复（见下「升级路径文档」）——update / 存储面仍在被修，只是 changelog 用词不匹配预注册正则。与 27.7 (a)(ii) 同样处理：登记，不据此改判定，留给开窗前正式评估判断「弧线是否真收尾」。
  另：10 条 described_pr 全是「Authored by」/「Related」归属行（27.7 (a)(i) 的形态），真实叙述条目 20；两量本就低于门槛，不影响读数。
- **(b) 判据 ②**：11.2（11-08 09:48Z）→ 11.3（11-10 17:59Z）**2.34 天** → 🔴 状态不变；4 周窗（10-14 → 11-11）主线 **10 个 stable = 2.5/周**（10.4 – 10.10、11.1 – 11.3；27.7 的 2.75/周含窗口首日的 10.2），维护线 5 个 tag（9.33 – 9.37），合计 15 tag / 4 周。
- **(c) 判据 ③**：11.3 `engines.node` 与 11.2 逐字同 `>=24.16.0 <25 || >=26.1.0`；`assertSupportedRuntime` / `isSupportedOpenClawNodeVersion` / `recordNodeSecurityWarning` 函数体逐字同，`NODE_RELEASE_FLOORS` 78 处、`NODE_SECURITY_RELEASE_FLOORS` 4 处片段逐字同；Mac Mini 26.12.1 在区间与安全推荐档内 → ✅ 不变。
- **(d) 新默认自主行为（按 25.5 口径 (a)×(b)）**：候选来源 = changelog ∪ 26.4 docs 默认值增量对比 ∪ 26.6 升级路径文档整份对比。changelog 侧：Changes 段自述无新配置项与功能，Highlights 七条（私有子任务结果不进流式回复 / 取消子任务后的交接 / **未应答的工具失败不再静默记成成功** / 认证超时 / 沙箱图片 / 证书 pin / 启动提速）全是修复。docs 侧：1318 → 1318 个文件，27 个有改动，新增默认值句 **3 条、★ 0**（全在 Ollama 本地模型面，我方无 ollama provider）。逐项：

| 候选 | 来源 | dist / 配置实证 | 结论 |
|------|------|----------|------|
| **未设 `maxTokens` 的模型行默认输出上限 8192 → 32768**（`docs/gateway/doctor/config-migrations.md` 新章节「Saved model output caps」：「OpenClaw's default output cap for a model with no authored, provider, or catalog `maxTokens` is 32768 tokens, or half the context window when that window is below 65,536 tokens (never below 8192 unless the window is smaller). Earlier releases used 8192」） | 26.6 升级路径文档对比（**changelog 未写**：Changes 段自述无新配置项与功能，全文无 `maxTokens` / output cap 字样；26.4 的默认值句式正则也只抓到 Ollama 三行） | 11.2 `const DEFAULT_MODEL_MAX_TOKENS = 8192`，`defaultMaxTokens = Math.min(providerMaxTokens ?? DEFAULT_MODEL_MAX_TOKENS, 窗口)`；11.3 `DEFAULT_MODEL_MAX_TOKENS = 32768` + `DEFAULT_MODEL_MAX_TOKENS_FLOOR = 8192` + 新函数 `resolveDefaultModelMaxTokens(窗口) = min(32768, max(min(8192, 窗口), floor(窗口 / 2)))`（11.2 为 0 处、11.3 为 42 处引用）；两版的取值顺序都是 `raw.maxTokens ?? catalog.maxTokens ?? defaultMaxTokens` → **显式写了的行不经过默认值**。11.3 新增 Doctor 检查 `core/doctor/legacy-output-cap`（11.2 为 0 处）：模型行的 `maxTokens` 恰为 4096 或 8192、且去掉后上限会变大时报一条信息，源码注释「Notice only: a saved maxTokens may be deliberate, so Doctor never rewrites it」。我方仓库记录的 `qwen-local` 行：`contextWindow: 131072`、**`maxTokens: 8192`（显式）**——去掉的话默认值会是 32768 | 代码级默认值翻转 ✓、落在我方 provider 面 ✓，但我方行显式设值 → **不生效**；且它改的是一个上限数值，不产生无人值守的 LLM 调用 / 消息 / 写入 → 不是自主行为 → **登记不入前置 C**；**7.2 加只读命令**（Mac Mini 实际行是否真有 `maxTokens` 以它为准，原则 #33）、**7.4 加 Doctor 提示核对**（预期出现一条信息；不要照提示删值——adapter 原样透传 `max_tokens`，与 25.4 的 #85889 是同一接缝） |
| 「Visible tool failures: report unanswered tool failures instead of silently ending a user-addressed turn as a success」（#182458） | Highlights | 修复，非默认翻转；方向与本项目 fail-plausible 关切一致 | 登记不入（收益侧） |
| Ollama 本地模型 `maxTokens` 默认为 32,768 本地上下文上限的一半（3 条新增默认值句） | 26.4 docs 对比 | 我方无 ollama provider | 不在我方面上 → 登记不入 |
| 其余有改动的 docs（cron schedules / troubleshooting、dreaming、custom-providers、gateway-lock、memory-config、sdk-subpaths 等 27 个文件） | 26.4 docs 对比 | 无新增默认值句命中我方面（★ 0） | 登记不入 |

  复查（11.2 ↔ 11.3，哈希后缀归一化后逐函数比较）：`resolveAgentToolSearchRuntimeConfig`（563 字符）、`resolveFailureAlert`、`hasFailureRepairOwner`、`requestFailureRepair`、`resolveNotifyOnExitEmptySuccess`、`resolveAgentRoute`、`assertSupportedRuntime`、`maybeRepairGroupAllowFromFallback` 逐字同；`allowAcrossProviders` 77 处、`qualityGuard` 87 处、`groupAllowFromFallbackToAllowFrom` 71 处片段逐字同（片段计数口径为全部 js/mjs 文件、前后各 200 字符，与 27.7 的计数口径不同，两版之间可比）；`failure-repair` 7 处仅 import 文件名的短哈希不同；`@openclaw/discord` 的 `allowBots` 17 处、`@openclaw/ai` 的 `relocateNonBehavioralRegion` 与 `OPENCLAW-RELOCATABLE-BOUNDARY`、`@openclaw/whatsapp` 的 `groupAllowFrom` 35 处逐字同 → 第 13 – 18 项结论不变。
  → **无新默认自主行为，前置 C 保持 18 项 + 1 项开窗前全量基线** → 日落规则四条件全满足 → 本节追加读数。
  **对候选来源方法的一点记录**：「代码改了默认值而 changelog 不写」在 26.4（repair / exec 空输出）之后又出现一次，而且这次是由 26.6 的「升级路径文档整份对比」而不是 26.4 的默认值句式正则抓到——那一段的英文写法是「default output cap … is 32768」，不含 `by default` / `defaults to`。两路来源各抓到对方漏的东西，都保留；26.4 已登记的盲区（代码改了而 changelog 与 docs 都不写）仍然存在。
- **升级路径文档整份对比（26.6，11.2 → 11.3）**：`docs/install/updating.md`「Upgrading very old versions」**桥接版本未变（2026.9.5）**（memory index 走 2026.9.7 亦未变），前置 D 不变；`docs/cli/doctor/` 下各文件与 `docs/gateway/doctor/running.md` 零改动（27.7 登记的「两处收回、两处删除」状态在 11.3 不变）。新增内容不改 7.x 两段配方：
  `updating.md` +3 段——SQLite header 探测批次超过 10 秒会拆分重试（「a path that cannot answer alone still refuses the backup」）/ updater 在 post-core 插件工作前释放临时的 Doctor 数据库 ownership / updater 进程死亡后由存活的 helper 完成或回收更新，`openclaw update repair` 可恢复被更新停掉的服务；三段都注明「must be present in the installed updater/helper」= 修复只对已装有它的 updater 生效。
  `install/updating/update-methods.md` +1 段——「OpenClaw 2026.10.10 and 2026.11.1 can report `spawnSync node ETIMEDOUT` while probing SQLite headers in a large state directory」，给出的退路是「use the manual procedure above for the first hop」+ 停 Gateway 后做文件系统级快照，并写明「Do not copy only the main file of a live SQLite database」。
  对我方的含义：7.3 走的本来就是手工包管理器路径（`npm install -g` + `doctor --fix`，不用 `openclaw update`），7.1 的全量 tar 是文件系统级快照——上游把这条路径写成了大状态目录下的官方退路；我方 `~/.openclaw` 含 media 与日志，属于它说的大状态目录。7.1 的快照在 4.27 上做（状态仍是文件形态），不涉及活的 SQLite。
  `gateway/doctor/config-migrations.md` +1 章节「Saved model output caps」（见 (d)）；`cli/update/repair-and-recovery.md`、`gateway/gateway-lock.md` 有改动，属更新动作内部细节。
- **前置 B 复查**：`exports` 11.2 → 11.3 **+1 / −0**（新增 `./plugin-sdk/memory-core-host-transcript-stats`），总数 351 → **352**；三个 removal-pending 子路径（`config-runtime` / `channel-message` / `infra-runtime`）仍不在 exports；weixin 仍 **2.4.10**（peer `>=2026.5.12`），不引用新增子路径 → **前置 B 不变**。
- **持有成本 / tripwire**：4.27 → 11.3 共 **64** 个 stable（主线 minor **47** / 维护线 14：6.33–6.35 / 7.33–7.35 / 8.33–8.35 / 9.33–9.37 / -N patch 3）；check_upgrade dev 实跑 **[2/6] 47/50 主线 stable（剩 3）**，按 2.5/周约 8 天补足——**11-16 周一 09:10 那次运行需要 5 天内再发 3 个主线 stable 才触发，11-23 更可能**，处置沿用 23.5 预注册，**不预先改机器**；[1/6] 15/180；[3/6] [4/6] 在 dev 因 GitHub API 不可达为「不可判」（Mac Mini 可达，按其读数）；
  weixin 4.27 上限仍 2.4.4，落后 **5 个已发布版本 / 142 天**；`@openclaw/whatsapp` / `@openclaw/discord` 2026.11.3 peer `>=2026.11.3` 锁步再证；4.27 仍未 deprecate（`npm view openclaw@2026.4.27 deprecated` 空，发布 195 天）；credential-prompt 弃用 11-30 未到期（11.3 changelog 无 deprecation / removal 章节）。
- **收益侧登记（不改结论）**：「Visible tool failures」（#182458）——未应答的工具失败不再把面向用户的回合静默记成成功，与 V37.9.294 的 `classify_tool_result_ok` 同一类问题在 Gateway 侧的修复；「Scheduled jobs: handle queued cron storage failures without exiting the Gateway」（#175678）与 V37.8.13 Gateway 静默宕同面；「Child-process environments: prevent … from inheriting unrelated Gateway secrets」（#179198 / #179415）与「Credential redaction: redact inline environment credentials from configuration reads」（#190618）落在 plist env 存放 provider key 的面上；「Update recovery … retaining rollback to the original package」= 升级失败面保护再增一项（成功后仍是单向门）；update-methods.md 自述 10.10 / 11.1 的 `openclaw update` 在大状态目录下会超时 = 方案 B（中间版本）第十二次再证不可取。
- **结论**：继续 hold（❌🔴✅，状态符号与 27.7 全同；**判据 ① 连续干净计数仍 1/2**）；**LAST_EVAL_DATE 保持 2026-10-27**；下次跟踪点同 27.7：下一个 stable 先跑 19.8 协议——**若是 ≥100 PR 的 stable 且 CLEAN → 判据 ① 满足 = 状态变化 → 新开第二十八节做开窗前正式评估**（按 25.5 口径对 11.x 线从 10.9 起做默认自主行为全量核实，并把 27.7 (a)(ii) 与本节 (a)(iii) 登记的协议外 update / 存储面修复放进「弧线是否真收尾」的判断）；DIRTY → 计数归零照常追加；再来一个 hotfix 规模且零命中 → 仍记 N/A_HOTFIX 不计入。
  **一个留给用户的判断点（不在本节改规则）**：上游 11.x 线目前是 3 天一版、其中小版本居多，N/A_HOTFIX「不加不减」意味着 ① 可能长时间停在 1/2；这是预注册规则的本意（小样本不作证据），不是缺陷，但若连续出现多个零命中的 hotfix，是否把「若干个连续零命中 hotfix 合计 PR 数 ≥ 100」视作一个可判单元，是一次规则修订，须在下一个读数到来之前由用户决定，不能在数据到达后改。**tripwire [2/6] 47/50 预计 11-16 或 11-23 触发，按 23.5 处置。** 下一次追加读数的位置为 27.9。
  **【2026-11-11 同日后记】Mac Mini 实测**：用户跑 7.2 新增的只读命令，输出 `providers: 1` / `provider: qwen-local providerMaxTokens: None | model: Qwen3-235B-A22B-Instruct-2507-W8A8 contextWindow: 131072 maxTokens: 8192` → 实际配置与仓库记录一致，该行显式带 8192，(d) 的「不生效」由部署环境坐实（不再只依据 docs/config.md）；开窗日 7.4 预期出现一条 `core/doctor/legacy-output-cap` 信息提示，保留该值不删。
  **【2026-11-19 后记】**下一个 stable（11.4 / 11.5）的读数因 11.5 出现落在我方面上的默认自主行为变化，按日落规则新开了第二十八节，27.9 没有使用。

---

## 第二十八节：第十七次评估（2026-11-19，2026.11.4 / 11.5 两个 stable 触发判据跟踪——27.8 预设「下一个 stable」到期；三项判据的状态符号与 27.8 全同（❌🔴✅），但 11.5 dist 实证 heartbeat 机制整体退役、改由默认启用的自动化任务承担 = 落在我方面上的默认自主行为变化 → 按日落规则新开节而非追加读数）

> **V37.9.388 | 第十七次评估 | 评估者：Claude Code | 仅评估，零升级动作**

### 28.1 一句话结论

**继续 hold（判据 ❌🔴✅）。** 11.2 的首个 CLEAN 没有被续上：11.4 与 11.5 按 19.8 协议都读 DIRTY，**判据 ① 连续干净计数由 1 归零**。
本次不是追加读数而是新开节，原因是 11.5 把 heartbeat 机制整体退役（运行时不再读 `HEARTBEAT.md`，heartbeat 配置键成为无效配置），
由 Doctor 把它转换成一条**默认启用、每 30 分钟在 agent 主会话里跑一个回合、结果投递给 owner 私聊**的普通自动化任务。
读码结论是：按我方现行 SOP（前置 D 两段式 + 前置 C 第 18 项标记）升到 11.5，PA 所在的 agent 会得到这样一条任务，
而原 heartbeat 的重复抑制与无路由跳过两项保护同时取消。这一项已原位写进前置 C 第 3 项，7.2 / 7.4 加了对应命令。

**诚实边界**：上面这条路径结论由两段证据拼成——11.5 dist 的转换代码（本次实读）+ 26.6 记录的 9.5 Doctor 实跑结果（会写 `agents.defaults.heartbeat.agentId`）。
两段串起来的结果**没有实跑**：dev 容器的 Node 是 22.23.5，不在 11.5 的 `engines.node` 区间内，下载官方 Node 做沙箱实跑的操作被本次会话的权限策略拒绝。
26.6 的教训是「读码只给出单条路径，两段 Doctor 串起来的结果要实跑才看得到」，所以这一项登记为**开窗前必须实跑定档**，现在不当作已验证事实使用。

### 28.2 上游现状（2026-11-19 实证）

- 触发：周四开工按原则 #1 核对上游，11.3 之后 8 天内两个主线 stable：**2026.11.4**（11-16 04:06Z，自述「99 in-range PRs + 0 retained seed-only PRs」，带 Changes 段三条新能力）/ **2026.11.5**（11-17 09:59Z，自述「351 in-range PRs + 0 retained seed-only PRs」，Changes 段含一条 **Breaking**）。
- dist-tags：latest = beta = **2026.11.5**；extended-stable 由 9.37 上移到 **2026.10.33**（11-18 03:11Z，维护线整体跳到 10.x，其贡献记录自述 8,358 个 PR）。
- 方法沿用「代码即事实」：`npm pack` 11.3（对照）/ 11.4 / 11.5 / 10.33 / 4.27 + `@openclaw/discord`、`@openclaw/ai`、`@openclaw/whatsapp` 的 11.3 与 11.5 + weixin 2.4.10 → 19.8 协议 + dist 函数体对照 + engines + exports + npm 元数据 + 26.4 docs 默认值增量对比 + 26.6 升级路径文档对比 + check_upgrade dev 实跑。tarball 内容只经 `python3 -I` 读取、零执行。
- **方法变化（如实登记）**：11.5 的构建产物对局部变量名做了混淆（11.4 `followupRun.run.config…` → 11.5 `t.run.config…`），27.x 用的「哈希后缀归一化后逐字比较」对 11.4 ↔ 11.5 全部报不同、不再可用。本次改为**标识符归一化比较**（保留字符串字面量、属性名、被调用的函数名与关键字，其余标识符统一替换后比较），仍有对象简写展开造成的噪声（`{ channel }` → `{ channel: e }`），对报不同的函数逐个读差异行定性。11.3 ↔ 11.4 仍可逐字比较，十个函数全部相同。

### 28.3 三条收敛判据逐一核对

- **判据 ①（❌，连续干净计数 1 → 0）**（两版六点读数已追加进 20.4 表）：
  - **11.4**：叙述 71 / 带描述 PR 22 / 裸 PR 77 / 语义量 93 / 行内引用 **122** → 可判（行内引用过门槛）→ **DIRTY 2**：「**Safer upgrades**: Prevent a newer CLI from **migrating** a shared database beyond an older installed Gateway daemon」/「**Service version skew**: Bind **migration** protection to the installed service's physical database」（同一组 PR：#186971 / #186898 / #187819 / #187870 / #187886 / #187878 / #187966 / #187937 / #190194 / #190177）。
    自述 99 in-range < 100 且 seed-only 0，但带 Changes 新能力段（PostgreSQL durability / Delegated administration / Input policy hooks）→ hotfix 分支的「自述无 capability 变更」不满足；行内引用本就过门槛，分支问题不影响结论。
  - **11.5**：47 / 56 / 295 / 103 / **136** → 可判（两量皆过门槛）→ **DIRTY 3**：「**Backups**: … inspect the backup engine without copying the live database, and preserve **SQLite** corruption diagnostics」（#194230 / #194234 / #194497）/「**Memory and SQLite**: … release completed SQLite readers, and prevent cursor restarts」（#180692 / #190242）/「**Breaking: harness and plugin session control** … bundled consumers are **migrated**」。第三条是 SDK 层迁移而非状态迁移，协议预注册「任一命中即 DIRTY」，不做事后区分；去掉它仍是 DIRTY 2。
  - → 11.2 的 1 归零，11.4 / 11.5 是 11.2 之后的第一、第二个不干净 stable。27.7 (a)(ii) 留下的问题（11.2 的 CLEAN 是弧线收尾，还是关键词换了面）有了部分回答：一个版本之后「migration」字样就回到 Highlights，11.5 又把共享状态库推进到 **schema 30**（见 28.4）——存储面仍在动。
  - 27.8 留给用户的判断点（是否把连续若干零命中 hotfix 合计 ≥100 PR 视作一个可判单元）在本次读数到来前没有决定，本次按现规则执行；计数已归零，该问题暂时没有对象，保留为开放项。
- **判据 ②（🔴 不变）**：11.3（11-10 17:59Z）→ 11.4（11-16 04:06Z）**5.42 天** / 11.4 → 11.5（11-17 09:59Z）**1.25 天**；4 周窗（10-22 → 11-19）主线 **10 个 stable = 2.5/周**（10.6 – 10.10、11.1 – 11.5），维护线 5 个 tag（9.34 – 9.37、10.33）。5.42 天是 10.9 → 10.10（4.44 天）之后最长的一次间隔，仍低于 7 天，且紧接着就是 1.25 天。
- **判据 ③（✅ 不变）**：11.4 / 11.5 `engines.node` 与 11.3 逐字同 `>=24.16.0 <25 || >=26.1.0`；`isSupportedOpenClawNodeVersion` 归一化后相同，`assertSupportedRuntime` 的差异只在解构简写与模块文件名；Mac Mini 26.12.1 在区间与安全推荐档内。

### 28.4 新默认行为核实 + 升级路径文档 + 前置 B + 持有成本 + 收益侧

**候选来源**：changelog ∪ 26.4 docs 默认值增量对比 ∪ 26.6 升级路径文档对比。11.3 → 11.5 的 docs 由 1318 个文件变为 1360 个，**835 个文件有改动**（11.2 → 11.3 是 27 个），新增默认值句 **204 条，★ 43**。逐项核实：

| 候选 | 来源 | dist / 配置实证 | 结论 |
|------|------|----------|------|
| **heartbeat 机制退役 → 默认启用的自动化任务**（11.5 `docs/gateway/heartbeat.md` 由 597 行重写为 263 行的「Heartbeat migration」；`config-migrations.md` 新章节「Heartbeat to ordinary automations」；**11.5 changelog 的叙述段没有提到这件事**） | 26.6 升级路径文档对比 | 11.3 / 11.4：`runHeartbeatOnce` 16 处、`DefaultProactiveJob` 0 处；**11.5：`runHeartbeatOnce` 0 处、`DefaultProactiveJob` 84 处**，新模块 `default-proactive-job` / `doctor-heartbeat-cadence-migration` / `doctor-heartbeat-legacy` / `doctor-automatic-heartbeat-repair`。`createDefaultProactiveJob`：`enabled: true`、`schedule.everyMs = 18e5`（30 分钟）、`sessionTarget: session:<agent 主会话>`、`payload.kind: "agentTurn"`（提示词「Review your automation scratch checklist … Use NO_REPLY when there is nothing to tell the user」）、`delivery: { mode: "announce", target: "owner" }`、`skipIfScratchEmpty: true`。`planDoctorHeartbeatMonitors` 只为「有显式 heartbeat 配置」或「已有 heartbeat 任务行 / 回执」的 agent 建任务；`resolveLegacyHeartbeatAgentsInBatch` 在 `agents.defaults.heartbeat.agentId` 有值时返回该 agent。`convertMonitor`：`enabled = 已登记 && 间隔 !== null`，间隔取 `heartbeat.every`，缺省 30 分钟，`"0m"` 解析为 0 → `null` → **任务以停用状态创建**。`validateLegacyHeartbeatConfig` 用严格 schema 校验旧配置，`projectRetiredHeartbeatConfig` 在任务落库并验证后删除 `agents.defaults.heartbeat` / 各 agent 的 `heartbeat` / 通道级 heartbeat 可见性键。导出 `./plugin-sdk/heartbeat-runtime` 在 11.5 删除 | 代码级 ✓、落在我方面上 ✓（PA 主会话、owner 私聊投递、`heartbeat_md_pa_self_silencing_case` 家族）。它替换的是前置 C 第 3 项已登记的默认行为，但关闭方式、投递语义与配置形态都变了 → **前置 C 第 3 项原位改写为可执行步骤**（同一件事，不新增项）；**7.2 加只读命令、7.4 加任务状态核对**；按 25.5 口径记为默认自主行为变化 → 本次新开节 |
| **Skill Workshop 的开关形态**（11.5 `config-migrations.md`：`skills.workshop.autonomous.enabled` / `approvalPolicy` / `maxPending` → `autonomous.mode`，「proposal queue settings removed」） | 26.6 升级路径文档对比 | 11.3 / 11.4 `resolveSkillWorkshopConfig`：`mode` 只认 `"off"` / `"auto"`，缺省 `"auto"`，`approvalPolicy` 已不被读取（11.3 文档写「Skill Workshop proposals were retired」）；11.5：`mode: autonomous?.mode ?? "auto"`，文档新增第三个值 `"propose"`（后台审查只存草稿） | 默认值（`auto`）两版相同，非翻转；但**前置 C 第 6 项写的找回审批门的键 `skills.workshop.approvalPolicy: "pending"` 至迟在 11.3 已不存在**（首次退役的版本本次未追溯）→ 第 6 项原位更正：目标 ≥11.5 用 `skills.workshop.autonomous.mode: "off"` 或 `"propose"` |
| **Collaborative steering 默认开**（11.5 Changes「Busy-session messages and security presets」；`config-migrations.md` 新章节「Collaborative steering default」；docs ★ 多条） | changelog + docs | `messages.queue.allowCollaborativeSteering ?? true` **11.3 已在**（`applyMessageDefaults`）；11.5 变的是「另一人的消息在引导关闭时改为安静排队」与 Doctor 不再落盘该键；门控是请求者与当前回合不一致（`hasReplySteeringRequesterMismatch`） | 默认值非本增量翻转；我方 WhatsApp `allowFrom` 只有一个号码，不存在跨请求者 → 登记不入 |
| **Tool Search 门控**（第 14 项复查） | dist | 11.3 = 11.4 逐字同；11.5 该函数被内联进 `tool-surface-bridge`，条件仍是 `tools.toolSearch !== void 0 \|\| (toolSearchMode !== "tools" && !isLocalModelLeanEnabled(...))` 时返回原配置；`localModelLean ?? false` 为 opt-in；`toolSearchMode` 仍只由 provider 的 `localService` 路由匹配设出 | 结论不变，显式 `tools.toolSearch: false` 仍走第一条件 → 第 14 项维持预防性 |
| **本地中继的看门狗时限**（11.5 `config-agents/models.md` 新增 `models.providers.<id>.remote`） | docs ★ | 11.5 新函数 `resolveRuntimeModelLocality`（11.3 无此函数名，是否以别的名字存在未追溯）：provider `remote === true` → 按托管端点计时（空闲与首事件 120 秒，有界 cron 运行 60 秒）；否则按 `baseUrl` 主机名判本地 | 我方 `qwen-local` 的 `baseUrl` 是 localhost 上的 proxy，会被判为本地模型、用本地时限；主力是带思考的模型，单回合可达数十秒 → **不要设 `remote: true`**；非自主行为，登记为集成面，7.4 顺带看长回合有没有被看门狗中断 |
| Cron「Agent-turn jobs default to the creating conversation」 | docs ★ | 11.3 同文件已有同一句（11.5 只删掉了句中的 heartbeats） | 非本增量 → 登记不入 |
| `tools.exec.applyPatch.workspaceOnly` 默认 `false` | docs ★ | `apply_patch` 不在 PA 白名单 16 工具内 | 不在我方面上 → 登记不入 |
| 私聊可以用 `NO_REPLY` 结束（`config-migrations.md`：11.3「Direct chats … require a result; only external channel groups can opt into `NO_REPLY`」→ 11.5「External direct and group chats can end with explicit `NO_REPLY`」） | 升级路径文档对比 | 仅文档对照，dist 未逐函数核 | 方向是回到 4.27 的语义（SOUL.md 规则 10 依赖私聊 `NO_REPLY`）→ 收益侧登记；**11.3 那句意味着 10.x – 11.4 之间私聊 `NO_REPLY` 不被接受，此前各次读数没有抓到**，如实记录 |
| 其余 ★：Discord 预览流默认 `progress`（26.4 已登记不入）/ bot-loop-protection（第 15 项已含）/ `sessions` 工具的 `assign_owner` 与重命名（PA 白名单是 `sessions_spawn` / `sessions_send` / `sessions_history`，不含该工具）/ cron 的 stream schedule 与超时预算 / 群组激活模式（我方 `groupPolicy: disabled`）/ `cyberFailover`（23.4 已登记不入）/ Control UI、GitHub 身份、CI、iOS 等 | docs ★ | 措辞重写、既有默认或不在我方面上 | 登记不入 |

复查（11.4 ↔ 11.5，标识符归一化比较）：`hasFailureRepairOwner`、`resolveNotifyOnExitEmptySuccess`、`resolveDefaultModelMaxTokens`、`isSupportedOpenClawNodeVersion` 相同；`resolveFailureAlert`、`maybeRepairGroupAllowFromFallback`、`assertSupportedRuntime` 的差异只在对象简写展开；`requestFailureRepair` 把 `cronStoreKey(deps.storePath)` 换成 `deps.storeKey`（存储键来源重构，触发条件未动）；`resolveAgentRoute` 去掉了路由缓存分支，绑定求值与会话键构造未变 → 第 13 – 18 项结论不变。
→ **前置 C 仍是 18 项 + 1 项开窗前全量基线**（第 3、6 项原位改写，不新增项）。

**升级路径文档对比（26.6，11.3 → 11.5）**：涉及的 20 个文件全部有改动，差异约 2,800 行。本次逐段读了 `install/updating.md` 的「Upgrading very old versions」与 `gateway/doctor/config-migrations.md` 全部差异，其余文件按关键词筛读（版本号、bridge、Gateway stopped、refuse、rollback、schema、launchd、npm install），**不是逐行通读**，如实登记。

- **桥接版本仍是 2026.9.5**，前置 D 不变；但该节开头新增一段：当前 Doctor 可以直接迁移 7 月前的 cron 任务、Voice Wake 设置、会话绑定与 OAuth 凭据，「these JSON formats do not require an intermediate release」，其余退役格式与配置键仍须过桥。对应地，`config-migrations.md` 删掉了 cron JSON（`jobs.json` / `jobs-state.json` / `runs/*.jsonl`）、投递队列、Voice Wake、OAuth sidecar 等须经 `2026.9.7` 的段落，改为由 Doctor 导入或归档。
- **一处此前没有登记的事实（非本增量，11.3 已在）**：上游文档里有**两个**中转版本——`updating.md` 指 `2026.9.5`，而 `config-migrations.md` / `state-migrations.md` 对若干格式指 `2026.9.7`，其中包括工作区里的嵌套布局 `<workspace>/.openclaw/workspace-state.json`（「Doctor no longer scans, imports, or removes the older … layout. Its files remain untouched. Upgrade through OpenClaw `2026.9.7`」）。我方 7.1 备份的正是 `~/.openclaw/workspace/.openclaw/` 这个目录，说明 4.27 的工作区用的是这个布局。27.x 各次读数只记了「memory index 走 2026.9.7」。9.5 的 Doctor 是否导入这个布局、不导入的后果是什么，本次没有核实 → 登记为**开窗前实跑要回答的问题**（桥接版本取 9.5 还是 9.7），前置 D 原位加注，不在读码层面下结论。
- **共享状态库升到 schema 30**（heartbeat 迁移文档的 Warning：「advances to schema 30 so an older Gateway cannot run these jobs … Keep a verified backup before upgrading. To roll back, restore the pre-upgrade backup into a separate state directory; do not lower schema version markers」）= 17.4 的单向门再加一道，7.1 的全量 tar 仍是唯一回滚依据。
- **系统 agent 的工作区**（`config-migrations.md` 新段）：已收敛的显式 roster 里系统 agent 没有 `workspace` 时，`doctor --fix` 会把 `AGENTS.md` / `SOUL.md` / `IDENTITY.md` / `USER.md` / `MEMORY.md` 与 `memory/`、`skills/` **复制**到一个固定目录并写入 `agents.entries.<id>.workspace`（设了 `agents.defaults.workspace` 时固定到 `<root>/<agentId>`，否则固定到启动工作区；不移动、不删除）。这与 26.6 记录的「工作区换成 `workspace-main`」是同一面：7.4 的归属核对命令已会打印各 agent 的 `workspace`，开窗日照常核对它是否仍是 `~/.openclaw/workspace`。
- **`--full-integrity-check` 又回到文档**（`cli/doctor/running.md`、`cli/update.md`）：27.6 登记它新增、27.7 登记它从 11.2 的文档里消失、本次它重新出现——同一个参数三次读数三个状态，再次说明升级路径文档每个 stable 都要重比。
- 另：`security.preset` 字段（未发布）被移除，Doctor 按未知键删除；`agents.defaults.compaction.memoryFlush.model` 退役（我方未设）；A2UI 小组件与 `registerBoardWidgetContentKind` SDK API 移除（weixin 不引用）。

**前置 B 复查**：`exports` 11.3 → 11.4 零变化；11.4 → 11.5 **+13 / −2**（删 `./plugin-sdk/heartbeat-runtime` 与 11.3 才新增的 `memory-core-host-transcript-stats`；10.10 删掉的 `path-existence-runtime` 又加了回来），总数 352 → **363**。weixin 仍 **2.4.10**（peer `>=2026.5.12`），包内 13 个 SDK 导入对 11.5 仍 12/13 可解析（`channel-message` 只在 `ERR_PACKAGE_PATH_NOT_EXPORTED` 回退分支），不引用被删的两个子路径；11.5 的 Breaking（第三方 harness 须在 `runAttempt` 回调内登记会话级 active run，插件 RPC handler 须把 `chatAbortControllers` / `chatQueuedTurns` 换成授权的 Gateway 方法分发，`expiresAtMs` 改名 `startDeadlineAtMs`）涉及的四个标识符在 weixin 2.4.10 包内均无引用 → **前置 B 不变**。weixin 另有 **3.0.0-beta-0**（11-09，beta 标签，peer 仍 `>=2026.5.12`），转 stable 时再看。

**持有成本 / tripwire**：4.27 → 11.5 共 **67** 个 stable（主线 minor **49** / 维护线 15：6.33–6.35 / 7.33–7.35 / 8.33–8.35 / 9.33–9.37 / 10.33 / -N patch 3）；check_upgrade dev 实跑 **[2/6] 49/50 主线 stable（剩 1）**——**下一个主线 stable 发布后的那个周一 09:10 即触发**（11-23 那次是否触发取决于届时 11.6 是否已发），处置沿用 23.5 预注册：10-20 已选过「改口径」，这次在「调阈值」与「接受每周告警」之间选，本节即触发日应做的那次正式评估，**不预先改机器**；[1/6] 本次评估后归零；[3/6] [4/6] 在 dev 因 GitHub API 不可达为「不可判」（Mac Mini 可达，按其读数）。
weixin 4.27 上限仍 2.4.4，落后 **5 个已发布版本 / 150 天**；`@openclaw/whatsapp` / `@openclaw/discord` 2026.11.5 peer `>=2026.11.5` 锁步再证；4.27 仍未 deprecate（`npm view openclaw@2026.4.27 deprecated` 空，发布 206 天）；credential-prompt 弃用 11-30 未到期（11.5 changelog 无对应章节）。

**收益侧登记（不改结论）**：
- heartbeat 退役的另一面：11.5 运行时不再读 `HEARTBEAT.md`、不再有 `HEARTBEAT_OK` 剥离路径（Doctor 把保存的提示词里独立出现的 `HEARTBEAT_OK` 改写为 `NO_REPLY`）——`heartbeat_md_pa_self_silencing_case` 的触发机制在上游被结构性移除。升级之后 `proxy_filters.RESERVED_FILE_BASENAMES` 里的 `HEARTBEAT.md` 拦截与 INV-HB-001 会失去保护对象，届时是一个可以退役的机制（日落法）；升级之前它们仍是必需的。
- 11.5「**Safer updates**: Failed Doctor or Gateway startup rolls back an activated update」+ 11.4「Rollback snapshots: Preserve the prior pre-update rollback snapshot when its replacement cannot be fully written」= 升级失败面的保护再增（成功后仍是单向门）；11.4「Stable plugin updates: Keep official plugin selectors on the stable channel instead of repeatedly returning to beta」落在前置 B 的面上。
- 11.4「**WhatsApp** final replies from being suppressed by unrelated reloads」/「Preserve unanswered prompts across Gateway restarts」、11.5「Restart-safe conversations」「Gateway reload: Configuration updates no longer hang」与 V37.8.13 / V37.9.374 的停摆家族相邻；11.5「Rate limits: Respect the configured maximum retry delay after tool execution」与 adapter 侧 429 处理相邻。
- 11.4「Upgrade recovery: Repair missing legacy canonical-login columns ahead of schema validation」、11.5「Update reliability: … tolerate harmless empty-WAL transitions」= 更新链本身仍在逐版修 → 方案 B（中间版本）第十三次再证不可取。

### 28.5 结论与建议：**继续 hold（判据 ❌🔴✅，连续干净计数 0/2）+ 开窗前必须在沙箱实跑两段 Doctor**

1. **结论**：继续 hold。判据 ① 计数归零，重新需要连续两个 ≥100 PR 且 CLEAN 的 stable；② 无收敛迹象；③ 不变。
2. **方案对比**：A（hold）仍是当前选择。C（现升最新）在 11.5 多了三件事——heartbeat 转换的结果要先定（见第 3 条）、中转版本 9.5 / 9.7 要先定（见 28.4）、共享状态库 schema 30 让回滚更依赖 7.1 的全量快照。B（中间版本）继续不可取。
3. **前置 C 第 3 项现在是可执行步骤（读码结论，待实跑定档）**：若不希望升级后 PA 多出一条每 30 分钟的主动回合，在**第二段 Doctor 之前**给 `agents.defaults.heartbeat` 加 `"every": "0m"`（任务会以停用状态创建，之后可用 `openclaw automations list --all` 查看、`openclaw automations remove <job-id>` 删除，删除是持久选择）；希望保留则什么都不加，并接受新的投递语义（重复更新会被投递、没有路由也会执行）。这个键在 4.27 的 schema 里同样合法，但是否现在就加属于 Mac Mini 配置变更，**本节不预先改机器**。
4. **开窗前必须做的一次实跑**（本次未能执行，见 28.1）：用与 Mac Mini 同形的配置，在隔离目录里依次跑 9.5（或 9.7）与目标版本的真 `doctor --fix`，回答四个问题——(a) 桥接后 `agents.defaults.heartbeat` 的实际形状，目标版本的 Doctor 是否接受；(b) 是否真的建出「Proactive check」任务、是否启用、投递目标解析到哪里；(c) `"every": "0m"` 是否如读码所示让任务停用；(d) `<workspace>/.openclaw/workspace-state.json` 在 9.5 与 9.7 下分别如何处理。实跑需要 Node ≥24.16（或 ≥26.1），可以在 Mac Mini 之外的任何机器上做。
5. **下次跟踪点 = 下一个 stable**：先跑 19.8 协议判 ①；记与 11.5（11-17 09:59Z）的间隔判 ②；`engines.node` 判 ③。候选来源仍是 changelog ∪ 26.4 docs 对比 ★ ∪ 26.6 升级路径文档对比；dist 函数对照用 28.2 的标识符归一化方式（11.5 起逐字比较不可用）。三项状态符号全同且按 25.5 口径无新默认自主行为 → 在本节末追加「28.6 追加读数」，不新开评估节、不重置 LAST_EVAL_DATE；追加读数仍走 19.8 协议，不得简化为裸 grep。前置 C 现为 18 项 + 1 项全量基线。
6. **tripwire [2/6] 49/50**：下一个主线 stable 之后的周一触发，按 23.5 在「调阈值」与「接受每周告警」之间选。

**LAST_EVAL_DATE 更新至 2026-11-19。**

> **2026-11-19 同日后记 · 用户决策：hold 期间的评估节奏规则（取代 28.5 第 5 条的候选来源要求与 23.5 的「触发日做一次正式评估」）**
>
> 背景：系统在 4.27 上运行良好，没有只有新版本才能解决的问题；上游 2–5 天一版，逐版本完整评估的投入与判据是否变化无关。用户决定：**短期不升级，沙箱实跑两段 Doctor 也不现在做**（目标版本会继续移动，留到开窗前）。
>
> 1. **每个新 stable 只做机械读数**：19.8 协议判 ①、与上一 stable 的间隔判 ②、`engines.node` 加 Mac Mini 实际 node 版本判 ③；结果在 20.4 表追加一行、在本节末追加一段读数、同步文档头 latest。**不做** dist 函数对照、26.4 docs 默认值对比、26.6 升级路径文档对比、前置 B 复查，**不新开评估节、不重置 LAST_EVAL_DATE**。
> 2. **完整评估只在以下任一条件出现时做**：(a) 4.27 被上游标记弃用或停止支持；(b) 出现影响我方且只在新版修复的安全漏洞；(c) WhatsApp 协议变化使 4.27 连不上且重启无效；(d) 微信或 Discord 插件在 4.27 上不可用；(e) 出现只有新版才能满足的业务需求；(f) 判据 ① 达到连续 2 个 CLEAN（开窗候选）；(g) 时间 tripwire [1/6] 满 180 天。
> 3. **tripwire [2/6] 触发日**：只在「调阈值」与「接受每周告警」之间选，不因此做完整评估。
> 4. **这条规则的代价（如实登记）**：机械读数期间，新版本的默认自主行为变化与升级路径变化不再逐版本核实，前置 C 清单会停在 11.5 的状态。因此开窗前的那次完整评估必须覆盖 **11.5 到目标版本的全部跨度**（changelog ∪ docs 默认值全量对比 ∪ 升级路径文档整份对比），并在沙箱实跑两段 Doctor；在那之前，前置 C 不得被当作完整清单使用。

### 28.6 机械读数（2026-11-20，2026.11.6）

> 按上面的节奏规则执行：只做三条判据的机械读数。没有做 dist 函数对照、docs 默认值对比、升级路径文档对比和前置 B 复查；不新开评估节，LAST_EVAL_DATE 仍是 2026-11-19。前置 C 仍停在 11.5 的状态。

- **上游**：latest = **2026.11.6**（11-19 16:52Z，changelog 自述「189 in-range PRs + 0 retained seed-only PRs」）；extended-stable 2026.10.33 不变；beta 指针 2026.11.10-beta.1。
- **判据 ①：不可判，不计入任一侧，连续干净计数仍 0/2。** 19.8 协议读数：叙述 17 / 带描述 PR 52 / 裸 PR 137 / 语义量 69 / 行内引用 33 → 语义量 < 100 且行内引用 < 50 → rc=3。52 条带描述 PR 全部是「Authored by」归属行，真实叙述只有 17 条。自述 189 in-range ≥ 100，hotfix 分支不适用。整份 changelog 的迁移关键词扫描是 0 命中，但协议规定不可判优先，这里不记 CLEAN。
- **协议的一个已知盲点第一次真实出现（只登记，不改规则）**：V37.9.377 写过「只有 ≥100 PR 的真 stable 同时两量皆低，才需要扩计数」，11.6 就是这个形态——189 个 PR 被压进 17 条合并叙述，行内只引用 33 个。若这种写法成为常态，判据 ① 会长期停在不可判。是否把自述 in-range 数作为第三个可判量属于规则修订，需要用户决定；在那之前照现规则记不可判。当前计数是 0/2，这一版无论怎么记都不会开窗。
- **判据 ②：🔴。** 11.5（11-17 09:59Z）→ 11.6（11-19 16:52Z）间隔 **2.29 天**；4 周窗（10-23 → 11-20）主线 10 个 stable = 2.5/周。
- **判据 ③：✅。** `engines.node` 仍是 `>=24.16.0 <25 || >=26.1.0`，与 11.5 逐字相同。Mac Mini 的 Node 以 10-27 记录的 26.12.1 为准，本次没有在 Mac Mini 上复核（dev 容器看不到那台机器）。**同日后记**：用户在 Mac Mini 上跑 `node -v` 得 `v26.12.1`，在区间内，判据 ③ 的我方半边实测确认；同次 `preflight_check.sh --full` 86 通过 / 0 失败 / 1 警告（跑的是合并前的 main，不含本次改动）。
- **完整评估的触发条件**：能机械核对的三项都没有出现——(a) `npm view openclaw@2026.4.27 deprecated` 为空，发布 207 天；(f) 连续 CLEAN 0/2；(g) 时间 tripwire 1/180 天。(b)–(e) 没有收到信号。
- **tripwire [2/6]：到阈值，用户决策调阈值。** dev 实跑 check_upgrade.sh 读数「50 ≥ 50 主线 stable（另维护线 15 / -N patch 3 不计入）」。按节奏规则第 3 条只在两个选项里选，用户 2026-11-20 选择 **阈值 50 → 75**（`check_upgrade.sh` 的 `VERSION_GAP_TRIPWIRE` 默认值）。按 2.5/周估算约 10 周后（2027 年 1 月底）再到阈值。代价：这段时间里版本差距这一项不再出声，落后距离只在每次机械读数里可见。
- 下一次机械读数的位置为 28.7。

### 28.7 机械读数（2026-11-27，2026.11.7 / 11.8 / 11.9 / 11.10）

> 按节奏规则执行：只做三条判据的机械读数。没有做 dist 函数对照、docs 默认值对比、升级路径文档对比和前置 B 复查；不新开评估节，LAST_EVAL_DATE 仍是 2026-11-19。前置 C 仍停在 11.5 的状态。

- **上游**：latest = **2026.11.10**（11-25 05:07Z）。11.6 之后 6 天发了四个主线 stable：**11.7**（11-23 01:21Z，自述 390 in-range PR）/ **11.8**（11-24 10:14Z，228 个，自述 maintenance release）/ **11.9**（11-25 00:33Z，15 个，自述 maintenance release）/ **11.10**（11-25 05:07Z，6,808 个，覆盖范围从一个 commit 起算而不是从 11.9 的 tag 起算）。extended-stable 由 2026.10.33 上移到 2026.10.34（11-26）；beta 指针与 latest 重合。
- **判据 ①：❌，连续干净计数仍 0/2。** 19.8 协议读数（叙述 / 带描述 PR / 裸 PR / 语义量 / 行内引用）：
  - 11.7：39 / 93 / 297 / 132 / 125 → 可判 → **DIRTY 2**（「avoid unrelated system Gateways blocking migrations」；另一条是 SDK 破坏性变更说明里指向 sdk-migration 文档的一句，协议不做事后区分）。
  - 11.8：103 / 33 / 195 / 136 / 305 → 可判 → **DIRTY 41**。清单外 1 条（Highlights「preserve complete SQLite recovery captures even when backups are slow」），其余 40 条在新增的「Upcoming deprecations」清单里。
  - 11.9：50 / 3 / 12 / 53 / 13 → 语义量 < 100 且行内引用 < 50 → rc=3。自述 15 in-range + 0 seed-only，Changes 段只有一句「This maintenance release concentrates on the fixes below」，19.8 的 hotfix 分支三条件全满足 → 内容直判 40 命中 → DIRTY；这 40 条全部在弃用期限清单里，清单外 0 条。不走该分支则 rc=3、不计入任一侧。两种记法计数都不加一，结论不依赖这个选择。
  - 11.10：57 / 1795 / 5013 / 1852 / 233 → 可判 → **DIRTY 46**。清单外 5 条（「Copy and swap Gateway state at startup rather than migrating the live copy in place」「replace migrated state databases without Windows file locks blocking the update」「Keep large agent databases registered after startup migrations … support moves back to SQLite」「Release SQLite snapshot disk space」，以及备份可选不带 Doctor 迁移原件），清单内 41 条。
- **协议的第二个盲点（只登记，不改规则）**：11.8 起 changelog 多了一个「### Upcoming deprecations」小节，逐条列出兼容记录和各自的迁移指南链接（11.8 / 11.9 各 40 行，11.10 为 41 行）。协议扫描整份 changelog，「migration guide」与「SQLite state」会命中，所以只要这个小节还在，任何版本都读成 DIRTY，与该版本实际改了什么无关。本次三个可判版本在清单外都另有命中（2 / 1 / 5），判定不依赖清单；11.9 清单外 0 命中，但它本身不可判。是否把这个小节排除在扫描范围之外属于规则修订，与 28.6 登记的「自述 in-range 数作为第三个可判量」是同一类问题，需要用户决定；在那之前照现规则记。当前计数 0/2，这两处怎么定都不会让本次读数开窗。
- **判据 ②：🔴。** 间隔 11.6 → 11.7 **3.35 天** / 11.7 → 11.8 **1.37 天** / 11.8 → 11.9 **0.60 天** / 11.9 → 11.10 **0.19 天**（约 4.6 小时）；4 周窗（10-30 → 11-27）主线 11 个 stable = **2.75/周**，另维护线 3 个（9.37 / 10.33 / 10.34）。
- **判据 ③：✅。** 四版 `engines.node` 都是 `>=24.16.0 <25 || >=26.1.0`，与 11.6 逐字相同。Mac Mini 的 Node 以 11-20 用户实测的 v26.12.1 为准，本次没有在 Mac Mini 上复核。
- **完整评估的触发条件**：能机械核对的三项都没有出现——(a) `npm view openclaw@2026.4.27 deprecated` 为空，按 npm 发布日 04-29 起算 211 天（28.6 写的 207 天按同一口径应为 205）；(f) 连续 CLEAN 0/2；(g) 时间 tripwire 8/180 天。(b)–(e) 没有收到信号。
- **tripwire [2/6]**：dev 实跑 check_upgrade.sh 读数「54/75 主线 stable（剩 21；另维护线 16 / -N patch 3 不计入）」，0/6 触发；[3/6] [4/6] 在 dev 是网络不可判，以 Mac Mini 每周一的运行结果为准。
- **读 changelog 时看到、没有核实的一条（登记给开窗前的完整评估）**：弃用期限清单里有 `doctor-pre-july-retired-state`，最早移除日期 2026-11-29，内容是「canonical SQLite state and byte-preserving archives for obsolete sources」。4.27 属于 2026-07 之前的安装，前置 D 的两段式路径依赖桥接版本的 Doctor 处理这类状态。11.10 在清单开头写明这些是「compatibility review dates, not removals in this release」，Doctor 迁移在各自的文档条件满足前仍保留。这条记录被真正移除之后，从 4.27 出发的路径是否还走得通，本次没有核实（属于升级路径文档对比，节奏规则下不做）；之后每次机械读数顺带记一句这条记录是否还在清单里。
- 下一次机械读数的位置为 28.8。

### 28.8 机械读数（2026-12-04，2026.11.11 / 11.12 / 11.13 / 12.1 / 12.2）

> 按节奏规则执行：只做三条判据的机械读数。没有做 dist 函数对照、docs 默认值对比、升级路径文档对比和前置 B 复查；不新开评估节，LAST_EVAL_DATE 仍是 2026-11-19。前置 C 仍停在 11.5 的状态。

- **上游**：latest = **2026.12.2**（12-03 20:11Z）。11.10 之后 9 天发了五个主线 stable：**11.11**（11-28 04:05Z，自述 7 in-range PR，maintenance release）/ **11.12**（11-29 05:42Z，93 个）/ **11.13**（12-01 01:20Z，569 个）/ **12.1**（12-02 04:50Z，新 minor 线，837 个，覆盖范围从一个 commit 起算而不是从 11.13 的 tag 起算）/ **12.2**（12-03 20:11Z，37 个）。extended-stable 仍是 2026.10.34；beta 指针与 latest 重合。
- **判据 ①：❌，连续干净计数仍 0/2。** 19.8 协议读数（叙述 / 带描述 PR / 裸 PR / 语义量 / 行内引用）：
  - 11.11：8 / 0 / 7 / 8 / 8 → 语义量 < 100 且行内引用 < 50 → rc=3。自述 7 in-range + 0 seed-only，Changes 段只有一句「This maintenance release concentrates on the fixes below」，hotfix 分支三条件全满足 → 内容直判 41 命中 → DIRTY；这 41 条全部在弃用期限清单里，清单外 0 条。不走该分支则 rc=3、不计入任一侧。两种记法计数都不加一。
  - 11.12：38 / 8 / 85 / 46 / 134 → 仅行内引用过门槛 → 可判 → **DIRTY 44**。44 条全部在弃用期限清单里，清单外 0 条。
  - 11.13：75 / 29 / 540 / 104 / 363 → 可判 → **DIRTY 45**。清单外 2 条（「Session lifecycle SDK migration」是 SDK 迁移说明，协议不做事后区分；「Inspect configured session stores and per-agent sandboxes」），清单内 43 条。
  - 12.1：14 / 21 / 816 / 35 / 32 → 语义量 < 100 且行内引用 < 50 → rc=3。自述 837 in-range ≥ 100，hotfix 分支不适用 → 不可判，不计入任一侧。整份 changelog 的迁移关键词扫描是 0 命中，但协议规定不可判优先，这里不记 CLEAN。
  - 12.2：12 / 2 / 35 / 14 / 33 → rc=3。自述 37 in-range + 0 seed-only，但 Changes 段有一条界面改动（首次运行时打开模型设置页），「自述无能力变更」这一条件是否满足有边际。适用 hotfix 分支则内容直判 1 命中（「startup model publication no longer reuses a closed SQLite reader」）→ DIRTY；不适用则 rc=3、不计入任一侧。两种记法计数都不加一，结论不依赖这个选择。
- **28.7 登记的弃用期限清单盲点，这次第一次单独决定了一个可判版本的读数**：11.12 清单外 0 命中，若把清单排除在扫描范围之外，它会读成 CLEAN。按现规则记 DIRTY。这个差别不影响当前计数：紧接着的 11.13 在清单外有 2 条命中，无论 11.12 怎么记，计数都回到 0。**12.1 起 changelog 不再有「Upcoming deprecations」小节**（12.1 / 12.2 的标题只有 Highlights / Changes / Fixes / Complete contribution record），这个盲点对之后的版本暂时不再起作用；小节是被移走还是只是这两版没写，没有核实。规则是否修订仍待用户决定。
- **28.6 登记的另一个盲点第二次出现**：12.1 有 837 个 PR，叙述只有 14 条、行内只引用 32 个，两量皆低于门槛，与 11.6 同形。新 minor 线的第一个版本读成不可判。12.x 的叙述条目写法也变了（标题后是句号而不是冒号），协议的计数方式不受影响。
- **判据 ②：🔴。** 间隔 11.10 → 11.11 **2.96 天** / 11.11 → 11.12 **1.07 天** / 11.12 → 11.13 **1.82 天** / 11.13 → 12.1 **1.15 天** / 12.1 → 12.2 **1.64 天**；4 周窗（11-06 → 12-04）主线 14 个 stable = **3.5/周**，为历次读数最高，另维护线 3 个（9.37 / 10.33 / 10.34）。
- **判据 ③：✅。** 五版 `engines.node` 都是 `>=24.16.0 <25 || >=26.1.0`，与 11.10 逐字相同。Mac Mini 的 Node 以 11-20 用户实测的 v26.12.1 为准，本次没有在 Mac Mini 上复核。
- **完整评估的触发条件**：能机械核对的三项都没有出现——(a) `npm view openclaw@2026.4.27 deprecated` 为空，按 npm 发布日 04-29 起算 218 天；(f) 连续 CLEAN 0/2；(g) 时间 tripwire 15/180 天。(b)–(e) 没有收到信号。
- **tripwire [2/6]**：dev 实跑 check_upgrade.sh 读数「59/75 主线 stable（剩 16；另维护线 16 / -N patch 3 不计入）」，0/6 触发；[3/6] [4/6] 在 dev 是网络不可判，以 Mac Mini 每周一的运行结果为准。按本次的 3.5/周估算，约 4 到 5 周后（2027 年 1 月上旬）到阈值，比 28.6 估的 1 月底早。
- **`doctor-pre-july-retired-state`（28.7 要求每次顺带记）**：11.11 / 11.12 / 11.13 的清单里仍有这一条，日期仍写 2026-11-29，而 11.12 与 11.13 的发布日已不早于这个日期。12.1 / 12.2 整个清单小节不在了，changelog 里也没有出现这个名字。这不能说明这条兼容记录已被移除：在发布包的 dist 目录里搜这个名字，五个版本都是 0 个文件，包括清单里还列着它的 11.11 与 11.13，所以这个搜索区分不了「还在」与「已移除」。从 4.27 出发的两段式路径在 12.x 上是否还走得通，本次没有核实，仍留给开窗前的完整评估。
- 下一次机械读数的位置为 28.9。

---
