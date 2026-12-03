#!/usr/bin/env bash
# run_finance_news.sh — 全球财经/政策新闻每日汇总
# 每天早上 07:30 HKT 由系统 crontab 触发（算力空闲窗口）
# 双通道抓取：12 个直连 RSS（NBER / Yahoo Finance / Guardian World 已退役）+ 10 个财经 X 账号 → LLM 分析 → 一份结构化简报推送
#
# 输出格式：
#   1. 原始新闻列表（出处/时间/价值/关键点评）
#   2. 国内 vs 海外对比总结
#   3. 一句话投资建议 + 风险提示
#
# crontab: 30 7 * * * bash -lc 'bash ~/.openclaw/jobs/finance_news/run_finance_news.sh >> ~/.openclaw/logs/jobs/finance_news.log 2>&1'
export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$PATH"
set -eo pipefail

# 防重叠执行
LOCK="/tmp/finance_news.lockdir"
mkdir "$LOCK" 2>/dev/null || { echo "[finance] Already running, skip"; exit 0; }
trap 'rmdir "$LOCK" 2>/dev/null' EXIT

JOB_DIR="${HOME}/.openclaw/jobs/finance_news"
CACHE="$JOB_DIR/cache"
# V37.8.5 暴露 JOB_DIR 给 heredoc Python（import finance_news_zombie）
export FINANCE_NEWS_JOBS_DIR="$JOB_DIR"
KB_SRC="${KB_BASE:-$HOME/.kb}/sources/finance_daily.md"
KB_WRITE_SCRIPT="${KB_WRITE_SCRIPT:-$HOME/kb_write.sh}"
PYTHON3=/usr/bin/python3

# V37.9.3: 统一使用系统默认 TZ（与下方 YESTERDAY/DAY_BEFORE 对齐，消除时区不一致漏洞）
TS="$(date '+%Y-%m-%d %H:%M:%S')"
DAY="$(date '+%Y-%m-%d')"
STATUS_FILE="$CACHE/last_run.json"

log() { echo "[$TS] finance: $1" >&2; }

mkdir -p "$CACHE/raw" "${KB_BASE:-$HOME/.kb}/sources"
test -f "$KB_SRC" || echo "# 全球财经/政策每日汇总" > "$KB_SRC"

# ── 加载 notify.sh ────────────────────────────────────────────────────
NOTIFY_LOADED=false

# V37.9.57: 公共反幻觉守卫 LEVEL_2_STANDARD (MR-8 single-source-of-truth)
# FAIL-OPEN: hallucination_guards 模块缺失 → 空字符串, 不阻塞 prompt 主流程
HG_GUARD_TEXT=$(python3 -c "
import sys, os
sys.path.insert(0, os.path.expanduser('~'))
sys.path.insert(0, '$(cd "$(dirname "$0")" && pwd)')
try:
    import hallucination_guards as hg
    print(hg.get_guard('LEVEL_2_STANDARD'))
except Exception:
    print('')
" 2>/dev/null)
export HG_GUARD_TEXT
for _np in "$HOME/openclaw-model-bridge/notify.sh" "$HOME/notify.sh"; do
    if [ -f "$_np" ]; then
        source "$_np"
        NOTIFY_LOADED=true
        break
    fi
done

# ── RSS 源配置（仅直连可达，不依赖 RSSHub）────────────────────────────
# 格式：name|feed_url|label|region
# region: intl=国际, cn=中国/亚太
RSS_FEEDS=(
    # ── 国际权威（Mac Mini 2026-04-13 验证）──
    "Fed Press|https://www.federalreserve.gov/feeds/press_all.xml|美联储官方声明|intl"
    # NBER 已退役 RSS feed（2026-07-10 Mac Mini 验证：/rss/new.xml 301→403，整站反爬，无公开 RSS 替代；NBER 迁至 email newsletter + RePEc 格式）— 剔除避免每日 403 WARN 噪声
    "FT|https://www.ft.com/rss/home|金融时报(摘要)|intl"
    "ECB|https://www.ecb.europa.eu/rss/press.xml|欧洲央行声明|intl"
    "BIS Speeches|https://www.bis.org/doclist/cbspeeches.rss|国际清算银行(央行演讲)|intl"
    # Yahoo Finance 已退役 RSS feed（2026-10-07 首见 404 → 2026-11-09 watchdog 仍报 404，持续 33 天；社区同期多项目报告 /news/rssindex、/rss/topstories、/news/rss 全部 404 无 drop-in 替代；per-ticker 源 feeds.finance.yahoo.com/rss/2.0/headline?s=^GSPC 可作候选，须 Mac Mini 验证可达后再加）— 剔除避免每日 404 WARN 噪声（V37.9.379，镜像 NBER V37.9.266）
    # V37.8.14 新增: 国际主流媒体(财经+政治)
    "BBC Business|https://feeds.bbci.co.uk/news/business/rss.xml|BBC商业新闻|intl"
    "BBC World|https://feeds.bbci.co.uk/news/world/rss.xml|BBC世界新闻(地缘政治)|intl"
    "CNBC|https://search.cnbc.com/rs/search/combinedcms/view.xml?partnerId=wrss01&id=100003114|CNBC财经|intl"
    # Guardian World 已退役（2026-12-01/02/03 连续三天 HTTP 403；12-03 Mac Mini 用浏览器 UA 直接请求 /world/rss 仍 403 = 对本机出口地址整体拒绝，非请求写法问题）— 剔除避免每日 403 WARN 噪声（V37.9.391，镜像 NBER V37.9.266 / Yahoo V37.9.379）；世界/地缘政治仍由 BBC World + Al Jazeera 覆盖
    # V37.8.14 新增: 地缘政治+智库分析(Mac Mini 2026-04-17 验证)
    "Al Jazeera|https://www.aljazeera.com/xml/rss/all.xml|半岛电视台(中东/全球政治)|intl"
    "Brookings|https://www.brookings.edu/feed/atom/|布鲁金斯学会(政策分析)|intl"
    "WorldBank|https://search.worldbank.org/api/v2/news?format=json&rows=10|世界银行新闻(API)|intl"
    # CFR rss.xml 返回 404（2026-04-17 Mac Mini 验证），暂不可用
    # ── 中国/亚太（Mac Mini 2026-04-13 验证）──
    "SCMP Economy|https://www.scmp.com/rss/5/feed|南华早报经济频道|cn"
    "36氪|https://36kr.com/feed|36氪科技财经|cn"
)

# ── 财经 X/Twitter 账号（Syndication API，无需认证）─────────────────────
# 格式：handle|显示名|标签|region
# 补充 RSS 无法覆盖的中国/亚太 + 国际权威声音
FINANCE_X_ACCOUNTS=(
    # ── 国际权威 ──
    # V37.8.4 已移除僵尸账号:
    #   Reuters         — 253天无更新
    #   WorldBank       — Syndication 返回 2KB stub
    #   BrookingsInst   — 585天无更新
    # V37.8.14 已移除僵尸账号(3天连续检测 2026-04-15/16/17 确认):
    #   ReutersBiz      — 100/100 超72h (stale)
    # V37.8.16 已移除僵尸账号(3天连续检测 2026-04-18/19/20 确认):
    #   ForeignPolicy   — 3 天连续 zombie 嫌疑 (4/18-19-20)
    #   Carnegie_Endow  — 3 天连续 zombie 嫌疑 (4/18-19-20)
    "IMFNews|IMF官方(X)|intl"
    "business|Bloomberg商业(X)|intl"
    "WSJ|华尔街日报(X)|intl"
    "TheEconomist|经济学人(X)|intl"
    # V37.8.14 新增: 地缘政治/外交(填补政治类信源空白)
    "StateDept|美国国务院(X)|intl"
    "EU_Commission|欧盟委员会(X)|intl"
    "UN|联合国(X)|intl"
    # ── 中国官媒 ──
    # V37.8.4 已移除僵尸账号:
    #   caixin          — 2227天无更新
    #   yicaichina      — 3364天无更新
    # V37.8.14 已移除僵尸账号(3天连续检测 2026-04-15/16/17 确认):
    #   XHNews          — 97/97 超72h (stale)
    #   CGTNOfficial    — 99/99 超72h (stale)
    #   globaltimesnews — 98/98 超72h (stale)
    # V37.8.16 已移除僵尸账号(3天连续检测 2026-04-18/19/20 确认):
    #   PDChina         — 3 天连续 zombie 嫌疑 (4/18-19-20)
    #   CNS1952         — 3 天连续 zombie 嫌疑 (4/18-19-20)
    "ChinaDaily|中国日报(X)|cn"
    # ── 港台/亚太 ──
    # V37.8.4 已移除僵尸账号:
    #   ChannelNewsAsia — 2955天无更新
    #   straits_times   — 420天无更新
    # V37.8.13 已移除僵尸账号:
    #   SCMPNews        — 3天连续 zombie 嫌疑(2026-04-14/15/16)
    # V37.8.16 已移除僵尸账号(3天连续检测 2026-04-18/19/20 确认):
    #   SingTaoDaily    — 3 天连续 zombie 嫌疑 (4/18-19-20)
    "NikkeiAsia|日经亚洲(X)|cn"
    "asahi|朝日新闻(X)|cn"
)

# 每日 job：按天去重，每天自动清空旧缓存
SEEN_FILE="$CACHE/seen_urls_${DAY}.txt"
: > "$SEEN_FILE"
ALL_NEW_FILE="$CACHE/all_new.jsonl"
> "$ALL_NEW_FILE"
# 清理前几天的 seen 文件
find "$CACHE" -name 'seen_urls_*.txt' -not -name "seen_urls_${DAY}.txt" -delete 2>/dev/null || true
find "$CACHE" -name 'seen_x_ids_*.txt' -not -name "seen_x_ids_${DAY}.txt" -delete 2>/dev/null || true

TOTAL_NEW=0
FETCH_ERRORS=0
INTL_COUNT=0
CN_COUNT=0

for feed_entry in "${RSS_FEEDS[@]}"; do
    IFS='|' read -r FEED_NAME FEED_URL FEED_LABEL FEED_REGION <<< "$feed_entry"
    FEED_FILE="$CACHE/feed_$(echo "$FEED_NAME" | tr ' /' '_').xml"

    # 抓取 RSS（3 次重试，指数退避）
    FETCH_OK=false
    for attempt in 1 2 3; do
        HTTP_CODE=$(curl -sSL --max-time 30 -w '%{http_code}' \
            -H "User-Agent: Mozilla/5.0 (Macintosh; Intel Mac OS X) AppleWebKit/537.36 Chrome/120.0.0.0" \
            -o "$FEED_FILE" \
            "$FEED_URL" 2>"$CACHE/curl_feed.err") || HTTP_CODE="000"

        if [ "$HTTP_CODE" = "200" ] && [ -s "$FEED_FILE" ]; then
            FETCH_OK=true
            break
        fi
        sleep "$((attempt * 3))"
    done

    if [ "$FETCH_OK" != "true" ]; then
        log "WARN: ${FEED_NAME} 抓取失败 (HTTP ${HTTP_CODE})，跳过"
        FETCH_ERRORS=$((FETCH_ERRORS + 1))
        continue
    fi

    # 解析 RSS/JSON → 提取近 24h 文章
    # V37.9.274 (SF1): 捕获 parse 退出码 — HTTP 200 但 XML 解析失败(反爬 HTML/非 XML)
    # 或异常须计入 FETCH_ERRORS, 否则全源 200-but-unparseable → status:ok 静默(守卫盲区)
    PARSE_RC=0
    $PYTHON3 - "$FEED_FILE" "$SEEN_FILE" "$FEED_NAME" "$FEED_LABEL" "$FEED_REGION" << 'PYEOF' >> "$ALL_NEW_FILE" || PARSE_RC=$?
import sys, json, re
import xml.etree.ElementTree as ET
from datetime import datetime, timedelta, timezone
from email.utils import parsedate_to_datetime

feed_file, seen_file, feed_name, feed_label, region = sys.argv[1:6]

with open(seen_file) as f:
    seen_urls = set(line.strip() for line in f if line.strip())

# 72h 窗口（覆盖周末）
cutoff = datetime.now(timezone.utc) - timedelta(hours=72)

def parse_date(s):
    """尝试解析多种日期格式"""
    if not s:
        return None
    try:
        return parsedate_to_datetime(s)
    except Exception:
        pass
    for fmt in ["%Y-%m-%dT%H:%M:%S%z", "%Y-%m-%dT%H:%M:%SZ", "%Y-%m-%d %H:%M:%S",
                "%Y-%m-%d", "%a, %d %b %Y %H:%M:%S %z"]:
        try:
            dt = datetime.strptime(s[:25], fmt)
            if dt.tzinfo is None:
                dt = dt.replace(tzinfo=timezone.utc)
            return dt
        except Exception:
            continue
    return None

articles = []

# 检测 JSON vs XML（读前几字节判断）
with open(feed_file, 'r', encoding='utf-8', errors='replace') as f:
    first_bytes = f.read(20).lstrip()
is_json = first_bytes.startswith('{') or first_bytes.startswith('[')

if is_json:
    try:
        with open(feed_file) as f:
            raw = f.read()
        data = json.loads(raw)
        # 兼容多种 JSON API 格式
        if "result" in data:
            items_list = data["result"].get("data", [])
        elif "documents" in data and isinstance(data["documents"], dict):
            items_list = list(data["documents"].values())
        elif isinstance(data, list):
            items_list = data
        else:
            items_list = []
        for item in items_list[:8]:
            raw_title = item.get("title", "")
            title = (raw_title.get("en", "") if isinstance(raw_title, dict) else str(raw_title)).strip()
            raw_url = item.get("url", item.get("link", ""))
            url = (raw_url.get("en", "") if isinstance(raw_url, dict) else str(raw_url)).strip()
            ctime = item.get("ctime", item.get("pub_date", item.get("pubDate", "")))
            intro = item.get("intro", item.get("summary", item.get("description", "")))[:300]
            if not title or url in seen_urls:
                continue
            articles.append({
                "title": title,
                "link": url,
                "description": intro,
                "pub_date": ctime,
                "feed_name": feed_name,
                "feed_label": feed_label,
                "region": region,
            })
    except Exception as e:
        print(f"[finance] {feed_name} JSON解析失败: {e}", file=sys.stderr)
        sys.exit(2)  # V37.9.274 (SF1): JSON feed 返回 HTML/畸形 → 计入 FETCH_ERRORS（非静默）
else:
    # 标准 RSS/Atom XML 解析
    try:
        tree = ET.parse(feed_file)
        root = tree.getroot()
    except ET.ParseError:
        try:
            with open(feed_file, 'r', encoding='utf-8', errors='replace') as f:
                content = f.read()
            root = ET.fromstring(content)
        except ET.ParseError:
            print(f"[finance] {feed_name} XML解析失败", file=sys.stderr)
            sys.exit(2)  # V37.9.274 (SF1): parse 失败信号回 shell → FETCH_ERRORS++（非静默 exit 0）

    # V37.9.274 (SF1): parse 成功但根元素非 RSS/Atom = 反爬 HTML 伪装成 feed（well-formed
    # 反爬 HTML 不触发 ParseError 却 0 个 item → 静默 status:ok）。检查根元素闭合此盲区。
    _root_tag = root.tag.split('}')[-1].lower()
    if _root_tag not in ('rss', 'feed', 'rdf', 'channel'):
        print(f"[finance] {feed_name} 根元素 <{_root_tag}> 非 RSS/Atom（反爬 HTML?）", file=sys.stderr)
        sys.exit(2)

    ns = {'atom': 'http://www.w3.org/2005/Atom',
          'content': 'http://purl.org/rss/1.0/modules/content/',
          'dc': 'http://purl.org/dc/elements/1.1/'}

    items = root.findall('.//item')
    if not items:
        items = root.findall('.//atom:entry', ns)

    for item in items[:15]:
        title_el = item.find('title')
        link_el = item.find('link')
        desc_el = item.find('description')
        date_el = item.find('pubDate')
        content_el = item.find('content:encoded', ns)

        # Atom fallback
        if link_el is None:
            link_el = item.find('atom:link', ns)
            if link_el is not None:
                link_el = type('o', (object,), {'text': link_el.get('href', '')})()
        if title_el is None:
            title_el = item.find('atom:title', ns)
        if date_el is None:
            date_el = item.find('atom:published', ns) or item.find('atom:updated', ns)

        title = (title_el.text or '').strip() if title_el is not None else ''
        link = (link_el.text or '').strip() if link_el is not None else ''
        description = ''
        if content_el is not None and content_el.text:
            description = re.sub(r'<[^>]+>', '', content_el.text)[:400]
        elif desc_el is not None and desc_el.text:
            description = re.sub(r'<[^>]+>', '', desc_el.text)[:400]
        pub_date = (date_el.text or '').strip() if date_el is not None else ''

        if not title or not link:
            continue
        if link in seen_urls:
            continue

        # 时间过滤（允许无日期的通过，避免漏掉）
        dt = parse_date(pub_date)
        if dt and dt < cutoff:
            continue

        articles.append({
            "title": title,
            "link": link,
            "description": re.sub(r'\s+', ' ', description).strip(),
            "pub_date": pub_date[:25],
            "feed_name": feed_name,
            "feed_label": feed_label,
            "region": region,
        })

# 每源最多 5 篇
for a in articles[:5]:
    print(json.dumps(a, ensure_ascii=False))
    with open(seen_file, 'a') as f:
        f.write(a["link"] + "\n")

count = min(len(articles), 5)
print(f"[finance] {feed_name}: {count} 篇", file=sys.stderr)
PYEOF
    # V37.9.274 (SF1): HTTP 200 但解析失败/异常(非零退出) → 计入 FETCH_ERRORS
    # (curl 成功但 parser 拿不到内容 = 反爬 HTML/非 XML), 否则全源 parse 失败静默 status:ok
    if [ "$PARSE_RC" != "0" ]; then
        log "WARN: ${FEED_NAME} HTTP 200 但解析失败/异常 (rc=${PARSE_RC}, 反爬或非 XML)，计入 fetch 失败"
        FETCH_ERRORS=$((FETCH_ERRORS + 1))
    fi

done

# ── 1.5 HTML 直解析源（非 RSS/非 API，直接解析首页 HTML）─────────────
# V37.8.14 新增：Caixin Global（之前误判为 paywall 不可用，实际首页 82 篇公开文章）
CAIXIN_HTML="$CACHE/raw/caixin_${DAY}.html"
CAIXIN_OK=false
for attempt in 1 2; do
    HTTP_CODE=$(curl -sSL --max-time 30 -w '%{http_code}' \
        -H "User-Agent: Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36" \
        -o "$CAIXIN_HTML" \
        "https://www.caixinglobal.com/" 2>/dev/null) || HTTP_CODE="000"
    if [ "$HTTP_CODE" = "200" ] && [ -s "$CAIXIN_HTML" ]; then
        CAIXIN_OK=true
        break
    fi
    sleep "$((attempt * 3))"
done

if [ "$CAIXIN_OK" = "true" ]; then
    $PYTHON3 - "$CAIXIN_HTML" "$SEEN_FILE" << 'CXEOF' >> "$ALL_NEW_FILE"
import sys, re, json
from datetime import datetime, timedelta, timezone

html_file, seen_file = sys.argv[1:3]
with open(html_file, "r", encoding="utf-8", errors="replace") as f:
    html = f.read()
with open(seen_file) as f:
    seen = set(l.strip() for l in f if l.strip())

cutoff = datetime.now(timezone.utc) - timedelta(hours=72)
articles = []
pattern = re.compile(
    r'<a[^>]*href="(https://www\.caixinglobal\.com/(\d{4})-(\d{2})-(\d{2})/[^"]+)"[^>]*>([^<]+)</a>'
)
added = set()
for m in pattern.finditer(html):
    url, y, mo, d, title = m.group(1), m.group(2), m.group(3), m.group(4), m.group(5).strip()
    if not title or len(title) < 15 or url in seen or url in added:
        continue
    if "?internalReferrer" in url or "?internalreferrer" in url:
        continue
    try:
        pub = datetime(int(y), int(mo), int(d), tzinfo=timezone.utc)
        if pub < cutoff:
            continue
    except:
        pass
    articles.append({"title": title, "link": url, "description": "",
                     "pub_date": f"{y}-{mo}-{d}",
                     "feed_name": "Caixin Global", "feed_label": "财新全球(英文)", "region": "cn"})
    added.add(url)

for a in articles[:8]:
    print(json.dumps(a, ensure_ascii=False))
    with open(seen_file, "a") as f:
        f.write(a["link"] + "\n")

print(f"[finance] Caixin Global: {min(len(articles), 8)} 篇", file=sys.stderr)
CXEOF
else
    log "WARN: Caixin Global 抓取失败 (HTTP ${HTTP_CODE})"
    FETCH_ERRORS=$((FETCH_ERRORS + 1))
fi

# ── 2. X/Twitter 财经账号抓取（Syndication API）───────────────────────
SEEN_X_FILE="$CACHE/seen_x_ids_${DAY}.txt"
: > "$SEEN_X_FILE"
# V37.8.4 新增：静默失败检测 — 抓到 HTML 但所有推文都超 72h 的账号 = 僵尸嫌疑
# V37.9.103: zombie_file 收 stub(embed-disabled,Syndication 永久拿不到) + dead(最新推文 ≥730天,真死/改名)
# = 真正可移除账号; frozen(有老推文但快照冻结,账号天天发推)写 DEGRADED_FILE(活账号勿移除,仅可观测不告警)
ZOMBIE_FILE="$CACHE/zombies_${DAY}.txt"
: > "$ZOMBIE_FILE"
DEGRADED_FILE="$CACHE/degraded_${DAY}.txt"
: > "$DEGRADED_FILE"
X_FETCH_OK=0
X_FETCH_FAIL=0

for x_entry in "${FINANCE_X_ACCOUNTS[@]}"; do
    IFS='|' read -r X_HANDLE X_LABEL X_REGION <<< "$x_entry"
    RAW_HTML="$CACHE/raw/${X_HANDLE}.html"

    # 抓取 Twitter Syndication API
    XFETCH_OK=false
    for attempt in 1 2; do
        HTTP_CODE=$(curl -sSL --max-time 20 -w '%{http_code}' \
            -H "User-Agent: Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36" \
            -o "$RAW_HTML" \
            "https://syndication.twitter.com/srv/timeline-profile/screen-name/${X_HANDLE}" \
            2>/dev/null) || HTTP_CODE="000"
        if [ "$HTTP_CODE" = "200" ] && [ -s "$RAW_HTML" ]; then
            XFETCH_OK=true
            break
        fi
        sleep "$((attempt * 3))"
    done

    if [ "$XFETCH_OK" != "true" ]; then
        X_FETCH_FAIL=$((X_FETCH_FAIL + 1))
        continue
    fi

    # 解析推文 → JSONL
    $PYTHON3 - "$RAW_HTML" "$SEEN_X_FILE" "$X_HANDLE" "$X_LABEL" "$X_REGION" "$ZOMBIE_FILE" "$DEGRADED_FILE" << 'XPYEOF' >> "$ALL_NEW_FILE"
import sys, json, re
from html import unescape
from datetime import datetime, timedelta, timezone

html_file, seen_file, handle, label, region, zombie_file, degraded_file = sys.argv[1:8]
# X 账号用 72h 窗口（覆盖周末，官媒周末发帖少）
CUTOFF = datetime.now(timezone.utc) - timedelta(hours=72)

with open(seen_file) as f:
    seen_ids = set(line.strip() for line in f if line.strip())

with open(html_file, encoding="utf-8", errors="replace") as f:
    html = f.read()

tweets = []
# 诊断计数
diag = {"total": 0, "rt_pure": 0, "short": 0, "seen": 0, "old": 0, "no_data": 0, "newest_age_days": None}
# V37.9.103: 追踪最新本人推文时间，classify_zombie 用它区分 frozen(冻结/低频,活账号) vs dead(真死)
newest_dt = None

next_data = re.search(
    r'<script\s+id="__NEXT_DATA__"\s+type="application/json">(.*?)</script>',
    html, re.DOTALL)
if next_data:
    try:
        data = json.loads(next_data.group(1))
        entries = (data.get("props", {})
                      .get("pageProps", {})
                      .get("timeline", {})
                      .get("entries", []))
        for entry in entries:
            if entry.get("type") != "tweet":
                continue
            td = entry.get("content", {}).get("tweet", {})
            if not td:
                continue
            text = td.get("full_text", td.get("text", ""))
            tweet_id = str(td.get("id_str", ""))
            created_at = td.get("created_at", "")
            diag["total"] += 1

            # V37.9.103: 在所有过滤之前解析时间追踪最新推文（覆盖 RT/过短/已见/超窗口全部推文，
            # 区分 frozen 冻结 vs dead 真死需要最新推文绝对年龄，不受下游过滤影响）
            try:
                _dt_track = datetime.strptime(created_at, "%a %b %d %H:%M:%S %z %Y")
                if newest_dt is None or _dt_track > newest_dt:
                    newest_dt = _dt_track
            except (ValueError, TypeError):
                pass

            # 跳过纯转推（保留带评论的引用推文）
            if text.startswith("RT @"):
                # 提取 RT 后的原文，如果整条都是 "RT @xxx: 原文" 且无额外内容则跳过
                diag["rt_pure"] += 1
                continue

            # 跳过过短推文（中文 10 字已有信息量）
            clean_for_len = re.sub(r'https?://\S+', '', text).strip()
            if len(clean_for_len) < 10:
                diag["short"] += 1
                continue

            if tweet_id in seen_ids:
                diag["seen"] += 1
                continue

            # 时间过滤
            try:
                dt = datetime.strptime(created_at, "%a %b %d %H:%M:%S %z %Y")
                if dt < CUTOFF:
                    diag["old"] += 1
                    continue
                pub_date = dt.strftime("%Y-%m-%d %H:%M")
            except (ValueError, TypeError):
                pub_date = ""

            # 清理文本
            clean_text = unescape(re.sub(r'https?://t\.co/\S+', '', text)).strip()
            link = f"https://x.com/{handle}/status/{tweet_id}" if tweet_id.isdigit() else ""

            tweets.append({
                "title": clean_text[:120],
                "link": link,
                "description": clean_text[:300],
                "pub_date": pub_date,
                "feed_name": f"X @{handle}",
                "feed_label": label,
                "region": region,
                "tweet_id": tweet_id,
            })
    except (json.JSONDecodeError, KeyError):
        pass
else:
    diag["no_data"] = 1

# V37.9.103: 计算最新推文年龄(天) → classify_zombie 区分 frozen(冻结/低频,勿移除) vs dead(真死,可移除)
if newest_dt is not None:
    diag["newest_age_days"] = (datetime.now(timezone.utc) - newest_dt).days

# 每账号最多 3 条
for t in tweets[:3]:
    print(json.dumps(t, ensure_ascii=False))
    with open(seen_file, 'a') as f:
        f.write(t.get("tweet_id", t["link"]) + "\n")

count = min(len(tweets), 3)
# V37.8.5 三层僵尸检测（闭合 V37.8.4 两个边缘盲区：CNS1952 99% + SingTaoDaily 0-tweet stub）
# 导入纯函数模块以获得可单测的 classify_zombie()；失败时硬退出（不提供 inline fallback，避免血案重演）
import os as _os, sys as _sys
_jobs_dir = _os.environ.get("FINANCE_NEWS_JOBS_DIR")
if _jobs_dir and _jobs_dir not in _sys.path:
    _sys.path.insert(0, _jobs_dir)
from finance_news_zombie import classify_zombie  # noqa: E402
is_zombie_suspect, zombie_tier = classify_zombie(diag, count)
if is_zombie_suspect:
    # V37.9.103: stub(embed-disabled,Syndication 永久拿不到) + dead(最新推文 ≥730天,真死/改名)
    # 进 zombie_file → 3天连续 → "建议移除"告警（真正可移除的账号）
    with open(zombie_file, 'a') as f:
        f.write(f"{handle}\n")
elif zombie_tier == "frozen":
    # V37.9.103: frozen(有老推文但快照冻结, 账号天天发推如 XHNews/CGTN)可能活着(V37.9.102 血案核心:
    # Syndication 把活账号快照冻在 6-10 月前), 绝不建议移除; 写 degraded_file 供 X 渠道退化可观测
    # (汇总日志, 不推 SYSTEM_ALERT — 用户已接受退化, 避免原则 #32 告警疲劳)
    with open(degraded_file, 'a') as f:
        f.write(f"{handle}|{zombie_tier}|{diag.get('newest_age_days')}\n")

# 始终打印诊断（含 0 条时的过滤原因）
if count > 0:
    print(f"[finance] X @{handle}: {count} 条", file=sys.stderr)
else:
    reasons = []
    if diag["no_data"]:
        reasons.append("无时间线数据")
    if diag["total"] == 0:
        reasons.append("API返回0推文")
    if diag["rt_pure"]:
        reasons.append(f"{diag['rt_pure']}条纯RT")
    if diag["short"]:
        reasons.append(f"{diag['short']}条过短")
    if diag["seen"]:
        reasons.append(f"{diag['seen']}条已见")
    if diag["old"]:
        reasons.append(f"{diag['old']}条超72h")
    reason_str = ", ".join(reasons) if reasons else "未知"
    # V37.9.103 tier 标记：stub(embed-disabled,可移除)/dead(真死,可移除)/frozen(冻结/低频,勿移除)
    if is_zombie_suspect:
        prefix = f"⚠️ 可移除[{zombie_tier}] "
    elif zombie_tier == "frozen":
        prefix = f"🧊 冻结[frozen] "
    else:
        prefix = ""
    _na = diag.get("newest_age_days")
    age_str = f"最新{_na}天前, " if _na is not None else ""
    print(f"[finance] X @{handle}: {prefix}0 条（原始{diag['total']}条, {age_str}过滤: {reason_str}）", file=sys.stderr)
XPYEOF

    X_FETCH_OK=$((X_FETCH_OK + 1))
done

if [ "$X_FETCH_OK" -gt 0 ] || [ "$X_FETCH_FAIL" -gt 0 ]; then
    log "X/Twitter: ${X_FETCH_OK} 账号成功, ${X_FETCH_FAIL} 失败"
fi
FETCH_ERRORS=$((FETCH_ERRORS + X_FETCH_FAIL))

# V37.9.103: X 渠道退化可观测（frozen 冻结账号汇总——有老推文但快照冻结的活账号）
# 不推 SYSTEM_ALERT — 用户已接受 X 渠道退化（V37.9.102 决策），仅日志记录避免原则 #32 告警疲劳
if [ -s "$DEGRADED_FILE" ]; then
    DEGRADED_COUNT=$(wc -l < "$DEGRADED_FILE" | tr -d ' ')
    DEGRADED_LIST=$(cut -d'|' -f1 "$DEGRADED_FILE" | tr '\n' ',' | sed 's/,$//')
    log "🧊 X 渠道退化: ${DEGRADED_COUNT}/${#FINANCE_X_ACCOUNTS[@]} 账号 frozen 零产出 (Syndication 快照冻结非账号死亡, 活账号勿移除): ${DEGRADED_LIST}"
fi

# V37.8.4 连续 3 天僵尸检测：本次 + 前两天都命中同一个 handle → 告警建议人工复核
# V37.9.3 加诊断 log：每个跳过分支必须 log 原因，消除"告警路径静默"observability 盲区
# V37.9.103: zombie_file 含 stub(embed-disabled) + dead(最新推文 ≥730天,真死/改名)=可移除账号，
# frozen(有老推文快照冻结的活账号)已分流到 DEGRADED_FILE 不进此告警 → 此告警仅对「可安全移除」触发（低噪声）
if [ -s "$ZOMBIE_FILE" ]; then
    TODAY_COUNT=$(wc -l < "$ZOMBIE_FILE" | tr -d ' ')
    log "X 可移除账号今日 ${TODAY_COUNT} 个（stub embed-disabled / dead ≥730天真死，详见 ${ZOMBIE_FILE}）"

    # 计算昨天、前天日期（macOS 和 Linux 语法不同，容错处理）
    YESTERDAY=$(date -v-1d +%Y-%m-%d 2>/dev/null || date -d 'yesterday' +%Y-%m-%d 2>/dev/null || echo "")
    DAY_BEFORE=$(date -v-2d +%Y-%m-%d 2>/dev/null || date -d '2 days ago' +%Y-%m-%d 2>/dev/null || echo "")
    Y_FILE="$CACHE/zombies_${YESTERDAY}.txt"
    DB_FILE="$CACHE/zombies_${DAY_BEFORE}.txt"
    log "3 天连续检测窗口: 今日=${DAY}(${TODAY_COUNT}) 昨=${YESTERDAY:-?} 前=${DAY_BEFORE:-?}"

    # V37.9.3 分条件诊断：每个分支必须 log，告警路径不得静默
    SKIP_REASON=""
    [ -z "$YESTERDAY" ]  && SKIP_REASON="date -v-1d/-d 都失败，昨日日期未解析"
    [ -z "$DAY_BEFORE" ] && SKIP_REASON="date -v-2d/-d 都失败，前日日期未解析"
    [ -n "$YESTERDAY" ]  && [ ! -f "$Y_FILE" ]  && SKIP_REASON="昨日 zombies 文件不存在: $Y_FILE"
    [ -n "$YESTERDAY" ]  && [ -f "$Y_FILE" ]  && [ ! -s "$Y_FILE" ]  && SKIP_REASON="昨日 zombies 文件为空: $Y_FILE (昨日无 zombie 命中，3 天链断)"
    [ -n "$DAY_BEFORE" ] && [ ! -f "$DB_FILE" ] && SKIP_REASON="前日 zombies 文件不存在: $DB_FILE"
    [ -n "$DAY_BEFORE" ] && [ -f "$DB_FILE" ] && [ ! -s "$DB_FILE" ] && SKIP_REASON="前日 zombies 文件为空: $DB_FILE (前日无 zombie 命中，3 天链断)"

    if [ -n "$YESTERDAY" ] && [ -n "$DAY_BEFORE" ] && [ -s "$Y_FILE" ] && [ -s "$DB_FILE" ]; then
        PERSISTENT=$(sort -u "$ZOMBIE_FILE" | comm -12 - <(sort -u "$Y_FILE") | comm -12 - <(sort -u "$DB_FILE") || true)
        if [ -n "$PERSISTENT" ]; then
            COUNT=$(echo "$PERSISTENT" | wc -l | tr -d ' ')
            log "⚠️ X 账号连续 3 天可移除（stub embed-disabled / dead ≥730天真死，${COUNT} 个）："
            ZOMBIE_LIST=""
            echo "$PERSISTENT" | while IFS= read -r h; do
                [ -z "$h" ] && continue
                log "  - @${h}"
            done
            ZOMBIE_LIST=$(echo "$PERSISTENT" | tr '\n' ',' | sed 's/,$//')
            # V37.8.14: 3 天连续检测必须推送告警（MR-4: 检测无通知 = silent failure）
            # V37.9.3: NOTIFY_LOADED=false 必须 log，不得静默吞告警（MR-14: 告警不得依赖失效主体自身）
            if [ "$NOTIFY_LOADED" = true ]; then
                log "推送 SYSTEM_ALERT 到 --topic alerts（${COUNT} 个可移除账号）"
                notify "[SYSTEM_ALERT] X 可移除账号连续 3 天检测命中 ${COUNT} 个（stub embed-disabled 空壳 / dead 最新推文 ≥730天真死改名）: ${ZOMBIE_LIST}。可安全移除（注：frozen 快照冻结的活账号 XHNews/CGTN 类已不在此列，V37.9.103 防错杀）。" --topic alerts || log "⚠️ notify 调用失败（exit=$?）"
            else
                log "⚠️ NOTIFY_LOADED=false，SYSTEM_ALERT 未推送：${COUNT} 个僵尸=${ZOMBIE_LIST}"
            fi
        else
            log "3 天交集为空：今日命中 ${TODAY_COUNT} 个，昨+前日未形成持续链"
        fi
    else
        log "3 天连续检测跳过：${SKIP_REASON:-条件不满足但未识别具体原因}"
    fi
fi

TOTAL_NEW="$(wc -l < "$ALL_NEW_FILE" | tr -d ' ')"
if [ "$TOTAL_NEW" -eq 0 ]; then
    # V37.9.227 (audit F): 全 RSS 源抓取失败 → fetch_failed 告警（非静默 ok）。
    # FETCH_ERRORS 含 RSS+X, ≥ RSS 源数即系统性抓取失败。
    if [ "$FETCH_ERRORS" -ge "${#RSS_FEEDS[@]}" ]; then
        log "ERROR: 系统性抓取失败（${FETCH_ERRORS} 源，≥${#RSS_FEEDS[@]} RSS）(fetch_failed)"
        printf '{"time":"%s","status":"fetch_failed","new":0,"errors":%d}\n' "$TS" "$FETCH_ERRORS" > "$STATUS_FILE"
        exit 1
    fi
    log "无新文章（${FETCH_ERRORS} 源抓取失败），跳过推送。"
    printf '{"time":"%s","status":"ok","new":0,"errors":%d}\n' "$TS" "$FETCH_ERRORS" > "$STATUS_FILE"
    exit 0
fi

# 统计国内/国际
INTL_COUNT=$($PYTHON3 -c "
import json
with open('$ALL_NEW_FILE') as f:
    print(sum(1 for l in f if json.loads(l).get('region')=='intl'))
")
CN_COUNT=$($PYTHON3 -c "
import json
with open('$ALL_NEW_FILE') as f:
    print(sum(1 for l in f if json.loads(l).get('region')=='cn'))
")
log "共 ${TOTAL_NEW} 篇新文章（国际 ${INTL_COUNT} / 国内 ${CN_COUNT}），${FETCH_ERRORS} 源失败"

# ── 构建 LLM 分析 prompt ──────────────────────────────────────────────
PROMPT_FILE="$CACHE/llm_prompt.txt"
$PYTHON3 - "$ALL_NEW_FILE" << 'PYEOF' > "$PROMPT_FILE"
import sys, json, re, os  # V37.9.58-hotfix2: os 用于 V37.9.57 LEVEL_2 注入 prompt += os.environ.get('HG_GUARD_TEXT')

articles = []
with open(sys.argv[1]) as f:
    for line in f:
        line = line.strip()
        if line:
            articles.append(json.loads(line))

intl = [a for a in articles if a.get("region") == "intl"]
cn = [a for a in articles if a.get("region") == "cn"]

def format_articles(arts, max_n=25):
    lines = []
    for i, a in enumerate(arts[:max_n], 1):
        desc = a.get("description", "")[:150]
        lines.append(f"{i}. [{a['feed_label']}] {a['title']}")
        if a.get("pub_date"):
            lines.append(f"   时间: {a['pub_date']}")
        if desc:
            lines.append(f"   摘要: {desc}")
        lines.append("")
    return "\n".join(lines)

prompt = f"""你是一位资深财经分析师。以下是过去24小时内来自全球权威信源的财经/政策新闻。
请严格基于以下提供的新闻内容，输出结构化分析报告。

⚠️ 严格约束：
- 只使用下方新闻中明确出现的信息，严禁虚构任何事件/政策/数据
- 每条新闻必须标注原始出处（如 [美联储]、[路透社]、[新华财经]）
- 如果某个领域无数据，直接标注"今日无相关信源"

═══ 第一部分：海外新闻（{len(intl)} 条）═══
{format_articles(intl)}

═══ 第二部分：国内/亚太新闻（{len(cn)} 条）═══
{format_articles(cn)}

═══ 请输出以下结构（总字数 800-1200 字）═══

## 📰 今日要闻（按价值排序，最多 8 条）

对每条新闻输出：
- **[来源] 中文标题**（发布时间）
  💡 价值：⭐~⭐⭐⭐⭐⭐ | 关键点评：一句话分析其影响

注意：英文标题必须翻译为中文，保留原始来源标注。

## 🌏 海外 vs 国内 对比总结

| 维度 | 海外动向 | 国内动向 |
|------|---------|---------|
| 货币政策 | ... | ... |
| 经济数据 | ... | ... |
| 产业趋势 | ... | ... |
| 风险信号 | ... | ... |

（无数据的维度写"今日无相关信源"，不要编造）

## 💰 一句话投资建议

（基于今日信息，≤50 字，必须有依据）

## ⚠️ 风险提示

（≤30 字，指出最大不确定性）
"""

# V37.9.57: append 反幻觉守卫 (MR-8 single-source-of-truth via env var)

prompt += os.environ.get('HG_GUARD_TEXT', '')

print(prompt)
PYEOF

# ── 调用 LLM ──────────────────────────────────────────────────────────
LLM_RAW="$CACHE/llm_raw_last.json"
$PYTHON3 -c "
import json
prompt = open('$CACHE/llm_prompt.txt').read()
with open('$CACHE/llm_payload.json', 'w') as f:
    json.dump({
        'model': 'default',
        'messages': [{'role': 'user', 'content': prompt}],
        'max_tokens': 3000,
        'temperature': 0.3
    }, f, ensure_ascii=False)
"

# V37.9.337: 失败原因可定性。此前 curl 退出码被 `|| true` 完全吞掉 + 解析失败
# 与内容过短合并成一句 "LLM 调用失败"，2026-09-01 07:30 的 llm_failed 因此
# 无法在运维面判断是超时 / 连接拒绝 / HTTP 错误 / 内容过短（只能上机手查）。
# 分类沿用兄弟 job 的 V37.9.36 三层（bad_json / http_error / no_choices），
# 额外补 curl 退出码——它是唯一能把「超时」与「空响应」区分开的信号。
LLM_MAX_TIME=180
LLM_MIN_CONTENT=200
LLM_OK=false
LAST_LLM_FAIL_REASON=""
for attempt in 1 2 3; do
    CURL_RC=0
    LLM_RESP=$(curl -s --max-time "$LLM_MAX_TIME" \
        -H "Content-Type: application/json" \
        -H "Authorization: Bearer $REMOTE_API_KEY" \
        -d "@$CACHE/llm_payload.json" \
        http://127.0.0.1:5001/v1/chat/completions 2>"$CACHE/llm.stderr") || CURL_RC=$?

    echo "$LLM_RESP" > "$LLM_RAW"

    if [ "$CURL_RC" -ne 0 ]; then
        case "$CURL_RC" in
            28) LAST_LLM_FAIL_REASON="curl_timeout_${LLM_MAX_TIME}s(rc=28)" ;;
            7)  LAST_LLM_FAIL_REASON="curl_connect_refused(rc=7)" ;;
            52) LAST_LLM_FAIL_REASON="curl_empty_reply(rc=52)" ;;
            *)  LAST_LLM_FAIL_REASON="curl_error(rc=${CURL_RC})" ;;
        esac
    else
        LLM_PARSE_ERR="$CACHE/llm_parse.err"
        : > "$LLM_PARSE_ERR"
        LLM_CONTENT=$($PYTHON3 -c "
import json, sys
raw = open('$LLM_RAW', encoding='utf-8', errors='replace').read()
if not raw.strip():
    print('empty_response', file=sys.stderr); sys.exit(0)
try:
    d = json.loads(raw)
except Exception as e:
    print(f'bad_json:{type(e).__name__}', file=sys.stderr); sys.exit(0)
if isinstance(d, dict) and 'error' in d:
    print('http_error:' + str(d['error'])[:200].replace(chr(10), ' '), file=sys.stderr); sys.exit(0)
try:
    c = d['choices'][0]['message']['content']
except (KeyError, IndexError, TypeError) as e:
    print(f'no_choices:{type(e).__name__}', file=sys.stderr); sys.exit(0)
if len(c) <= $LLM_MIN_CONTENT:
    print(f'short_content:{len(c)}<={$LLM_MIN_CONTENT}', file=sys.stderr); sys.exit(0)
print(c)
" 2>"$LLM_PARSE_ERR") || true
        LAST_LLM_FAIL_REASON="$(head -c 200 "$LLM_PARSE_ERR" 2>/dev/null | LC_ALL=C tr '\n' ' ')"
        if [ -z "$LAST_LLM_FAIL_REASON" ] && [ -n "${LLM_CONTENT:-}" ]; then
            LLM_OK=true
            break
        fi
    fi

    # V37.9.361: 失败证据独立留存。llm_raw_last.json 每次尝试、每次运行都被覆盖——
    # 2026-09-24 07:30 三次 short_content:13 的原始响应在次日成功运行后已被覆盖，
    # 原因分类知道「是什么类」却拿不到「那 13 个字符是什么」。本文件只在失败时写
    # （首次尝试新建、后续尝试追加），成功运行绝不触碰 → 保留最近一次失败运行的全部尝试。
    ATTEMPT="$attempt" FAIL_REASON="${LAST_LLM_FAIL_REASON:-unknown}" CURL_EXIT="$CURL_RC" \
    RAW_PATH="$LLM_RAW" EVIDENCE_PATH="$CACHE/llm_raw_failed.json" $PYTHON3 -c "
import json, os, time
env = os.environ
raw_path, out = env['RAW_PATH'], env['EVIDENCE_PATH']
raw = open(raw_path, encoding='utf-8', errors='replace').read() if os.path.exists(raw_path) else ''
rec = {'time': time.strftime('%Y-%m-%d %H:%M:%S'), 'attempt': int(env['ATTEMPT']),
       'reason': env['FAIL_REASON'], 'curl_rc': int(env['CURL_EXIT']), 'raw': raw[:20000]}
try:
    d = json.loads(raw)
    c = d['choices'][0]
    rec['finish_reason'] = c.get('finish_reason')
    rec['content'] = (c.get('message') or {}).get('content')
    rec['usage'] = d.get('usage')
    rec['model'] = d.get('model')
except Exception:
    pass
doc = {'attempts': []}
if rec['attempt'] > 1 and os.path.exists(out):
    try:
        doc = json.load(open(out, encoding='utf-8'))
    except Exception:
        doc = {'attempts': []}
doc['attempts'].append(rec)
tmp = out + '.tmp'
json.dump(doc, open(tmp, 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
os.replace(tmp, out)
" 2>/dev/null || log "WARN: LLM 失败证据写入失败（不影响本次运行）"

    log "WARN: LLM attempt ${attempt}/3 失败: ${LAST_LLM_FAIL_REASON:-unknown}"
    if [ "$attempt" -lt 3 ]; then sleep "$((attempt * 10))"; fi
done

if [ "$LLM_OK" != "true" ]; then
    log "ERROR: LLM 3次调用全部失败 (最后原因: ${LAST_LLM_FAIL_REASON:-unknown})，推送原始标题"
    # Fallback: 只推送标题列表
    LLM_CONTENT=$($PYTHON3 -c "
import json
arts = []
with open('$ALL_NEW_FILE') as f:
    for l in f:
        if l.strip(): arts.append(json.loads(l))
lines = ['⚠️ LLM分析失败，以下为原始标题：\n']
for a in arts[:15]:
    lines.append(f'• [{a[\"feed_label\"]}] {a[\"title\"]}')
print('\n'.join(lines))
")
fi

# ── 组装消息 + 推送 ──────────────────────────────────────────────────
MSG_HEADER="📊 每日财经简报 ${DAY}（国际 ${INTL_COUNT} + 国内 ${CN_COUNT} 条 | ${FETCH_ERRORS} 源不可用）"
FULL_MSG="${MSG_HEADER}

${LLM_CONTENT}"

# 截断 WhatsApp 长度限制
WA_MSG="${FULL_MSG:0:3800}"

# ── KB 归档 ──────────────────────────────────────────────────────────
# V37.9.362: 标记必须是写进文件的那一行 "## ${DAY}"。此前传裸 "$DAY" 且内容
# 不带日期标题 → 归档里从没有 "## YYYY-MM-DD" 段（只有 LLM 模板的 "## 📰 今日要闻"
# 等无日期标题）→ 按日期窗口读的晚间整理/周回顾/观察者永远找不到当日财经
# （晚间报「今日无更新」），且幂等标记永不命中（同日重跑整段重复）。
# helper 取运行时副本，与其余 16 个归档调用点同形。
KB_APPEND_SCRIPT="$HOME/kb_append_source.sh"
if [ -f "$KB_APPEND_SCRIPT" ]; then
    {
        echo ""
        echo "## ${DAY}"
        printf '%s\n' "$LLM_CONTENT"
    } | bash "$KB_APPEND_SCRIPT" "$KB_SRC" "## ${DAY}"
else
    # fallback: 直接 append
    printf '\n## %s\n\n%s\n' "$DAY" "$LLM_CONTENT" >> "$KB_SRC"
fi

# ── KB notes 写入 ────────────────────────────────────────────────────
# V37.9.363: kb_write.sh 只收位置参数 (内容 标签 类型)，从不读 stdin、不解析选项。
# 此前这里用 --title/--tags 选项 + 管道传正文 → 正文被丢弃，每天写入一条内容为
# "--title" 的垃圾笔记 + 一个 "topics/财经简报 <日期>.md" 垃圾文件。对齐兄弟 job 写法。
if [ -f "$KB_WRITE_SCRIPT" ]; then
    KB_NOTE="# 财经简报 ${DAY}

${LLM_CONTENT}"
    bash "$KB_WRITE_SCRIPT" "$KB_NOTE" "finance-news" "note" 2>/dev/null || true
fi

# ── 推送（WhatsApp + Discord）────────────────────────────────────────
if [ "$NOTIFY_LOADED" = "true" ]; then
    # V37.9.281 (对抗审计 JOB-F2): 裸 notify 失败在 set -eo pipefail 下杀脚本 →
    # 下方 status 写入被跳过 (stale status)。失败已入 notify 队列, WARN 后继续。
    notify "$WA_MSG" --topic daily || \
        log "WARN: 推送失败 (已入 notify 队列), 继续写 status"
else
    # fallback: 直接推送
    OPENCLAW="${OPENCLAW:-/opt/homebrew/bin/openclaw}"
    TO="${OPENCLAW_PHONE:-+85200000000}"
    "$OPENCLAW" message send --to "$TO" --content "$WA_MSG" --channel whatsapp 2>/dev/null || true
    if [ -n "${DISCORD_CH_DAILY:-}" ]; then
        "$OPENCLAW" message send --channel-id "$DISCORD_CH_DAILY" --content "$FULL_MSG" --channel discord 2>/dev/null || true
    fi
fi

# ── 状态记录 ──────────────────────────────────────────────────────────
# V37.9.227 (audit F): LLM 3 次全失败时 status 不得写 ok（原无条件 ok = 唯一非 fail-loud job）。
# 推了 ⚠️ 降级标题给用户但 LLM 分析实际失败 → llm_failed 让 watchdog 告警（兄弟 job 惯例）。
if [ "$LLM_OK" != "true" ]; then
    RUN_STATUS="llm_failed"
else
    RUN_STATUS="ok"
fi
# V37.9.337: llm_failed 时把定性原因写进 status，运维面无需上机查日志
printf '{"time":"%s","status":"%s","new":%d,"intl":%d,"cn":%d,"errors":%d,"llm_fail_reason":"%s"}\n' \
    "$TS" "$RUN_STATUS" "$TOTAL_NEW" "$INTL_COUNT" "$CN_COUNT" "$FETCH_ERRORS" \
    "$(printf '%s' "${LAST_LLM_FAIL_REASON:-}" | LC_ALL=C tr -d '"\\' | head -c 120)" > "$STATUS_FILE"

log "完成: ${TOTAL_NEW} 篇 → LLM 分析(${RUN_STATUS}) → 推送"
