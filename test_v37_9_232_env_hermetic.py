#!/usr/bin/env python3
"""V37.9.232 守卫 — 治理 runtime 所跑测试必须对生产 env hermetic。

血案背景（2026-07-03 07:00 Mac Mini 治理审计红灯，dev 完整复现）:
    V37.9.218/222 flip 后 Mac Mini 生产 env 有 FALLBACK_ORDER + PROVIDER=doubao_21。
    治理 runtime python_assert 以 subprocess 跑测试文件，子进程继承生产 env →
    两处测试被生产 env 污染:
    ① test_adapter._exec_build 的 mock env 用 `_os.environ.copy()` 起步 →
       FALLBACK_ORDER 泄漏进被测 _build_fallback_chain → 走 V37.9.218 分支调
       reg.get() → V37.9.129 时代的 MockReg 无 .get → AttributeError →
       INV-FALLBACK-EXCLUDE-001 每日 07:00 ❌（其声明"mock 路径 env-independent"为假）
    ② test_v37_9_77_enforcement.TestAdapterResolvePrimaryProvider.setUp 用
       `os.environ.setdefault("PROVIDER", "qwen")` → 生产 env 已有
       PROVIDER=doubao_21 时 setdefault 无效 → import adapter 得 doubao_21 →
       6 个断言 name=="qwen" 的测试全挂 → INV-ROUTER-001 ❌（dev 复现时浮出，
       Mac Mini 07:00 cron env key 集合不同暂未触发 = 潜伏）

    这是 MR-9「测试污染生产」的镜像形态: **生产 env 污染测试**。dev 无这些 env
    永远绿 → 假 hermetic 只在生产环境暴露（dev-production 接缝, 日落法 #34）。

本守卫 = 判别器固化: 用生产同款 env 注入真 subprocess 跑两套件，任何未来改动让
测试重新依赖进程 env 会在 dev CI 立即红灯，不再等 Mac Mini 07:00 审计。
"""

import os
import subprocess
import sys
import unittest

REPO = os.path.dirname(os.path.abspath(__file__))

# Mac Mini 生产同款 env（V37.9.218 FALLBACK_ORDER + V37.9.222 doubao_21 primary flip → V37.9.381 doubao_21_tokenhub;
# key 全用假值 — 测试永不真调任何 provider, 只让 available()/import 路径走生产形态）
# ⚠️ 维护契约: 生产 env 形态演进（新 provider key / 新路由开关进 .env_shared/plist）
# 时本 dict 必须同步 — 否则判别器对新 env 盲（V37.9.298 血案: V37.9.290 迁出
# DOUBAO_21_TOKENHUB_API_KEY + V37.9.271 ROUTER_ENFORCE=on 未入模型 → 2026-08-12 07:00
# INV-ROUTER-001 ❌ 才暴露, 本守卫全程绿 = 守卫自身的 stale-model 盲区）。
_PROD_LIKE_ENV = {
    # V37.9.381: 2026-11-09 生产 env 形态 — Ark key 被 Volcengine 停用后主力切 doubao_21_tokenhub,
    # ARK_21_API_KEY / ARK_21_ENDPOINT_ID / ARK_API_KEY / ARK_ENDPOINT_ID 从两 plist 删除
    # (switch_primary.py 实录), FALLBACK_ORDER 生产值不含 doubao_21
    # V37.9.394 (2026-12-22): 主力切到 deepseek_flash，doubao_21_tokenhub 排到 fallback 首位
    "FALLBACK_ORDER": "doubao_21_tokenhub,deepseek_full,deepseek,qwen",
    "PROVIDER": "deepseek_flash",
    "FALLBACK_PROVIDER": "deepseek_full",
    "DEEPSEEK_FULL_API_KEY": "test-fake-key",
    "DEEPSEEK_API_KEY": "test-fake-key",
    "REMOTE_API_KEY": "test-fake-key",
    # V37.9.298: 2026-08 生产 env 形态（V37.9.290 平台迁移 + V37.9.271/272 GLM 路由）
    "DOUBAO_21_TOKENHUB_API_KEY": "test-fake-key",
    "GLM5_API_KEY": "test-fake-key",
    # V37.9.345: doubao 槽位改名 (DOUBAO_API_KEY → DOUBAO_21_TOKENHUB_API_KEY)
    # + 第 13 个 provider kimi_k3 独立 env
    "KIMI_K3_API_KEY": "test-fake-key",
    # V37.9.393: 第 13 个 provider deepseek_flash 独立 env
    "DEEPSEEK_FLASH_API_KEY": "test-fake-key",
    "ROUTER_ENFORCE": "on",
}


def _run_with_prod_env(args):
    env = dict(os.environ)
    env.update(_PROD_LIKE_ENV)
    return subprocess.run(
        [sys.executable] + args,
        capture_output=True, text=True, timeout=120, cwd=REPO, env=env,
    )


class TestGovernanceTestsHermeticUnderProdEnv(unittest.TestCase):
    """两个治理 runtime 所跑套件在生产同款 env 注入下必须绿（判别器固化）。"""

    def test_inv_fallback_exclude_tests_pass_with_prod_env(self):
        """INV-FALLBACK-EXCLUDE-001 runtime 的 3 个测试 — 血案 ① 复现命令"""
        proc = _run_with_prod_env([
            "-m", "unittest",
            "test_adapter.TestHotReloadFunctional.test_v37_9_129_auto_chain_excludes_geo_blocked",
            "test_adapter.TestHotReloadFunctional.test_v37_9_129_no_exclude_keeps_provider",
            "test_adapter.TestHotReloadFunctional.test_v37_9_129_explicit_fallback_also_excluded",
        ])
        self.assertEqual(proc.returncode, 0,
                         f"生产 env 注入下 V37.9.129 测试必须绿（假 hermetic 回归）:\n"
                         f"{proc.stderr[-800:]}")

    def test_inv_router_suite_passes_with_prod_env(self):
        """INV-ROUTER-001 runtime 的 V37.9.77 全套件 — 血案 ② 复现命令
        (V37.9.298: _PROD_LIKE_ENV 补 DOUBAO_21_TOKENHUB_API_KEY 后本测试兼任 2026-08-12
        07:00 INV-ROUTER-001 ❌ 的回归判别器 — FAIL-OPEN 测试的 pop 若回退到
        只清旧名 ARK_API_KEY, 此处立即红灯)"""
        proc = _run_with_prod_env(["test_v37_9_77_enforcement.py"])
        self.assertEqual(proc.returncode, 0,
                         f"生产 env 注入下 V37.9.77 套件必须绿（PROVIDER 泄漏回归）:\n"
                         f"{proc.stderr[-800:]}")

    def test_fallback_order_suite_passes_with_prod_env(self):
        """V37.9.298: V37.9.218 FALLBACK_ORDER 套件在生产 env 注入下必须绿。
        同族缺口 ②: _chain(keys=子集) 曾 clear=False 合并真实 env → 生产真 key
        泄入让 test_unavailable_no_key_skipped 的 "无 key 跳过" 前提失效。"""
        proc = _run_with_prod_env(["test_v37_9_218_fallback_order.py"])
        self.assertEqual(proc.returncode, 0,
                         f"生产 env 注入下 V37.9.218 套件必须绿（provider key 泄漏回归）:\n"
                         f"{proc.stderr[-800:]}")

    def test_router_decide_suite_passes_with_prod_env(self):
        """V37.9.298: V37.9.76 router_decide 套件在生产 env 注入下必须绿。
        同族缺口 ③: ROUTER_ENFORCE=on (V37.9.271 生产配置) 泄入让
        test_decide_known_job_returns_chosen 的 mode=="shadow" 断言失效。"""
        proc = _run_with_prod_env(["test_v37_9_76_router.py"])
        self.assertEqual(proc.returncode, 0,
                         f"生产 env 注入下 V37.9.76 套件必须绿（ROUTER_ENFORCE 泄漏回归）:\n"
                         f"{proc.stderr[-800:]}")


class TestSourceGuards(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        with open(os.path.join(REPO, "test_adapter.py"), encoding="utf-8") as f:
            cls.adapter_tests = f.read()
        with open(os.path.join(REPO, "test_v37_9_77_enforcement.py"), encoding="utf-8") as f:
            cls.router_tests = f.read()

    def _exec_build_region(self):
        i = self.adapter_tests.index("def _exec_build(")
        return self.adapter_tests[i:i + 1800]

    def test_exec_build_starts_from_empty_env(self):
        """_exec_build mock env 必须空字典起步（不 copy 真实进程 env）。
        注: 断言精确代码形态（含赋值前缀）— docstring 引用退役模式 `_os.environ.copy()`
        作文档不误触（V37.9.178 教训: 守卫别被自己的注释咬）。"""
        region = self._exec_build_region()
        self.assertIn("env = {}", region)
        self.assertNotIn("env = _os.environ.copy()", region,
                         "回退到 env = _os.environ.copy() = 生产 env 重新泄漏进 mock")

    def test_router_setup_forces_baseline_env(self):
        """setUp 必须 patch.dict 强制 PROVIDER=qwen（setdefault 在生产 env 下无效）+ pop 路由类 env"""
        i = self.router_tests.index("class TestAdapterResolvePrimaryProvider")
        region = self.router_tests[i:i + 2900]
        self.assertIn('patch.dict(os.environ', region)
        self.assertIn('"PROVIDER": "qwen"', region)
        self.assertIn('"FALLBACK_ORDER"', region)
        # V37.9.298: doubao 两代 key env 必须在 setUp pop 名单
        # (2026-08-12 07:00 INV-ROUTER-001 ❌ 血案: 只 pop 旧名 ARK_API_KEY)
        self.assertIn('"DOUBAO_21_TOKENHUB_API_KEY"', region,
                      "setUp pop 名单必须含 DOUBAO_21_TOKENHUB_API_KEY (V37.9.290 迁移后 doubao 的 key env)")
        self.assertNotIn('os.environ.setdefault("PROVIDER"', region,
                         "回退到 setdefault = 生产 PROVIDER=doubao_21 重新泄漏")

    def test_v37_9_232_markers(self):
        self.assertIn("V37.9.232", self.adapter_tests)
        self.assertIn("V37.9.232", self.router_tests)


if __name__ == "__main__":
    unittest.main(verbosity=2)
