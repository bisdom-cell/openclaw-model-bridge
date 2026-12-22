import base64, getpass, json, os, plistlib, re, shutil, struct, sys, time, zlib
from urllib.request import Request, urlopen
from urllib.error import HTTPError

HOME = os.path.expanduser("~")
LA = os.path.join(HOME, "Library", "LaunchAgents")
ADAPTER = os.path.join(LA, "com.openclaw.adapter.plist")
PROXY = os.path.join(LA, "com.openclaw.proxy.plist")
ENVSH = os.path.join(HOME, ".env_shared")
KEY = "DEEPSEEK_FLASH_API_KEY"
NAME = "deepseek_flash"
MODEL = "deepseek-v4-1-flash-261214"
BASE = os.environ.get("FLASH_BASE", "https://ai-tokenhub.com/api/v1")
STAMP = time.strftime("%Y%m%d%H%M%S")


def load(p):
    with open(p, "rb") as f:
        return plistlib.load(f)


def save(p, d):
    shutil.copy2(p, p + ".bak." + STAMP)
    mode = os.stat(p).st_mode
    tmp = p + ".tmp." + str(os.getpid())
    with open(tmp, "wb") as f:
        plistlib.dump(d, f)
    os.chmod(tmp, mode)
    os.replace(tmp, p)


def env_of(d):
    return d.setdefault("EnvironmentVariables", {})


def envsh_set(k, v, only_if_present=False):
    if not os.path.isfile(ENVSH):
        return "SKIP(no file)"
    with open(ENVSH, encoding="utf-8") as f:
        lines = f.read().split("\n")
    pat = re.compile(r"^\s*(export\s+)?" + re.escape(k) + "=")
    hit = [i for i, l in enumerate(lines) if pat.match(l)]
    new = 'export %s="%s"' % (k, v)
    if hit:
        if lines[hit[-1]] == new:
            return "UNCHANGED"
        lines[hit[-1]] = new
    elif only_if_present:
        return "SKIP(not set there)"
    else:
        if lines and lines[-1] == "":
            lines.insert(len(lines) - 1, new)
        else:
            lines.append(new)
    shutil.copy2(ENVSH, ENVSH + ".bak." + STAMP)
    mode = os.stat(ENVSH).st_mode
    tmp = ENVSH + ".tmp." + str(os.getpid())
    with open(tmp, "w", encoding="utf-8") as f:
        f.write("\n".join(lines))
    os.chmod(tmp, mode)
    os.replace(tmp, ENVSH)
    return "UPDATED"


def cmd_key():
    k = getpass.getpass("paste key (hidden): ").strip()
    if not re.match(r"^sk-[0-9a-f]{32}$", k):
        print("ABORT: key 形状不对（应为 sk- 加 32 位十六进制），未写入任何文件")
        return 1
    for p in (ADAPTER,):
        if not os.path.isfile(p):
            print("SKIP(no file)", p)
            continue
        d = load(p)
        if env_of(d).get(KEY) == k:
            print("UNCHANGED", p)
            continue
        env_of(d)[KEY] = k
        save(p, d)
        print("UPDATED", p)
    print(envsh_set(KEY, k), ENVSH)
    print("key 末 6 位:", k[-6:])
    return 0


def call(key, body, timeout=180):
    req = Request(BASE + "/chat/completions", data=json.dumps(body).encode(), method="POST")
    req.add_header("Content-Type", "application/json")
    req.add_header("Authorization", "Bearer " + key)
    req.add_header("User-Agent", "curl/8.0")
    t = time.time()
    try:
        with urlopen(req, timeout=timeout) as r:
            raw = r.read()
            code = r.status
    except HTTPError as e:
        return {"ok": False, "code": e.code, "sec": time.time() - t, "err": e.read()[:300].decode("utf-8", "replace")}
    except Exception as e:
        return {"ok": False, "code": None, "sec": time.time() - t, "err": "%s: %s" % (type(e).__name__, e)}
    sec = time.time() - t
    try:
        j = json.loads(raw)
        ch = j["choices"][0]
        m = ch.get("message") or {}
    except Exception as e:
        return {"ok": False, "code": code, "sec": sec, "err": "bad body: " + raw[:200].decode("utf-8", "replace")}
    u = j.get("usage") or {}
    rt = ((u.get("completion_tokens_details") or {}).get("reasoning_tokens")) or 0
    rtext = m.get("reasoning") or m.get("reasoning_content") or ""
    return {"ok": True, "code": code, "sec": sec, "content": m.get("content") or "",
            "finish": ch.get("finish_reason"), "tool_calls": m.get("tool_calls") or [],
            "reasoning": bool(rt) or bool(rtext), "rt": rt, "model": j.get("model"),
            "ptok": u.get("prompt_tokens"), "ctok": u.get("completion_tokens")}


def red_png():
    w = h = 64
    row = b"\x00" + b"\xff\x00\x00" * w
    raw = zlib.compress(row * h)

    def chunk(t, d):
        return struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d) & 0xffffffff)
    png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0)) + chunk(b"IDAT", raw) + chunk(b"IEND", b"")
    return "data:image/png;base64," + base64.b64encode(png).decode()


def show(tag, r):
    if not r["ok"]:
        print("%s  FAILED code=%s %.1fs  %s" % (tag, r["code"], r["sec"], r["err"]))
        return
    print("%s  %s %.1fs finish=%s reasoning=%s(rt=%s) tok=%s/%s model=%s" % (
        tag, r["code"], r["sec"], r["finish"], "yes" if r["reasoning"] else "no", r["rt"], r["ptok"], r["ctok"], r["model"]))
    print("     content[:120]=%r" % r["content"][:120])
    if r["tool_calls"]:
        f = r["tool_calls"][0].get("function") or {}
        print("     tool_call=%s %s" % (f.get("name"), f.get("arguments")))


def cmd_probe():
    if not os.path.isfile(ADAPTER):
        print("ABORT: 找不到", ADAPTER)
        return 1
    key = env_of(load(ADAPTER)).get(KEY, "")
    if not key:
        print("ABORT: adapter plist 里没有", KEY, "—— 先跑 key 步骤")
        return 1
    print("key 末 6 位:", key[-6:], "| model:", MODEL, "| base:", BASE)
    q = [{"role": "user", "content": "计算 17 乘以 23，只回答数字。"}]
    long_q = [{"role": "user", "content": "下面是一段论文摘要，请用三句中文总结要点。\n\nWe study silent failures in a production LLM agent runtime over eight weeks. "
               "We find that most incidents are discovered by a human looking at the product, not by tests or health checks. "
               "We propose a taxonomy of five classes and a defense framework built around provenance, grounding and seam-level observation."}]
    a = call(key, {"model": MODEL, "messages": q, "max_tokens": 2000})
    show("A 文字(默认)      ", a)
    b = call(key, {"model": MODEL, "messages": q, "max_tokens": 2000, "thinking": {"type": "disabled"}})
    show("B 文字(关思考)    ", b)
    c = call(key, {"model": MODEL, "messages": long_q, "max_tokens": 2000})
    show("C 批量形态(默认)  ", c)
    d = call(key, {"model": MODEL, "messages": [{"role": "user", "content": "东京现在天气怎么样？"}], "max_tokens": 2000,
                   "tools": [{"type": "function", "function": {"name": "get_weather", "description": "查询城市天气",
                              "parameters": {"type": "object", "properties": {"city": {"type": "string"}}, "required": ["city"]}}}]})
    show("D 工具调用        ", d)
    e = call(key, {"model": MODEL, "max_tokens": 2000, "messages": [{"role": "user", "content": [
        {"type": "text", "text": "这张图是什么颜色？只回答颜色。"},
        {"type": "image_url", "image_url": {"url": red_png()}}]}]})
    show("E 看图            ", e)

    print("")
    print("==== 判定 ====")
    text_ok = a["ok"] and "391" in a["content"] and a["finish"] == "stop"
    batch_ok = c["ok"] and len(c["content"].strip()) >= 30 and c["finish"] == "stop"
    tool_ok = d["ok"] and d["finish"] == "tool_calls" and bool(d["tool_calls"])
    reasons = a["ok"] and c["ok"] and (a["reasoning"] or c["reasoning"])
    off_ok = b["ok"] and "391" in b["content"]
    vis_ok = e["ok"] and any(w in e["content"].lower() for w in ("红", "red"))
    slow = c["ok"] and c["sec"] > 60
    if not (a["ok"] and c["ok"] and d["ok"]):
        print("不可判: 有请求失败（见上面 FAILED 行），不要切换，把整段输出发给 Claude")
        return 2
    print("文字作答:     ", "通过" if text_ok else "未通过（内容不是预期答案）")
    print("批量形态作答: ", "通过" if batch_ok else "未通过（内容过短或未正常结束）")
    print("工具调用:     ", "通过" if tool_ok else "未通过")
    print("默认带思考:   ", "是" if reasons else "否")
    print("接受关思考:   ", ("是" if off_ok else "请求成功但答案不对") if b["ok"] else "否（code=%s）" % b["code"])
    print("能看图:       ", "是" if vis_ok else ("否（code=%s）" % e["code"] if not e["ok"] else "请求成功但没认出红色"))
    print("批量耗时:      %.1fs%s" % (c["sec"], "  偏慢" if slow else ""))
    print("")
    if text_ok and batch_ok and tool_ok and not reasons and not slow:
        print("结论: 可以切换（跑 switch 步骤）。带图请求" + ("主力自己能处理，但须先把输出发给 Claude 补上看图声明" if vis_ok else "会改道给 fallback 链里能看图的 provider"))
        return 0
    plug = os.path.join(HOME, "providers.d", "deepseek_flash_provider.py")
    declared_off = os.path.isfile(plug) and 'reasoning_off_body = {"thinking"' in open(plug, encoding="utf-8").read()
    if text_ok and batch_ok and tool_ok and reasons and off_ok and declared_off and not slow:
        print("结论: 可以切换（跑 switch 步骤）。模型默认带思考，运行目录里的插件已声明关思考，批量请求会带上它")
        return 0
    if text_ok and batch_ok and tool_ok and reasons:
        print("结论: 先不要切换。模型默认带思考，须先在插件里补上关思考声明，否则批量任务会变慢。把整段输出发给 Claude")
        return 3
    print("结论: 先不要切换，把整段输出发给 Claude")
    return 3


def cmd_switch():
    if not os.path.isfile(ADAPTER):
        print("ABORT: 找不到", ADAPTER)
        return 1
    d = load(ADAPTER)
    e = env_of(d)
    if not e.get(KEY):
        print("ABORT: adapter plist 里没有", KEY)
        return 1
    plugin = os.path.join(HOME, "providers.d", "deepseek_flash_provider.py")
    if not os.path.isfile(plugin):
        print("ABORT: 运行时目录里还没有", plugin, "—— 等 auto_deploy 同步（约 2 分钟）后再跑")
        return 1
    for k in ("MODEL_ID", "VL_MODEL_ID"):
        if e.get(k):
            print("ABORT: adapter plist 设置了 %s=%s，它会覆盖新主力的模型名，先处理这一项" % (k, e[k]))
            return 1
    old_p = e.get("PROVIDER", "qwen")
    old_order = [x.strip() for x in e.get("FALLBACK_ORDER", "").split(",") if x.strip()]
    order = []
    for n in ["doubao_21_tokenhub"] + old_order + ([old_p] if old_p != NAME else []):
        if n != NAME and n not in order:
            order.append(n)
    new_order = ",".join(order)
    print("PROVIDER:       %s -> %s" % (old_p, NAME))
    print("FALLBACK_ORDER: %s -> %s" % (",".join(old_order) or "(unset)", new_order))
    changed = 0
    for p in (ADAPTER, PROXY):
        if not os.path.isfile(p):
            print("SKIP(no file)", p)
            continue
        dd = load(p)
        ee = env_of(dd)
        want = {}
        if p == ADAPTER or "PROVIDER" in ee:
            want["PROVIDER"] = NAME
        if p == ADAPTER or "FALLBACK_ORDER" in ee:
            want["FALLBACK_ORDER"] = new_order
        if all(ee.get(k) == v for k, v in want.items()):
            print("UNCHANGED", p)
            continue
        ee.update(want)
        save(p, dd)
        changed += 1
        print("UPDATED", p)
    r1 = envsh_set("PROVIDER", NAME, only_if_present=True)
    r2 = envsh_set("FALLBACK_ORDER", new_order, only_if_present=True)
    print("%s / %s %s" % (r1, r2, ENVSH))
    print("改动 plist %d 个。下一步: bash ~/restart.sh" % changed)
    return 0


if __name__ == "__main__":
    sub = sys.argv[1] if len(sys.argv) > 1 else ""
    fn = {"key": cmd_key, "probe": cmd_probe, "switch": cmd_switch}.get(sub)
    if not fn:
        print("usage: flash_setup.py key|probe|switch")
        sys.exit(64)
    sys.exit(fn())
