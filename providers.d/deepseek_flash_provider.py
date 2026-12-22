"""V37.9.393 — DeepSeek V4.1 Flash Provider (ai-tokenhub 托管, 第 13 个 provider)

接入 `deepseek-v4-1-flash-261214` (via ai-tokenhub API hub)。2026-12-22 用户指令:
接入并设为第一优先级 (主力, Mac Mini `PROVIDER=deepseek_flash`)。

区别于同网关的另两个 DeepSeek 槽位:
- `deepseek_full`  = deepseek-v4-pro-ga-260813 (满血版 GA, DEEPSEEK_FULL_API_KEY)
- `deepseek`       = 自建端点 w4a8-mtp 量化版 (DEEPSEEK_API_KEY + DEEPSEEK_BASE_URL)
本 provider 是独立模型 + 独立 key + 独立 env, 三者互不共用。

设计契约:
- API key 只走 env `DEEPSEEK_FLASH_API_KEY`, 不入库 (公开仓库安全底线; 用户在对话里
  给出的明文 key 只进 Mac Mini 的 plist 与 .env_shared)。env 名里的厂商与型号和它服务的
  模型一致 (V37.9.345 厂商一致性守卫)。
- base_url = https://ai-tokenhub.com/api/v1 (公开域名, 与 deepseek_full / glm5_coding /
  doubao_21_tokenhub / kimi_k3 同网关)。
- dev 无 env → ProviderRegistry.available() 因缺 key 自动排除。

诚实语义 (原则 #23 — 只声明实测过的能力):
- V37.9.393 入库时 tier=declared、verified_* 全 False (模型尚未被调用过)。
- V37.9.394 Mac Mini 探针 2026-12-22 (本模型 @ ai-tokenhub, 五个请求全部 200, 响应 model
  回显本 model id): 逐项翻案 ——
  - text: "17 乘以 23" → content "391" + finish_reason=stop, 1.9s
  - 批量形态 (论文摘要三句总结, 无 tools): 完整中文总结 + stop, 3.9s, reasoning_tokens=271
  - tool_calling: finish_reason=tool_calls + get_weather{"city":"东京"}, 2.0s
  - vision: 64x64 纯红 PNG data URI 经 image_url → content「红色」+ stop, 2.1s
    → V37.9.393 的保守 False 翻案 (此前 DeepSeek V 系实测不能看图, 4.1 flash 能)
  - reasoning: 默认带思考 (四个默认请求 reasoning_tokens 14 / 271 / 19 / 25)
  - 关思考: `thinking:{type:disabled}` 被接受, reasoning_tokens=0, content 仍为 "391"
    → 声明 reasoning_off_body, 批量请求走 B1 注入 (V37.9.222)。
- 未测的保持不声明 / 不验证: streaming (verified False), json_mode (False), 生产 fallback 接管。
- 单样本的边界: 关思考只测了一道算术题。doubao_21_tokenhub 上关思考曾对短指令返回拒答文案
  (V37.9.382, 2/9), 本模型是否有同类现象未测; 生产产物里若出现拒答文案按该条的预案处理。
- context_window / max_output_tokens 仍为保守占位 (131072 / 8192), 待实测。
"""
from providers import BaseProvider, ModelInfo, ProviderCapabilities


class DeepSeekFlashProvider(BaseProvider):
    name = "deepseek_flash"
    display_name = "DeepSeek V4.1 Flash (ai-tokenhub)"
    base_url = "https://ai-tokenhub.com/api/v1"   # 公开域名, 非机密
    api_key_env = "DEEPSEEK_FLASH_API_KEY"
    auth_style = "bearer"
    reasoning_off_body = {"thinking": {"type": "disabled"}}   # V37.9.394 探针: 被接受, reasoning_tokens=0
    models = [
        ModelInfo(
            model_id="deepseek-v4-1-flash-261214",
            display_name="deepseek-v4-1-flash-261214 (V4.1 Flash)",
            modalities=["text", "vision"],
            context_window=131072,     # 保守占位, 待实测
            max_output_tokens=8192,    # 保守占位, 待实测
            is_default=True,
            is_vision=True,            # V37.9.394 探针实测能看图 (单模型多模态)
        ),
    ]
    capabilities = ProviderCapabilities(
        text=True,
        vision=True,           # V37.9.394 探针: 红色 PNG → 「红色」
        audio=False,
        video=False,
        tool_calling=True,     # OpenAI /v1 基线
        streaming=True,        # OpenAI /v1 基线
        json_mode=False,       # 未实测不声明
        reasoning=True,        # V37.9.394 探针: 默认带思考 (reasoning_tokens 14–271)
        context_window=131072,
        max_output_tokens=8192,
        verified_text=True,          # V37.9.394: content "391" + finish_reason=stop
        verified_vision=True,        # V37.9.394: 红色 PNG → 「红色」+ stop
        verified_tool_calling=True,  # V37.9.394: finish_reason=tool_calls + get_weather
        verified_streaming=False,
        verified_fallback=False,
        verified_reasoning=True,     # V37.9.394: reasoning_tokens > 0 (默认) / = 0 (关思考)
        verification_tier="feature_verified",
        tier_evidence="ai-tokenhub 探针 2026-12-22 (V37.9.394, model=deepseek-v4-1-flash-261214, 响应 model 回显一致): "
                      "text(content '391' + stop, 1.9s) / 批量形态(三句中文总结 + stop, 3.9s, reasoning_tokens=271) / "
                      "tool_calling(finish_reason=tool_calls + get_weather 东京) / vision(64x64 红色 PNG → 「红色」) / "
                      "reasoning(默认带思考; thinking:disabled 被接受且 reasoning_tokens=0)；streaming / json_mode / 生产 fallback 未测",
    )
