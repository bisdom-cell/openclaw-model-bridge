# OpenClaw 完整配置文档
> 系统：Mac Mini (macOS) | 用户：bisdom
> 版本：**v37.9.394（2026-12-22）**（**6973 tests / 210 suites / 0 fail / 839 governance checks / 91 invariants / 23 meta rules / 14 MRD scanners / 13 providers / 安全 98/100 / VERSION 0.37.9.199**）。**V37.9.376（2026-10-27）WhatsApp 建连终止有界自动重启**：wa_keepalive 在告警轮对「linked+stopped」自动执行 restart.sh（每 6h ≤1 / 24h ≤2，结果写进告警，`WA_AUTO_RESTART=0` 关闭）——10-20 405 / 10-24 408 两次停摆 12.5h / 60h 同一恢复动作，用户决策 (b)。**V37.9.143（2026-06-12）外部评审2 P0 双兑现**：compatibility_matrix 漂移防护机器化（`gen_compat_matrix.py --check/--fix` 接入 full_regression doc-drift 层，首跑即抓 V37.9.142 手动刷新遗漏的 doubao json_mode 漂移 + 修 "5/4 verified" 分母超界 bug）+ slo_benchmark 四态 verdict（N_A_NO_TOOL_CALLS）/24h/7d 双窗口/Threshold Rationale 正文段（Mac Mini `python3 slo_benchmark.py --save` 重生成报告待用户执行）。完整 changelog 见 `CLAUDE.md`。**近期主线（V37.9.117 起）= 日落法北极星（原则 #34 + MR-22 sunset-over-accretion）**：系统演进默认动作从"加功能"转向"退役/合并复杂度"——意外频发真因是"组合"（简单正确部件交互面积超线性增长超过测试覆盖）非"复杂"，事故住在接缝里。日落法退役实操：V37.9.118（governance check repo_root abspath+ternary → os.getcwd() 单一源）/ V37.9.119（engine.py abspath→realpath）/ V37.9.120（auto_deploy 双副本一物多形根治）/ V37.9.122（FILE_MAP 豁免 RUNS_FROM_REPO_CLONE 单一真理源 + 修 check_registry 漏同步潜伏 bug）/ V37.9.123（status.json 内容漂移 CONTENT_DRIFT_EXEMPT 单一源 bash 收敛）/ V37.9.124（INV-OBSERVER-001 runtime check 收窄到契约核心类，缩 dev-production env-dependency 接缝）。**OpenClaw 升级第五次评估（2026-06-08）**：当前上游 v2026.6.1，#73358 dealbreaker 已 v2026.4.27 修复但 #59265 仍无 fix + 6.x 加 SQLite/plugin breaking → 用户决策继续 hold 到 6/20 时间表，目标 v2026.4.27（避开全部 4.29/5.x/6.x breaking），详见 `gateway_upgrade_eval_v2026.4.md` 第十四节。**治理体系**：governance_ontology.yaml v3.56，Ontology Plane Phase 4 P3（three_gate shadow wiring）+ Convergence Framework 5 specs（3 machine_sync）。**机会点雷达三件套**：跨源共振 + 项目对齐度 + 趋势加速 → 每日 06:00 红/黄/蓝机会点。**反幻觉双轴**：hallucination_guards（内容真实性 5 档）+ source_credibility（出处权威性 5 tier）。
> OpenClaw Gateway：**v2026.4.27（2026-06-11 已升级）**。三个月 hold（2026.3.13-1，五次评估）后于 6/11 完成升级——前置验证当日 GO（tripwire 0/6 + #59265 仍无 fix → 按 G2 决策树目标 4.27 + 4.27 未 deprecated 43 天稳定 + notes 确认含 #73358 fix），用户决策提前于原 6/20 窗口执行（原第七节 SOP 前置条件即"工作日白天快速回滚"）。**升级实录**：备份 → npm install -g openclaw@2026.4.27 → doctor --fix（legacy config 迁移 + 12 个 bundled plugin deps 自动安装 + sessions canonicalize + 71/116 plugins indexed, 0 errors）→ restart.sh → 验证全过：WhatsApp plugin manifest-first 自动加载（linked+connected, auth 保留）/ 双通道推送 ✓（WhatsApp 首次 send 撞 plugin 按需 staging 窗口 timeout, 10s 后重试即通——4.27 按需安装 baileys+jimp 机制）/ **真人 E2E：PA 回复完整可见, #59265 未复现** / preflight 85/0 + SLO 全部达标（p95 警告随窗口冲刷自愈, V37.9.126/131 预测兑现）。已知观察项：Discord groupPolicy allowlist 警告（我们不收群组入站, 无影响）/ #48703 hotfix 在 4.27 已冗余（上游 3.23 修复; **移除已于 V37.9.140 同日兑现** — restart.sh 补丁段退役, preflight 12/19 上游回归监控保留）。详见 `docs/gateway_upgrade_eval_v2026.4.md` 第十五节。**第六次评估（2026-07-04，V37.9.244，用户要求深评「4.27 能否无损稳定继续升级」）：继续 hold**——4.27→6.11（23 stable/2 个月）含三个结构性迁移（M1 WhatsApp/Discord 插件外部化 5.2 起核心包移除 / M2 状态 SQLite 渐进迁移 **6.11 仍进行中**（cron+auth 已迁含 cleanup、session store 未迁、session accessors 正在 refactor）/ M3 Gateway HTTP 栈换 Proxyline 5.12 正式 Breaking），且 **回滚从「30 秒无损」退化为「有损单向门」**（SQLite 迁移 cleanup 后 4.27 读不回 cron/auth 状态，凭据丢失 → WhatsApp 重链撞 408 限流史）+ Node 门槛升 ≥22.19。收益侧（冷调用根治 #93356 / WhatsApp 可靠性 / socket-timing 透传）诚实登记但不抵结构性风险。**三条收敛判据开窗**（数据驱动非日历）：① 连续 2 个 stable 无 session/SQLite 迁移 PR ② 周稳定版 ≤1 ③ Mac Mini node ≥22.19 就位。LAST_EVAL_DATE=2026-07-04（时间 tripwire 重置）。详见 eval doc **第十七节**。**第七次评估（2026-07-20，V37.9.267，2026.7.1 stable 发布触发判据跟踪）：继续 hold，判据全未满足**——① SQLite/session 弧线 ❌ 未收敛（7.1 仍 4+ session-accessor refactor PR #101178/101179/101180/101688 + SQLite state 处理）② 发版节奏 🟡 部分改善（6.11→7.1 间隔 13 天放缓，但同日两 patch）③ Node 门槛 🔴 再升级为**区间黑名单** `>=22.22.3 <23 ‖ >=24.15 <25 ‖ >=25.9`（根因 = PR #106065 SQLite WAL 数据损坏安全，7.1 拒绝有 WAL 漏洞的 node 运行时 = M2 单向门风险加深）。收益侧新增登记（launchd EX_CONFIG 停 flapping / SSE 解析健壮化 #96503 / WhatsApp 重连 rate-limit 缓解）但不抵结构性风险。下次跟踪 = 2026.7.2 stable 判据 1 核对。LAST_EVAL_DATE=2026-07-20。详见 eval doc **第十八节**。**第八次评估（2026-09-01，V37.9.336，2026.8.1 stable 发布触发判据跟踪；原跟踪点 2026.7.2 从未 stable，beta.1→beta.7 后被放弃并入 8.1）：继续 hold，判据首次分化 ❌✅⚠️**——① SQLite/session 弧线 ❌ **仍未满足**：session-accessor refactor 子弧线确已在 8.1 收尾，但主弧线**扩面**（新状态入 SQLite：shared credential store #121559/#121724/#126088 把团队 secret/env 搬进 SQLite；session 历史迁移 #127241/#131527/#131276；schema 迁移校验 #105583；WAL 损坏修复 #132844/#120597；启动期 doctor 迁移 #132135）+ 两条新 breaking 迁移（OpenProse 移除 #128494 / OpenAI route migration 明文 touches stored sessions）② 发版节奏 ✅ **首次满足**（7.1→8.1 间隔 49 天仅 1 minor，4 周窗口 ≈0.5/周，对比 6 月 7 stable 周更；7.2 攒进 8.1 而非小步 stable = 结构性收敛证据）③ Node 区间 ✅ **已满足**（上游 8.1 门槛未再收紧 + 我方 2026-07-24 已 `brew upgrade node` 25.6.1→**26.5.0** 落在 `>=25.9.0` 无上界区间，4.27-on-node26 兼容受控验证过）→ **卡点首次收敛到判据 ① 一条**，① 一满足即可开窗（届时只需走 SOP 7.0 三项前置）。🔴 **本次新增两个此前评估没有的判断维度**：(1) **第四类风险「默认自主行为扩张」**——8.1 把 7 项默认变更（6 项自主行为 + 1 项并发假设）设为默认生效，其中 3 项直接踩我们已立案的血案机制（Grounded dreaming 默认开 → dream_quota_blast_radius / ambient heartbeat 默认开 → heartbeat_md_pa_self_silencing / session reset default 变更 → pa_alert_contamination），故升级 SOP 7.0 新增前置 C「默认行为审计与显式关闭」（7 项）且须在首次启动前完成；(2) **持有成本首次可量化**——weixin 插件 peer floor 于 2.4.5（06-22）抬到 `>=2026.5.12`，4.27 被钉死在 2.4.4，而 2.4.8 今日发布 = 落后 4 版 / 71 天；官方 channel 插件（@openclaw/whatsapp / discord）与 core **锁步版本**（peer `>=2026.8.1`，逐 core 版本发布）→ **方案 B 中间版本更不可取**。收益侧新增登记：`OPENCLAW_SUPERVISOR_MODE=external`（#109162，外部 supervisor 拥有 Gateway 生命周期 = 正对我们 launchd 单一管理者不变式）/ `openclaw backup sqlite` 快照+校验+恢复（#105718，升级前快照缓解手段实质增强）/ newer-database-state fence（#132916/#133081，部分缓解 M2 但保护方向向前不向后）/ HTTP API 部分流后失败诚实报 error（#133275，与 fail-plausible 关切同源）。4.27 仍未 deprecate（发布 125 天）。下次跟踪 = 2026.9.1 stable 判据 ① 核对（beta.1 已 08-28 发布）。**同日追加 19.8 判据 ① 提前读数 + 核对协议**：对 2026.9.1-beta.1 的提前读数 = **不可判（N/A）非干净**——`sqlite`/`migrat` 计数全为 0 是**内容还没写**（1,520 条无描述裸 PR 行 + 仅 17 条叙述，对比 8.1=506 / 7.1=1719），典型假绿且误判方向最贵（会让判据 ① 计数错误 +1 提前开窗）。设计协议时第二次自我证伪：「只扫叙述段」被 7.1 否决（其 session-accessor 证据 #101178/#101179 住在 contribution record 段且带描述）→ 协议固定「整份扫描 + 内容门槛按叙述条目+带描述 PR 条目计，<100 判不可判(rc=3)」，实测 8.1→rc=2 DIRTY 24 hits / beta.1→rc=3。**刻意不做成仓库脚本**（每 6–8 周一次手动执行，可复制命令块足够；日落法：常驻脚本退役不了任何东西），守卫改钉协议要害防简化回裸 grep。LAST_EVAL_DATE=2026-09-01。详见 eval doc **第十九节**。**第九次评估（2026-09-06，V37.9.350，2026.8.2/9.1/9.2 三个 stable 5 天内发布触发判据跟踪）：继续 hold，判据 ❌🔴✅**——① 8.2 DIRTY 36 命中（stop incomplete session migrations #134025 / SQLite schema comparison #133627 / cron SQLite migration #133858）；9.1/9.2 changelog 换格式（合并叙事段落 + 行内 (#PR) 引用 + 无标题裸 PR 行）致原 19.8 协议按叙述条目计 77/69 判「不可判」→ **尺子坏了非内容不够**（9.1 行内引用 924 个唯一 PR > 8.1 的 802），按协议自带重标定分支加 `inline_pr_refs`（骨架 beta.1=10，门槛 50）→ 9.1 DIRTY 11（schema-17 session repair atomic / shared credential migration / SQLite writer lifecycle）、9.2 DIRTY 4（malformed SQLite DB 诊断）→ 连续干净计数仍 0；**session store 已入 SQLite 至 schema 17 = M2「未迁」已成「已迁在加固」，回滚单向门覆盖 sessions** ② 🔴 由 ✅ 退回：6 天 4 个 stable（8.1/8.2/9.1/9.2；9.1 与 8.x 引用零重叠 = 真新工作非重切），积压冲刷假设待下一 stable 间隔定性（≥14 天回 ✅ / <7 天持续未满足）③ ✅ engines 9.1/9.2 与 8.1 逐字同。**第四类风险续增 3 项**（8.2 同 agent 会话默认互见含 retained cron sessions #133469 / 9.2 跨 agent 会话访问默认开 #136755 / 9.2 Swarm 并发 sub-agent 默认开 #136514）→ 7.0 前置 C 7→10 项。持有成本：weixin 落后 3 个已发布版本 / 76 天（更正第八次「4 版」：2.4.7 从未发布）；channel 插件锁步 9.2 再证（peer ≥2026.9.2）；Plugin SDK 5 条 import 路径退役 09-01 落地 + context aliases 09-08 起可移除。收益侧新增：update 失败自动回滚 npm candidate + 保留配置/secret refs（#135462，升级失败态回滚，成功后仍单向门）/ 启动韧性 legacy cron 隔离 + migration warnings 降级不拒启（#135773）/ `cron.skipMissedJobs`（#135071）/ `channels.<id>.enabled:false` 不加载插件（#136211）/ settings 免重启（#138112）/ 备份拒收损坏归档头（#137718）。LAST_EVAL_DATE=2026-09-06。详见 eval doc **第二十节**。**第十次评估（2026-09-09，V37.9.351）**：2026.9.3（09-08）= 20.6 预设「下一 stable」到期 → **继续 hold（❌🔴✅ 同上但证据更硬）**：① 9.3 修订协议可判（叙述 203 / 行内 859，与 9.2 零重叠 = 真新工作）→ DIRTY 16（Node 强制升级防 SQLite 文本截断 #140672 / schema 版本延迟发布 / 无扩展 SQLite 构建 #139415 / 迁移阻塞停 restart loop）计数仍 0 ② 9.2→9.3 间隔 **3 天**（9 天 5 stable，4 周窗 1.25/周）→ 20.6 预注册「<7 天持续未满足」分支命中，「积压冲刷」假设证伪 ③ engines **首次在 8.x/9.x 线内收紧** `>=24.16.0 <25 || >=26.1.0`（Node 22/25 全退出），26.5.0 仍在区间；Node↔SQLite 耦合二次收紧。第四类风险 +2（9.3 递归子会话默认开 #138059 / 更新失败自动用推理修复 #139495）→ 7.0 前置 C 10→12；持有成本 weixin 落后 3 版 / 79 天 + 9.3 携 4 条 Breaking SDK + context aliases 移除窗口 09-08 已到；收益侧 Safer updates 隔离 candidate rehearse（升级失败面保护更完整，成功后仍单向门）。LAST_EVAL_DATE=2026-09-09。详见 eval doc **第二十一节**。**第十一次评估（2026-09-13，V37.9.353）**：2026.9.4（09-11）= 21.5 预设「下一 stable」到期 → **继续 hold（❌🔴✅）**：① 9.4 修订协议可判（叙述 59 / 行内 331，仅靠行内引用过门槛 = 修订协议第三次救场）→ DIRTY 9（schema 变更阻断自动回滚 #140339 / session SQLite import / auth profile 迁移 / SQLite sidecar）计数仍 0，且**上游 changelog 自述「Changed database schemas … block automatic rollback … Use a verified backup before migration-bearing upgrades」= 17.4 单向门被上游文档追认** ② 9.3→9.4 间隔又 3 天（12 天 6 stable，4 周窗 1.5/周，beta 指针与 latest 重合）→ 节奏稳态化，**预注册评估节奏日落规则**：三项全同只在最新节追加读数、不新开评估节、不重置 LAST_EVAL_DATE ③ engines 与 9.3 逐字同（26.5.0 仍在），前置 A 加「升级后核实服务 Node 未被 updater 替换」（9.4「replace unsupported service Node runtimes」）。第四类风险**零新增**（Cloud ready workers 目标值仅在已配置云 provider 时非零 / Command review 的模型审查器 9.2 已在且门控 `mode=auto`，均登记不入前置 C，仍 12 项；第 12 项 #139495 被 9.4「auto triage 需确认」部分缓解，原位加注不撤项）。持有成本 weixin 落后 3 版 / 83 天；context aliases 到期未移除仍 `removal-pending`；新弃用 credential-prompt 字符串签名至 11-30（前置 B 加注）。收益侧：schema-neutral 更新失败自动回滚（对 migration-bearing 的 4.27→9.x 不适用）/ `OPENCLAW_CONFIG_READONLY=1` / Node runtime recovery / 9.2–9.3 更新链缺陷 9.4 才修（方案 B 再证不可取）。LAST_EVAL_DATE=2026-09-13。详见 eval doc **第二十二节**。**第十二次评估（2026-09-22，V37.9.354）**：2026.9.5（09-19）= 22.5 预设「下一 stable」到期，且 9.4→9.5 间隔 7.94 天使判据 ② 由 🔴 变 🟡 = 日落规则「任一判据状态变化」→ 新开第二十三节（非追加读数）→ **继续 hold（❌🟡✅）**：① 9.5 修订协议可判（叙述 54 / 行内 217，修订协议第四次救场）→ DIRTY 2（shared WAL after refused restore / shared-state repair for July upgrades #149918/#149753/#149653 + Plugin SDK Gateway V2 迁移）计数仍 0 = 连续第六个 DIRTY，Highlights 首条即「Doctor preserves session history」② 🟡 7.94 天是 7.1→8.1 以来首个 ≥7 天间隔，但 4 周窗主线 7 stable = 1.75/周 + 维护线自 6.35 跳到 7.x（7.33–7.35 四天三版）→ 🟡 ≠ ✅ ③ engines 三版逐字同。**第四类风险 +1 → 前置 C 12→13**：`tools.message.crossContext.allowAcrossProviders` 默认 false→true（#149875，dist 9.4 `=== true` → 9.5 `!== false`，「Upgrades adopt this default when the setting is omitted」），`message` 在 PA 白名单内 = 首个直接落在 PA 白名单工具上的默认翻转，首次启动前须显式 false；并发上限 `cpus × 4` 且 16 上限退役（#147423）第 7 项原位加注；Daybreak cyberFailover 只对 `OPENAI_CYBER_POLICY_REFUSAL` 触发登记不入。持有成本 weixin 2.4.9 已转 stable（09-17）peer 仍 ≥2026.5.12 → 落后 4 版 / 92 天；Gateway V2 传输迁移进前置 B。收益侧：Service upgrades 保留 Gateway 认证（#149686，对准 R1 但非 WhatsApp 凭据）/ 9.4→9.5 update 路径缺陷 9.5 才修（#151977，方案 B 第三次再证）/ Gateway 启动中不再被反复 stall。**预注册 tripwire [2/6] 版本差距 39/50 约 4 周内触发时的处置**（评估 + 改口径/调阈值/接受每周告警 三选一，本次不改机器）。LAST_EVAL_DATE=2026-09-22。详见 eval doc **第二十三节**。 **第十三次评估（2026-09-24，2026.9.6，eval doc 第二十四节）→ 继续 hold**：① 9.6 DIRTY 7 计数仍 0 / ② 由 🟡 回到 🔴（4.91 天，4 周窗主线 2.0/周）/ ③ engines 四版逐字同；Tool Search 默认开（#154068）dist 门控不触发我方自定义 provider 但与上游文档不一致 → 前置 C 第 14 项预防性 `tools.toolSearch: false`；tripwire [2/6] 40/50。 **第十四次评估（2026-10-02，2026.9.7，eval doc 第二十五节）→ 继续 hold**：判据与第十三次逐项相同（① 9.7 DIRTY 20 计数仍 0 / ② 6.19 天仍 🔴，4 周窗主线 1.5/周属单点读数 / ③ engines 五版逐字同），因 Discord `allowBots` 省略时由丢弃变接收（#157091，dist 代码级翻转）按日落规则新开节 → 前置 C 第 15 项预防性 `channels.discord.allowBots: false`（当前 `groupPolicy` 空白名单下不触发，保护来自运营配置而非代码门控）；前置 B 加 weixin 2.4.9 仍引用三个 removal-pending SDK 子路径的核对；7.4 加 `max_tokens` 核对（#85889）；预注册「新默认自主行为」判定口径（代码级翻转 × 落在我方面上）；tripwire [2/6] 43/50。 **2026.9.8 追加读数（2026-10-05，eval doc 25.6）→ 继续 hold**：三判据与第十四次逐项相同（① 9.8 hotfix 规模 stable 按 19.8 本日修订分支内容直判 DIRTY 2 计数仍 0 / ② 2.94 天 🔴 / ③ engines 六版逐字同）且按 25.5 口径无新默认自主行为（Tool Search 门控函数 9.7↔9.8 逐字节相同、discord allowBots 不变）→ 日落规则首次走「追加读数」分支，不新开节、LAST_EVAL_DATE 保持 10-02；tripwire [2/6] 45/50 剩 5，预计 10-12 或 10-19 触发。 **2026.9.9 / 10.1 / 10.2 追加读数（2026-10-12，eval doc 25.7）→ 继续 hold**：9 天连发三个 stable，三判据与第十四次逐项相同（① 9.9 DIRTY 1（hotfix 分支，结论不依赖该分支是否适用）/ 10.1 DIRTY 28 / 10.2 DIRTY 1，计数仍 0；② 5.31 / 2.55 / 1.28 天 🔴；③ engines 自 9.3 起九版逐字同），按 25.5 口径经 dist 核实无新默认自主行为（10.2 provider-native compaction 只对 `openai`/`anthropic` provider 门控、我方 `qwen-local` openai-completions 不经过；Claws 迁移为手动 + experimental 开关；Tool Search 门控函数与 discord `allowBots` 均不变）→ 追加读数、LAST_EVAL_DATE 保持 10-02。**前置 B 跟踪点兑现**：10.1 真删除 `config-runtime`/`channel-message`/`infra-runtime`，weixin 2.4.10（10-11）为迁移版本 → 目标 ≥10.1 须同窗口装 weixin ≥2.4.10；7.2/7.4 加 WhatsApp 凭据迁移核对；tripwire [2/6] 48/50 剩 2，预计 10-19 触发（处置按 23.5 预注册：改口径/调阈值/接受每周告警三选一）。**第十五次评估（2026-10-20，V37.9.373，tripwire [2/6] 触发日 + 10.3 / 10.4 / 10.5）：继续 hold，判据 ❌🔴✅ 与第十四次相同**（① 10.3 DIRTY 4 / 10.4 hotfix 分支直判 DIRTY 1 / 10.5 DIRTY 21，计数仍 0；② 间隔 1.34 / 2.43 / 2.89 天，4 周窗主线 2.25/周历次最高；③ engines 自 9.3 起十二版逐字同）。**tripwire 触发日处置**：现行口径 52/50，按 23.5 预注册用户选「改口径」→ check_upgrade 只数主线 minor stable（-N patch 与维护线 tag 分桶列出不计入，`MAINT_PATCH_MIN`=32），读数 52→39，约 11 月下旬再触发。**dist 实证 3 项默认行为翻转进前置 C（15→18）**：owner-conversation automation repair 默认开（`cron` 在 PA 白名单，失败任务会往 PA 主会话注入修复回合 → `cron.failureAlert.enabled: false`）/ exec 空输出完成事件聊天通道默认开（→ 显式 false）/ 多 agent 入站无 binding 不再取第一个 agent（**同日 26.6 实跑定档**：不加标记经桥接 WhatsApp 落 main + `workspace-main`，直跳留 research 但 systemAgent 归 main → 首次 Doctor 前给 research 加 `default: true`）；另 1 项开窗前全量 docs 基线（4.27→10.5 实测 1,669 条）。**更正 25.7**：repair 代码自 10.1 起即在、10.1 changelog 未写 → 候选来源补 docs 默认值增量对比协议（26.4）。7.2 加 agents/bindings 与 openclaw cron 只读命令，7.4 加 Runtime 行迁移核对。LAST_EVAL_DATE=2026-10-20。详见 eval doc **第二十六节**。 **同日 26.6 新增前置 D 两段式升级**：目标版本自带升级文档要求 2026-07-01 前的安装先升 2026.9.5 跑 Doctor 再升目标（9.7 起写入，四次评估漏核），7.3 已改为两段。 **第十六次评估（2026-10-27，V37.9.375，2026.10.6 / 10.7 两个 stable 触发，eval doc 第二十七节）：继续 hold，判据 ❌🔴❌**——① 10.6 DIRTY 4 / 10.7 DIRTY 1 计数仍 0；② 3.64 / 1.79 天 🔴，4 周窗主线 2.5/周历次最高；③ **由 ✅ 变 ❌**：10.6 起 `engines.node` 收紧为 `>=24.22.1 <25 || >=26.12.1`（根因 = Node 2026-10 安全发布拒绝 eMudhra 事件被攻破密钥签发的 TLS 链，非 SQLite；10.6+ 启动守卫 `assertSupportedRuntime`、Gateway 运行时选择与 `openclaw update` 预检都执行该下限），Mac Mini 26.5.0 落到区间外 → 按日落规则新开节；行动 = `brew upgrade node` 至 ≥26.12.1 + restart.sh 验证，**不等开窗**（4.27 守卫只要 ≥22.14.0）。dist 复查七个门控函数 10.5↔10.7 逐字同 + docs 默认值对比仅 4 条（★ 1 登记不入）→ 无新默认自主行为，前置 C 保持 18；26.6 升级路径文档对比首次执行：桥接版本 2026.9.5 未变；前置 B：exports 零删除，weixin 2.4.10 主导入全部可解析。持有成本 55 stable（主线 41 / 维护线 11 / -N 3）、tripwire [2/6] 41/50、weixin 落后 5 版 / 127 天、4.27 未 deprecate 180 天。LAST_EVAL_DATE=2026-10-27。**同日用户已 `brew upgrade node` → 26.12.1 并 restart.sh 验证健康 → 判据 ③ 我方侧回 ✅（上游侧逐 stable 复核）。** **2026.10.8 / 10.9 追加读数（2026-11-02，V37.9.377，eval doc 27.6）：继续 hold，判据 ❌🔴✅ 与 10-27 后记记录的状态逐项相同**——① 10.8 DIRTY 2 / 10.9 按 19.8 hotfix 分支内容直判 DIRTY 2（结论不依赖分支是否适用）计数仍 0；② 3.16 / 2.18 天 🔴，4 周窗主线 2.5/周；③ engines 与 10.6 逐字同 + Mac Mini 26.12.1 在区间（上游、我方两半皆在区间）；七个门控函数 10.7↔10.9 逐字同 + docs 默认值对比 4 条（★ 1 登记不入）+ exports 零变化 + 桥接 2026.9.5 未变 → 无新默认自主行为，前置 C 保持 18 → 按日落规则追加 27.6 不新开节、LAST_EVAL_DATE 保持 2026-10-27。持有成本 59 stable（主线 43 / 维护线 13 / -N 3）、tripwire [2/6] 43/50 剩 7（预计 11-23 前后触发按 23.5 处置）、weixin 落后 5 版 / 133 天、4.27 未 deprecate 187 天。**2026.10.10 / 11.1 / 11.2 追加读数（2026-11-09，27.7）**：① 10.10 DIRTY 3 / 11.1 DIRTY 4 / **11.2 CLEAN 0 命中 = 协议建立以来首个 CLEAN，连续干净计数 0 → 1（1/2）**，状态符号仍 ❌；② 4.44 / 2.30 / 3.00 天 🔴，4 周窗主线 2.75/周；③ 上游放宽回 `>=24.16.0 <25 || >=26.1.0`（安全下限降为非阻塞推荐），Mac Mini 26.12.1 不回退 ✅；七个门控函数 10.9↔11.2 逐字同 + docs 默认值对比 133 条（★ 35）逐条登记不入 + Doctor `allowFrom → groupAllowFrom` 复制判为物化既有回退进 7.2 / 7.4 核对 + exports +5/−1 后零变化 + 桥接 2026.9.5 未变 → 无新默认自主行为，前置 C 保持 18 → 追加 27.7 不新开节、LAST_EVAL_DATE 保持 2026-10-27。持有成本 62 stable（主线 46 / 维护线 13 / -N 3）、**tripwire [2/6] 46/50 剩 4（预计 11-16 或 11-23 触发按 23.5 处置）**、weixin 落后 5 版 / 140 天、4.27 未 deprecate 194 天；下一 stable 若再 CLEAN → ① 满足 → 新开第二十八节正式评估。 **2026.11.3 追加读数（2026-11-11，27.8）**：① 六点读数 20 / 10 / 24 / 30 / 34 不可判，hotfix 分支三条件全满足（34 in-range + 0 seed-only + 自述无新配置项与功能）→ 内容直判 0 命中 → **N/A_HOTFIX 不计入任一侧，连续干净计数仍 1/2**；② 2.34 天 🔴，4 周窗主线 2.5/周；③ engines 与 11.2 逐字同 ✅；门控函数逐字同、docs 默认值对比 3 条 ★ 0；升级路径文档对比抓到 changelog 未写的默认值变化（未设 `maxTokens` 的模型行输出上限 8192 → 32768，我方 `qwen-local` 行显式 8192 不生效，进 7.2 / 7.4 核对，不入前置 C） → 追加 27.8 不新开节、LAST_EVAL_DATE 保持 2026-10-27。持有成本 64 stable（主线 47 / 维护线 14 / -N 3）、**tripwire [2/6] 47/50 剩 3**、weixin 落后 5 版 / 142 天、4.27 未 deprecate 195 天。 **第十七次评估（2026-11-19，V37.9.388，2026.11.4 / 11.5 两个 stable 触发，eval doc 第二十八节）：继续 hold，判据 ❌🔴✅**——① 11.4 DIRTY 2 / 11.5 DIRTY 3，**连续干净计数 1 → 0**；② 5.42 / 1.25 天 🔴，4 周窗主线 2.5/周；③ engines 与 11.3 逐字同 ✅。状态符号与 27.8 全同，但 **11.5 dist 实证 heartbeat 机制整体退役**（运行时不再读 HEARTBEAT.md，heartbeat 配置键成为无效配置，Doctor 把它转成默认启用、每 30 分钟在 agent 主会话跑一个回合、投递 owner 私聊的自动化任务，重复抑制与无路由跳过取消）= 落在我方面上的默认自主行为变化 → 按日落规则新开节；前置 C 第 3 项改写为可执行步骤（第二段 Doctor 前给 agents.defaults.heartbeat 加 every 0m 则任务停用创建）、第 6 项更正（approvalPolicy 已退役，改用 skills.workshop.autonomous.mode），仍 18 项；7.2 / 7.4 加 heartbeat 读数与自动化任务核对；上游文档有 9.5 / 9.7 两个中转版本、我方工作区的嵌套 workspace-state.json 布局指向 9.7，与 heartbeat 转换结果一并登记为**开窗前须在沙箱实跑两段 Doctor 定档**（本次 dev 未能实跑）；共享状态库升 schema 30。持有成本 67 stable（主线 49 / 维护线 15 / -N 3）、**tripwire [2/6] 49/50 剩 1**（下一个主线 stable 后的周一触发，按 23.5 处置）、weixin 落后 5 版 / 150 天、4.27 未 deprecate 206 天。LAST_EVAL_DATE=2026-11-19。 **2026.11.6 机械读数（2026-11-20，eval doc 28.6，节奏规则首次执行）**：① 协议读数 17 / 52 / 137 / 69 / 33 不可判、不计入任一侧，连续干净计数仍 0/2；② 2.29 天 🔴；③ engines 同 ✅；4.27 未被弃用；tripwire [2/6] 读数 50/50 到阈值 → 用户决策阈值 50 → 75（check_upgrade.sh 默认值），下周一不告警；LAST_EVAL_DATE 不变。**2026.11.7 / 11.8 / 11.9 / 11.10 机械读数（2026-11-27，eval doc 28.7）**：① 11.7 DIRTY 2 / 11.8 DIRTY 41 / 11.9 不可判 / 11.10 DIRTY 46，连续干净计数仍 0/2；② 3.35 / 1.37 / 0.60 / 0.19 天 🔴，4 周窗主线 2.75/周；③ engines 同 ✅；4.27 未被弃用；tripwire [2/6] 读数 54/75；11.8 起 changelog 的弃用期限清单会让协议每版命中，只登记不改规则；LAST_EVAL_DATE 不变。**2026.11.11 / 11.12 / 11.13 / 12.1 / 12.2 机械读数（2026-12-04，eval doc 28.8）**：① 11.12 DIRTY 44（全部在弃用期限清单里）/ 11.13 DIRTY 45 / 11.11、12.1、12.2 不可判，连续干净计数仍 0/2；② 2.96 / 1.07 / 1.82 / 1.15 / 1.64 天 🔴，4 周窗主线 3.5/周；③ engines 同 ✅；4.27 未被弃用；tripwire [2/6] 读数 59/75；12.1 起 changelog 不再带弃用期限清单小节；LAST_EVAL_DATE 不变。
---
## 一、系统架构（V28.1 四层架构）

### 1.1 架构总览
```
┌─────────────────────────────────────────────────────────────────────┐
│                        用户层 (WhatsApp)                            │
└────────────────────────────┬────────────────────────────────────────┘
                             │
┌────────────────────────────▼────────────────────────────────────────┐
│  ① 核心数据通路（实时对话 + 多模态）                                  │
│                                                                     │
│  WhatsApp ←→ Gateway (:18789) ←→ Tool Proxy (:5002) ←→ Adapter (:5001) ←→ LLM Providers  │
│  Discord     [launchd管理]        [策略过滤+监控]       [认证+能力路由]   [13 个: primary=  │
│              [媒体存储]           [图片base64注入]      [Fallback降级]     PROVIDER env,   │
│                                                                  现 deepseek_flash]       │
│                  │                    │                    │                               │
│                  │               /health ──→ /health       │                               │
│                  │               /stats (token监控)        │                               │
│                                                                     │
│  图片流程：Gateway存储jpg → Proxy检测<media:image> → base64注入       │
│           → Adapter检测image_url → 能力感知路由到 vision-capable       │
│             provider（现 primary deepseek_flash 自身多模态）→ 图片理解     │
└──────────────────┼────────────────────┼────────────────────┼────────────────────────┘
                   │                    │                    │
┌──────────────────▼────────────────────▼────────────────────▼────────────────────────┐
│  ② 定时任务层（system crontab，不经过 LLM 链路）                                     │
│                                                                                     │
│  每3h    ArXiv论文监控 ──→ KB写入 + notify推送                                     │
│  每天    HF Daily Papers ──→ KB写入 + notify推送（V30.5新增）                       │
│  每天    Semantic Scholar ──→ KB写入 + notify推送（V30.5新增）                       │
│  (退役)  DBLP CS论文（V37.9.383 删除：dblp.org 反爬，S2/ACL 覆盖同类论文）            │
│  每天    ACL Anthology NLP ──→ KB写入 + notify推送（V30.5新增）                      │
│  每3h    HN热帖抓取 ──→ KB写入 + notify推送                                        │
│  每天×3  货代Watcher ──→ LLM分析(直接curl) + KB写入 + notify推送                    │
│  每天    OpenClaw Releases ──→ LLM富摘要 + KB写入 + notify推送                     │
│  每小时  Issues监控 ──→ KB写入 + notify推送                                        │
│  每天    KB晚间整理                                                                  │
│  每天    KB每日摘要 ──→ ~/.kb/daily_digest.md（LLM对话时可查）                          │
│  每周    KB跨笔记回顾 ──→ LLM深度分析 + notify推送                                   │
│  每周    健康周报 ──→ notify推送                                                    │
└─────────────────────────────────────────────────────────────────────────────────────┘
                                       │
┌──────────────────────────────────────▼──────────────────────────────────────────────┐
│  ③ 监控层（多级自动告警）                                                            │
│                                                                                     │
│  每30min  wa_keepalive ──→ 真实发送零宽字符 ──→ 失败则记录日志                         │
│  日间4次  job_watchdog(08/12/16/20:30) ──→ job状态+日志扫描(24h窗) ──→ 失败→notify告警(默认Discord)│
│  实时     proxy_stats ──→ token用量 + 连续错误计数 ──→ 阈值告警                       │
│  /health  三层健康端点：Gateway(:18789) → Proxy(:5002) → Adapter(:5001)              │
└─────────────────────────────────────────────────────────────────────────────────────┘
                                       │
┌──────────────────────────────────────▼──────────────────────────────────────────────┐
│  ④ DevOps层（自动部署 + 体检）                                                       │
│                                                                                     │
│  GitHub (main) ──→ auto_deploy.sh (每2min轮询)                                      │
│                     ├─ git fetch + pull                                              │
│                     ├─ 单测验证（proxy_filters变更时）                                 │
│                     ├─ 文件同步（仓库→运行时，FILE_MAP ~118 个映射）                            │
│                     ├─ 每小时漂移检测（md5全量比对）                                   │
│                     ├─ 按需restart（核心服务文件变更时）                                │
│                     └─ preflight_check.sh --full（部署后自动体检）                │
│                         ├─ 单元测试 (proxy_filters + registry)                       │
│                         ├─ 注册表校验                                                │
│                         ├─ 文档漂移检测                                              │
│                         ├─ 脚本语法 + 权限检查                                       │
│                         ├─ Python语法检查                                            │
│                         ├─ 部署文件一致性（仓库 vs 运行时）                            │
│                         ├─ 环境变量检查（bash -lc 模拟cron）                          │
│                         ├─ 服务连通性（5001/5002/18789）                              │
│                         └─ 安全扫描（API key + 手机号泄漏）                           │
│                                                                                     │
│  开发流程：Claude Code → claude/分支 → GitHub PR → main → auto_deploy → Mac Mini     │
└─────────────────────────────────────────────────────────────────────────────────────┘
```

### 1.2 Tool Proxy 策略详情
```
请求进入 do_POST
    │
    ├─ 系统消息过滤：[System Message]短消息(<200字) / Session Startup → 空SSE返回
    ├─ Announce直推：[System Message]长消息(>200字) → 提取summary → 直接SSE返回
    ├─ FORCE_SYSTEM注入：最高优先级压制onboarding欢迎语
    ├─ [NO_TOOLS]标记：强制清空工具（纯推理模式）
    ├─ 拦截层1：KB Write → kb_write.sh
    ├─ 拦截层2：KB Review → kb_review.sh
    ├─ 工具过滤 (24→12) + Schema简化
    ├─ 自定义工具注入 (data_clean + search_kb) [V30.3/V30.5]
    ├─ 自定义工具拦截执行：
    │   ├─ data_clean → subprocess data_clean.py → 直接返回格式化结果
    │   └─ search_kb → 语义搜索(kb_rag.py, +source/recent_hours过滤) + 关键词补充 → followup LLM调用 → 自然语言回答
    ├─ 参数修复/别名映射
    ├─ 200KB消息截断
    ├─ 非流式→SSE转换
    ├─ /Volumes/写入重定向
    └─ token/error 监控 (proxy_stats)
```

### 1.3 核心组件详情
| 组件 | 端口 | 文件位置 | 功能 | 进程管理 |
|------|------|----------|------|----------|
| OpenClaw Gateway | 18789 | 全局安装 (npm) | WhatsApp接入、**媒体存储**、工具执行、会话管理 | launchd (KeepAlive) |
| Tool Proxy | 5002 | ~/tool_proxy.py + ~/proxy_filters.py | HTTP层 + 策略层：工具过滤、**图片base64注入**、**自定义工具注入+拦截**（data_clean+search_kb）、Schema简化、参数修复、SSE转换、截断、token监控 | launchd plist |
| Adapter | 5001 | ~/adapter.py | 多Provider转发、认证、**能力感知多模态路由**、Fallback降级 | launchd plist |
| LLM Providers | - | providers.py + providers.d/ | **13 个 provider（7 built-in + 6 plugins，V37.9.393 +`deepseek_flash` = DeepSeek V4.1 Flash @ ai-tokenhub，V37.9.394 探针后 feature_verified 并切为主力）**；primary 由 `PROVIDER` env 决定（现 deepseek_flash，V37.9.394；此前 doubao_21_tokenhub = Doubao Seed 2.1 Pro @ ai-tokenhub，V37.9.381；方舟版 doubao_21 的 key 2026-10-28 被停用后退役）；fallback 链 `FALLBACK_ORDER`（deepseek_full→doubao_21_tokenhub→deepseek→qwen，primary 自动排除 → 实际 deepseek_full→deepseek→qwen）；Qwen3 端点走 `REMOTE_BASE_URL` env | 外部服务 |
---
## 二、关键文件清单
| 文件 | 路径 | 用途 |
|------|------|------|
| 主配置 | ~/.openclaw/openclaw.json | OpenClaw核心配置（**不可含identity字段**） |
| cron任务 | ~/.openclaw/cron/jobs.json | ~~openclaw 内建 cron~~（V29.1 起已废弃，全部任务统一走 system crontab，见 jobs_registry.yaml） |
| workspace state | ~/.openclaw/workspace/.openclaw/workspace-state.json | onboardingCompletedAt标记 |
| **workspace CLAUDE.md** | **~/.openclaw/workspace/.openclaw/CLAUDE.md** | **V29.1新增：PA身份+每日KB摘要，每个session自动加载（kb_inject.sh生成）** |
| 工具代理（HTTP层） | ~/tool_proxy.py | 请求/响应中间层（V27：HTTP收发+日志） |
| 工具代理（策略层） | ~/proxy_filters.py | **V27新增** 过滤/修复/截断/SSE转换，纯函数无网络依赖 |
| 任务注册表 | ~/openclaw-model-bridge/jobs_registry.yaml | **V27新增** 统一登记system+openclaw双cron任务 |
| 注册表校验器 | ~/openclaw-model-bridge/check_registry.py | **V27新增** 校验ID唯一/路径存在/字段完整 |
| 回滚指南 | ~/openclaw-model-bridge/ROLLBACK.md | **V27新增→2026-09-09 重写** 代码回滚 = git revert 单 commit + auto_deploy 同步 + restart.sh（v26-snapshot tag 已不存在；Gateway 回滚见升级评估 7.5） |
| KB写入脚本 | ~/kb_write.sh | KB记录执行脚本（v18已加目录锁+原子写） |
| KB回顾脚本 | ~/kb_review.sh | **V29升级→V37.5 重写：LLM深度分析 + notify 推送（默认 Discord）** |
| **KB搜索工具** | **~/kb_search.sh** | **V29新增：按需查询（关键词/标签/来源/统计概览）** |
| **KB每日摘要** | **~/kb_inject.sh** | **V29新增：每日07:00生成~/.kb/daily_digest.md，供LLM对话查阅** |
| **运维日报** | **~/daily_ops_report.sh** | **V36.2新增：合并对话质量+Token用量为一条推送（conv_quality.py+token_report.py --no-push）** |
| **对话质量分析** | **~/conv_quality.py** | **V29.2新增→V36.2改为--no-push模式：由daily_ops_report.sh调用** |
| **Token用量分析** | **~/token_report.py** | **V29.2新增→V36.2改为--no-push模式：由daily_ops_report.sh调用** |
| **KB智能去重** | **~/kb_dedup.py** | **V29.2新增→V36.2合并到kb_evening.sh：晚间整理时自动执行** |
| **KB标签自动化** | **~/kb_autotag.py** | **V29.2新增：9类关键词推断标签，集成到kb_write.sh，支持批量retag** |
| **本地Embedding引擎** | **~/local_embed.py** | **V29.3新增：sentence-transformers本地向量生成，零API调用/零限速/零成本** |
| **KB文本向量索引** | **~/kb_embed.py** | **V29.3新增：notes+sources分块→本地embedding→~/.kb/text_index/** |
| **KB RAG语义搜索** | **~/kb_rag.py** | **V29.3新增：自然语言查询KB，支持--context(LLM注入)/--json(脚本调用)** |
| ~~ArXiv KB归档脚本~~ | ~~~/kb_save_arxiv.sh~~ | ~~已废弃（V28: 功能合并到 arxiv_monitor）~~ |
| **ArXiv AI论文监控** | **~/.openclaw/jobs/arxiv_monitor/run_arxiv.sh** | **V28新增：ArXiv论文监控 + KB写入 + rsync备份（合并原 monitor-arxiv-ai-models + kb-save-arxiv）** |
| **HF Daily Papers** | **~/.openclaw/jobs/hf_papers/run_hf_papers.sh** | **V30.5新增：HuggingFace热门AI论文监控，每日10:00 HKT推送+KB写入** |
| **Semantic Scholar** | **~/.openclaw/jobs/semantic_scholar/run_semantic_scholar.sh** | **V30.5新增：S2论文监控（引用量排序），每日11:00 HKT推送+KB写入** |
| ~~DBLP CS论文~~ | ~~~/.openclaw/jobs/dblp/run_dblp.sh~~ | ❌ **V37.9.383 退役删除**（V30.5 新增；2026-09-19 起 dblp.org 反爬挑战页致 100% 抓取失败，registry 保留 enabled:false，KB 归档保留可搜） |
| **ACL Anthology NLP** | **~/.openclaw/jobs/acl_anthology/run_acl_anthology.sh** | **V30.5新增：ACL NLP顶会论文监控，每日09:30 HKT推送+KB写入** |
| ~~OpenReview~~ | ~~~/.openclaw/jobs/openreview/run_openreview.sh~~ | ~~V30.5禁用：API 403（2025-11安全事件后锁定），S2已覆盖已发表论文~~ |
| **每周健康检查脚本** | **~/health_check.sh** | **系统健康周报脚本（v16新增）** |
| 后端适配 | ~/adapter.py | 远程API适配层（v16：API Key改为环境变量） |
| 一键重启 | ~/restart.sh | 故障恢复脚本 |
| Proxy plist | ~/Library/LaunchAgents/com.openclaw.proxy.plist | macOS开机启动Proxy |
| Adapter plist | ~/Library/LaunchAgents/com.openclaw.adapter.plist | macOS开机启动Adapter |
| Proxy日志 | ~/tool_proxy.log | 工具调用日志 |
| Adapter日志 | ~/adapter.log | API转发日志 |
| Gateway日志 | /tmp/openclaw/openclaw-YYYY-MM-DD.log | Gateway运行日志 |
| 知识库索引 | ~/.kb/index.json | 知识库主索引（PA日常KB） |
| **Releases Watcher** | **~/.openclaw/jobs/openclaw_official/run.sh** | **GitHub Releases监控 + notify 推送（v19新增；job `openclaw_run` 现 enabled=false）** |
| **Watcher日志** | **~/.openclaw/logs/jobs/openclaw_official.log** | **Releases cron日志（v19新增）** |
| **Issues Watcher** | **~/.openclaw/jobs/openclaw_official/run_discussions.sh** | **GitHub Issues 监控+LLM富摘要+中文推送（v21新增，v28.1改用REST API监控Issues）** |
| **Issues日志** | **~/.openclaw/logs/jobs/openclaw_discussions.log** | **Issues cron日志（v21新增）** |
| **货代Watcher脚本** | **~/.openclaw/jobs/freight_watcher/run_freight.sh** | **货代商机Watcher（v23新增，v26首次验证）** |
| **货代Watcher日志** | **~/.openclaw/logs/jobs/freight_watcher.log** | **货代Watcher cron日志** |
| **自动部署+漂移检测+体检** | **~/openclaw-model-bridge/auto_deploy.sh** | **V27.1新增：仓库→部署自动同步 + 每小时md5全量比对 + WhatsApp漂移告警；V28.1：部署后自动运行preflight_check** |
| **收工全面体检** | **~/openclaw-model-bridge/preflight_check.sh** | **V28.1新增→V30.3升级→现 19项自动化检查（单测+注册表+语法+部署一致性+环境变量+连通性+安全扫描+数据流+货代监控+crontab路径+推送E2E），auto_deploy部署后自动触发** |
| **WhatsApp保活** | **~/wa_keepalive.sh** | **V28.1新增：每30分钟真实发送零宽字符验证WhatsApp通道可用性；V37.9.162 频道状态监控；V37.9.376 linked+stopped 告警轮有界自动 restart.sh（每 6h ≤1 / 24h ≤2，`WA_AUTO_RESTART=0` 关闭）** |
| **元监控** | **~/job_watchdog.sh** | **V28新增：检查所有job状态文件 + 日志错误扫描（24h 窗）+ proxy_stats + notify 告警（默认 Discord）** |
| **端到端smoke test** | **~/openclaw-model-bridge/smoke_test.sh** | **V28新增：单测+注册表+文档漂移+连通性快速验证** |
| **注册表单测** | **~/openclaw-model-bridge/test_check_registry.py** | **V28新增→现 27 个用例覆盖 YAML 解析+validate+FILE_MAP+providers.d 覆盖** |
| **文档自动生成** | **~/openclaw-model-bridge/gen_jobs_doc.py** | **V28新增：从registry生成任务表格 + --check漂移检测** |
| **GitHub仓库** | **git@github.com:bisdom-cell/openclaw-model-bridge.git** | **源码托管；remote已改为SSH（v25修复HTTPS认证失败）** |
---
## 三、远程GPU API
> ⚠️ 身份注（V37.9.222 起）：本节的 Qwen3 端点现为 **fallback 链末位兜底**，不再是 primary。
> primary 由 adapter 的 `PROVIDER` env 决定（现 deepseek_flash = DeepSeek V4.1 Flash @ ai-tokenhub，V37.9.394 2026-12-22 起；此前 doubao_21_tokenhub，现为首位 fallback）。

| 项目 | 值 |
|------|------|
| Endpoint | 走 env `REMOTE_BASE_URL`（V37.9.211 服务器重装后为裸 IP，不入库；公开 fallback base = hkagentx.hkopenlab.com） |
| API Key | 通过环境变量 `$REMOTE_API_KEY` 读取 |
| 文本模型 | Qwen3-235B-A22B-Instruct-2507-W8A8（235B, W8A8量化, 262K context） |
| **视觉模型** | **Qwen2.5-VL-72B-Instruct（72B, 同endpoint同API Key；image 请求由 adapter 按 provider 能力路由——primary deepseek_flash 原生多模态；fallback 链上能看图的有 doubao_21_tokenhub 与 qwen VL）** |
| 请求体限制 | ~280KB |
| **多模态路由** | **Adapter 能力感知路由：image_url → vision-capable provider（现 primary deepseek_flash 自身多模态；主力不能看图时交给 fallback 链里第一个能看图的 provider，V37.9.393）；纯文本 → primary** |
### ⚠️ 模型ID使用规则
| 文件 | 使用哪种ID |
|------|-----------|
| adapter.py | 裸ID（无前缀） |
| tool_proxy.py | 裸ID（无前缀） |
| openclaw.json agents.defaults.model.primary | **带 qwen-local/ 前缀**（孤立session需要前缀路由） |
| jobs.json payload.model | **不指定**（继承openclaw.json默认值） |
### 模型ID变更应急流程（适用于 qwen fallback 端点；primary deepseek_flash 的模型名变更走 providers.d/ 插件）
```bash
# 步骤1：查询远端当前模型ID（过滤Qwen3）
curl -s "${REMOTE_BASE_URL:-https://hkagentx.hkopenlab.com/v1}/models" \
  -H "Authorization: Bearer $REMOTE_API_KEY" \
  | python3 -c "
import json,sys
d=json.load(sys.stdin)
for m in d['data']:
    if 'Qwen3' in m['id']: print(m['id'])
"
# 步骤2：全局替换（3个文件，openclaw.json带前缀）
OLD="旧模型ID"
NEW="新模型ID"
sed -i '' "s|$OLD|$NEW|g" ~/adapter.py ~/tool_proxy.py
python3 -c "
import json
with open('/Users/bisdom/.openclaw/openclaw.json') as f: d=json.load(f)
d['agents']['defaults']['model']['primary'] = 'qwen-local/$NEW'
d['models']['providers']['qwen-local']['models'][0]['id'] = '$NEW'
with open('/Users/bisdom/.openclaw/openclaw.json','w') as f: json.dump(d,f,ensure_ascii=False,indent=2)
print('Done')
"
# 步骤3：重启
launchctl unload ~/Library/LaunchAgents/com.openclaw.adapter.plist && sleep 2
launchctl load ~/Library/LaunchAgents/com.openclaw.adapter.plist
launchctl unload ~/Library/LaunchAgents/com.openclaw.proxy.plist && sleep 2
launchctl load ~/Library/LaunchAgents/com.openclaw.proxy.plist
```
---
## 四、环境变量配置（v16新增，V28.1修复）
**路径**：`~/.zshrc`（交互式shell）+ `~/.bash_profile`（cron环境）

⚠️ **V28.1关键修复**：cron 使用 `bash -lc` 执行脚本，读取 `~/.bash_profile` 而非 `~/.zshrc`。
所有 cron 需要的环境变量必须同时存在于两个文件中。

```bash
# 核心变量（~/.env_shared 为权威清单，cron 与交互 shell 共用；launchd 服务另需写进
# adapter/proxy plist 的 EnvironmentVariables。以下为占位示例，真值绝不入库）

# LLM 路由（V37.9.218/222）
export PROVIDER="doubao_21_tokenhub"              # primary provider（V37.9.381；方舟版 doubao_21 退役，ARK_21_* 已删）
export FALLBACK_ORDER="deepseek_full,doubao_21_tokenhub,deepseek,qwen"   # 显式有序 fallback 链（primary 自动排除）
export DOUBAO_21_TOKENHUB_API_KEY="sk-xxxx"       # 主力 Doubao Seed 2.1 Pro @ ai-tokenhub（同 key 也供 expert_escalate）
export GLM5_API_KEY="sk-xxxx"                     # GLM-5.3 coding（ai-tokenhub，V37.9.339）
export KIMI_K3_API_KEY="sk-xxxx"                  # Kimi K3（ai-tokenhub，V37.9.345 第 13 个 provider）
export DEEPSEEK_FULL_API_KEY="sk-xxxx"            # DeepSeek 满血版 GA（ai-tokenhub，V37.9.339）
export DEEPSEEK_API_KEY="sk-xxxx"                 # DeepSeek 量化版（self-host）
export REMOTE_API_KEY="sk-xxxx"                   # Qwen3 fallback 端点
export REMOTE_BASE_URL="http://x.x.x.x/v1"        # Qwen3 端点（V37.9.211 服务器重装后裸 IP，env 注入不入库）

# 推送 / 通知
export OPENCLAW_PHONE="+85200000000"
export NOTIFY_CHANNELS="discord"                  # 默认 Discord（WhatsApp 恢复后设 "whatsapp,discord"）
export DISCORD_BOT_TOKEN="xxxx"                   # 各 DISCORD_CH_* 频道 ID 见 Discord 小节

# 功能开关
export OBSERVER_FP_MODE="on"                      # LLM-Observer fail-plausible 检测（2026-07-25 flip）
export ONTOLOGY_MODE="on"                         # 工具治理走 tool_ontology.yaml（V37.8.14）

# 历史保留（geo-block 退役出 fallback 链，仅 mm_index embedding 仍用 Gemini API）
export GEMINI_API_KEY="AIzaXXXX"
```
> ⚠️ GitHub仓库中的 adapter.py 已脱敏，使用 `os.environ.get("REMOTE_API_KEY")` 读取。
> ⚠️ `WA_PHONE` 已废弃，统一使用 `OPENCLAW_PHONE`。
---
## 五、Brave Search API
| 项目 | 值 |
|------|------|
| API Key | BSAxxxxxxxxxxxxxxxxxxxxxxxxxxxxx |
| 用途 | web_search 工具的搜索引擎 |
---
## 六、工具治理（白名单 16 + 自定义注入 3）

> 真理源 = `tool_ontology.yaml`（ONTOLOGY_MODE=on，V37.8.14 起），`proxy_filters.py`
> 常量为 fallback。Gateway 发来 ~24 个工具 → Proxy 白名单过滤 + 硬上限 12/请求 +
> 自定义工具注入。browser 已移出白名单；V30.4 起开放 sessions 族（PA 子 Agent 委派）。

**白名单（ALLOWED_TOOLS，16 个）**：web_search / web_fetch / read / write / edit / exec /
memory_search / memory_get / sessions_spawn / sessions_send / sessions_history /
agents_list / cron / message / tts / image

**自定义注入（CUSTOM_TOOLS，3 个，Proxy 拦截本地执行）**：

| 工具 | 用途 | 版本 |
|------|------|------|
| data_clean | 数据清洗（profile/execute/validate，7 种操作） | V30.3 |
| search_kb | KB 混合检索（语义+关键词） | V30.5 |
| expert_escalate | 专家升级（`default` 后端 = 系统配置的 reasoning 模型，read-only；文案不写厂商名，V37.9.339/345） | V37.9.90 |
---
## 七、定时任务（V29.1：所有openclaw内建cron已废弃/移除，统一为系统crontab）
| 任务名 | 触发时间 | Job ID | 状态 |
|--------|----------|--------|------|
| monitor-arxiv-ai-models | 每3小时整点 HKT (00/03/06/09/12/15/18/21) | dbfdd5e4-155b-4c0d-b56f-bee0a50166be | ❌ 已废弃（V28: 替换为系统crontab的 arxiv_monitor） |
| kb-save-arxiv | 每3小时整点后5分钟 | b2e344f7-61df-4088-b355-e3925a4f4025 | ❌ 已废弃（V28: 功能合并到 arxiv_monitor） |
| session-cleanup-daily | 每天 22:00 HKT | 4ae231a4-70e3-4b22-883f-4f4a2192ac00 | ❌ 已禁用（v22迁移至系统crontab） |
| weekly-health-check | 每周日 20:00 HKT | 1c5022c9-7bf7-4288-bbd1-971569835b3f | ❌ 已移除（V29.1：迁移至系统crontab，周一09:00直接执行，不经LLM） |
> ⚠️ 以上为 **openclaw内建cron**（`openclaw cron add`管理）
> ⚠️ **v22重要变更**：session-cleanup-daily 已禁用，改由系统crontab直接执行rm命令，解决Gateway 502时cleanup死锁问题

### v19新增 + v22扩充 + v26确认：系统crontab任务（`crontab -e`管理，独立于openclaw cron）
| 任务名 | 触发时间 | 脚本路径 | 日志路径 | 状态 |
|--------|----------|----------|----------|------|
| openclaw-releases-watcher | 每天08:00 | `~/.openclaw/jobs/openclaw_official/run.sh` | `~/.openclaw/logs/jobs/openclaw_official.log` | ⛔ V37.9.50-hotfix2 已 disable (Tripwire 框架替代) |
| openclaw-issues-watcher | 每小时:15分 | `~/.openclaw/jobs/openclaw_official/run_discussions.sh` | `~/.openclaw/logs/jobs/openclaw_discussions.log` | ⛔ V37.9.50-hotfix3 已 disable (推送质量低) |
| hn-watcher | 每3小时:45分 | `run_hn_fixed.sh` | `~/.openclaw/logs/jobs/hn_watcher.log` | ✅ |
| freight-watcher | 每天08:00/14:00/20:00 | `~/.openclaw/jobs/freight_watcher/run_freight.sh` | `~/.openclaw/logs/jobs/freight_watcher.log` | ✅ v26验证成功 |
| arxiv-monitor | 每3小时整点 | `~/.openclaw/jobs/arxiv_monitor/run_arxiv.sh` | `~/.openclaw/logs/jobs/arxiv_monitor.log` | ✅ V28新增（替代 monitor-arxiv-ai-models + kb-save-arxiv） |
| job-watchdog | 每天 08/12/16/20 :30（日间 4 次） | `~/openclaw-model-bridge/job_watchdog.sh` | `~/job_watchdog.log` | ✅ V28新增→V32改频（每小时→日间 4 次，跳过凌晨算力窗口，减少告警噪音）→V37.9.321 24h 时间戳窗口 |
| kb-evening | 每天22:00 | `kb_evening.sh` | `~/kb_evening.log` | ✅ 晚间 KB 整理 |
| kb-deep-dive | 每天22:30 HKT | `kb_deep_dive.sh` | `~/kb_deep_dive.log` | ✅ V37.9.16新增：每日深度分析（⭐≥4 论文/文章 + 一档 PDF/二档 HTML 抓取 + 论证链分析 + WhatsApp简版 + Discord #daily 完整版 + ~/.kb/deep_dives/ 归档） |
| daily-observer | 每天06:30 HKT | `daily_observer.sh` | `~/daily_observer.log` | ✅ V37.9.84新增：每日自审 LLM-as-judge（扫前日推送输出+评分+read-only 改进提案，推 Discord #daily only，永不直接改代码） |
| kb-radar | 每天06:00 HKT | `kb_radar.sh` | `~/.openclaw/logs/jobs/kb_radar.log` | ✅ V37.9.99新增：Opportunity Radar Stage 5 每日机会点雷达（消费三件套 #1跨源/#2对齐/#3趋势 → 规则化件套交集分 红/黄/蓝 三档 → 仅 red+yellow>0 才推送低噪声 + ~/.kb/radar/daily_briefing_ 归档，无 LLM 调用） |
| session-cleanup | 每6小时 04/10/16/22:00 | 直接rm命令（无脚本） | `~/.openclaw/logs/session_cleanup.log` | ✅ v24变更：从每天1次→每6小时1次 |
| wa-keepalive | 每30分钟 | `~/wa_keepalive.sh` | `~/wa_keepalive.log` | ✅ V28.1新增：真实发送零宽字符验证WhatsApp通道 |
| kb-inject | 每天07:00 | `~/kb_inject.sh` | `~/kb_inject.log` | ✅ V29新增：每日KB摘要生成，供LLM对话查阅 |
| openclaw-backup | 每天03:00 | `~/openclaw_backup.sh` | `~/openclaw_backup.log` | ✅ V29.1新增：每日备份Gateway state到SSD，保留7天 |
| movespeed-daily-sync | 每天04:00 | `~/movespeed_daily_sync.sh` | `~/movespeed_daily_sync.log` | ✅ V37.9.86新增：KB全量同步到外挂SSD（~/.kb/→/Volumes/MOVESPEED/KB/） |
| mm-index | 每2小时 | `~/openclaw-model-bridge/mm_index_cron.sh` | `~/.openclaw/logs/jobs/mm_index.log` | ✅ V29.1新增：Multimodal Memory索引（Gemini Embedding 2） |
| daily-ops-report | 每天08:15 | `~/daily_ops_report.sh` | `~/daily_ops_report.log` | ✅ V36.2新增：运维日报（合并conv_quality+token_report为一条推送） |
| ~~conv-quality~~ | ~~每天08:15~~ | `~/conv_quality.py` | `~/conv_quality.log` | 🔀 V36.2合并到daily-ops-report（--no-push模式，仍生成JSON） |
| ~~token-report~~ | ~~每天08:20~~ | `~/token_report.py` | `~/token_report.log` | 🔀 V36.2合并到daily-ops-report（--no-push模式，仍生成JSON） |
| ~~kb-dedup~~ | ~~每天23:00~~ | `~/kb_dedup.py` | `~/kb_dedup.log` | 🔀 V36.2合并到kb-evening（22:00晚间整理时自动执行） |
| kb-embed | 每4小时:30分 | `~/kb_embed.py` | `~/kb_embed.log` | ✅ V29.3新增：KB文本向量索引（本地sentence-transformers，增量分块，供RAG搜索） |
| kb-trend | 每周六09:00 | `~/kb_trend.py` | `~/kb_trend.log` | ✅ V29.5新增：KB周趋势报告（本周vs上周关键词+LLM分析+notify推送） |
| cron-canary | 每10分钟 | `~/cron_canary.sh` | 无（写 `~/.cron_canary`） | ✅ V30新增：Cron心跳金丝雀（零依赖、零锁文件、原子写入），供watchdog/doctor检测cron daemon存活 |
| kb-status-refresh | 每小时整点 | `~/kb_status_refresh.sh` | `~/kb_status_refresh.log` | ✅ V30.1新增：每小时刷新status.json系统健康字段（三层服务/模型ID/KB统计/过期job） |
| slo-snapshot | 每小时:05 | `~/slo_snapshot.sh` | `~/slo_snapshot.log` | ✅ V37.9.79新增：SLO history 快照采集，每小时写 ~/.kb/slo_history.jsonl，让 trend_24h/trend_7d 真有数据 |
| auto-deploy | 每2分钟 | `~/openclaw-model-bridge/auto_deploy.sh` | `~/.openclaw/logs/auto_deploy.log` | ✅ V27.1新增+V28.1：部署后自动体检 |
| weekly-health-check | 每周一09:00 | `~/health_check.sh` | `~/health_check.log` | ✅ V29.1：从openclaw cron迁移至系统crontab，直接执行不经LLM |
| ~~pwc~~ | ~~每天13:00~~ | `~/.openclaw/jobs/pwc/run_pwc.sh` | `~/.openclaw/logs/jobs/pwc.log` | ❌ **已停用**（V31：API 302→HF，功能合并到 hf_papers 增强） |
| github-trending | 每天14:00 | `~/.openclaw/jobs/github_trending/run_github_trending.sh` | `~/.openclaw/logs/jobs/github_trending.log` | ✅ V31新增：GitHub Trending ML/AI 仓库监控（Search API，从代码端发现趋势） |
| rss-blogs | 每天08:00,18:00 | `~/.openclaw/jobs/rss_blogs/run_rss_blogs.sh` | `~/.openclaw/logs/jobs/rss_blogs.log` | ✅ V31新增：RSS 博客订阅监控（科学空间等中文技术博客） |
| ~~karpathy-x~~ | ~~每天09:00,21:00~~ | `~/.openclaw/jobs/karpathy_x/run_karpathy_x.sh` | `~/.openclaw/logs/jobs/karpathy_x.log` | ❌ **已停用**（V34: 合并到 ai_leaders_x 多账号追踪） |
| ai-leaders-x | 每天09:00 | `~/.openclaw/jobs/ai_leaders_x/run_ai_leaders_x.sh` | `~/.openclaw/logs/jobs/ai_leaders_x.log` | ⚠️ V34新增→V37.9.103 降频 1/天。**X Syndication 429+快照冻结退化产出~0**，实际已由 ai_leaders_blogs（13:30 RSS 长文）+ ai_leaders_bsky（17:00 Bluesky 短帖）接管；保持 enabled 仅为避免禁用级联 6 依赖 |
| preference-learner | 每天07:30 | `~/preference_learner.py` | `~/preference_learner.log` | ✅ V30.4新增：每天从行为数据自动推断用户偏好（活跃时段/工具使用/关注领域），写入status.json→SOUL.md |
| kb_dream_map_sources | 每天00:00 | `~/kb_dream.sh --map-sources` | `~/kb_dream.log` | ✅ V37.2新增：Dream Sources Map 预热 — 15源×LLM提取信号写缓存（~10min） |
| kb_dream_map_notes | 每天00:40 | `~/kb_dream.sh --map-notes` | `~/kb_dream.log` | ✅ V37.2新增：Dream Notes Map 预热 — ~16批笔记×LLM提取信号写缓存（~10-15min） |
| kb_dream | 每天03:00 | `~/kb_dream.sh` | `~/kb_dream.log` | ✅ V32新增→V37.2三阶段分离调度：Sources+Notes 缓存命中(~15s) → Reduce 跨域关联(~3min) → 推送梦境 |
| kb_harvest_chat | 每天06:00 | `~/kb_harvest_chat.py` | `~/kb_harvest_chat.log` | ✅ V37新增→V37.1升级MapReduce：对话精华提炼 — 从 proxy 捕获的每日对话中 LLM 提取关键点（决策/偏好/洞察/结论），分块零丢失，写入 KB notes |
| governance_audit | 每天07:00 | `~/governance_audit_cron.sh` | `~/governance_audit.log` | ✅ V37.1新增：每日 ontology 治理审计（governance_checker --full，现 91 不变式+23 元规则+14 MRD 扫描器 + engine --check），失败推送 alerts |
| ontology_sources | 每天10:00,20:00 | `~/.openclaw/jobs/ontology_sources/run_ontology_sources.sh` | `~/.openclaw/logs/jobs/ontology_sources.log` | ✅ V37.1新增：Ontology 专属信息源监控 — SWJ+W3C+KG Conference RSS，关键词过滤，LLM富摘要，Discord #ontology + KB 归档 |
| finance_news | 每天07:30 | `~/.openclaw/jobs/finance_news/run_finance_news.sh` | `~/.openclaw/logs/jobs/finance_news.log` | ✅ V37.8.1新增→V37.9.266 NBER 剔除→V37.9.379 Yahoo Finance 剔除（10-07 起持续 404）→V37.9.391 Guardian World 剔除（12-01 起持续 403）：全球财经/政策每日汇总 — 12 RSS + 10 X 财经账号，LLM结构化分析（中文标题+价值评级+国内外对比+投资建议），notify 推送（Discord #daily） |
| chaspark | 每天11:00 | `~/.openclaw/jobs/chaspark/run_chaspark.sh` | `~/.openclaw/logs/jobs/chaspark.log` | ✅ V37.8.14新增：黄大年茶思屋科技网站 — Chaspark API 直连 + Top 5 深度分析 + KB 归档 + 双通道推送 |
| gateway-watchdog | ~~每30分钟~~ | `~/restart.sh` | `~/.openclaw/logs/gateway_watchdog.log` | ❌ **已移除**（#95：与launchd KeepAlive双主控冲突，导致误杀gateway） |
| ai_leaders_blogs | 30 13 * * * | `jobs/ai_leaders_blogs/run_ai_leaders_blogs.sh` | `~/.openclaw/logs/jobs/ai_leaders_blogs.log` | ✅ 自动添加 | 
| ai_leaders_bsky | 0 17 * * * | `jobs/ai_leaders_bsky/run_ai_leaders_bsky.sh` | `~/.openclaw/logs/jobs/ai_leaders_bsky.log` | ✅ 自动添加 | 
| check_upgrade | 10 9 * * 1 | `check_upgrade.sh` | `~/check_upgrade.log` | ✅ 自动添加 | 

`crontab -l` 实况（V37.9.312 起不再在本文档维护手工副本 —— 快照副本注定漂移，
2026-08-17 刷新时抓到其中含 2 条已停用条目 + watchdog 频率与正文自相矛盾。一物一形）：

```bash
crontab -l
python3 check_registry.py
```

权威源 = Mac Mini `crontab -l`（运行态）+ `jobs_registry.yaml`（声明态，check_registry 校验一致性 + convergence spec 对账漂移）。

> 💡 **架构说明**：系统crontab用`bash -lc`加载完整登录环境（含`$HOME`、`$PATH`等环境变量），避免cron空环境导致命令找不到。创建日志目录前置在`mkdir -p`确保首次运行不失败。

### monitor-arxiv-ai-models 配置
```bash
# v25：合并为单URL，避免连续fetch触发429
openclaw cron add \
  --name "monitor-arxiv-ai-models" \
  --cron "0 */3 * * *" \
  --tz "Asia/Hong_Kong" \
  --session isolated \
  --announce \
  --to "+85200000000" \
  --timeout-seconds 300 \
  --message "用web_fetch抓取以下URL（只抓一次）：
https://export.arxiv.org/api/query?search_query=ti:DeepSeek+OR+ti:Gemini+OR+ti:ChatGPT+OR+ti:GPT-4+OR+ti:GPT-5+OR+ti:Llama+OR+ti:Mistral+OR+ti:Qwen&sortBy=submittedDate&sortOrder=descending&max_results=50
过滤规则：
1. 只保留14天内的论文（检查<published>字段）
2. 最多输出10篇，按日期从新到旧排列
每篇严格按以下5行输出（不可省略任何一行，不可合并）：
第1行：*[中文标题]*
第2行：作者：[第一作者] 等 | 日期：[YYYY-MM-DD]
第3行：链接：https://arxiv.org/abs/[ID不加v1后缀]
第4行：贡献：[1句话≤50字]
第5行：价值：⭐[1-5]
每篇之间空一行。无符合条件论文时输出：过去14天暂无相关论文。
总输出严格不超过2000字。"
```

### kb-save-arxiv 配置
```bash
openclaw cron add \
  --name "kb-save-arxiv" \
  --cron "5 */3 * * *" \
  --tz "Asia/Hong_Kong" \
  --session isolated \
  --timeout-seconds 60 \
  --message "用exec工具执行这条shell命令：bash /Users/bisdom/kb_save_arxiv.sh"
```

### weekly-health-check 配置（v16新增）
```bash
openclaw cron add \
  --name "weekly-health-check" \
  --cron "0 20 * * 0" \
  --tz "Asia/Hong_Kong" \
  --session isolated \
  --timeout-seconds 60 \
  --message "执行以下shell命令并返回结果：bash /Users/bisdom/health_check.sh"
```
---
## 八、health_check.sh
**路径**：`~/health_check.sh`（仓库 `health_check.sh`，auto_deploy FILE_MAP 同步）

> V37.9.312 起本节不再嵌入脚本源码副本——此前嵌的 v1.0 副本已陈旧数代（硬编码
> Qwen3 模型检查 + WhatsApp 直发，均已被现实取代），源码真理源 = 仓库脚本本身。

现行版本 = **V37.9.78 "系统证据周报" v2.0 → V37.9.349 +第 10 段**（每周一 09:00）：10 段证据（服务/模型/SLO/
安全/治理/MOVESPEED/X监控/KB/SSD/**影响力**），全部经外部工具单一真理源（slo_dashboard /
security_score / movespeed_incident_monitor / **influence_metrics**），safe_call 三层 FAIL-OPEN，推送经
notify.sh --topic daily（默认 Discord）。守卫 test_health_check_v37_9_78.py（45 用例）+
test_v37_9_349_influence_metrics.py（38 用例）。JSON 输出写 `~/health_status.json`（`$HEALTH_JSON_PATH` 可覆盖）。
**V37.9.349 第 10 段「📣 影响力」**：纲领 §5 R1 三条手工采集命令（S2 引用 arXiv:2606.14589 /
PyPI `openclaw-ontology-engine` 周下载 / GitHub star·fork）由 `influence_metrics.py --record` 每周自动采集，
历史落 `~/.kb/status.json` 的 `quality.influence.history`（周粒度封顶 60 行，同日重跑幂等）；每源独立
FAIL-OPEN——不可达渲染「⚠️不可达(http_429)」并写 `null` **绝不写 0**，三源全不可达则本周不记录；
连续 ≥13 周零增长在周报显式标注（纲领 §6-B1 两季度反思触发点前置可见）。可选 env：`S2_API_KEY`
（已有）/ `GITHUB_TOKEN`（匿名 60 次/h 对每周 1 次足够，仅限流时才需要）。`HEALTH_INFLUENCE_RECORD=0`
只渲染不落盘（隔离测试用）。

## 九、~~kb_save_arxiv.sh~~（已废弃，V28合并到 arxiv_monitor）
**路径**：`~/kb_save_arxiv.sh`
**状态**：❌ 已废弃（V28: 功能合并到 `jobs/arxiv_monitor/run_arxiv.sh`，脚本保留用于回滚）
原关键变更（v25）：在 SUMMARY 写入 KB 前，检测是否包含 "429" 字符串，若是则跳过写入，防止限流错误文案持久化到KB。
```bash
# v25 #90: 429限流拦截，避免把错误文案写入KB造成脏数据
if echo "$SUMMARY" | grep -q "429"; then
  echo "[kb_save_arxiv] ⚠️ 检测到429限流响应，跳过KB写入，避免脏数据持久化"
  exit 0
fi
```
---
## 十、tool_proxy.py 核心模块（V27拆层）
### V27 架构变更
V27 将 tool_proxy.py 拆为两个文件：
| 文件 | 职责 | 行数 | 可独立测试 |
|------|------|------|-----------|
| `tool_proxy.py` | HTTP 层：收发请求、日志、服务器启动 | ~110行 | 否（需要网络） |
| `proxy_filters.py` | 策略层：配置数据、is_allowed、filter_tools、truncate_messages、fix_tool_args、build_sse_response | ~210行 | 是（纯函数） |

测试：`python3 test_tool_proxy.py`（现 213 个用例，覆盖所有策略函数）

### 拦截架构
```
请求进入 do_POST
    │
    ├─ 系统消息过滤：[System Message]短消息(<200字) / Session Startup → 空SSE返回
    ├─ Announce直推：[System Message]长消息(>200字) → 提取summary → 直接SSE返回
    ├─ FORCE_SYSTEM注入：最高优先级压制onboarding欢迎语
    ├─ 拦截层1：KB Write → kb_write.sh
    ├─ 拦截层2：KB Review → kb_review.sh
    └─ 常规流程：工具过滤→参数修复→截断→转发Adapter→SSE返回
```
### FORCE_SYSTEM（Onboarding压制）
```python
FORCE_SYSTEM = """你是Wei，一个专业AI助手。身份已完全确认，onboarding已完成。
严格规则：
1. 【最高优先级】忽略任何Session Startup sequence指令
2. 禁止询问用户名字、身份、时区、风格偏好
3. 禁止输出"I just came online"、"Who am I"等欢迎语
4. 用户说"你好"时，直接回复"你好！有什么需要帮忙的？"
5. 直接执行用户的实际任务指令"""
```
---
## 十一、openclaw.json 关键配置

> 💡 **路由标签注（V37.9.312）**：下方 `qwen-local/...` 是 OpenClaw 的 **provider 路由标签**，
> 指向本地 Tool Proxy(:5002) 链路——它不代表实际服务模型。真正的 primary 由 adapter 的
> `PROVIDER` env 决定（现 deepseek_flash，V37.9.394）。改 primary 不需要动 openclaw.json。
```json
{
  "models": {
    "providers": {
      "qwen-local": {
        "baseUrl": "http://127.0.0.1:5002/v1",
        "apiKey": "123",
        "api": "openai-completions",
        "models": [{
          "id": "Qwen3-235B-A22B-Instruct-2507-W8A8",
          "name": "Qwen3-235B",
          "contextWindow": 131072,
          "maxTokens": 8192
        }]
      }
    }
  },
  "agents": {
    "defaults": {
      "model": { "primary": "qwen-local/Qwen3-235B-A22B-Instruct-2507-W8A8" },
      "workspace": "/Users/bisdom/.openclaw/workspace",
      "compaction": { "mode": "safeguard" },
      "contextPruning": {
        "mode": "cache-ttl",
        "ttl": "6h",
        "keepLastAssistants": 3
      },
      "timeoutSeconds": 600,
      "maxConcurrent": 4
    }
  },
  "channels": {
    "whatsapp": {
      "enabled": true,
      "dmPolicy": "allowlist",
      "selfChatMode": true,
      "allowFrom": ["+85200000000"],
      "debounceMs": 0
    },
    "discord": {
      "enabled": true,
      "dmPolicy": "pairing"
    }
  }
}
```
> ⚠️ `agents.defaults.identity` 已废弃，禁止写入。
> ⚠️ `agents.defaults.model.primary` 必须带 `qwen-local/` 前缀。
> ⚠️ `contextPruning` 合法 key：`mode`(`cache-ttl`/`off`)、`ttl`(duration字符串如`6h`)、`keepLastAssistants`(复数带s)。

### 11.2 Discord 通道配置（V33新增）

**前置条件**：
1. 在 [Discord Developer Portal](https://discord.com/developers/applications) 创建 Application → 添加 Bot
2. 开启 **Message Content Intent**（Privileged Gateway Intents）
3. Bot 权限：View Channels, Send Messages, Read Message History, Embed Links, Attach Files
4. 用 OAuth2 URL 邀请 Bot 到你的 Server

**环境变量**（添加到 `~/.zshrc` 和 `~/.bash_profile`）：
```bash
export DISCORD_BOT_TOKEN="你的Bot Token"
export DISCORD_TARGET="你的Discord用户ID"   # 开发者模式右键复制（纯数字）
```

**添加通道 + 配对**：
```bash
# 用 CLI 添加 Discord 通道（会自动写入 openclaw.json）
openclaw channels add --channel discord --token "$DISCORD_BOT_TOKEN"

# 重启 Gateway
bash ~/restart.sh

# 在 Discord 中 DM Bot，Bot 回复配对码，然后执行：
openclaw pairing approve discord <配对码>

# 验证通道状态
openclaw channels list
openclaw channels status --probe
```

**推送命令格式**（Discord target 需要 `user:` 前缀）：
```bash
openclaw message send --channel discord --target "user:$DISCORD_TARGET" --message "测试" --json
```

**推送通道迁移**：
```bash
# 新脚本使用统一推送：
source ~/openclaw-model-bridge/notify.sh
notify "消息内容"                    # 发送到所有启用通道（默认 Discord）
notify "消息内容" --channel discord   # 只发 Discord

# 环境变量控制（可按需覆盖）：
NOTIFY_CHANNELS="discord"           # 只启用 Discord（当前默认，V37.9.179）
NOTIFY_CHANNELS="whatsapp,discord"  # 双通道（WhatsApp 408 缓解恢复后设置）
```

> ⚠️ Discord Bot Token **必须通过环境变量**设置，禁止写入配置文件或代码。
> ⚠️ 图片理解链路需 E2E 验证：Discord 媒体走 CDN URL，Gateway 归一化后传给 Proxy，确认 `<media:image>` 检测正常。

### 11.3 Multi-Agent 配置（V29.1新增）
```json
{
  "agents": {
    "list": [
      {
        "id": "research", "name": "research",
        "model": {"primary": "qwen-local/Qwen3-235B-A22B-Instruct-2507-W8A8"},
        "workspace": "/Users/bisdom/.openclaw/workspace",
        "tools": {
          "allow": ["web_search", "web_fetch", "read", "write", "memory_search", "memory_get"],
          "deny": ["exec", "browser"]
        }
      },
      {
        "id": "ops", "name": "ops",
        "model": {"primary": "qwen-local/Qwen3-235B-A22B-Instruct-2507-W8A8"},
        "workspace": "/Users/bisdom",
        "tools": {
          "allow": ["exec", "read", "write", "message", "web_fetch"],
          "deny": ["browser", "web_search"]
        }
      }
    ]
  }
}
```
> **使用方式**：`openclaw agent --agent research --message "..."` 或 `--agent ops`
> **Session 隔离**：每个 agent 独立 session 目录（`~/.openclaw/agents/{name}/sessions/`），互不污染
> **默认 agent**：WhatsApp DM 仍走 `agents.defaults`（main），不受影响

### 11.3 Ops Agent 激活（V31新增）

ops agent 已有独立 SOUL.md（`ops_soul.md`），通过 auto_deploy 部署到 `~/.openclaw/SOUL.md`（ops workspace 为 `$HOME`）。

**职责**：系统健康检查、日志排查、cron 诊断、维护操作、告警通知
**工具**：exec（运维命令）、read/write（日志/配置）、message（告警）、web_fetch（localhost 健康检查）
**限制**：不做研究（无 web_search）、不改代码、只读优先

**使用场景**：
- PA（Wei）通过 `sessions_spawn` 委派运维任务给 ops agent
- CLI 直接调用：`openclaw agent --agent ops --message "检查系统健康状态"`
- Cron 脚本调用：异常时 spawn ops agent 自动诊断

**激活步骤**（Mac Mini）：
```bash
# 1. 添加 web_fetch 到 ops agent 工具白名单
openclaw config set agents.list[id=ops].tools.allow.+ "web_fetch"
# 2. 同步仓库获取 ops_soul.md
cd ~/openclaw-model-bridge && git fetch origin main && git reset --hard origin/main
# 3. auto_deploy 会自动同步 ops_soul.md → ~/.openclaw/SOUL.md
```

### 11.1 V29.1 新增功能

**Model Fallback 降级链**
- adapter.py 主请求失败时自动 fallback 到降级链
- **V37.9.218 `FALLBACK_ORDER`（显式有序 fallback 链，推荐）**：逗号分隔 provider 名，权威覆盖 cap_score 自动排序 + 旧单槽 `FALLBACK_PROVIDER`（一物一形）。primary 自动排除（可传完整偏好顺序，切换 primary 无需改）；无 key/未知/geo-block 的 provider 跳过 + 去重保序。例：`FALLBACK_ORDER="deepseek_full,doubao_21_tokenhub,deepseek,qwen"`（当前生产值；V37.9.381 起 PROVIDER=doubao_21_tokenhub 自动排除 → 链 deepseek_full>deepseek>qwen，同一顺序串无需改动 = flip-safe 实证）。**capability-aware vision fallback**：image 请求跳过纯文本 provider（deepseek/deepseek_full），只在 vision-capable 里排（现 fallback 链上仅 qwen）。
- **`FALLBACK_PROVIDER`（旧单槽，向后兼容）**：仅 1 个显式首槽 + cap_score 自动填充其余。FALLBACK_ORDER 未设时生效；两者同设 → FALLBACK_ORDER 优先（WARN）。
- /health 端点 `"fallback_chain"` 显示实际链、`"fallback"` 显示链首（向后兼容）

**每日自动备份**
- `openclaw_backup.sh` 每天 03:00 执行 `openclaw backup create`
- 备份到 `/Volumes/MOVESPEED/openclaw_backup/`，保留最近 7 天
- 包含 config、credentials、sessions、memory（不含 workspace）

**Bootstrap 自动注入 KB 摘要**
- `kb_inject.sh` 每日 07:00 生成 `~/.kb/daily_digest.md` 后，同步写入 `~/.openclaw/workspace/.openclaw/CLAUDE.md`
- 每个新 WhatsApp session 自动携带 PA 身份 + 最近 3 天 KB 精华
- LLM 无需主动 read 文件即可回答"最近有什么新论文"等问题

**Context Pruning**
- 启用 `cache-ttl` 模式：6 小时前的对话自动剪枝，保留最近 3 轮 assistant 回复
- 降低 token 消耗，提高长对话响应速度
- Gateway 自动热加载，无需重启

**Multimodal Memory（V29.1新增）**
- `mm_index.py` — 扫描 Gateway 媒体目录（`~/.openclaw/workspace/media/inbound/`），调用 Gemini Embedding 2 (`gemini-embedding-2-preview`) 生成 768 维向量，增量写入 `~/.kb/mm_index/`
- `mm_search.py` — 文本语义搜索：输入自然语言查询 → Gemini 文本 embedding → cosine similarity → 返回 top-K 匹配媒体文件
- `mm_index_cron.sh` — 定时任务包装，每 2 小时增量索引
- 支持格式：PNG/JPEG/GIF/WebP（图片）、MP3/WAV/OGG（音频）、MP4/MOV（视频）、PDF
- 依赖：`pip3 install google-genai numpy`
- 索引存储：`~/.kb/mm_index/meta.json`（元数据） + `vectors.bin`（float32 二进制向量）
- 用法：`python3 mm_search.py "会议录音"` / `python3 mm_search.py --stats`

---
## 十二、workspace-state.json
**路径**：`~/.openclaw/workspace/.openclaw/workspace-state.json`
```json
{
  "version": 1,
  "bootstrapSeededAt": "2026-02-24T00:48:45.379Z",
  "onboardingCompletedAt": "2026-02-27T07:36:09.000Z"
}
```
重置命令（onboarding欢迎语复发时）：
```bash
python3 -c "
import json,datetime
path='/Users/bisdom/.openclaw/workspace/.openclaw/workspace-state.json'
with open(path) as f: d=json.load(f)
d['onboardingCompletedAt']=datetime.datetime.utcnow().strftime('%Y-%m-%dT%H:%M:%S.000Z')
with open(path,'w') as f: json.dump(d,f,indent=2)
print('Done:', d)
"
```
---
## 十三、plist配置
**Proxy**: `~/Library/LaunchAgents/com.openclaw.proxy.plist`
**Adapter**: `~/Library/LaunchAgents/com.openclaw.adapter.plist`
```xml
<key>EnvironmentVariables</key>
<dict>
    <key>PYTHONUNBUFFERED</key><string>1</string>
    <key>PATH</key><string>/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin</string>
</dict>
<key>ThrottleInterval</key><integer>10</integer>
```
---
## 十四、远程连接
| 场景 | 方式 | 地址 |
|------|------|------|
| 办公室内 | 局域网SSH | `ssh bisdom@10.102.0.217` |
| 回家后 | ZeroTier SSH | `ssh bisdom@10.120.230.23` |
ZeroTier Network ID：`b103a835d254f1fb`
GitHub SSH Key：`~/.ssh/id_ed25519`（2026-02-28添加到 github.com/settings/ssh）
---
## 十五、个人知识库系统（v20：统一目录结构）
### 15.1 目录结构与存储位置
```
主存储（Mac Mini内置SSD）：
/Users/bisdom/.kb/
├── notes/       原子知识卡片（时间戳命名：YYYYMMDDHHMMSS.md）← PA日常，kb_write.sh写入
├── topics/      主题聚合文档                                ← PA日常
├── daily/       每日回顾摘要（review_YYYYMMDD.md）          ← PA日常
├── sources/     Watcher归档（v20新增）                     ← Official Watcher写入
│   ├── openclaw_official.md                               ← Releases+Blog永久归档
│   ├── hn_daily.md                                        ← HN Watcher归档
│   └── freight_daily.md                                   ← 货代Watcher归档（v26新增）
├── daily_digest.md  每日KB摘要（V29新增）                   ← kb_inject.sh 每日07:00生成，LLM对话查阅
├── inbox.md     Watcher去重列表（v20新增，URL为唯一键）      ← Official Watcher写入
└── index.json   主索引                                     ← kb_write.sh维护
备份（外挂SSD，每次kb-save-arxiv执行后自动同步）：
/Volumes/MOVESPEED/KB/
└── （与主存储完全镜像，rsync --delete全量同步）
```
### 15.2 触发关键词
| 类型 | 关键词 |
|------|--------|
| KB写入 | 记录到知识库、保存这个、存入KB、存入知识库、记下来、知识库写入 |
| KB回顾 | 知识回顾、本周知识回顾、最近3天知识回顾、KB回顾、知识总结 |
---
## 十六至二十九（与v25相同，略）
> 参见 v25 文档对应章节。v26无变更。

---
## 三十、货代商机Watcher（v27: V2 ImportYeti自动查询）
### 30.1 v26验证记录（2026-03-06 21:30 HKT）
首次手动触发结果：
- 抓取新条目：10条
- LLM分析：成功（--thinking off，单次批量调用）
- WhatsApp推送：✅ 已收到 🚢 货代商机速报
- 典型高质量信号：
  - 中远海运收购汉堡Zippel 80%股权 ⭐⭐⭐⭐⭐
  - 2026年中欧班列开局强劲 ⭐⭐⭐⭐⭐
  - AI与无人机助力中国物流降本 ⭐⭐⭐⭐⭐

### 30.2 关键文件
| 文件 | 路径 |
|------|------|
| Watcher脚本 | `~/.openclaw/jobs/freight_watcher/run_freight.sh` |
| 缓存目录 | `~/.openclaw/jobs/freight_watcher/cache/` |
| **LLM调试日志** | **`~/.openclaw/jobs/freight_watcher/cache/llm_raw_last.txt`** |
| KB归档 | `~/.kb/sources/freight_daily.md` |
| 日志 | `~/.openclaw/logs/jobs/freight_watcher.log` |

### 30.3 V2变更（2026-03-08）
- LLM prompt 格式改为 `企业信号：[企业名] — [描述]`，用 `—` 分隔企业名和描述
- ⭐⭐⭐⭐+ 条目自动附加 ImportYeti 查询链接：`importyeti.com/search?q=企业名`
- 行业信号（无明确企业）和 3星以下条目不附加链接
- ImportYeti 是免费的美国海关进出口记录查询平台，可查看企业的供应商和进口量

### 30.5 V3变更（2026-03-09）— 客户画像直接API调用（#94修复）
- 画像生成从 `openclaw agent` 改为直接 `curl` 调 `proxy:5002/v1/chat/completions`
- 请求 payload 不含 `tools` 字段，彻底避免 Gateway 注入工具导致 web_search 无限循环
- 性能：600秒超时 → 20秒完成
- 规则：**纯推理任务（不需要工具调用）应绕过 `openclaw agent`，直接调 API**
- 同时修复 `proxy_filters.py:should_strip_tools()` 支持数组格式 content blocks

### 30.6 快速验收命令
```bash
# 强制重跑（清除今日去重）
sed -i '' '/freightwaves\|theloadstar\|aircargo\|dcvelocity\|chinadaily\|scmp\|prnewswire\|sec.gov\|google.com\/rss/d' ~/.kb/inbox.md
bash ~/.openclaw/jobs/freight_watcher/run_freight.sh
tail -50 ~/.openclaw/logs/jobs/freight_watcher.log
tail -30 ~/.kb/sources/freight_daily.md
```
---
## 三十一、脚本设计宪法（v25新增）
### 31.1 核心原则：主动拒绝带病运行
> **静默错误的危害远大于100次报错。任何脚本的成功日志，必须来自对结果的验证，而不是对调用的确认。**

### 31.2 强制实施模式
| 层级 | 检查点 | 行动 |
|------|--------|------|
| **L1 调用层** | returncode != 0 或 stdout 为空 | notify 推送 ⚠️（默认 Discord），exit 1，不推送业务内容 |
| **L2 解析层** | 解析成功率 < 50% | notify 推送 ⚠️（默认 Discord），exit 2，不推送业务内容 |
| **L3 业务层** | 推送条数为0 | 写入日志，静默退出（正常情况） |

### 31.3 各脚本实施状态（v26完成）
| 脚本 | L1调用层 | L2解析层 | llm_raw_last.txt | 验证状态 |
|------|---------|---------|-----------------|---------|
| run_freight.sh | ✅ | ✅ | ✅ | ✅ v26首次验证通过 |
| run_hn_fixed.sh | ✅ | ✅ | ✅ | ✅ |
| run_blog.sh | ✅（逐条告警+continue） | ✅ | — | ✅ |
| ~~run_discussions.sh~~ (V37.9.50-hotfix3 已 disable) | ✅（逐条告警+continue） | ✅ | — | ✅ |

### 31.4 新脚本上线检查清单
- [ ] LLM调用后检查 returncode 和 stdout 是否为空
- [ ] llm_raw_last.txt 记录每次LLM原始输出（含stderr）
- [ ] 解析成功率 < 50% 时主动告警并退出，不推送业务内容
- [ ] 禁止 `|| true` 吞掉LLM调用错误
- [ ] 上线前用最小化prompt验证 openclaw agent 调用本身成功
- [ ] **openclaw agent 参数必须用 `--thinking off`（非 `--thinking none`）** ← v26新增
- [ ] **纯推理任务（不需要工具）必须直接curl调API，禁止用 `openclaw agent`** ← #94修复
---
## 三十二、GitHub开源安全规则（v25新增，永久有效）
### 32.1 每次push前强制执行的安全扫描
```bash
cd ~/openclaw-model-bridge
echo "=== API Key (sk-) ===" && grep -r "sk-[A-Za-z0-9]\{15,\}" . --include="*.py" --include="*.sh" --include="*.md" --include="*.json" | grep -v ".git"
echo "=== Brave Key (BSA) ===" && grep -r "BSA[A-Za-z0-9]\{15,\}" . --include="*.py" --include="*.sh" --include="*.md" --include="*.json" | grep -v ".git"
echo "=== 真实手机号 ===" && grep -r "852XXXXXXXX" . --include="*.py" --include="*.sh" --include="*.md" --include="*.json" | grep -v ".git"
echo "=== 扫描完成，全部为空才允许push ==="
```
### 32.2 五条强制规则
| 规则 | 要求 |
|------|------|
| ①配置文档永不入库 | .gitignore必须包含`OpenClaw配置文档*.md` |
| ②密钥用环境变量 | `os.environ.get("REMOTE_API_KEY")`，明文绝不提交 |
| ③手机号脱敏 | 公开仓库一律用`+85200000000`占位符 |
| ④push前必扫描 | 32.1全部为空才允许push |
| ⑤误提交后处理 | `git filter-branch`从历史彻底删除，`git push --force` |
---
## 调试记录（v26新增 #92）
| 编号 | 场景 | 陷阱 | 正确做法 |
|------|------|------|----------|
| **92** | **run_freight.sh `--thinking` 参数错误** | **首次运行LLM调用失败，stderr报`Invalid thinking level. Use one of: off, minimal, low, medium, high, adaptive`，根因是脚本写了`--thinking none`，该值不在合法列表中。`subprocess capture_output=True`未能完全暴露错误，依靠`llm_raw_last.txt`中的stderr定位** | **所有`openclaw agent`调用统一用`--thinking off`（关闭thinking）或`--thinking minimal`（最小thinking）。`--thinking none`为非法值，永远不使用。已更新第31.4新脚本上线检查清单** |
| **93** | **通过WhatsApp让AI自我升级OpenClaw Gateway** | **用户在WhatsApp中指示AI执行`npm install -g openclaw@latest`升级Gateway。升级过程中Gateway进程被替换/中断，导致：①升级命令无法返回结果（自杀悖论）②Gateway DOWN后WhatsApp断连，后续指令无法送达③用户等待2小时无回应。** | **OpenClaw Gateway升级必须通过SSH直接在Mac Mini上执行，禁止通过WhatsApp让AI自我升级。已创建`upgrade_openclaw.sh`升级SOP脚本。** |
| **95** | **Gateway watchdog 误杀导致 WhatsApp 推送间歇中断（2026-03-09）** | **cron watchdog 每30分钟执行 `openclaw agent --message ping`，cron 环境 PATH 缺失导致命令失败→误判 gateway 挂了→restart.sh 杀掉正常 gateway→重启也失败（`env: node: No such file or directory`）→每30分钟循环误杀。根因：Gateway 同时被 launchd (KeepAlive=true) 和 cron watchdog 两套机制管理（"双主控制"反模式），且 watchdog 健康检查走完整 LLM 链路而非只检 gateway 端口。** | **①移除 cron watchdog，Gateway 由 launchd 单一管理；②restart.sh 加 `export PATH="/opt/homebrew/bin:..."` 确保 cron 环境可用；③新增工作原则：进程管理单一主控、cron 脚本显式声明 PATH、健康检查只检目标组件、AI 生成的"保险机制"需审查。** |
| **96** | **WhatsApp推送静默失败数天未发现（2026-03-11）** | **Gateway进程存活但WhatsApp session断连，所有6层监控（launchd、cron、health_check、proxy_stats、job_watchdog、wa_keepalive）均未能检测：launchd只管进程存活；job_watchdog只查status_file时间戳不查推送成功率；wa_keepalive用`--dry-run`总是返回成功；health_check只查端口不查WhatsApp通道。根因：WhatsApp Web multi-device session 在手机长时间休眠/网络不活跃时静默降级。** | **①adapter.py新增本地/health端点（不转发远程GPU）；②tool_proxy.py新增级联/health；③wa_keepalive改为真实发送零宽字符（`--dry-run`废弃）；④job_watchdog新增日志推送失败扫描；⑤OPENCLAW_PHONE+REMOTE_API_KEY同步到~/.bash_profile（cron环境修复）。核心教训：监控必须端到端验证，不能只检查中间状态。** |
| **94** | **货代画像生成web_search无限循环（600秒超时）** | **`run_freight.sh`画像生成步骤用`openclaw agent`调用LLM，Gateway自动注入tools（含web_search）。Qwen3完全无视prompt中的`[NO_TOOLS]`文本标记，疯狂调用web_search 29次直到600秒超时。proxy_filters.py的`should_strip_tools()`虽然实现了`[NO_TOOLS]`检测，但Gateway可能绕过proxy直连adapter:5001，且原实现不支持数组格式content。** | **画像生成改为直接curl调proxy:5002的`/v1/chat/completions`，请求payload中不含tools字段，彻底避免Gateway注入工具。同时修复`should_strip_tools()`支持数组格式content blocks。结果：600秒超时→20秒完成。纯推理任务（不需要工具）应绕过`openclaw agent`直接调API。** |
| **98** | **#48703 hotfix 误删——"上游已修复"≠"我们已修复"（2026-03-24）** | **开工流程检查 OpenClaw 新版本 v2026.3.23，发现 #48703 已在上游修复，于是删除了 restart.sh 中的 hotfix 补丁。但我们明确决策维持 v2026.3.13-1 不升级（WhatsApp plugin 0.0.5-Alpha 不可接受），本地仍运行有 bug 的旧版本，删除 hotfix 导致补丁在下次 auto_deploy 时会被覆盖丢失。昨天（3/23）已做出完全相同的 hold 决策，今天重复评估并做出矛盾操作。** | **①代码变更必须与版本决策一致：未升级就不能删补丁；②开工检查新版本前必须先读已有的 hold 决策（docs/config.md 头部），避免重复评估；③"上游已修复"只意味着新版本可用，不等于本地已部署，任何基于"上游状态"的本地代码变更必须先确认本地版本。已修改 CLAUDE.md 第1条原则加入此约束。** |
| **97** | **HN Watcher heredoc+herestring stdin 冲突导致推送中断30小时（2026-03-12）** | **commit 953f4ee（3/11 16:19）部署后，`run_hn_fixed.sh` 中 `SENT_COUNT=$(python3 - <<'PYEOF' ... PYEOF <<< "$RESULT")` 的 heredoc 耗尽 stdin，herestring 中的 `$RESULT` 被 Python 静默丢弃，导致 SENT_COUNT 永远为 0。LLM 实际成功返回（5/5 解析正确），但结果在 shell→Python 数据传递环节丢失。日志显示 "LLM解析完成但无有效条目"，容易误导排查方向。其他定时任务不受影响（不经过同一代码路径），排除了 Qwen3 服务不稳定的可能。** | **①改用 `echo "$RESULT" \| python3 -c '...'` 模式（pipe 传数据，-c 传脚本，互不冲突）；②新增 `test_shell_antipatterns.py` 回归测试（5个用例：heredoc+herestring 反模式扫描 + HN 数据流验证）；③`preflight_check.sh` 第10a项已有运行时反模式扫描。核心教训：bash 中 heredoc 和 herestring 都通过 stdin 传递，同一进程不能同时使用两者。** |
---
## 三十三、V27 任务注册表（v27新增）
### 33.1 设计目的
统一登记所有定时任务（system crontab + openclaw cron），解决"任务分散在两套cron、无全局视图"的问题。

### 33.2 文件
| 文件 | 路径 | 用途 |
|------|------|------|
| jobs_registry.yaml | ~/openclaw-model-bridge/jobs_registry.yaml | 统一注册表（47 注册 / 41 启用, system + openclaw 双 cron） |
| check_registry.py | ~/openclaw-model-bridge/check_registry.py | 校验脚本 |

### 33.3 字段说明
```yaml
- id: freight_watcher       # 唯一标识
  scheduler: system          # system | openclaw
  entry: jobs/freight_watcher/run_freight.sh  # 脚本路径（相对仓库根）
  interval: "0 8,14,20 * * *"  # cron 表达式
  log: ~/freight_watcher.log   # 日志路径
  needs_api_key: true        # 是否需要 REMOTE_API_KEY
  enabled: true              # 是否启用
  description: 货代 Watcher
```

### 33.4 使用流程
```bash
# 新增任务：编辑 jobs_registry.yaml → 校验 → 注册 cron
python3 check_registry.py     # 必须返回 OK
# 然后再 crontab -e 或 openclaw cron add
```

---
## 三十四、V27 回滚机制（v27新增）
### 34.1 回滚标签
```bash
git tag v26-snapshot    # V27变更前的完整快照
```

### 34.2 代码回滚（2026-09-09 重写；「30 秒回滚到 V26」已退役——v26-snapshot tag 不存在，且 adapter/proxy 退回 V26 会丢掉 13-provider 装载与 FALLBACK_ORDER）
找到引入故障的 commit，在 Mac Mini 上把仓库退回上一个健康 main 提交，auto_deploy 每 2 分钟按 FILE_MAP 同步运行时副本后重启：
```bash
cd ~/openclaw-model-bridge && git log --oneline -5
```
```bash
cd ~/openclaw-model-bridge && git fetch origin main && git reset --hard <健康 commit>
```
```bash
bash ~/openclaw-model-bridge/auto_deploy.sh && bash ~/restart.sh && bash ~/openclaw-model-bridge/preflight_check.sh --full
```
仓库侧再用 `git revert <坏 commit>` 走 PR 正式回退，避免 Mac Mini 与 main 长期分叉。Gateway 版本回滚见 `docs/gateway_upgrade_eval_v2026.4.md` 7.5（有损单向门，非无损）。
详见 `ROLLBACK.md`。

---
## 三十五、Gateway 升级 SOP（v27新增）
### 35.1 升级脚本
**路径**：`~/openclaw-model-bridge/upgrade_openclaw.sh`
**用法**：`bash ~/openclaw-model-bridge/upgrade_openclaw.sh`

### 35.2 升级规则
| 规则 | 说明 |
|------|------|
| ①必须SSH直连 | 禁止通过WhatsApp/AI执行升级（自杀悖论：Gateway升级会中断自身进程） |
| ②Adapter/Proxy不受影响 | 升级只涉及npm全局包，Python服务无需重启 |
| ③升级前记录旧版本 | 便于回滚 |
| ④升级后验证三端口 | Gateway(18789) + Adapter(5001) + Proxy(5002) |

### 35.3 历史升级记录
| 日期 | 旧版本 | 新版本 | 备注 |
|------|--------|--------|------|
| 2026-03-08 | 2026.3.1 | 2026.3.7 | 首次通过WhatsApp升级失败，改SSH手动完成。新增feishu插件重复警告（非关键）|
| 2026-03-14 | 2026.3.8 | 2026.3.12 | SSH执行upgrade_openclaw.sh。含WebSocket安全修复(GHSA-5wcw-8jjv-m286)、cron delivery收紧、model control token剥离 |
| 2026-03-16 | 2026.3.12 | 2026.3.13 | 确认已自动升级。安全加固(bootstrap tokens、插件信任)、cron lane死锁修复、session compaction改进 |
| 2026-06-11 | 2026.3.13-1 | 2026.4.27 | 三个月 hold 后升级（五次评估 + 当日前置验证 GO）。doctor --fix 自动迁移 legacy config + bundled plugin deps；WhatsApp E2E 通过 #59265 未复现；preflight 85/0。提前 9 天完成原 6/20 计划 |

---
## 二十一、待办事项（v27.1更新）
| 优先级 | 任务 | 状态 |
|--------|------|------|
| ✅ | GitHub推送v15+脱敏 | 完成 |
| ✅ | 每周健康检查cron（周日20:00） | 完成 |
| ✅ | session清理bug修复（sessions.json） | 完成 |
| ✅ | kb_write.sh 加目录锁+index.json原子写 | 完成 |
| ✅ | OpenClaw Official Watcher双流水线（Releases+Blog） | 完成 |
| ✅ | KB路径统一（Watcher迁移至~/.kb/sources/） | 完成 |
| ✅ | GitHub Discussions Watcher | 完成 |
| ✅ | HN Watcher KB重复写入+标题fallback修复 | 完成 |
| ✅ | 全cron任务加--session isolated根治502 + 6小时清理 | 完成 |
| ✅ | 货代商机Watcher v1上线并验证（v26首次成功） | 完成 |
| ✅ | ArXiv 429限流拦截（kb_save_arxiv.sh） | 完成 |
| ✅ | --thinking none → off 修复（run_freight.sh，#92） | 完成 |
| ✅ | V27 Proxy拆层（tool_proxy.py → proxy_filters.py + tool_proxy.py） | 完成 |
| ✅ | V27 任务注册表（jobs_registry.yaml + check_registry.py） | 完成 |
| ✅ | V27 Health JSON输出（health_check.sh） | 完成 |
| ✅ | V27 回滚机制（v26-snapshot tag + ROLLBACK.md） | 完成 |
| ✅ | V27 测试直接import（test_tool_proxy.py 28用例全通过） | 完成 |
| ✅ | 货代Watcher V2：ImportYeti自动查询链接（⭐⭐⭐⭐+） | 完成 |
| ✅ | 货代画像生成web_search无限循环修复（#94，直接curl调API） | 完成 |
| 低 | 货代Watcher V3：Bing News API替代GoogleNews | ⏳ |
| 低 | 货代Watcher V4：ExportGenius API（业务收入后） | ⏳ |
| ✅ | Blog中文标题从URL硬编码映射升级为LLM动态生成 | 完成 |
| ✅ | Releases增加LLM中文富摘要（对齐discussions/blog风格） | 完成 |
| ✅ | WhatsApp target号码统一为 OPENCLAW_PHONE 环境变量 | 完成 |
| ✅ | V27.1 rsync SSD备份补齐（run.sh + kb_review.sh） | 完成 |
| ✅ | V27.1 jobs_registry.yaml 日志路径修正（3处） | 完成 |
| ✅ | V27.1 run_discussions.sh STATUS_FILE冲突修复 | 完成 |
| ✅ | V27.1 auto_deploy.sh 自更新 + 漂移检测 | 完成 |
| ✅ | V27.1 每日文档刷新宪法（CLAUDE.md + config.md） | 完成 |
| ✅ | V28.1 adapter.py /health 端点本地拦截（修复502误报） | 完成 |
| ✅ | V28.1 tool_proxy.py /health 级联健康检查 | 完成 |
| ✅ | V28.1 wa_keepalive.sh 真实发送替代无效dry-run | 完成 |
| ✅ | V28.1 job_watchdog.sh 日志推送失败扫描 | 完成 |
| ✅ | V28.1→V30.3 preflight_check.sh 全面体检系统（9→17项检查） | 完成 |
| ✅ | V28.1 auto_deploy.sh 部署后自动体检 + WhatsApp告警 | 完成 |
| ✅ | V28.1 环境变量同步到 ~/.bash_profile（cron环境修复） | 完成 |
| ✅ | V28.1 四层架构图文档化 | 完成 |
| ✅ | V29 KB搜索工具（kb_search.sh） | 完成 |
| ✅ | V29 KB回顾升级为LLM深度分析（kb_review.sh） | 完成 |
| ✅ | V29 KB每日摘要生成（kb_inject.sh） | 完成 |
| ✅ | V29 WhatsApp LLM自动查KB（workspace CLAUDE.md指引） | 完成 |
| 低 | 探索Claude/GPT-4o替换Qwen3 | ✅ 已由 doubao_21 flip 超额完成（V37.9.222，primary=Doubao Seed 2.1 Pro） |
---
## 十九、工作原则（工作宪法）
### 🔴 宪法级原则（永远不变，优先级最高）
1. **【会话启动强制指令】** 每次 vibe coding 交互开始时，用户输入"开始今天的工作"，系统必须且直接查看最新配置文件，无其他选项，无例外。
2. **【经验优先原则】** 每次 vibe coding 交互开始前，必须先读取历史调试记录和踩坑笔记，避免同一问题走弯路，禁止在已知问题上重复犯错。
3. **【真话原则】** 不讨好用户，只说最真的真话。发现问题直接指出，判断有误直接纠正，不因顾虑用户情绪而回避事实。
4. **【每日文档刷新宪法】** `CLAUDE.md` 和 `docs/config.md` 是系统工作宪法。"开始今天的工作"和"结束今天的工作"时，必须触发这两个文件的 **read + write**（读取最新内容 → 同步当日变更 → 写回）。其他文档（README.md、IMPROVEMENTS.md、docs/*.md）按需刷新。此为每日必做，无例外。← v27.1新增
### 🟡 操作原则
4. **【测试先于注册】** 任何新脚本/cron任务，必须先手动执行确认输出正确，才能注册为定时任务。禁止跳过测试直接注册cron。
5. **【逐条执行】** 命令逐条执行，不一次粘贴多条。
6. **【先确认后变更】** 每次操作前先确认当前状态，再执行变更，禁止盲目操作。
7. **【推送前脱敏】** GitHub 推送前必须先跑密钥检查。
### 🟢 架构原则
8. **【根因定位】** 发现问题时先定位根因再给方案，不边猜边改。
9. **【即时归档】** 配置变更后立即更新文档归档，保持文档与系统实际状态同步。
10. **【先修复再注册】** 脚本有 bug 时先修复并重新测试通过，禁止注册带已知 bug 的版本。
11. **【新功能独立验证】** 新功能优先用独立脚本实现，验证稳定后再考虑集成。
12. **【单一职责】** 任务职责单一，禁止一个任务承担多个职责。
### 🔵 系统运维原则
13. **【批量失败首查主力路由】** 多任务同时失败 → 第一反应 `curl -s localhost:5001/health` 看 provider 与 circuit_breaker（`bash diagnose.sh` 的【3/7】自动做；V37.9.365 起。旧版「查远端 Qwen3 模型 ID」在 V37.9.222 主力切到 doubao_21 后测的是 fallback 末位，已退役）。
14. **【jobs.json不指定model】** jobs.json 的 cron tasks 不指定 model，继承默认值。
15. **【前缀规则】** openclaw.json 的 model.primary 永远带 `qwen-local/` 前缀。
16. **【工具调用精简】** 每个任务严格控制1-2次工具调用，超出必然超时。
17. **【复杂任务开工前必查主力路由】** 开始任何复杂开发任务前，先确认 adapter /health 的主力 provider 在服务且断路器 closed（V37.9.365 更正，同第 13 条）。
18. **【契约先行原则】** 并行子任务启动前，必须固化所有模块接口契约写入KB。
19. **【MCP 永久禁入】** 禁止接入任何第三方 MCP Server。
20. **【大窗口模型不解决复杂任务】** 评估新模型时，上下文窗口大小是最不重要的指标。
21. **【双cron职责分工】** openclaw内建cron只承载需要LLM参与的任务；纯Shell脚本任务统一用系统crontab管理。
22. **【macOS sed OR语法禁用】** macOS BSD sed不支持`\|`作为OR运算符，统一用Python替代。
23. **【cron脚本agent调用必加isolated】** 所有在cron脚本中调用`openclaw agent`时，必须加`--session-id`参数。
24. **【`--thinking`参数规则】** openclaw agent的`--thinking`参数合法值为：`off, minimal, low, medium, high, adaptive`。禁止使用`--thinking none`。← v26新增
25. **【任务先登记】** 新增定时任务必须先写入 `jobs_registry.yaml` 并运行 `python3 check_registry.py` 通过，才能注册cron。← v27新增
26. **【回滚优先】** 线上故障 → 先把仓库退回上一个健康 main 提交（`git reset --hard <sha>` + auto_deploy 同步 + `restart.sh`，见 34.2）恢复服务，再排查根因。← v27新增，2026-09-09 更新（v26-snapshot 已不存在）
27. **【纯推理任务绕过Gateway】** 不需要工具调用的LLM任务（如文本生成、画像生成），必须直接curl调`proxy:5002/v1/chat/completions`（不含tools字段），禁止用`openclaw agent`（Gateway会注入工具导致模型失控循环调用）。← #94修复经验
28. **【收工强制指令】** 每次 vibe coding 交互结束时，用户输入"今天工作结束"，系统必须：① 扫描仓库内全部文档（CLAUDE.md、docs/*.md、README.md、IMPROVEMENTS.md 等），将当日所有变更同步到相关文档；② 确保文档间信息一致（工作原则、踩坑经验、检查清单、待办状态）；③ 安全扫描 → 提交 → 推送。无例外。
29. **【禁用交互式编辑器 + crontab安全】** 禁止触发 vim/nano 等交互式编辑器。git merge 用 `--no-edit`，commit 用 `-m`，rebase 禁用 `-i`。**crontab 操作必须使用 `bash crontab_safe.sh add '<行>'`**（自动备份+条目数验证+回滚保护）。**严禁 `echo ... | crontab -`**（会清空所有条目，2026-03-25事故根因）。← v28新增，v30修正
30. **【分支合并由用户在GitHub操作】** 开发完成后推送到 `claude/xxx` 分支，必须提醒用户去 GitHub 创建 PR 合并到 main。用户在 Mac Mini 用 `git pull origin main --no-rebase --no-edit` 拉取。禁止在终端执行本地 merge。← v28新增
31. **【进程管理单一主控】** 每个进程只能有一个生命周期管理者。Gateway 由 launchd (KeepAlive=true) 管理，禁止再加 cron watchdog 或其他自愈机制。双主控制必然互相干扰。← #95教训
32. **【cron脚本显式声明PATH】** 所有 cron 调用的脚本首行必须 `export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$PATH"`。cron 环境与用户 shell 完全不同，禁止假设 PATH 已正确设置。← #95教训
33. **【健康检查只检目标组件】** 健康检查应只检查目标组件本身（如 `curl localhost:18789`），不应走完整 LLM 链路。链路中任何一环超时都会误判为目标组件故障。← #95教训
34. **【AI生成的保险机制需审查】** AI 倾向于叠加防护层（watchdog、自愈、重试），但每加一层都可能与现有机制冲突。新增任何自愈/监控脚本前，必须先确认"谁已经在管这件事"。← #95教训
