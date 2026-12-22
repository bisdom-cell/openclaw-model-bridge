#!/bin/bash
# full_regression.sh — 全量全业务回归测试
# 每次发布新功能/新任务前必须运行，100% 通过才允许推送
# 用法：bash full_regression.sh
set -uo pipefail

# macOS pip3 用户安装的可执行文件路径（bandit 等）
export PATH="$HOME/Library/Python/3.9/bin:$PATH"

PASS=0
FAIL=0
TOTAL_TESTS=0
FAILED_SUITES=()
# V37.9.140 (#27 修复): 条件跳过但仍属 suite 清单的计数 — 对抗审计层按 git 工作树
# 洁净度条件执行, 跳过不应让 quality.test_suites 在 N/N+1 间抖动 (抖动会让
# gen_readme_badges doc-drift 守卫假阳性)。PASS 仍只数真执行通过的 suite (汇总行诚实),
# 仅 status.json 回写用 PASS + SUITES_SKIPPED_COUNTED 保持 suite 清单数确定。
SUITES_SKIPPED_COUNTED=0
# V37.9.188 (#13 修复): README 徽章漂移检测移到证据回写之后跑（验证本-run 权威值,
# 抓本 session 漂移；旧序在回写前跑只能验上次 run 的值 = V37.9.180 漏 --write 泄漏进
# merge 的递归根因, V37.9.181 登记）。它在回写后跑但仍属 suite 清单, 用此计数器计入
# suites 总数 (否则 suites 少 1 → 假漂移)。镜像 SUITES_SKIPPED_COUNTED 确定值模式。
SUITES_DEFERRED_COUNTED=1

TS="$(date '+%Y-%m-%d %H:%M:%S')"
echo "╔══════════════════════════════════════════════════════╗"
echo "║     Full Regression Test — 全量全业务回归测试         ║"
echo "║     $TS                            ║"
echo "╚══════════════════════════════════════════════════════╝"
echo ""

run_suite() {
    local name="$1"
    local cmd="$2"
    echo -n "  🧪 $name ... "
    output=$(eval "$cmd" 2>&1)
    rc=$?
    # V37.9.69 fix C: 提取测试数量, 取末行 (unittest summary 永远在 stdout 末尾)
    # 防多匹配 (子进程跑别的 unittest 或代码 print "Ran X test" 字样) 让 count 含多行 →
    # `$((TOTAL_TESTS + count))` syntax error → TOTAL_TESTS 计数失真. tail -n1 保证 count
    # 是单一整数. 算术兜底 ${count:-0} 防 count 空串.
    count=$(echo "$output" | grep -oE 'Ran [0-9]+ test' | tail -n1 | grep -oE '[0-9]+' | head -n1 || echo "0")
    count="${count:-0}"
    TOTAL_TESTS=$((TOTAL_TESTS + count))
    if [ "$rc" -eq 0 ]; then
        echo "✅ ($count tests)"
        PASS=$((PASS + 1))
    else
        echo "❌ FAILED"
        echo "$output" | tail -10
        echo ""
        FAIL=$((FAIL + 1))
        FAILED_SUITES+=("$name")
    fi
}

# ═══════════════════════════════════════════════════════════════
# 第一层：单元测试（纯逻辑，无外部依赖）
# ═══════════════════════════════════════════════════════════════
echo "📋 第一层：单元测试"
run_suite "hallucination_guards (V37.9.57 公共反幻觉守卫 5 档模板)" "python3 test_hallucination_guards.py"
run_suite "source_credibility (V37.9.98 来源可信度评级 — observer proposal #2, dream/evening 注入 + MR-8 drift guard)" "python3 test_source_credibility.py"
run_suite "v37_9_58_hotfix (V37.9.58-hotfix 8 ALIGNED jobs HG_LEVEL_4_TEXT 注入必配 import os 守卫)" "python3 test_v37_9_58_hotfix.py"
run_suite "heredoc_import_scanner (V37.9.58-hotfix2 MR-18 + INV-HEREDOC-IMPORT-001 framework 级 import 一致性 scanner)" "python3 test_heredoc_import_scanner.py"
run_suite "auto_inject_guard (V37.9.85 MR-18 Step 2 + INV-AUTO-INJECT-001 batch inject/migrate 前瞻守卫)" "python3 test_auto_inject_guard.py"
run_suite "watchdog_self_monitoring (V37.9.58-hotfix3 MR-19 + INV-WATCHDOG-SELF-001 watchdog silent abort 7 天血案 治本)" "python3 test_watchdog_self_monitoring.py"
run_suite "watchdog_coverage (V37.9.59 watchdog 监控覆盖率 47%→74%+ JOBS +4 + LOG_FRESHNESS +11 + 自监控)" "python3 test_watchdog_coverage.py"
run_suite "cron_monitor_scanner (V37.9.60 MR-19 err_trap_handler 契约横向推广 + INV-CRON-MONITOR-001 4 个 governed 监控脚本)" "python3 test_cron_monitor_scanner.py"
run_suite "cron_monitor_fatal_handler (V37.9.63 MR-8 抽公共 helper + 顺势修 V37.9.60 CLI bug + 7 governed scripts 迁移)" "python3 test_cron_monitor_fatal_handler.py"
run_suite "cross_os_quirk_scanner (V37.9.67 INV-CROSS-OS-001 P0 — cmd&&||/grep|head/awk LC_ALL/zsh-specific 4 quirk 主动检测)" "python3 test_cross_os_quirk_scanner.py"
run_suite "cross_env_path_scanner (V37.9.94 INV-CROSS-ENV-PATH-001 — MR-15 deployment-layout 第 4 次演出后立 framework, 防 5th _resolve_*_path 漏 Mac Mini canonical)" "python3 test_cross_env_path_scanner.py"
run_suite "governance_runtime_isolation_scanner (V37.9.159 INV-GOV-RUNTIME-ISOLATION-001 — MR-23 test-pollutes-production 4 次演出 framework 化, 自动发现治理-runtime 测试集 + D1/D2/D3, 首跑抓 test_health_check 真 bug)" "python3 test_governance_runtime_isolation_scanner.py"
run_suite "pa_coupling (V37.9.249-251 H1-B PA 硬编码守卫 — A1 kb_*.sh 默认 \$HOME/.kb + D3 35 脚本 TZ=\${SYSTEM_TZ:-…} + A2 diagnose \$HOME/.openclaw + B3 全仓 122 文件拦截新写 /Users/<name> 个人路径, docs/pa_coupling_inventory.md)" "python3 test_pa_coupling.py"
run_suite "v37_9_95_ai_leaders (V37.9.95 ai_leaders_x 多元化 19→31 跨 12 派别 — 周一 #32 用户视角反馈驱动)" "python3 test_v37_9_95_ai_leaders.py"
run_suite "v37_9_99_ai_leaders_throttle (V37.9.99 #14 inter-account 节流防 429 — 31 账号翻倍撞限流修复)" "python3 test_v37_9_99_ai_leaders_throttle.py"
run_suite "ai_leaders_rotation (V37.9.101 轮换抓取防 429 + 健康分类 — 2026-06-03 复盘实测 31 全 429)" "python3 test_ai_leaders_rotation.py"
run_suite "v37_9_96_proxy_plist_env (V37.9.96 INV-PROXY-PLIST-ENV-001 — 守 proxy plist ARK_API_KEY+ARK_ENDPOINT_ID, V37.9.91 Doubao expert_escalate 真生产缺口, 镜像 V37.9.54 adapter plist 模式)" "python3 test_v37_9_96_proxy_plist_env.py"
run_suite "kb_dream_helpers (V37.9.68 INV-DREAM-MULTITHEME-001 — Qwen-BIM 连续几周血案防御 + 14 天 ban-list + 主题归一化 + 三阶推送 helper)" "python3 test_kb_dream_helpers.py"
run_suite "v37_9_69 (V37.9.69 双修 — B 项 watchdog test alternation + C 项 full_regression count bug 修复)" "python3 test_v37_9_69.py"
run_suite "v37_9_72 (V37.9.72 CORE 项调查 — 治理审计契约对齐 ok 替代 pass + auto_deploy 阈值 600→4200 修 V37.9.59 错配)" "python3 test_v37_9_72.py"
run_suite "v37_9_116 (V37.9.116 governance_audit CONVERGENCE_DRY_RUN=1 — INV-CRON-004 auto_deploy 双行 3 次复发根治, 生产审计只检测不静默改 crontab)" "python3 test_v37_9_116.py"
run_suite "v37_9_76_router (V37.9.76 Capability-Based Dynamic Router PoC — providers.find_best_provider + router_decide shadow mode + kb_dream/hf_papers 集成)" "python3 test_v37_9_76_router.py"
run_suite "v37_9_218_fallback_order (V37.9.218 FALLBACK_ORDER 显式有序 fallback 链 + capability-aware vision fallback — 替代单槽一物一形)" "python3 test_v37_9_218_fallback_order.py"
run_suite "v37_9_77_enforcement (V37.9.77 enforcement — adapter ?provider=X + ROUTER_ENFORCE env feature flag + kb_dream RADAR retry 集成 + mode=shadow/on)" "python3 test_v37_9_77_enforcement.py"
run_suite "crontab_safe_remove (V37.9.65 cmd_remove + 严格 count + 拒绝全清空 + V37.9.64 freight 用户痛点闭环)" "python3 test_crontab_safe_remove.py"
run_suite "proxy_filters (工具过滤/截断/SSE)" "python3 test_tool_proxy.py"
run_suite "notify_weixin (V37.9.170 微信 openclaw-weixin 推送分支 + WhatsApp 临时禁用切换)" "python3 test_notify_weixin.py"
run_suite "v37_9_237_atomic_tmp (V37.9.237 审计 finding C 安全半边 — status.json/index.json 唯一 tmp pid 后缀消除并发交错损坏→系统失忆)" "python3 test_v37_9_237_atomic_tmp.py"
run_suite "v37_9_268_security_badge_source (V37.9.268 徽章源 quality.security_score vs full_regression 实时 security 解耦 — dev git remote http-proxy artifact 致假 doc-drift 根因修复)" "python3 test_v37_9_268_security_badge_source.py"
run_suite "notify_jobs_routing (V37.9.171 内容 job 主推走 notify.sh — Path B 单频道 10 job)" "python3 test_notify_jobs_routing.py"
run_suite "v37_9_175_proxy_alert_marker (V37.9.175 Path B 续 — proxy _send_alert 收编 notify.sh + [SYSTEM_ALERT] 标记, .py 盲区闭合, NO_REPLY 污染根因)" "python3 test_v37_9_175_proxy_alert_marker.py"
run_suite "v37_9_226_data_clean_confinement (V37.9.226 审计安全加固 — data_clean 路径限制防密钥泄漏 + ingest cap/Content-Length guard)" "python3 test_v37_9_226_data_clean_confinement.py"
run_suite "v37_9_227_cron_fail_loud (V37.9.227 审计 F — ontology_sources/finance_news 全源抓取失败+LLM 失败 fail-loud 非静默 ok)" "python3 test_v37_9_227_cron_fail_loud.py"
run_suite "v37_9_274_silent_failure_fixes (V37.9.274 审计 SF1 cron parse-fail 计入 FETCH_ERRORS+根元素校验 / SF2 observer --dry-run 不持久化)" "python3 test_v37_9_274_silent_failure_fixes.py"
run_suite "v37_9_281_push_honesty (V37.9.281 对抗审计 notify 队列完整性 claim-touch/CLI 守卫/evict 收紧 + arxiv/dblp/s2/finance/chaspark/wa_keepalive 推送诚实)" "python3 test_v37_9_281_push_honesty.py"
run_suite "v37_9_282_parse_guard_rollout (V37.9.282 JOB-F1 8 脚本 200-but-unparseable 守卫铺开 — parse exit 2 + 根白名单/根形状 + PARSE_RC 路由 fail-loud)" "python3 test_v37_9_282_parse_guard_rollout.py"
run_suite "v37_9_283_alert_cooldown (V37.9.283 NOT-F5 ProxyStats per-key 告警冷却防风暴 + NOT-F3 quiet_alert 静默期收编 notify discord-only)" "python3 test_v37_9_283_alert_cooldown.py"
run_suite "v37_9_288_proxy_honest_output (V37.9.288 对抗审计批次2 — 参数 null-归一/fix_date_cols 打通/SystemExit 收编/搜索坏了≠没搜到/expert SOUL 渲染/per-step 诚实)" "python3 test_v37_9_288_proxy_honest_output.py"
run_suite "v37_9_292_mm_index_family (V37.9.292 对抗审计 B-F1 — mm_index 静默失效家族: cron RC 捕获/条件 save_meta/TOCTOU+对齐自愈/watchdog err_pattern 契约/memory_plane stderr)" "python3 test_v37_9_292_mm_index_family.py"
run_suite "v37_9_293_kb_ghost_vectors (V37.9.293 对抗审计 B-F4/B-F5 — 幽灵 chunk 剪除+对齐校验权威重建+indexed_at 三级透传激活 freshness decay+load_vectors 双侧 WARN)" "python3 test_v37_9_293_kb_ghost_vectors.py"
run_suite "v37_9_300_alert_body (V37.9.300 告警疲劳机械成因 — preflight 告警正文含 ⚠️ 顶层警告+排除误导性明细行, 真实血案样本行为级验证)" "python3 test_v37_9_300_alert_body.py"
run_suite "v37_9_301_governance_alert_body (V37.9.301 同族第二例 — 07:00 治理告警按缩进分层: 失败不变式不再被明细挤掉+顶层计数行不再被丢+截断留痕+并存警告进正文)" "python3 test_v37_9_301_governance_alert_body.py"
run_suite "v37_9_302_chaos_catch_signal (V37.9.302 守卫之守卫度量 bug — 混沌 catch 判据逐信号取代求和: 负载下噪声计数器下降不再把真 catch 报成 BLIND SPOT)" "python3 test_v37_9_302_chaos_catch_signal.py"
run_suite "v37_9_304_ops_chain_honesty (V37.9.304 对抗审计 C 镜头 — helper strict-exit/daily_sync 死代码复活/watchdog CRON_COUNT 清空告警自我中和/crontab_safe 误回滚+restore rc/backup cp rc/mount 表/diagnose 守卫/error_rate config)" "python3 test_v37_9_304_ops_chain_honesty.py"
run_suite "v37_9_305_dream_radar_window (V37.9.305 对抗审计 A 镜头 — Radar #1 日期窗口扫昨日全天/Top5 标签诚实化/ban-list 空值 WARN/notes 信号缓存回填/kb_radar stderr 分离)" "python3 test_v37_9_305_dream_radar_window.py"
run_suite "v37_9_306_evening_llm_resilience (V37.9.306 kb_evening llm_failed 告警 — 客户端超时紧于服务端预算 120→300s + 同族唯一无重试 job 补 retry=1, 共享 call_llm retries 默认 0 零回归)" "python3 test_v37_9_306_evening_llm_resilience.py"
run_suite "v37_9_294_proxy_slo_metrics (V37.9.294 对抗审计 C-F3/C-F4 — REST subprocess 504/500 收编+followup 降级哨兵断 KB 自反馈+elapsed 全轮重算+tool_ok 结构化分类)" "python3 test_v37_9_294_proxy_slo_metrics.py"
run_suite "v37_9_295_expert_degraded_followup (V37.9.295 C-F2 后半 — expert api_unavailable/quota followup 化真降级, SOUL 规则 12 结构性兑现 + 二次失败回 V37.9.288 渲染)" "python3 test_v37_9_295_expert_degraded_followup.py"
run_suite "v37_9_238_fetch_errors_fail_loud (V37.9.238 审计 F follow-up — rss_blogs/ai_leaders_blogs/bsky FETCH_ERRORS 计数器 + MR-9 ProxyStats 测试污染隔离)" "python3 test_v37_9_238_fetch_errors_fail_loud.py"
run_suite "v37_9_239_sse_delivery (V37.9.239 审计 B-delivery — streaming fallthrough SSE client 收 text/event-stream 非 application/json 错配)" "python3 test_v37_9_239_sse_delivery.py"
run_suite "v37_9_228_parse_stats_signal (V37.9.228 审计 B — proxy parse-block 抛异未记 success → record_error, 修零 stats 信号监控盲区)" "python3 test_v37_9_228_parse_stats_signal.py"
run_suite "v37_9_229_slo_fallback_surface (V37.9.229 审计 A — adapter fallback 经 X-Adapter-Fallback header surface, record_fallback 复活 + slo 原始计数落盘, 修 fail-plausible SLO)" "python3 test_v37_9_229_slo_fallback_surface.py"
run_suite "v37_9_231_client_disconnect (V37.9.231 审计 E — client 断开 ≠ backend 失败: _deliver 收编四回写点, 不误开断路器/不对死 socket 跑 fallback 链)" "python3 test_v37_9_231_client_disconnect.py"
run_suite "v37_9_232_env_hermetic (V37.9.232 治理红灯根治 — 治理 runtime 所跑测试对生产 env hermetic: FALLBACK_ORDER/PROVIDER 泄漏判别器固化)" "python3 test_v37_9_232_env_hermetic.py"
run_suite "v37_9_271_glm_chat_route (V37.9.271 chat-界面 provider 前缀路由 — 'glm ' 前缀→strip tools+coding system+?provider=glm5_coding, unfinished [29])" "python3 test_v37_9_271_glm_chat_route.py"
run_suite "v37_9_273_override_circuit_breaker (V37.9.273 ?provider= override 请求不污染默认 primary 断路器 — GLM chat 路由 audit finding)" "python3 test_v37_9_273_override_circuit_breaker.py"
run_suite "check_registry (注册表校验器)" "python3 test_check_registry.py"
run_suite "v37_9_206_providers_filemap_coverage (V37.9.206 provider 插件部署覆盖守卫 — deepseek 双插件漏 FILE_MAP 致 fallback 静默失效血案)" "python3 test_v37_9_206_providers_filemap_coverage.py"
run_suite "cron_health (锁/心跳/告警/完整性)" "python3 test_cron_health.py"
run_suite "status_update (三方状态CRUD)" "python3 test_status_update.py"
run_suite "status_update_v9_38 (V37.9.38 unfinished 双路径修复 + 顶层迁移)" "python3 test_status_update_v37_9_38.py"
run_suite "llm_cron_audit (V37.9.38 LLM cron fail-fast 合规扫描器)" "python3 test_llm_cron_audit.py"
run_suite "run_semantic_scholar_v9_39 (V37.9.39 S2 5 字段深度 + per-paper retry + LLM_DEGRADED + 多窗口)" "python3 test_run_semantic_scholar_v37_9_39.py"
run_suite "v37_9_40_dblp_ailead (V37.9.40 AI Leaders X 5 字段深度迁移；DBLP 侧随 V37.9.383 退役移除)" "python3 test_v37_9_40_dblp_ailead.py"
run_suite "v37_9_41_hn (V37.9.41 HN 5 字段深度迁移)" "python3 test_v37_9_41_hn.py"
run_suite "v37_9_43_arxiv (V37.9.43 arxiv_monitor 5 字段深度迁移)" "python3 test_v37_9_43_arxiv.py"
run_suite "v37_9_43_hotfix (V37.9.43-hotfix preflight 3 警告闭环 — W1 freight schema + W3 wa_e2e FILE_MAP)" "python3 test_v37_9_43_hotfix.py"
run_suite "v37_9_44_github_trending (V37.9.44 github_trending 5 字段深度迁移)" "python3 test_v37_9_44_github_trending.py"
run_suite "v37_9_45_hf_papers (V37.9.45 hf_papers 6 字段 + Opportunity Radar #2 PoC)" "python3 test_v37_9_45_hf_papers.py"
run_suite "adapter (路由/Fallback/认证)" "python3 test_adapter.py"
run_suite "providers (Provider Compatibility Layer)" "python3 test_providers.py"
run_suite "kb_business (KB全业务逻辑)" "python3 test_kb_business.py"
run_suite "kb_review (V37.5 fail-fast + registry-driven)" "python3 test_kb_review.py"
run_suite "kb_evening (V37.6 import reuse + V37.7 today-count)" "python3 test_kb_evening.py"
run_suite "kb_deep_dive (V37.9.16 picker+fetcher+prompt+shell guards)" "python3 test_kb_deep_dive.py"
run_suite "v37_9_132_arxiv_first_links (V37.9.132 方案A: dblp/hf/S2 写 KB arxiv 直链优先 — deep_dive 76% 摘要级结构 gap 修复)" "python3 test_v37_9_132_arxiv_first_links.py"
run_suite "ontology_sources_doi (V37.9.183 ontology_sources KB-write 捕获 DOI → deep_dive DOI→S2 OA 全文解析覆盖 ScienceDirect 付费墙)" "python3 test_ontology_sources_doi.py"
# V37.9.130: 历史 debt 补登 — V37.1 起 test_harvest_chat.py 从未注册进回归
run_suite "harvest_chat (V37.1 MapReduce + V37.9.130 hierarchical Reduce 300s + fail-soft + --days 3 自动补提炼)" "python3 test_harvest_chat.py"
run_suite "kb_radar (V37.9.99 Opportunity Radar Stage 5 — 件套交集红/黄/蓝 + shell guards)" "python3 test_kb_radar.py"
run_suite "daily_observer (V37.9.84 Daily Self-Critique Observer)" "python3 test_daily_observer.py"
run_suite "llm_observer_ground_truth (V37.9.193 研究攻关 #1 Stage 1 — fail-plausible 带标注验证集 schema 守卫 + summary/signal drift guard)" "python3 test_llm_observer_ground_truth.py"
run_suite "llm_observer (V37.9.195 研究攻关 #1 Stage 2 — 确定性 Layer 1 pre-filter S1-S5 + 5 黄金 case ground-truth tie + 干净输出 FP=0 + sabotage)" "python3 test_llm_observer.py"
run_suite "llm_observer_selfcheck (V37.9.197 研究攻关 #1 Stage 4 — 自验证 harness scorecard: defense 100%/FP 0%/Category B held-out FN + sabotage 证 detector load-bearing)" "python3 test_llm_observer_selfcheck.py"
run_suite "expert_escalation (V37.9.90-r1 Expert Escalation Capability — Doubao backend)" "python3 test_expert_escalation.py"
run_suite "v37_9_91_expert_escalate_wiring (V37.9.91 Expert Escalation wiring — proxy_filters CUSTOM_TOOLS + tool_proxy 分支 + FILE_MAP + ontology yaml)" "python3 test_v37_9_91_expert_escalate_wiring.py"
run_suite "cross_source_signal_aggregator (V37.9.46 Opportunity Radar Stage 1 PoC)" "python3 test_cross_source_signal_aggregator.py"
run_suite "project_alignment_scorer (V37.9.47 Opportunity Radar Stage 2 rule_check)" "python3 test_project_alignment_scorer.py"
run_suite "kb_trend_acceleration (V37.9.48 Opportunity Radar Stage 3 5-archetype trend)" "python3 test_kb_trend_acceleration.py"
run_suite "top_alignment_picker (V37.9.56 Sub-Stage 4c Opportunity Radar #2 Top 5 高对齐 picker)" "python3 test_top_alignment_picker.py"
run_suite "v37_9_49_radar_integration (V37.9.49 Sub-Stage 4a #1+#3 kb_dream/evening 集成)" "python3 test_v37_9_49_radar_integration.py"
run_suite "v37_9_50_semantic_scholar (V37.9.50 Sub-Stage 4b 1 脚本 PoC 6字段 + rule_check)" "python3 test_v37_9_50_semantic_scholar.py"
run_suite "v37_9_51_sub_stage_4b_batch (V37.9.51 Sub-Stage 4b 6 脚本批量 6字段+rule_check 机械迁移)" "python3 test_v37_9_51_sub_stage_4b_batch.py"
run_suite "v37_9_98_s2_api_key (V37.9.98 Semantic Scholar API key 认证 header 集成 + FAIL-OPEN)" "python3 test_v37_9_98_s2_api_key.py"
run_suite "gen_readme_badges (V37.9.99 README 徽章自动生成/漂移守卫 — 外部评审 P0)" "python3 test_gen_readme_badges.py"
run_suite "gen_compat_matrix (V37.9.143 compatibility_matrix 漂移防护 — 外部评审2 P0)" "python3 test_gen_compat_matrix.py"
run_suite "v37_9_52_doubao_provider (V37.9.52 第 8 个 provider 槽位 — V37.9.345 起 doubao_21_tokenhub = Doubao 2.1 @ ai-tokenhub + module 重入 bug fix)" "python3 test_v37_9_52_doubao_provider.py"
run_suite "v37_9_345_kimi_k3_and_rename (V37.9.345 第 13 个 provider Kimi K3 + doubao 槽位改名退役命名债 + api_key_env 厂商一致性扫描)" "python3 test_v37_9_345_kimi_k3_and_rename.py"
run_suite "v37_9_348_source_refresh (V37.9.348 信息源刷新 — 对齐本体/论文关键词/arxiv 查询/github 主题/深读权重/rss feed 对齐纲领 T2-T8 + 宪法级 #1, 零新 job)" "python3 test_v37_9_348_source_refresh.py"
run_suite "v37_9_349_influence_metrics (V37.9.349 影响力指标机械化 — 纲领 R1 三命令折进 health_check 第 10 段, 每源 FAIL-OPEN 不写 0 / status.json quality.influence MR-9 / watchdog err_pattern 契约 / 零新 job)" "python3 test_v37_9_349_influence_metrics.py"
run_suite "v37_9_355_world_model_embodied (V37.9.355 World Model / 具身机器人 两个新跟踪领域接入既有信息平台 — 对齐本体 +2 方向/深读权重/arxiv ti:/S2+DBLP 18/github 主题/rss +2 feed/autotag 机器人分类, 行为级 + 零新 job)" "python3 test_v37_9_355_world_model_embodied.py"
run_suite "v37_9_53_doubao_verified (V37.9.53 flip verified_text + reasoning capability + fallback chain 排名前移)" "python3 test_v37_9_53_doubao_verified.py"
run_suite "v37_9_54_abc (V37.9.54 ABC: restart.sh marker-based plist reload + verified_vision + INV-PLIST-ENV-001)" "python3 test_v37_9_54_abc.py"
run_suite "v37_9_55_doubao_more_verified (V37.9.55 flip verified_tool_calling + verified_streaming, cap_score 12→16 超 Qwen3 14)" "python3 test_v37_9_55_doubao_more_verified.py"
run_suite "run_rss_blogs (V37.9.36 LLM fail-fast + 占位符 fallback 禁止)" "python3 test_run_rss_blogs.py"
run_suite "ai_leaders_blogs (V37.9.108 ai_leaders X→博客/Substack RSS 转向 + feed 不重叠 rss_blogs + 复用管道)" "python3 test_ai_leaders_blogs.py"
run_suite "ai_leaders_bsky (V37.9.111 ai_leaders 加 Bluesky 实时短观点维度 — getAuthorFeed JSON + 复用 blogs 管道 + parser 行为守卫)" "python3 test_ai_leaders_bsky.py"
run_suite "v37_9_18_cron_strict_checks (V37.9.18 preflight 双 warning + crontab_safe 退出码)" "python3 test_v37_9_18_cron_strict_checks.py"
run_suite "convergence (V37.9.19 Phase 4 Layer 5 — declared→runtime convergence framework + jobs_to_crontab spec)" "python3 test_convergence.py"
run_suite "audit_log (审计日志/链式哈希)" "python3 test_audit_log.py"
run_suite "v37_9_320_audit_surfaces (V37.9.320 对抗审计三面 — audit 链检测边界/日志不存在≠已校验/security_score 静态姿态诚实/expert 配额记不了账不花钱)" "python3 test_v37_9_320_audit_surfaces.py"
run_suite "v37_9_322_slo_verdict_honesty (V37.9.322 对抗审计 — slo_checker 无数据可判≠达标/死方法错单位健康布尔退役/安全扫描跑不动必须响)" "python3 test_v37_9_322_slo_verdict_honesty.py"
run_suite "v37_9_323_preference_learner (V37.9.323 对抗审计 — 机器观察冒充「必须遵守」的用户指令: 截断 JSON 残片/最老当最新/自我强化回路/退化活跃窗口/无日期条目当近期)" "python3 test_v37_9_323_preference_learner.py"
run_suite "v37_9_324_kb_integrity_verify (V37.9.324 对抗审计 — KB 完整性校验器的检测那一半从不运行: 生产唯一调用是 --update, 每日重设基线把灾难吸收进基线)" "python3 test_v37_9_324_kb_integrity_verify.py"
run_suite "v37_9_325_incident_evidence (V37.9.325 对抗审计 — 故障时收集到的证据不存在: gateway 日志路径无写入方/服务探测无硬上限被调用方杀掉/PA 手册硬编码陈旧 52 天的模型)" "python3 test_v37_9_325_incident_evidence.py"
run_suite "v37_9_326_dream_time_diversity (V37.9.326 Dream 素材 4 月钉死血案 — sources 头15K窗口/笔记升序/30K保头三层叠加: 尾部窗口+月份轮转+每部分预算)" "python3 test_v37_9_326_dream_time_diversity.py"
run_suite "v37_9_331_drill_forensics_honesty (V37.9.331 对抗审计 — gameday rc=3 误报/快照日志假计数/断路器验证空转 + movespeed target_missing 桶 + kb_autotag 词边界血案)" "python3 test_v37_9_331_drill_forensics_honesty.py"
run_suite "v37_9_334_check_upgrade_tripwire (V37.9.334 对抗审计 — 升级 tripwire 零接线死告警/字典序 2026.10.x 漏计/网络失败假绿/EOL 关键词陈旧 + context 告警品牌中性化)" "python3 test_v37_9_334_check_upgrade_tripwire.py"
run_suite "v37_9_335_windows_sync (V37.9.335 Windows E 盘每日镜像 — MR-8 生产路径跨文件契约 + --max-delete 防灾难镜像保险丝 + 无可达 host 诚实失败)" "python3 test_v37_9_335_windows_sync.py"
run_suite "v37_9_336_upgrade_sop_currency (V37.9.336 第八次评估 — SOP 硬编码回滚版本血案 + 30 秒无损承诺退役 + 评估↔SOP 跨节前置契约 + 原则 #35 命令块无注释; V37.9.350 第九次评估落地 + 19.8 协议重标定行为级真跑 + 最新评估节动态派生)" "python3 test_v37_9_336_upgrade_sop_currency.py"
run_suite "v37_9_337_finance_llm_diagnosability (V37.9.337 finance_news LLM 失败可定性 — curl 退出码不再被 || true 吞掉 + 三层分类对齐兄弟 job + 短内容不谎称调用失败)" "python3 test_v37_9_337_finance_llm_diagnosability.py"
run_suite "v37_9_338_cron_line_canonical (V37.9.338 canonical crontab 行 — 治理 INV-CRON-003 判据前移 dev CI + 手写行退役, 血案: check_upgrade 缺 bash -lc 连报两天)" "python3 test_v37_9_338_cron_line_canonical.py"
run_suite "reliability_bench (故障场景评测)" "python3 test_reliability_bench.py"
run_suite "memory_plane (统一记忆平面)" "python3 test_memory_plane.py"
run_suite "slo_dashboard (SLO仪表盘)" "python3 test_slo_dashboard.py"
run_suite "slo_benchmark (V37.9.99 三态 + V37.9.143 四态 N_A/双窗口/阈值正文)" "python3 test_slo_benchmark.py"
run_suite "finance_news_zombie (V37.8.5 三层僵尸检测)" "python3 test_finance_news_zombie.py"
run_suite "dream_surrogate_sanitize (V37.8.6 log→stderr + surrogate 清洗 + 反污染 prompt)" "python3 test_dream_surrogate_sanitize.py"
run_suite "ontology_parser (V37.8.7 separator+key-based 解析，防级联错位)" "python3 test_ontology_parser.py"
run_suite "governance_mrd_v8_9 (V37.8.9 MRD-LOG-STDERR + MRD-LLM-PARSER-POSITIONAL)" "python3 test_governance_mrd_v8_9.py"
run_suite "wa_gateway_resilience (V37.8.13 Gateway 宕机韧性三层修复)" "python3 test_wa_gateway_resilience.py"
if [ -f test_wa_channel_status.py ]; then
    run_suite "wa_channel_status (V37.9.162 WhatsApp 频道掉线监控 — 2026-06-16 静默 7h 血案闭环)" "python3 test_wa_channel_status.py"
fi
run_suite "v37_9_379_watchdog_fetch_failed_render (V37.9.379 watchdog fetch_failed 告警只渲染真存在的字段 — 10/14 写入方不写 http_code 致告警出现空括号 (HTTP )；真源码抽状态块跑真 bash + 写入方从源码发现逐一喂 + 反向证据 + dblp/s2 生产端 errors 计数)" "python3 test_v37_9_379_watchdog_fetch_failed_render.py"
run_suite "v37_9_386_degradation_alert_evidence (V37.9.386 SLO 降级率告警说出原因 — adapter /health 暴露主力最近失败原因 + proxy 降级按去向计数 + slo_checker 违规行同一行带 去向/主力/断路器/原因；血案: 主力 key 停用 12 天告警只有百分比)" "python3 test_v37_9_386_degradation_alert_evidence.py"
run_suite "v37_9_393_deepseek_flash_vision_reroute (V37.9.393 第 13 个 provider DeepSeek V4.1 Flash + 主力不能看图时带图请求改道到能看图的 fallback，不再剥掉图片让主力作答)" "python3 test_v37_9_393_deepseek_flash_vision_reroute.py"
run_suite "v37_9_395_preflight_python_yaml (V37.9.395 体检先报 python3 能否导入 yaml，缺失时点名解释器)" "python3 test_v37_9_395_preflight_python_yaml.py"
run_suite "v37_9_376_wa_bounded_auto_restart (V37.9.376 wa_keepalive 有界自动重启 — 10-20 405 / 10-24 408 两次建连终止同一恢复动作，告警轮 linked+stopped 自动 restart.sh 每 6h≤1/24h≤2 次仍告警；parser auto 字段 + 真源码抽函数跑真 bash + 整脚本端到端 + watchdog 契约)" "python3 test_v37_9_376_wa_bounded_auto_restart.py"
if [ -f test_restart_launchd.py ]; then
    run_suite "restart_launchd (V37.9.13 restart.sh 单一 manager 契约)" "python3 test_restart_launchd.py"
fi
if [ -f test_v37_9_314_audit_leftovers.py ]; then
    run_suite "v37_9_314_audit_leftovers (V37.9.314 审计余项六连 — backup MIN_KEEP+verify / crontab_safe 锁 / upgrade 单一管理者 / TZ pin / dream radar preamble / picker 字段吸收)" "python3 test_v37_9_314_audit_leftovers.py"
fi
if [ -f test_v37_9_311_backup_fallback.py ]; then
    run_suite "v37_9_311_backup_fallback (V37.9.311 备份 fallback 落盘路径 — 4.27 写 CWD 非 ~/.openclaw/backups + 归档不入库)" "python3 test_v37_9_311_backup_fallback.py"
fi
if [ -f test_v37_9_310_sbin_path.py ]; then
    run_suite "v37_9_310_sbin_path (V37.9.310 PATH 缺 /sbin 致 macOS 工具找不到 — 备份中断真因回归)" "python3 test_v37_9_310_sbin_path.py"
fi
if [ -f test_v37_9_309_ssd_mount_diagnostics.py ]; then
    run_suite "v37_9_309_ssd_mount_diagnostics (V37.9.309 SSD 挂载检测可诊断性 + mount 模式对真实 macOS 格式的判定钉死)" "python3 test_v37_9_309_ssd_mount_diagnostics.py"
fi
if [ -f test_v37_9_308_restart_exit_code.py ]; then
    run_suite "v37_9_308_restart_exit_code (V37.9.308 对抗审计 C4 — restart.sh 诚实退出码 + Gateway bootstrap 守卫 + auto_deploy quiet_alert)" "python3 test_v37_9_308_restart_exit_code.py"
fi
if [ -f test_movespeed_incident_capture.py ]; then
    run_suite "movespeed_incident_capture (V37.9.14 SSD rsync 事故取证 helper + INV-BACKUP-001 check 4)" "python3 test_movespeed_incident_capture.py"
fi
if [ -f test_movespeed_incident_monitor.py ]; then
    run_suite "movespeed_incident_monitor (V37.9.26 watchdog 24h ≥5 incident 主动告警 + INV-INCIDENT-001)" "python3 test_movespeed_incident_monitor.py"
fi
if [ -f test_movespeed_rsync_helper.py ]; then
    run_suite "movespeed_rsync_helper (V37.9.27 jitter+retry+fail-loud+capture wrapper + V37.9.31 fail-open contract + INV-RETRY-001)" "python3 test_movespeed_rsync_helper.py"
fi
if [ -f test_freight_schema_v9_31.py ]; then
    run_suite "freight_schema (V37.9.31 — last_run.json deep_dive 字段 schema 完整性 + preflight 容忍新 status)" "python3 test_freight_schema_v9_31.py"
fi
if [ -f test_importyeti_scraper_anti_crawl.py ]; then
    run_suite "importyeti_scraper (V37.9.31 — playwright-stealth + multi-UA + Cloudflare backoff)" "python3 test_importyeti_scraper_anti_crawl.py"
fi
if [ -f test_freight_v9_33.py ]; then
    run_suite "freight_v9_33 (V37.9.33 — Tier 1/2 权威源扩展 + LLM 三层深度分析 + Step 8 向后兼容)" "python3 test_freight_v9_33.py"
fi
run_suite "v37_9_356_freight_l2_format (V37.9.356 货代 L2 判据重定义 — 三层格式而非评级数/新闻数比值，诚实低信号日不再被丢弃)" "python3 test_v37_9_356_freight_l2_format.py"
run_suite "v37_9_358_atomic_deploy_copy (V37.9.358 auto_deploy 原子复制 — 就地 cp 覆盖运行中 job 脚本致 bash 读错位字节，血案: S2 09-22 11:12 syntax error)" "python3 test_v37_9_358_atomic_deploy_copy.py"
run_suite "v37_9_359_notify_partial_delivery (V37.9.359 notify 返回码「≥1 通道送达即 0」— 部分失败入队+PARTIAL 信号, 血案: 09-23 WhatsApp 428 掉线 Discord 已送达却全 job 记 send_failed + arxiv 假 CORE)" "python3 test_v37_9_359_notify_partial_delivery.py"
run_suite "v37_9_362_archive_section_contract (V37.9.362 sources 永久归档段契约 — 全部 kb_append_source 调用点从源码发现逐一守 H2 标记/标记写进文件/一天多跑带班次 + helper 内层 H2 降级 + 观察者同日多段累积, 血案: arxiv 20:00 班次被当同日重复静默丢弃 / 财经无日期段晚间报今日无更新 / 茶思屋旧文冒充今日)" "python3 test_v37_9_362_archive_section_contract.py"
run_suite "v37_9_363_kb_write_callers (V37.9.363 kb_write.sh 调用契约 — 全部调用点从源码发现逐一守 只收位置参数/不读 stdin + kb_write 遇 --选项 响亮失败不写入 + finance/chaspark 真源码块接真 kb_write 跑, 血案: 选项写法让正文被丢弃 每天写入 \"--title\" 垃圾笔记与垃圾 topics 文件 生产累计 327+287)" "python3 test_v37_9_363_kb_write_callers.py"
run_suite "v37_9_364_chaspark_waf_retry (V37.9.364 茶思屋 API 被华为云 WAF 间歇拦截 HTTP 418 时等待后重试一次 — 真源码抓取块接假 curl/假 sleep 跑: 418→200 继续且日志不被 watchdog 当错误 / 两次 418 仍 error 且可被扫到 / 200·500·curl 失败不重试 / 失败码是 000 不是 000000 / 默认等 120 秒)" "python3 test_v37_9_364_chaspark_waf_retry.py"
run_suite "v37_9_365_model_route_truth (V37.9.365 周报/诊断「模型」检查测主力不测 fallback 末位 — 真源码抽块接假 curl 喂 adapter /health: 报主力+fallback 链+断路器, OPEN 变红/diagnose 判失败, 接入点 ID 不进输出 / 旧 Qwen3 远端比对退役 / 四个读者同一真理源 / launchd 标签须在 services_registry 登记)" "python3 test_v37_9_365_model_route_truth.py"
run_suite "v37_9_370_dev_env_hermetic (V37.9.370 dev 镜像装上 numpy/pdfplumber 后三套件变红的根治 — local_embed 库路径只 raise 不 print+exit（aggregator --json FAIL-OPEN 契约在部分依赖缺失时仍纯 JSON+rc 0）/ memory_plane kb 层可导入≠可用（镜像 mm 层查索引 meta）/ kb_deep_dive 测试 hermetic 化；全部不依赖 dev 装了什么)" "python3 test_v37_9_370_dev_env_hermetic.py"
run_suite "v37_9_371_collector_stderr_contract (V37.9.371 collector stdout=JSON 数据契约 / stderr=诊断 分开捕获 — kb_deep_dive/kb_evening/kb_review 三包装脚本 2>&1 合并致任一行 stderr（LLM 重试 WARN/pdfminer/bs4 警告）把成功运行记成 parse_error 并丢弃当日产物；真源码抽块跑真 bash + 反向证据 + 重试 WARN 不匹配 watchdog err_pattern + 全仓同类扫描)" "python3 test_v37_9_371_collector_stderr_contract.py"
if [ -f test_movespeed_incident_analyzer.py ]; then
    run_suite "movespeed_incident_analyzer (V37.9.28 F2 — 数据驱动诊断分析工具)" "python3 test_movespeed_incident_analyzer.py"
fi
if [ -f test_slo_checker.py ]; then
    run_suite "slo_checker (V37.9.28 F4 — direction 字段显式声明 + format_alert 修复)" "python3 test_slo_checker.py"
fi
# V37.9.241: 三个暗测试补注册 — 从未进 full_regression 导致其中两个期望静默腐烂
# (test_engine 3 fail: V37.9.91 +expert_escalate 后 2→3/18→19 无人知;
#  test_notify_activity 1 fail: 代码改 _MRD 注入后 literal 守卫 stale)。
# V37.9.130 harvest_chat 同款注册债家族第 2/3/4 实例。
run_suite "data_clean (V30.3 数据清洗 80 用例 — V37.9.241 补注册, openpyxl 缺失时 Excel 类 skip)" "python3 test_data_clean.py"
run_suite "v37_9_316_data_clean_ops (V37.9.316 对抗审计 — remove_test 词边界血案/fix_dates 行号/列不存在诚实/dedup_near ID 披露/跨步骤行号标注)" "python3 test_v37_9_316_data_clean_ops.py"
run_suite "ontology_engine_base (V36.2 引擎基础套件 — V37.9.241 补注册+修 3 个 V37.9.91 腐烂期望)" "python3 -m unittest ontology.tests.test_engine"
run_suite "notify_activity (V37.8 activity 层守卫 — V37.9.241 补注册+守卫升级 _MRD 注入形式)" "python3 -m unittest ontology.tests.test_notify_activity"
run_suite "v37_9_241_dark_tests (V37.9.241 dark-test 对账守卫 — 全部 test_*.py 必须注册 full_regression)" "python3 test_v37_9_241_dark_tests.py"
if [ -f ontology/tests/test_governance_cron_matcher.py ]; then
    run_suite "governance_cron_matcher (INV-CRON-003/004 匹配器)" "python3 -m unittest ontology.tests.test_governance_cron_matcher"
fi
if [ -f ontology/tests/test_governance_summary.py ]; then
    run_suite "governance_summary (INV-GOV-001 silent error)" "python3 -m unittest ontology.tests.test_governance_summary"
fi
if [ -f ontology/tests/test_governance_load_timeout.py ]; then
    run_suite "governance_load_timeout (V37.9.285 执行器负载超时单点分类)" "python3 -m unittest ontology.tests.test_governance_load_timeout"
fi
if [ -f ontology/tests/test_dream_cache_stability.py ]; then
    run_suite "dream_cache_stability (INV-DREAM-001/002 + INV-CACHE-002)" "python3 -m unittest ontology.tests.test_dream_cache_stability"
fi
if [ -f ontology/tests/test_audit_perf_dimensions.py ]; then
    run_suite "audit_perf_dimensions (V37.9.3 MRD-AUDIT-PERF-001 4 维度判定)" "python3 -m unittest ontology.tests.test_audit_perf_dimensions"
fi
if [ -f test_security_ontology_alignment.py ]; then
    run_suite "security_ontology_alignment (V37.9.3 路线 C Step 3 数据源统一)" "python3 test_security_ontology_alignment.py"
fi
if [ -f test_kb_embed_workspace.py ]; then
    run_suite "kb_embed_workspace (V37.9.5 INV-KB-COVERAGE-001 workspace .md 索引)" "python3 test_kb_embed_workspace.py"
fi
if [ -f test_watchdog_freshness.py ]; then
    run_suite "watchdog_freshness (V37.9.6 INV-WATCHDOG-FRESHNESS-001 行级时间戳过滤)" "python3 test_watchdog_freshness.py"
fi
if [ -f test_phase4_ontology_skeleton.py ]; then
    run_suite "phase4_ontology_skeleton (V37.9.9 domain+policy ontology 骨架守卫)" "python3 test_phase4_ontology_skeleton.py"
fi
if [ -f ontology/tests/test_engine_phase4.py ]; then
    run_suite "engine_phase4 (V37.9.12 load_domain_ontology+find_by_domain+evaluate_policy 契约)" "python3 ontology/tests/test_engine_phase4.py"
fi
run_suite "tool_policy_plugin (V37.9.160 Tool Policy Plugin chunk 1 — policies.d/ 自动发现+校验+evaluate_policy 加性集成, V3 别人会扩展)" "python3 test_tool_policy_plugin.py"
if [ -f ontology/tests/test_three_gate.py ]; then
    run_suite "three_gate (V37.9.15 Phase 4 P3 三阶段门控 shadow wiring)" "python3 ontology/tests/test_three_gate.py"
fi
if [ -f test_health_check_v37_9_78.py ]; then
    run_suite "health_check_v37_9_78 (V37.9.78 系统证据周报 v2.0: 9 段证据 + safe_call + FAIL-OPEN + INV-HEALTHCHECK-001)" "python3 test_health_check_v37_9_78.py"
fi
if [ -f test_v37_9_79_slo.py ]; then
    run_suite "v37_9_79_slo (V37.9.79 SLO 三项: tool 0/0→N/A + p95 阈值 50000 + slo_snapshot cron)" "python3 test_v37_9_79_slo.py"
fi
# V37.9.79-hotfix: test_config_slo 一直只在 CI 跑没在 full_regression, 引发 V37.9.79 CI fail
if [ -f test_config_slo.py ]; then
    run_suite "config_slo (config_loader + slo_checker, V37.9.79-hotfix 闭环 CI/dev 测试覆盖差异)" "python3 test_config_slo.py"
fi

# V37.9.82: INV-PATH-CONSISTENCY-001 三方对齐 audit (jobs_registry ↔ FILE_MAP ↔ V37.9.66 path convention)
if [ -f test_path_consistency_scanner.py ]; then
    run_suite "path_consistency_scanner (V37.9.82 INV-PATH-CONSISTENCY-001: 防 V37.9.56-hotfix/V37.9.66 同款 Class B 路径假设错配)" "python3 test_path_consistency_scanner.py"
fi
# V37.9.122: 日落法 #27 FILE_MAP 豁免收敛 — RUNS_FROM_REPO_CLONE 单一真理源 (修 V37.9.120 漏同步 check_registry 潜伏 bug)
if [ -f test_v37_9_122_filemap_exemption_convergence.py ]; then
    run_suite "v37_9_122_filemap_exemption_convergence (日落法 #27: RUNS_FROM_REPO_CLONE 单一真理源 + 修 check_registry 潜伏 bug + preflight 收敛)" "python3 test_v37_9_122_filemap_exemption_convergence.py"
fi
# V37.9.123: 日落法 #27 概念 B — CONTENT_DRIFT_EXEMPT (status.json 内容漂移) 单一真理源 + bash --print-exempt 查询
if [ -f test_v37_9_123_content_drift_convergence.py ]; then
    run_suite "v37_9_123_content_drift_convergence (日落法 #27 概念 B: CONTENT_DRIFT_EXEMPT 单一真理源 + auto_deploy FAIL-SAFE / preflight FAIL-OPEN 收敛)" "python3 test_v37_9_123_content_drift_convergence.py"
fi
# V37.9.124: 日落法 #29 — INV-OBSERVER-001 runtime 收窄到契约核心类 (缩 dev-production env-dependency 接缝)
if [ -f test_v37_9_124_inv_runtime_narrowing.py ]; then
    run_suite "v37_9_124_inv_runtime_narrowing (日落法 #29: INV runtime 收窄契约核心类非全套件, 防 V37.9.121-hotfix2 env-dependency 误报)" "python3 test_v37_9_124_inv_runtime_narrowing.py"
fi
run_suite "v37_9_86_trap_override (V37.9.86 bash trap override lockdir 残留: 5 脚本修复 + 行为层反向/正向验证)" "python3 test_v37_9_86_trap_override.py"
# V37.9.156: preflight check 16 推送 smoke test 4.27 冷调用假失败修复 (timeout 签名 fail→warn, 真故障仍 fail)
if [ -f test_v37_9_156_preflight_push_warn.py ]; then
    run_suite "v37_9_156_preflight_push_warn (V37.9.156→174: preflight push test 改测 notify 真实管线 + 退役 4.27 whatsapp hack)" "python3 test_v37_9_156_preflight_push_warn.py"
fi
# V37.9.157: governance runtime check 跑的 openclaw-invoking subprocess 必须 stub (防 4.27 冷调用劫持 💥 + 真发消息)
if [ -f test_v37_9_157_governance_openclaw_isolation.py ]; then
    run_suite "v37_9_157_governance_openclaw_isolation (V37.9.157: INV-CRON-MONITOR/INV-REVIEW 💥 根治 — test+check stub openclaw + 守卫 + 反向验证)" "python3 test_v37_9_157_governance_openclaw_isolation.py"
fi
# V37.9.99-pkg: ontology-engine pip 包化第一块 — config-injection keystone + pyproject + 二层契约
if [ -f test_ontology_packaging.py ]; then
    run_suite "ontology_packaging (V37.9.99-pkg Phase 5 chunk1: ONTOLOGY_CONFIG_DIR 注入 + pyproject + console 入口 + 宪法删除安全)" "python3 test_ontology_packaging.py"
fi

# V37.9.104: ontology-engine 包化 chunk 4 — 第一个真消费方 demo (WeatherBot) 经 config-injection 被同一引擎治理 (引擎的"Doubao 时刻")
if [ -f test_ontology_extension_demo.py ]; then
    run_suite "ontology_extension_demo (V37.9.104 Phase 5 chunk4: WeatherBot 消费方 demo + config-injection 端到端 + 反向验证注入真起作用)" "python3 test_ontology_extension_demo.py"
fi

# V37.9.144: 外部评审2 P1(b) — examples/minimal_runtime 10 分钟最小 Core Runtime 入口
# (1 provider + tool governance 三类语义 + 1 policy 优雅降级 + SLO mini-stats + golden trace 自校验)
if [ -f test_minimal_runtime.py ]; then
    run_suite "minimal_runtime (V37.9.144 P1(b): 最小 Core Runtime demo + golden trace 自校验 + 无 PyYAML 优雅降级 + sabotage 反向验证)" "python3 test_minimal_runtime.py"
fi

# V37.9.148: 外部评审2 P2(c) — examples/external_dogfood 仓库外 dogfood
# (离线 build wheel → 隔离 venv 装 wheel → toy LibraryBot 复制出仓库到 /tmp 跑 →
#  config-injection 审计 + 反向验证 bundled 默认, 证发布的引擎可被第三方消费)
if [ -f test_external_dogfood.py ]; then
    run_suite "external_dogfood (V37.9.148 P2(c): wheel 装隔离 venv + import ontology_engine 去泛化 + 仓库外消费 + 反向验证 config-injection 是机制)" "python3 test_external_dogfood.py"
fi

# V37.9.126: ontology-engine 包化 chunk 3b — MRD 扫描文件名模式 Layer 2 config-injection (registry/notify/preflight/诊断白名单 移到 mrd_scan_patterns, 消费方可 override)
if [ -f test_mrd_config_injection.py ]; then
    run_suite "mrd_config_injection (V37.9.126 chunk 3b: MRD 扫描文件名模式 config-injection + byte-identical + demo 端到端 + 反向 sabotage)" "python3 test_mrd_config_injection.py"
fi

# V37.9.329: Dream 素材覆盖面 — 位置性窗口 → 内容感知取样 + 跨夜轮转（增长维度）
if [ -f test_v37_9_329_dream_material_coverage.py ]; then
    run_suite "v37_9_329_dream_material_coverage (V37.9.329: sources 月份分层取样替换尾部窗口 + max-min 公平预算修字母序丢源 + 日序轮转让覆盖率与语料规模无关 + 跨时间对照 prompt)" "python3 test_v37_9_329_dream_material_coverage.py"
fi

# V37.9.328: 日志扫描消费者 vs 生产者字符串契约（watchdog 死告警 + 日报死指标血案）
if [ -f test_v37_9_328_fallback_alert_contract.py ]; then
    run_suite "v37_9_328_fallback_alert_contract (V37.9.328: adapter.py AST 抽 log 模板 → watchdog 真 grep + conv_quality 真 parser 跨文件契约 + token_report「昨日」标签)" "python3 test_v37_9_328_fallback_alert_contract.py"
fi

# 条件性测试（仅当文件存在时运行）
for tf in test_conv_quality.py test_kb_autotag.py test_kb_dedup.py test_token_report.py test_arxiv_parser.py test_shell_antipatterns.py; do
    if [ -f "$tf" ]; then
        suite_name=$(echo "$tf" | sed 's/test_//' | sed 's/.py//')
        run_suite "$suite_name" "python3 $tf"
    fi
done
echo ""

# ═══════════════════════════════════════════════════════════════
# 第二层：注册表 + 文档一致性
# ═══════════════════════════════════════════════════════════════
echo "📋 第二层：注册表与文档"
echo -n "  📑 jobs_registry.yaml 校验 ... "
if python3 check_registry.py 2>&1 | grep -q "OK"; then
    echo "✅"
    PASS=$((PASS + 1))
else
    echo "❌"
    FAIL=$((FAIL + 1))
    FAILED_SUITES+=("registry validation")
fi

echo -n "  📑 docs/config.md 漂移检测 ... "
if python3 gen_jobs_doc.py --check 2>&1 | grep -q "OK"; then
    echo "✅"
    PASS=$((PASS + 1))
else
    echo "❌"
    python3 gen_jobs_doc.py --check 2>&1
    FAIL=$((FAIL + 1))
    FAILED_SUITES+=("config drift")
fi

# V37.9.188 (#13): README 徽章漂移检测移到证据回写之后（见文件末尾 "第 2.5 层"）——
# 它依赖 status.json 本-run 回写的 test_count/suites/security, 必须在回写后才能验本-run 值。
# gen_jobs_doc / gen_compat_matrix 不依赖 status.json 统计 (验 jobs_registry / providers.py), 留原位。

echo -n "  🔌 compatibility_matrix 漂移检测 (V37.9.143 外部评审2 P0) ... "
if python3 gen_compat_matrix.py --check >/dev/null 2>&1; then
    echo "✅"
    PASS=$((PASS + 1))
else
    echo "❌"
    python3 gen_compat_matrix.py --check 2>&1 | tail -5
    FAIL=$((FAIL + 1))
    FAILED_SUITES+=("compat matrix drift")
fi
echo ""

# ═══════════════════════════════════════════════════════════════
# 第三层：安全扫描
# ═══════════════════════════════════════════════════════════════
echo "📋 第三层：安全扫描"
echo -n "  🔒 API Key 泄漏扫描 ... "
LEAKED=$(grep -r "sk-[A-Za-z0-9]\{20,\}" . --include="*.py" --include="*.sh" 2>/dev/null | grep -v ".git" | grep -v "sk-xx" | grep -v "sk-REPLACE" | grep -v "sk-X\.\.\." | grep -v "test_" || true)
if [ -z "$LEAKED" ]; then
    echo "✅"
    PASS=$((PASS + 1))
else
    echo "❌"
    echo "$LEAKED"
    FAIL=$((FAIL + 1))
    FAILED_SUITES+=("API key leak")
fi

echo -n "  🔒 手机号泄漏扫描 ... "
# V37.9.85: +85200000001 是 governance_ontology.yaml 内嵌单测 fixture (非泄漏)
PHONE_LEAKED=$(grep -r "+852[0-9]\{8\}" . --include="*.py" --include="*.sh" 2>/dev/null | grep -v ".git" | grep -v "+85200000000\|+85200000001" | grep -v "test_" || true)
if [ -z "$PHONE_LEAKED" ]; then
    echo "✅"
    PASS=$((PASS + 1))
else
    echo "❌"
    echo "$PHONE_LEAKED"
    FAIL=$((FAIL + 1))
    FAILED_SUITES+=("phone leak")
fi

echo -n "  🔒 危险 crontab 模式扫描 ... "
DANGEROUS=$(grep -rn "| crontab -" . --include="*.sh" 2>/dev/null | grep -v ".git" | grep -v "^.*:#" | grep -v "echo" | grep -v "crontab_safe" | grep -v "full_regression" || true)
if [ -z "$DANGEROUS" ]; then
    echo "✅"
    PASS=$((PASS + 1))
else
    echo "❌"
    echo "$DANGEROUS"
    FAIL=$((FAIL + 1))
    FAILED_SUITES+=("dangerous crontab pattern")
fi

echo -n "  🔒 依赖漏洞扫描 (pip-audit) ... "
if command -v pip-audit &>/dev/null; then
    AUDIT_OUT=$(pip-audit --desc -q 2>&1) || true
    VULN_COUNT=$(echo "$AUDIT_OUT" | grep -cE "^Name" 2>/dev/null || echo "0")
    # pip-audit 无漏洞时输出为空
    if [ -z "$(echo "$AUDIT_OUT" | grep -iE 'found [1-9]|CRITICAL|HIGH')" ]; then
        echo "✅ 无已知漏洞"
        PASS=$((PASS + 1))
    else
        echo "⚠️ 发现漏洞（非阻塞）"
        echo "$AUDIT_OUT" | head -10
    fi
else
    echo "⚠️ pip-audit 未安装（pip3 install pip-audit）"
fi

echo -n "  🔒 审计日志完整性 ... "
if python3 audit_log.py --verify --json 2>/dev/null | python3 -c "import sys,json; sys.exit(0 if json.load(sys.stdin).get('ok') else 1)" 2>/dev/null; then
    # V37.9.320 (对抗审计 AL-2): 区分「日志不存在」与「已校验通过」——
    # 原文案对 0 条记录打 ✅, 于是**销毁全部审计证据**会得到最令人安心的输出。
    AUDIT_JSON=$(python3 audit_log.py --verify --json 2>/dev/null || echo '{}')
    AUDIT_COUNT=$(echo "$AUDIT_JSON" | python3 -c "import sys,json; print(json.load(sys.stdin).get('total',0))" 2>/dev/null || echo 0)
    AUDIT_EXISTS=$(echo "$AUDIT_JSON" | python3 -c "import sys,json; print('1' if json.load(sys.stdin).get('exists') else '0')" 2>/dev/null || echo 0)
    if [ "$AUDIT_EXISTS" = "1" ]; then
        echo "✅ ($AUDIT_COUNT records)"
    else
        echo "⚠️ 审计日志不存在（无可校验，非「已验证通过」）"
    fi
    PASS=$((PASS + 1))
else
    echo "❌ 链式哈希校验失败"
    FAIL=$((FAIL + 1))
    FAILED_SUITES+=("audit integrity")
fi
echo -n "  🔒 Ontology 治理审计（91不变式 + 23元规则） ... "
if [ -f ontology/governance_checker.py ]; then
    GOV_RESULT=$(python3 ontology/governance_checker.py 2>&1)
    GOV_RC=$?
    if [ $GOV_RC -eq 0 ]; then
        GOV_PASS=$(echo "$GOV_RESULT" | grep -c "✅" || true)
        echo "✅ ($GOV_PASS checks pass)"
        PASS=$((PASS + 1))
    else
        echo "❌"
        echo "$GOV_RESULT" | grep "❌"
        FAIL=$((FAIL + 1))
        FAILED_SUITES+=("governance ontology")
    fi
else
    echo "⏭ ontology/ 不存在（宪法最高条：删除不影响原系统）"
fi

echo -n "  🔒 Ontology 一致性（tool_ontology vs hardcoded） ... "
if [ -f ontology/engine.py ]; then
    ONTO_RESULT=$(python3 ontology/engine.py --check 2>&1)
    ONTO_RC=$?
    if [ $ONTO_RC -eq 0 ]; then
        echo "✅ consistent"
        PASS=$((PASS + 1))
    else
        echo "❌"
        echo "$ONTO_RESULT" | tail -3
        FAIL=$((FAIL + 1))
        FAILED_SUITES+=("ontology consistency")
    fi
else
    echo "⏭ ontology/ 不存在"
fi

echo -n "  🔒 Ontology diff（硬编码 vs 本体声明） ... "
if [ -f ontology/diff.py ]; then
    DIFF_RESULT=$(python3 ontology/diff.py --check 2>&1)
    DIFF_RC=$?
    if [ $DIFF_RC -eq 0 ]; then
        echo "✅ 全量一致"
        PASS=$((PASS + 1))
    else
        echo "⚠️ 存在差异（非阻塞）"
        echo "$DIFF_RESULT" | grep -E "⚠️|❌" | head -5
    fi
else
    echo "⏭ ontology/ 不存在"
fi

echo -n "  🔒 Ontology 项目隔离验证 ... "
if [ -d ontology/ ]; then
    # 宪法最高条：原项目测试不依赖 ontology
    ISOLATION_RESULT=$(python3 -c "
import proxy_filters
assert len(proxy_filters.ALLOWED_TOOLS) > 0
print('proxy_filters OK: independent of ontology')
" 2>&1)
    if [ $? -eq 0 ]; then
        echo "✅ proxy_filters 不依赖 ontology"
        PASS=$((PASS + 1))
    else
        echo "❌ proxy_filters 依赖 ontology（违反宪法最高条！）"
        FAIL=$((FAIL + 1))
        FAILED_SUITES+=("ontology isolation")
    fi
else
    echo "⏭ ontology/ 不存在"
fi
echo ""

# ═══════════════════════════════════════════════════════════════
# 第 3.5 层：对抗性混沌审计 — Category A 回归防线（V37.9）
# Cat A 10 场景模拟已知血案回归攻击，audit 必须 100% catch
# 每次 PR 合并前跑一次确认治理防御力未退化
# ═══════════════════════════════════════════════════════════════
echo "📋 第 3.5 层：对抗性混沌审计（Category A 回归防线）"
if [ -f ontology/tests/adversarial_chaos_audit.py ]; then
    # 检查 git 工作树干净（chaos audit 需要）— 豁免 status.json（证据回写）
    DIRTY=$(git status --porcelain 2>/dev/null | grep -v "status.json$" || true)
    if [ -n "$DIRTY" ]; then
        echo "  ⚠️ git 工作树不干净（非 status.json），跳过对抗审计执行（suite 数仍计入 — V37.9.140 #27 防计数抖动）"
        SUITES_SKIPPED_COUNTED=$((SUITES_SKIPPED_COUNTED + 1))
    else
        echo -n "  🎯 Category A 10 场景（已知血案回归） ... "
        CHAOS_OUTPUT=$(python3 ontology/tests/adversarial_chaos_audit.py --category a 2>&1)
        CHAOS_EXIT=$?
        CAT_A_PASS=$(echo "$CHAOS_OUTPUT" | grep -oE "真实防御率: [0-9]+/[0-9]+" | tail -1)
        if [ "$CHAOS_EXIT" -eq 0 ] && echo "$CHAOS_OUTPUT" | grep -q "PASS: 10"; then
            echo "✅ $CAT_A_PASS (10/10 全抓)"
            PASS=$((PASS + 1))
        else
            echo "❌ $CAT_A_PASS — audit 对已知血案回归防御退化"
            echo "$CHAOS_OUTPUT" | grep -E "FAIL|DIRTY|STALE" | head -5
            FAIL=$((FAIL + 1))
            FAILED_SUITES+=("adversarial Cat A regression")
        fi
    fi
else
    echo "⏭ adversarial_chaos_audit.py 不存在"
fi
echo ""

# ═══════════════════════════════════════════════════════════════
# 第四层：代码质量（非阻塞，仅报告）
# ═══════════════════════════════════════════════════════════════
echo "📋 第四层：代码质量（参考项）"

# 代码覆盖率
echo -n "  📊 代码覆盖率 ... "
if command -v coverage &>/dev/null || python3 -c "import coverage" 2>/dev/null; then
    COV_OUTPUT=$(python3 -m coverage run --source=. --omit="test_*,*/site-packages/*" -m pytest test_tool_proxy.py test_check_registry.py test_status_update.py test_adapter.py test_providers.py -q 2>&1 || \
                 python3 -m coverage run --source=proxy_filters,status_update,adapter,providers,audit_log --omit="test_*" -m unittest test_tool_proxy test_status_update test_adapter test_providers 2>&1)
    COV_REPORT=$(python3 -m coverage report --format=total 2>/dev/null || python3 -m coverage report 2>/dev/null | tail -1 | awk '{print $NF}')
    echo "📈 $COV_REPORT"
else
    echo "⚠️ coverage 未安装（pip3 install coverage）"
fi

# Bandit 安全扫描
echo -n "  🛡️  bandit 静态安全分析 ... "
# V37.9.325 血案：本地这段曾与 CI 双重漂移 —— (1) 只扫 5 个文件而 CI 扫 8 个
# （多 config_loader/slo_checker/incident_snapshot）→ 即使本地装了 bandit 也扫不到
# incident_snapshot.py (2) 有问题只记 ⚠️ 不计失败，而 CI 拿退出码当阻塞门
# → 本地「✅ 可以安全推送」而 PR 上 All checks have failed。现与 CI 同清单同口径
# （文件清单一致性由 test_v37_9_325_incident_evidence.py 的跨文件契约守卫钉死）。
BANDIT_TARGETS="proxy_filters.py adapter.py tool_proxy.py status_update.py audit_log.py config_loader.py slo_checker.py incident_snapshot.py"
if command -v bandit &>/dev/null; then
    BANDIT_OUT=$(bandit -r $BANDIT_TARGETS -q -ll 2>&1)
    BANDIT_RC=$?
    if [ "$BANDIT_RC" -eq 0 ]; then
        echo "✅ 无中高危漏洞"
        PASS=$((PASS + 1))
    else
        # 与 CI 同口径：bandit 非零退出 = 阻塞，不再降级成 ⚠️ 参考项
        echo "❌ 发现中高危问题（CI 会以此阻塞合并）"
        echo "$BANDIT_OUT" | head -20
        FAIL=$((FAIL + 1))
        FAILED_SUITES+=("bandit 静态安全分析")
    fi
else
    # 跑不动 ≠ 没问题（V37.9.320 AL-2）：明说 CI 拿它当阻塞门，别把本地绿读成 CI 绿
    echo "⚠️ bandit 未安装，本地未校验 — CI 会以它为阻塞门（pip3 install bandit）"
fi
echo ""

# ═══════════════════════════════════════════════════════════════
# 第一道门：非-徽章 suite 失败立即终止
# (README 徽章漂移检测移到证据回写之后跑 — 见下方"第 2.5 层"，V37.9.188 修 #13)
# ═══════════════════════════════════════════════════════════════
if [ "$FAIL" -gt 0 ]; then
    echo "══════════════════════════════════════════════════════"
    echo "  结果: $PASS 通过 / $FAIL 失败 / 共 $TOTAL_TESTS 个测试用例"
    echo "══════════════════════════════════════════════════════"
    echo ""
    echo "❌ 失败项:"
    for s in "${FAILED_SUITES[@]}"; do
        echo "  • $s"
    done
    echo ""
    echo "⛔ 回归测试未通过，禁止推送！"
    exit 1
fi

# ═══════════════════════════════════════════════════════════════
# 证据口径自动化：所有指标回写 status.json（单一数据源）
# V37.9.188 (#13): 回写在 README 徽章漂移检测之前 — 让徽章守卫读到本-run 权威值
# ═══════════════════════════════════════════════════════════════
REGRESSION_TS="$(date '+%Y-%m-%d %H:%M')"
if [ -f status_update.py ]; then
        echo ""
        echo "📊 证据回写 status.json ..."

        # 1) 测试数 + 回归结果
        python3 status_update.py --set quality.test_count "$TOTAL_TESTS" --by full_regression 2>/dev/null
        python3 status_update.py --set quality.last_regression "${REGRESSION_TS} pass" --by full_regression 2>/dev/null
        # V37.9.140 (#27) + V37.9.188 (#13): suites = PASS + 条件跳过计入 + 延迟计入(回写后跑的徽章检测)
        # 让 suite 清单数与执行条件/回写时序解耦, 保持确定值。
        SUITES_TOTAL=$((PASS + SUITES_SKIPPED_COUNTED + SUITES_DEFERRED_COUNTED))
        python3 status_update.py --set quality.test_suites "$SUITES_TOTAL" --by full_regression 2>/dev/null
        echo "   test_count=$TOTAL_TESTS, suites=$SUITES_TOTAL (含 ${SUITES_SKIPPED_COUNTED} 条件跳过 + ${SUITES_DEFERRED_COUNTED} 回写后徽章检测)"

        # 2) 安全评分（单次调用，解析三个字段）
        if [ -f security_score.py ]; then
            SEC_JSON=$(python3 security_score.py --json 2>/dev/null || echo "{}")
            SEC_SCORE=$(echo "$SEC_JSON" | python3 -c "import sys,json; print(json.load(sys.stdin).get('total',''))" 2>/dev/null || echo "")
            SEC_MAX=$(echo "$SEC_JSON" | python3 -c "import sys,json; print(json.load(sys.stdin).get('max',100))" 2>/dev/null || echo "100")
            SEC_PCT=$(echo "$SEC_JSON" | python3 -c "import sys,json; print(json.load(sys.stdin).get('percentage',''))" 2>/dev/null || echo "")
            if [ -n "$SEC_SCORE" ]; then
                # V37.9.268: 不再用环境敏感的实时 security 覆盖徽章源 quality.security_score
                # (gen_readme_badges:104 读它做 doc header 徽章)。根因: security_score 传输安全
                # 的 Git 协议子项跑 `git remote -v` — dev 沙箱 remote 是 http-proxy → 0 分,
                # 生产 SSH → 5 分 ⇒ dev 95 vs 生产 98 = 纯 dev 环境 artifact 非真实安全差异。
                # 每次 full_regression 用 dev 值覆盖徽章源会让 dev doc-drift 假失败
                # (V37.9.243/245 长期"偶发失败观察项"根因, V37.9.267 厘清)。
                # 修复: quality.security_score 作稳定发布态徽章源(生产真变时手动 --set),
                # 只记 health.security_score 作环境敏感诊断值(不驱动徽章)。
                python3 status_update.py --set health.security_score "${SEC_SCORE}/${SEC_MAX} (${SEC_PCT}%)" --by full_regression 2>/dev/null
                echo "   security_score=${SEC_SCORE}/${SEC_MAX} (${SEC_PCT}%) [记 health; 徽章源 quality 保持发布态]"
            fi
        fi

        # 3) 治理不变式
        # V37.9.125: 旧 depth 字符计数解析器静默失败 (撞 [SYSTEM_ALERT] stdout 污染 + 字符串内括号
        # 误判 depth + V37.3 起 --json 附带 combined object) → status.json governance 字段长期 stale.
        # 改鲁棒: 跳所有 log 前缀行 ([proxy]/[SYSTEM_ALERT]/[gate:...] 任意 [WORD]/[word:]) +
        # raw_decode 解析第一段 legacy 不变式数组 (正确处理字符串内括号, 忽略尾部 combined object).
        if [ -f ontology/governance_checker.py ]; then
            GOV_STATS=$(python3 ontology/governance_checker.py --json 2>/dev/null | python3 -c "
import sys, json, re
raw = sys.stdin.read()
lines = raw.splitlines(keepends=True)
start = next((i for i, ln in enumerate(lines)
              if ln.lstrip().startswith('[') and not re.match(r'\[[A-Za-z_]+[\]:]', ln.lstrip())), None)
if start is not None:
    data, _ = json.JSONDecoder().raw_decode(''.join(lines[start:]))
    total = len(data)
    passed = sum(1 for d in data if d['status'] == 'pass')
    checks = sum(d.get('total_checks', 0) for d in data)
    checks_passed = sum(d.get('passed_checks', 0) for d in data)
    print(f'{passed}/{total}/{checks_passed}/{checks}')
" 2>/dev/null || echo "")
            if [ -n "$GOV_STATS" ]; then
                GOV_INV_PASSED=$(echo "$GOV_STATS" | cut -d/ -f1)
                GOV_INV_TOTAL=$(echo "$GOV_STATS" | cut -d/ -f2)
                GOV_CHK_PASSED=$(echo "$GOV_STATS" | cut -d/ -f3)
                GOV_CHK_TOTAL=$(echo "$GOV_STATS" | cut -d/ -f4)
                python3 status_update.py --set quality.governance_invariants "${GOV_INV_PASSED}/${GOV_INV_TOTAL}" --by full_regression 2>/dev/null
                python3 status_update.py --set quality.governance_checks "${GOV_CHK_PASSED}/${GOV_CHK_TOTAL}" --by full_regression 2>/dev/null
                echo "   governance=${GOV_INV_PASSED}/${GOV_INV_TOTAL} invariants, ${GOV_CHK_PASSED}/${GOV_CHK_TOTAL} checks"
            fi
        fi

        # 4) 版本号
        if [ -f VERSION ]; then
            VERSION_STR=$(cat VERSION | tr -d '[:space:]')
            python3 status_update.py --set quality.version "$VERSION_STR" --by full_regression 2>/dev/null
            echo "   version=$VERSION_STR"
        fi

        echo "✅ 证据回写完成"
fi

# ═══════════════════════════════════════════════════════════════
# 第 2.5 层：README 徽章漂移检测（V37.9.188 修 #13 — 证据回写后跑）
# 验证 README/doc-header 徽章 == 本-run 刚回写的 test_count/suites/security。
# 旧序在回写前跑 → 只能验上次 run 的值 → 本 session 加测试漏 --write 的漂移
# 只在下次 run 才被抓（V37.9.180 漏 --write 合并进 main 的递归根因，V37.9.181 登记）。
# ═══════════════════════════════════════════════════════════════
echo ""
echo "📋 第 2.5 层：README 徽章漂移检测（证据回写后 — V37.9.188 修 #13 递归滞后）"
echo -n "  🏷️  README 徽章 + doc header 统计漂移 ... "
if python3 gen_readme_badges.py --check >/dev/null 2>&1; then
    echo "✅"
    PASS=$((PASS + 1))
else
    echo "❌"
    python3 gen_readme_badges.py --check 2>&1 | tail -3
    FAIL=$((FAIL + 1))
    FAILED_SUITES+=("README badge drift")
fi

# ═══════════════════════════════════════════════════════════════
# 最终汇总
# ═══════════════════════════════════════════════════════════════
echo ""
echo "══════════════════════════════════════════════════════"
echo "  结果: $PASS 通过 / $FAIL 失败 / 共 $TOTAL_TESTS 个测试用例"
echo "══════════════════════════════════════════════════════"

if [ "$FAIL" -gt 0 ]; then
    echo ""
    echo "❌ 失败项:"
    for s in "${FAILED_SUITES[@]}"; do
        echo "  • $s"
    done
    echo ""
    echo "⛔ README 徽章漂移 — 请跑 python3 gen_readme_badges.py --write 同步徽章后重试，禁止推送！"
    exit 1
fi

echo ""
echo "✅ 全量回归测试通过，可以安全推送"
exit 0
