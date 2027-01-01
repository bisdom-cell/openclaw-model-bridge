# Provider Compatibility Matrix

> 数据真理源：`providers.py`（`python3 providers.py` 人读 / `--json` 机读 / `--capability-matrix` 能力矩阵直出 / `--tier-matrix` 验证档位直出）| 最后刷新：2026-09-09（v37.9.352）
> **13 Providers**（7 built-in + 6 plugins：DeepSeek V4.1 Flash @ ai-tokenhub（主力，V37.9.394）+ Doubao Seed 2.1 Pro @ ai-tokenhub（首位 fallback）+ DeepSeek×2 + GLM-5.3 coding + Kimi K3；方舟版 Doubao 2.1 V37.9.381 退役）。**漂移防护已接入（V37.9.143 → V37.9.146）**：本文档的三张机器表（"支持的 Provider" + "验证档位" + "能力矩阵"）由 `gen_compat_matrix.py --check` 在 full_regression doc-drift 层守卫，漂移时 CI 失败；`--fix` 一键重写。人工段落（Fallback 路径 / 添加新 Provider / 工具模式验证）不参与机器比对。

---

## 支持的 Provider

| Provider | Models | Modalities | Tool Calling | Streaming | Context | Verified |
|----------|--------|------------|-------------|-----------|---------|----------|
| Qwen (Remote GPU) | Qwen3-235B-A22B-Instruct-2507-W8A8, Qwen2.5-VL-72B-Instruct | text, vision | Yes | Yes | 262K | text, vision, tool_calling, streaming, fallback |
| OpenAI | gpt-4o | text, vision, audio | Yes | Yes | 128K | none |
| Google Gemini | gemini-2.5-flash | text, vision | Yes | Yes | 1048K | text, fallback |
| Anthropic Claude | claude-sonnet-4-6 | text, vision | Yes | Yes | 200K | none |
| Kimi (Moonshot AI) | kimi-k2.5 | text, vision | Yes | Yes | 262K | none |
| MiniMax | MiniMax-M2.7 | text, vision | Yes | Yes | 204K | none |
| GLM (Zhipu AI) | glm-5, glm-5v-turbo | text, vision | Yes | Yes | 202K | none |
| DeepSeek V4.1 Flash (ai-tokenhub) | deepseek-v4-1-flash-261214 | text, vision | Yes | Yes | 131K | text, vision, tool_calling, reasoning |
| DeepSeek-V4-Pro 满血版 (ai-tokenhub) | deepseek-v4-pro-ga-260813 | text | Yes | Yes | 1048K | text, reasoning |
| DeepSeek-V4-Pro | DeepSeek-V4-Pro | text | Yes | Yes | 65K | text, tool_calling, streaming |
| Doubao Seed 2.1 Pro (ai-tokenhub) | doubao-seed-2-1-pro-260628 | text, vision | Yes | Yes | 262K | text, vision, tool_calling, reasoning |
| GLM-5.3 Coding (ai-tokenhub) | glm-5-3-260814 | text | Yes | Yes | 131K | text, reasoning |
| Kimi K3 (ai-tokenhub) | kimi-k3-260716 | text | Yes | Yes | 262K | text, tool_calling, streaming, reasoning |

插件接入（6 个 `providers.d/` 插件，V37 Provider Plugin Interface）：`deepseek_flash_provider.py`（主力，V37.9.393/394）、`doubao_21_tokenhub_provider.py`（首位 fallback；方舟版 `doubao_seed_21_provider.py` 已于 V37.9.381 退役）、`deepseek_full_provider.py`、`deepseek_provider.py`、`glm5_coding_provider.py`、`kimi_k3_provider.py`。

## 验证档位

> **字段化已接入（V37.9.146，外部评审2 P2(a)）**：本表由 `providers.py` 的 `verification_tier` 字段直出（`--tier-matrix`），退役 V37.9.142 手写表 = 一物一形，`gen_compat_matrix.py --check` 守卫漂移。诚实标注 "支持" ≠ "生产验证"。
> 四档语义：**production_observed**（真实生产流量运行过）> **feature_verified**（分项 E2E 实测通过）> **smoke_tested**（最小 text 调用通过）> **declared**（能力仅来自文档/配置声明，未实测）。tier 声明与 `verified_*` 布尔由 `--check-tiers` 守卫可证一致（防"改了 verified_* 忘改 tier"漂移）。

| Provider | 档位 | 依据 |
|----------|------|------|
| Qwen (Remote GPU) | **production_observed** | V27 起承载全部生产流量至 2026-07（V37.9.222 primary flip 至 doubao_21 后转 fallback 兜底）；5 capability 实测 |
| OpenAI | **declared** | 能力声明完整 + 合约校验通过，0/N 生产验证（无 API key 配置） |
| Google Gemini | **production_observed**（已退役出 fallback 链） | 曾为生产 fallback 真 fire（V37.8.10 等）；V37.9.129 实证香港 geo-block 永久退役，config.yaml fallback.exclude_providers: [gemini] |
| Anthropic Claude | **declared** | 能力声明完整 + 合约校验通过，0/N 生产验证（无 API key 配置） |
| Kimi (Moonshot AI) | **declared** | 能力声明完整 + 合约校验通过，0/N 生产验证（无 API key 配置） |
| MiniMax | **declared** | 能力声明完整 + 合约校验通过，0/N 生产验证（无 API key 配置） |
| GLM (Zhipu AI) | **declared** | 能力声明完整 + 合约校验通过，0/N 生产验证（无 API key 配置） |
| DeepSeek V4.1 Flash (ai-tokenhub) | **feature_verified** | ai-tokenhub 探针 2026-12-22 (V37.9.394, model=deepseek-v4-1-flash-261214, 响应 model 回显一致): text(content '391' + stop, 1.9s) / 批量形态(三句中文总结 + stop, 3.9s, reasoning_tokens=271) / tool_calling(finish_reason=tool_calls + get_weather 东京) / vision(64x64 红色 PNG → 「红色」) / reasoning(默认带思考; thinking:disabled 被接受且 reasoning_tokens=0)；streaming / json_mode / 生产 fallback 未测 |
| DeepSeek-V4-Pro 满血版 (ai-tokenhub) | **feature_verified**（2026-09-02 槽位换 GA 模型 (V37.9.339) 后 E2E 半升档 (text+reasoning, V37.9.340)） | ai-tokenhub E2E 探针 2026-09-02 (V37.9.340, model=deepseek-v4-pro-ga-260813): text+reasoning 2/2 通过 (200 + finish_reason=stop + bat-ball 题 4 字符答案 + reasoning 字段填充, usage 113/145, 响应 model 回显 GA 名 = 路由正确)；tool_calling/streaming 未在 GA 模型探针保持 False; -huakun 时代史见 docstring |
| DeepSeek-V4-Pro | **feature_verified** | Mac Mini E2E 实测 2026-06-30: text/streaming/tool_calling/json_mode 4/4 通过 (content+finish_reason / SSE chunk+[DONE] / finish_reason=tool_calls+arguments / response_format=json_object 干净 JSON)；vision 实测不支持 (400 非多模态) / reasoning 无 R1 reasoning_content 通道 / 未真生产 fallback 接管。部署=w4a8-mtp 量化, 推理响应偶发乱码 token |
| Doubao Seed 2.1 Pro (ai-tokenhub) | **feature_verified**（2026-09-02 槽位更正 doubao-2.1 @ ai-tokenhub (V37.9.341) 后 E2E 升档 (V37.9.342 tool_calling+reasoning, V37.9.343 补 text, V37.9.382 补 vision)） | ai-tokenhub E2E 探针 2026-09-02 (V37.9.342, model=doubao-seed-2-1-pro-260628): tool_calling+reasoning 2/2 通过 (finish_reason=tool_calls + tool_calls 长度 1 + reasoning 字段填充, usage 466/94, 响应 model 回显本 model id = ai-tokenhub 路由正确)；V37.9.343 补跑不带 tools 的纯文本探针: content 4 字符 + finish_reason=stop + reasoning 字段, usage 76/247 → verified_text 达标 flip True (V37.9.342 那轮带 tools 故 content 为空, 够不着「有 content + finish_reason=stop」标准)；V37.9.382 (2026-11-09 主力切换当日) 看图探针: 64x64 纯红 PNG 以 data URI 经 image_url 发送 → content「红色」+ finish_reason=stop → verified_vision flip True；streaming/json_mode 本平台未测; Ark 侧 doubao_21 的 5/5 证据不跨平台迁移；V37.9.381 起为生产 primary (方舟版退役), 生产观察期未满不升 production_observed |
| GLM-5.3 Coding (ai-tokenhub) | **feature_verified**（2026-09-02 槽位换版本 GLM-5.3 (V37.9.339) 后 E2E 半升档 (text+reasoning, V37.9.340)） | ai-tokenhub E2E 探针 2026-09-02 (V37.9.340, model=glm-5-3-260814): text+reasoning 2/2 通过 (200 + finish_reason=stop + 250 字符 is_prime 代码 + reasoning 字段填充, usage 25/326, 响应 model 回显 5.3 名 = 路由正确)；tool_calling/streaming/json_mode 未在 5.3 探针保持 False; 5.2 时代史见 docstring |
| Kimi K3 (ai-tokenhub) | **feature_verified** | V37.9.346 Mac Mini E2E 3/3: text(stop + content '$0.05') / tool_calling(finish_reason=tool_calls + get_weather Tokyo) / streaming(478 SSE 行); reasoning 字段 + reasoning_tokens=190 证 reasoning 通道 (V37.9.345 保守 False 经实测翻案). V37.9.347 补齐: json_mode 实测支持 (纯 JSON 可解析) 翻案为 True / vision 实测 HTTP 400 InvalidParameter 坐实 False |

## 能力矩阵

| Provider | Text | Vision | Audio | Video | Tool Calling | Streaming | JSON Mode | Reasoning | Context Window |
|----------|------|--------|-------|-------|-------------|-----------|-----------|-----------|---------------|
| Qwen (Remote GPU) | Yes | Yes | — | — | Yes | Yes | — | — | 262K |
| OpenAI | Yes | Yes | Yes | — | Yes | Yes | Yes | — | 128K |
| Google Gemini | Yes | Yes | — | — | Yes | Yes | Yes | — | 1048K |
| Anthropic Claude | Yes | Yes | — | — | Yes | Yes | — | — | 200K |
| Kimi (Moonshot AI) | Yes | Yes | — | — | Yes | Yes | Yes | — | 262K |
| MiniMax | Yes | Yes | — | — | Yes | Yes | Yes | — | 204K |
| GLM (Zhipu AI) | Yes | Yes | — | — | Yes | Yes | Yes | — | 202K |
| DeepSeek V4.1 Flash (ai-tokenhub) | Yes | Yes | — | — | Yes | Yes | — | Yes | 131K |
| DeepSeek-V4-Pro 满血版 (ai-tokenhub) | Yes | — | — | — | Yes | Yes | — | Yes | 1048K |
| DeepSeek-V4-Pro | Yes | — | — | — | Yes | Yes | Yes | — | 65K |
| Doubao Seed 2.1 Pro (ai-tokenhub) | Yes | Yes | — | — | Yes | Yes | Yes | Yes | 262K |
| GLM-5.3 Coding (ai-tokenhub) | Yes | — | — | — | Yes | Yes | — | Yes | 131K |
| Kimi K3 (ai-tokenhub) | Yes | — | — | — | Yes | Yes | Yes | Yes | 262K |

> Reasoning 维度 V37.9.53 新增（doubao seed reasoning model 实证驱动）。cap_score（V37.9.381 方舟版 doubao_21 的 16 退出后；V37.9.382 `doubao_21_tokenhub` 本平台看图实测 flip verified_vision 12→14）: Qwen3 14 / `doubao_21_tokenhub` 14 / Kimi K3 13。生产主力由 `PROVIDER` env 决定不看 cap_score；cap_score 只影响无 `FALLBACK_ORDER` 时的自动排序与 router 选择（text+prefer reasoning 现选 `doubao_21_tokenhub` 14+10，与生产主力一致；无 prefer 时与 qwen 并列，稳定排序取先注册的 qwen）。

## Fallback 降级路径（V37.9.394 现状）

```
DeepSeek V4.1 Flash @ ai-tokenhub (Primary = PROVIDER env `deepseek_flash`, 300s timeout)
    ↓ 失败 / 超时 / 电路断路 (连续 5 次失败 open, 300s 后 half-open)
Doubao Seed 2.1 Pro @ ai-tokenhub → DeepSeek-V4-Pro 满血 GA → DeepSeek 量化 → Qwen3-235B
    (FALLBACK_ORDER env 显式有序链, V37.9.218; 逐级降, image 请求自动跳过纯文本 provider)
    ↓ 全链失败
502 Error (完整 upstream 错误链一起返回, V37.8.10 compose_backend_error_str)
```

- **Gemini 不在链中**：V37.9.129 实证香港 geo-block 后经 `fallback.exclude_providers` 永久排除（key 保留, 地理不可达）。`available`（有 key）≠ `working`（地理可达）。
- 电路断路器参数中心化于 `config.yaml`：`circuit_breaker_threshold: 5` / `circuit_breaker_reset_seconds: 300`。
- fallback 链权威 = `FALLBACK_ORDER` env（显式有序，V37.9.218；primary 自动排除 + 无 key/geo-block 跳过）；`build_fallback_chain()` cap_score 自动推导仅作 env 未设时的兜底。

## 添加新 Provider

**首选：插件方式（V37 Provider Plugin Interface，零核心代码改动）** — 在 `providers.d/` 放 YAML 或 Python 文件即自动发现，详见 `docs/provider_plugin_guide.md`（60 秒接入）。真实样例：`providers.d/kimi_k3_provider.py`（V37.9.345 最新接入）与 `providers.d/deepseek_full_provider.py`（均经此路径接入）。

```yaml
# providers.d/my_provider.yaml
name: my_provider
display_name: My Custom Provider
base_url: https://api.example.com/v1
api_key_env: MY_API_KEY
auth_style: bearer
models:
  - model_id: my-model-v1
    modalities: [text]
    context_window: 32768
    is_default: true
capabilities:
  text: true
  tool_calling: true
  streaming: true
```

也可继承 `BaseProvider` 写 Python 插件（需要动态逻辑时，如 Doubao 从 env 读 endpoint ID）。注册后：

```bash
python3 providers.py --validate
export MY_API_KEY=...
bash restart.sh
```

## 工具模式验证

| 模式 | Qwen | doubao_21_tokenhub (主力 @ ai-tokenhub) | DeepSeek 满血 | DeepSeek 量化 | GLM-5.3 coding | Kimi K3 | Gemini | 其余 built-in |
|------|------|-----------|--------------|--------------|----------------|---------|--------|--------------|
| 单工具调用 | :white_check_mark: | :white_check_mark: (V37.9.342) | :white_check_mark: (V37.9.205) | :white_check_mark: (V37.9.202) | :white_check_mark: (V37.9.258) | :white_check_mark: (V37.9.346) | ~~退役~~ | — |
| 多工具并行 | :white_check_mark: | — | — | — | — | — | — | — |
| 自定义工具拦截 | :white_check_mark: | 生产 primary（V37.9.381 起，同模型方舟版 V37.9.222–381 生产验证） | — | — | — | — | — | — |
| Schema 简化 | :white_check_mark: | 生产 primary（同上） | — | — | — | — | — | — |
| 参数修复/别名映射 | :white_check_mark: | 生产 primary（同上） | — | — | — | — | — | — |

---

*此文档由 `providers.py` 的能力声明驱动，`python3 providers.py --json` 可获取机器可读版本。三张机器表（支持的 Provider / 验证档位 / 能力矩阵）由 `gen_compat_matrix.py --check` 守卫；人工段落（Fallback 路径 / 工具模式验证）的事实锚点：`FALLBACK_ORDER`/`PROVIDER` env（V37.9.218/222/381）+ 各 provider E2E changelog（V37.9.202/205/258/342/346）。*
