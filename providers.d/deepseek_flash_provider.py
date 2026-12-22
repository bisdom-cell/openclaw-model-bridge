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
- verification_tier = declared, verified_* 全 False: 入库时这个模型一次都没被调用过
  (dev 出口到不了 ai-tokenhub)。Mac Mini 探针通过后逐项翻。
- 能力只声明 OpenAI /v1 基线 (text / tool_calling / streaming)。
- vision 不声明: DeepSeek V 系此前实测无视觉 (deepseek_full V37.9.205 image_url → 400),
  4.1 flash 是否不同未知。不声明时 adapter 的图片改道 (V37.9.393) 会把带图请求直接交给
  fallback 链里第一个能看图的 provider, 主力不会收到被剥掉图片的请求。
- reasoning / reasoning_off_body 不声明: 是否默认带思考、是否接受 `thinking:disabled`
  都未实测。若探针显示默认带思考, 批量请求会变慢 (V37.9.220), 须先补 reasoning_off_body
  再作主力 —— 同网关上 deepseek_full 接受该片段 (V37.9.222), 但那是另一个模型。
- json_mode 不声明: DeepSeek V4 Pro 家族 response_format 返回围栏非严格 JSON, flash 未测。
- context_window / max_output_tokens 为保守占位 (131072 / 8192), 待实测。
"""
from providers import BaseProvider, ModelInfo, ProviderCapabilities


class DeepSeekFlashProvider(BaseProvider):
    name = "deepseek_flash"
    display_name = "DeepSeek V4.1 Flash (ai-tokenhub)"
    base_url = "https://ai-tokenhub.com/api/v1"   # 公开域名, 非机密
    api_key_env = "DEEPSEEK_FLASH_API_KEY"
    auth_style = "bearer"
    reasoning_off_body = None   # 未实测, 见 docstring
    models = [
        ModelInfo(
            model_id="deepseek-v4-1-flash-261214",
            display_name="deepseek-v4-1-flash-261214 (V4.1 Flash)",
            modalities=["text"],
            context_window=131072,     # 保守占位, 待实测
            max_output_tokens=8192,    # 保守占位, 待实测
            is_default=True,
        ),
    ]
    capabilities = ProviderCapabilities(
        text=True,
        vision=False,          # 未实测不声明
        audio=False,
        video=False,
        tool_calling=True,     # OpenAI /v1 基线
        streaming=True,        # OpenAI /v1 基线
        json_mode=False,       # 未实测不声明
        reasoning=False,       # 未实测不声明
        context_window=131072,
        max_output_tokens=8192,
        verified_text=False,
        verified_vision=False,
        verified_tool_calling=False,
        verified_streaming=False,
        verified_fallback=False,
        verified_reasoning=False,
        verification_tier="declared",
    )
