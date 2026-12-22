"""V37.9.393 — DeepSeek V4.1 Flash 接入 (第 13 个 provider) + 主力不能看图时的图片改道.

背景: 2026-12-22 用户指令接入 deepseek-v4-1-flash-261214 @ ai-tokenhub 并设为第一优先级。
这个模型能不能看图未知 (DeepSeek V 系此前实测不能)。读 adapter 发现: 主力不能看图
(VL_MODEL_ID 为空) 时, 带图请求的图片在清洗阶段被剥掉, 主力只拿到文字照常作答 ——
用户发了图, 得到一份没看过图的回答, 没有任何报错。

本套件守两件事:
  1. deepseek_flash 作为独立 provider 的诚实语义 (declared / verified_* 全 False / 独立 env /
     无硬编码 key / 进部署清单)
  2. 图片改道: 主力不能看图且 fallback 链里有能看图的 provider 时, 带图请求保留图片、
     跳过主力、交给第一个能看图的 fallback, 且不碰主力断路器; 其余情形行为不变。
"""
import importlib
import json
import os
import re
import sys
import threading
import unittest
from urllib.request import Request, urlopen

REPO = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, REPO)
PLUGIN = os.path.join(REPO, "providers.d", "deepseek_flash_provider.py")


def _read(name):
    with open(os.path.join(REPO, name), encoding="utf-8") as f:
        return f.read()


class TestDeepSeekFlashPlugin(unittest.TestCase):
    def setUp(self):
        if "providers" in sys.modules:
            del sys.modules["providers"]
        self.providers = importlib.import_module("providers")
        self.reg = self.providers.get_registry()
        self.p = self.reg.get("deepseek_flash")

    def test_registered_and_contract_valid(self):
        self.assertIsNotNone(self.p)
        self.assertEqual(self.providers.ProviderContract.validate(self.p), [])

    def test_identity(self):
        self.assertEqual(self.p.model_id, "deepseek-v4-1-flash-261214")
        self.assertEqual(self.p.base_url, "https://ai-tokenhub.com/api/v1")
        self.assertEqual(self.p.api_key_env, "DEEPSEEK_FLASH_API_KEY")
        self.assertEqual(self.p.auth_style, "bearer")

    def test_env_is_not_shared_with_other_deepseek_slots(self):
        """三个 DeepSeek 槽位各用各的 env —— 共用会让一把 key 被发给它无权访问的模型。"""
        envs = {n: self.reg.get(n).api_key_env
                for n in ("deepseek", "deepseek_full", "deepseek_flash")}
        self.assertEqual(len(set(envs.values())), 3, envs)

    def test_feature_verified_after_probe_v394(self):
        """V37.9.394 Mac Mini 探针: 只翻实测过的四项, 证据锚定本模型名。"""
        caps = self.p.capabilities
        self.assertEqual(caps.verification_tier, "feature_verified")
        for f in ("verified_text", "verified_vision", "verified_tool_calling", "verified_reasoning"):
            self.assertTrue(getattr(caps, f), f)
        self.assertIn("deepseek-v4-1-flash-261214", caps.tier_evidence)
        self.assertIn("V37.9.394", caps.tier_evidence)
        self.assertEqual(self.reg.tier_consistency_violations(), [])

    def test_unprobed_items_stay_unverified_v394(self):
        """探针没测的不随手标绿: streaming / 生产 fallback / json_mode。"""
        caps = self.p.capabilities
        self.assertFalse(caps.verified_streaming)
        self.assertFalse(caps.verified_fallback)
        self.assertFalse(caps.json_mode)

    def test_probe_findings_declared_v394(self):
        """能看图 → 单模型多模态 (vl_model_id = 自身); 默认带思考 → 必须声明关思考片段,
        否则作主力时批量请求带思考跑 (V37.9.220)。"""
        caps = self.p.capabilities
        self.assertTrue(caps.vision)
        self.assertTrue(caps.reasoning)
        self.assertEqual(self.p.reasoning_off_body, {"thinking": {"type": "disabled"}})
        legacy = self.p.to_legacy_dict()
        self.assertEqual(legacy.get("vl_model_id"), "deepseek-v4-1-flash-261214")
        self.assertEqual(legacy.get("reasoning_off_body"), {"thinking": {"type": "disabled"}})

    def test_unavailable_without_key(self):
        saved = os.environ.pop("DEEPSEEK_FLASH_API_KEY", None)
        try:
            self.assertNotIn("deepseek_flash", [p.name for p in self.reg.available()])
        finally:
            if saved is not None:
                os.environ["DEEPSEEK_FLASH_API_KEY"] = saved

    def test_no_hardcoded_key_in_plugin(self):
        src = _read("providers.d/deepseek_flash_provider.py")
        self.assertIsNone(re.search(r"sk-[A-Za-z0-9]{15,}", src))
        self.assertIn('api_key_env = "DEEPSEEK_FLASH_API_KEY"', src)

    def test_in_deploy_file_map(self):
        self.assertIn(
            "providers.d/deepseek_flash_provider.py|$HOME/providers.d/deepseek_flash_provider.py",
            _read("auto_deploy.sh"))

    def test_registered_in_full_regression(self):
        self.assertIn("test_v37_9_393_deepseek_flash_vision_reroute.py",
                      _read("full_regression.sh"))


class _SpyCB:
    def __init__(self):
        self.calls = []
        self._open = False

    def is_open(self):
        self.calls.append("is_open")
        return self._open

    def record_success(self):
        self.calls.append("success")

    def record_failure(self):
        self.calls.append("failure")

    def state(self):
        return "open" if self._open else "closed"


_TEXT_FB = {"name": "fb_text", "base_url": "http://fb-text.invalid/v1",
            "model_id": "text-model", "auth_style": "bearer", "api_key": "k",
            "vl_model_id": "", "reasoning_off_body": None}
_VISION_FB = {"name": "fb_vision", "base_url": "http://fb-vision.invalid/v1",
              "model_id": "vision-text-model", "auth_style": "bearer", "api_key": "k",
              "vl_model_id": "vision-model", "reasoning_off_body": None}
_IMAGE_MSG = [{"role": "user", "content": [
    {"type": "text", "text": "what is in this picture"},
    {"type": "image_url", "image_url": {"url": "data:image/png;base64,AAAA"}}]}]
_TEXT_MSG = [{"role": "user", "content": "hi"}]


class TestVisionFallbackReadyPure(unittest.TestCase):
    def setUp(self):
        import adapter
        self.a = adapter
        self._saved = (adapter.VL_MODEL_ID, adapter.FALLBACK_CHAIN)

    def tearDown(self):
        self.a.VL_MODEL_ID, self.a.FALLBACK_CHAIN = self._saved

    def test_truth_table(self):
        a = self.a
        cases = [
            # (VL_MODEL_ID, chain, is_override, expected)
            ("", [_TEXT_FB, _VISION_FB], False, True),
            ("", [_TEXT_FB], False, False),
            ("", [], False, False),
            ("vl", [_TEXT_FB, _VISION_FB], False, False),
            ("", [_TEXT_FB, _VISION_FB], True, False),
        ]
        for vl, chain, ovr, want in cases:
            a.VL_MODEL_ID, a.FALLBACK_CHAIN = vl, chain
            self.assertIs(a._vision_fallback_ready(ovr), want, (vl, [c["name"] for c in chain], ovr))


class TestVisionRerouteEndToEnd(unittest.TestCase):
    """真 adapter 进程内起临时端口, 只替换出站传输层。"""

    @classmethod
    def setUpClass(cls):
        import adapter
        cls.a = adapter
        cls._saved = {k: getattr(adapter, k) for k in (
            "FALLBACK_CHAIN", "FAST_ROUTE", "_forward_request", "_circuit_breaker", "VL_MODEL_ID")}
        cls._saved_env = {k: os.environ.get(k) for k in ("ROUTER_ENFORCE", "GLM5_API_KEY")}
        os.environ["ROUTER_ENFORCE"] = "on"
        os.environ["GLM5_API_KEY"] = "test-override-key"
        adapter.FAST_ROUTE = None
        cls.srv = adapter.ThreadedServer(("127.0.0.1", 0), adapter.ProxyHandler)
        cls.port = cls.srv.server_address[1]
        threading.Thread(target=cls.srv.serve_forever, daemon=True).start()

    @classmethod
    def tearDownClass(cls):
        cls.srv.shutdown()
        cls.srv.server_close()
        for k, v in cls._saved.items():
            setattr(cls.a, k, v)
        for k, v in cls._saved_env.items():
            if v is None:
                os.environ.pop(k, None)
            else:
                os.environ[k] = v

    def setUp(self):
        self.cb = _SpyCB()
        self.a._circuit_breaker = self.cb
        self.a.VL_MODEL_ID = ""
        self.a.FALLBACK_CHAIN = [dict(_TEXT_FB), dict(_VISION_FB)]
        self.sent = []
        ok = json.dumps({"choices": [{"message": {"content": "ok"}}]}).encode()

        def fake(url, data, auth_headers, timeout=300):
            self.sent.append((url, json.loads(data)))
            if url in self.fail_urls or any(u in url for u in self.fail_urls):
                raise OSError("HTTP Error 500: boom")
            return 200, ok
        self.fail_urls = set()
        self.a._forward_request = fake

    def tearDown(self):
        self.a._forward_request = self._saved["_forward_request"]
        self.a._circuit_breaker = self._saved["_circuit_breaker"]
        self.a.VL_MODEL_ID = self._saved["VL_MODEL_ID"]
        self.a.FALLBACK_CHAIN = self._saved["FALLBACK_CHAIN"]

    def _post(self, messages, query="", tools=None):
        payload = {"model": self.a.REAL_MODEL_ID, "messages": messages}
        if tools:
            payload["tools"] = tools
        req = Request(f"http://127.0.0.1:{self.port}/v1/chat/completions{query}",
                      data=json.dumps(payload).encode(), method="POST")
        req.add_header("Content-Type", "application/json")
        try:
            with urlopen(req, timeout=15) as resp:
                return resp.status, dict(resp.headers), resp.read()
        except Exception as e:
            return getattr(e, "code", None), {}, b""

    @staticmethod
    def _has_image(body):
        return any(isinstance(m.get("content"), list)
                   and any(isinstance(p, dict) and p.get("type") == "image_url" for p in m["content"])
                   for m in body["messages"])

    def test_image_goes_to_vision_fallback_with_image_intact(self):
        """用户可见结果: 带图请求由能看图的模型作答, 图片内容原样到达。"""
        status, headers, _ = self._post(_IMAGE_MSG)
        self.assertEqual(status, 200)
        self.assertEqual(len(self.sent), 1, [u for u, _ in self.sent])
        url, body = self.sent[0]
        self.assertIn("fb-vision.invalid", url)
        self.assertEqual(body["model"], "vision-model")
        self.assertTrue(self._has_image(body))
        self.assertEqual(headers.get("X-Adapter-Fallback"), "fb_vision")

    def test_primary_never_receives_the_stripped_request(self):
        self._post(_IMAGE_MSG)
        self.assertFalse(any(self.a.TARGET_BASE in u for u, _ in self.sent))
        self.assertFalse(any("fb-text.invalid" in u for u, _ in self.sent))

    def test_breaker_not_written_by_reroute(self):
        """改道不是主力故障: 不记成功也不记失败。"""
        self._post(_IMAGE_MSG)
        self.assertNotIn("failure", self.cb.calls)
        self.assertNotIn("success", self.cb.calls)

    def test_text_request_still_goes_to_primary(self):
        self._post(_TEXT_MSG, tools=[{"type": "function", "function": {"name": "x", "parameters": {}}}])
        self.assertEqual(len(self.sent), 1)
        url, body = self.sent[0]
        self.assertIn(self.a.TARGET_BASE, url)
        self.assertEqual(body["model"], self.a.REAL_MODEL_ID)
        self.assertIn("success", self.cb.calls)

    def test_vision_fallback_failure_is_reported_not_papered_over(self):
        """能看图的 fallback 都失败 → 502, 不退回「剥掉图片让主力作答」。"""
        self.fail_urls = {"fb-vision.invalid"}
        status, _, _ = self._post(_IMAGE_MSG)
        self.assertEqual(status, 502)
        self.assertFalse(any(self.a.TARGET_BASE in u for u, _ in self.sent))

    def test_no_vision_fallback_keeps_previous_behaviour(self):
        """链里没有能看图的 provider: 行为与改动前相同 (主力收到纯文字)。"""
        self.a.FALLBACK_CHAIN = [dict(_TEXT_FB)]
        self._post(_IMAGE_MSG)
        url, body = self.sent[0]
        self.assertIn(self.a.TARGET_BASE, url)
        self.assertFalse(self._has_image(body))
        self.assertEqual(body["messages"][0]["content"], "what is in this picture")

    def test_vision_capable_primary_unchanged(self):
        self.a.VL_MODEL_ID = "primary-vl-model"
        self._post(_IMAGE_MSG)
        self.assertEqual(len(self.sent), 1)
        url, body = self.sent[0]
        self.assertIn(self.a.TARGET_BASE, url)
        self.assertEqual(body["model"], "primary-vl-model")
        self.assertTrue(self._has_image(body))

    def test_override_request_not_rerouted(self):
        """?provider= 是用户显式选择, 不改道。"""
        self._post(_IMAGE_MSG, query="?provider=glm5_coding")
        self.assertFalse(any("fb-vision.invalid" in u for u, _ in self.sent))

    def test_reroute_is_logged_under_its_own_name(self):
        src = _read("adapter.py")
        self.assertIn("VISION REROUTE:", src)
        self.assertRegex(src, r"if not cb_open and not vision_reroute:")


if __name__ == "__main__":
    unittest.main(verbosity=1)
