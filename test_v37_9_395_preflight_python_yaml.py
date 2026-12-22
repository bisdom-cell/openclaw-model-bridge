#!/usr/bin/env python3
"""V37.9.395 体检先报「python3 能否导入 yaml」。

2026-12-20 Homebrew 新链接的 python 3.15 排到系统 python 前面且没有 PyYAML，
auto_deploy 触发的体检只报「proxy_filters 单测失败」。本套件从 preflight_check.sh
真源码抽出该检查块，用假 python3 跑真 bash。
"""
import os
import re
import stat
import subprocess
import tempfile
import unittest

REPO = os.path.dirname(os.path.abspath(__file__))
SRC = open(os.path.join(REPO, "preflight_check.sh"), encoding="utf-8").read()


def _block():
    m = re.search(r'(PY3_EXE=\$\(command -v python3.*?\nfi\n)', SRC, re.S)
    assert m, "未在 preflight_check.sh 找到 python3/yaml 检查块"
    return m.group(1)


def _run(fake_python_body):
    with tempfile.TemporaryDirectory() as d:
        fake = os.path.join(d, "python3")
        with open(fake, "w") as f:
            f.write("#!/bin/bash\n" + fake_python_body + "\n")
        os.chmod(fake, os.stat(fake).st_mode | stat.S_IEXEC)
        script = (
            'pass() { echo "PASS: $1"; }\n'
            'fail() { echo "FAIL: $1"; }\n' + _block()
        )
        env = dict(os.environ, PATH=d + ":/usr/bin:/bin")
        r = subprocess.run(["bash", "-c", script], env=env,
                           capture_output=True, text=True, timeout=20)
        return r.stdout, fake


class TestPythonYamlCheck(unittest.TestCase):
    def test_missing_yaml_fails_and_names_interpreter(self):
        out, fake = _run('echo "ModuleNotFoundError: No module named yaml" >&2; exit 1')
        self.assertIn("FAIL:", out)
        self.assertIn(fake, out)
        self.assertIn("yaml", out)
        self.assertIn("brew unlink", out)

    def test_yaml_present_passes(self):
        out, fake = _run("exit 0")
        self.assertIn("PASS:", out)
        self.assertNotIn("FAIL:", out)
        self.assertIn(fake, out)

    def test_check_runs_before_unit_tests(self):
        self.assertLess(SRC.index('python3 -c "import yaml"'),
                        SRC.index("python3 test_tool_proxy.py"))

    def test_registered_in_full_regression(self):
        fr = open(os.path.join(REPO, "full_regression.sh"), encoding="utf-8").read()
        self.assertIn("test_v37_9_395_preflight_python_yaml.py", fr)


if __name__ == "__main__":
    unittest.main()
