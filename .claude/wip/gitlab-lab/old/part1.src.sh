#!/usr/bin/env bash
# =====================================================================
#  Fido-Biznes Academy · GitLab CI/CD · 1-qism — nazariya va .gitlab-ci.yml (C)
#  Foydalanish / Usage:
#    ./gitlab-part1-lab.sh --setup C          muhitni tayyorlash (~/gitlab-lab/ci)
#    ./gitlab-part1-lab.sh --list             topshiriqlar
#    ./gitlab-part1-lab.sh --task C3          topshiriq matni
#    ./gitlab-part1-lab.sh --hint C3          maslahat
#    ./gitlab-part1-lab.sh --check [C3|C|all]
#    ./gitlab-part1-lab.sh --plan FILE EVENT  pipeline ni simulyatsiya qilish (mr|push:BRANCH|tag:TAG|schedule)
#    ./gitlab-part1-lab.sh --clean            1-qism fayllarini oʻchirish
#    ./gitlab-part1-lab.sh --kirill ...       kirill yozuvida
#  GitLab server kerak emas: tekshiruv .gitlab-ci.yml ni GitLab qoidalari boʻyicha oʻqiydi va
#  turli hodisalar (MR, push, tag, schedule) uchun qaysi job lar ishlashini hisoblaydi.
# =====================================================================
# shellcheck disable=SC2088,SC2016  # "~" in messages is text; $VARS in single quotes are GitLab syntax
set -uo pipefail

LAB_VERSION="1.0 (2026-11-05)"
LAB_ID="fba-gitlab1"
STATE_DIR="$HOME/.fba-lab"
SC="${FBA_YOZUV:-latn}"
ME="$(id -un)"
PROG="./$(basename "$0")"

# ---------------------------------------------------------------- output
if [[ -t 1 ]]; then
  C_OK=$'\e[32m'; C_BAD=$'\e[31m'; C_WARN=$'\e[33m'; C_DIM=$'\e[2m'; C_B=$'\e[1m'; C_ACC=$'\e[38;5;208m'; C_0=$'\e[0m'
else
  C_OK=""; C_BAD=""; C_WARN=""; C_DIM=""; C_B=""; C_ACC=""; C_0=""
fi

t() { if [[ "$SC" == "cyrl" ]]; then printf '%s' "$2"; else printf '%s' "$1"; fi; }
say()  { printf '%s\n' "$*"; }
head1() { printf '\n%s%s%s\n' "$C_B$C_ACC" "$*" "$C_0"; }
ok()   { printf '  %s✓%s %s\n' "$C_OK" "$C_0" "$*"; }
bad()  { printf '  %s✗%s %s\n' "$C_BAD" "$C_0" "$*"; }
warn() { printf '  %s!%s %s\n' "$C_WARN" "$C_0" "$*"; }

REASONS=()
why() { REASONS+=("$1"); }
CHK_NOTE=""
note() { CHK_NOTE="$1"; }
trim() { local s="$1"; s="${s#"${s%%[![:space:]]*}"}"; s="${s%"${s##*[![:space:]]}"}"; printf '%s' "$s"; }

# ================================================================ TASKS
TASKS=(C1 C2 C3 C4 C5 C6 C7 C8 C9 C10)

task_text() {
  case "$1" in
    C1) t $'Pipeline anatomiyasi\n`~/gitlab-lab/ci/c1/.gitlab-ci.yml` ni oʻqing. Unda nechta stage va nechta job bor? Javob: `~/gitlab-lab/javoblar1.txt` → `C1: <stage lar> <job lar>` (masalan `C1: 4 9`).' $'Pipeline анатомияси\n`~/gitlab-lab/ci/c1/.gitlab-ci.yml` ни ўқинг. Унда нечта stage ва нечта job бор? Жавоб: `~/gitlab-lab/javoblar1.txt` → `C1: <stage lar> <job lar>` (масалан `C1: 4 9`).' ;;
    C2) t $'DORA metrikalari\n`~/gitlab-lab/ci/c2/deploys.csv` — 4 haftalik deploy jurnali. Toʻrtta DORA metrikasini hisoblang va `c2/dora.txt` ga yozing: haftasiga deploy lar soni, lead time (soat, mediana), change failure rate (%), MTTR (daqiqa, mediana).' $'DORA метрикалари\n`~/gitlab-lab/ci/c2/deploys.csv` — 4 ҳафталик deploy журнали. Тўртта DORA метрикасини ҳисобланг ва `c2/dora.txt` га ёзинг: ҳафтасига deploy лар сони, lead time (соат, медиана), change failure rate (%), MTTR (дақиқа, медиана).' ;;
    C3) t $'Birinchi pipeline\n`~/gitlab-lab/ci/c3/.gitlab-ci.yml` yozing: stage lar `build`, `test`, `deploy`; barcha job lar uchun image — `python:3.12-slim` (bir marta, `default:` da). `build` — `dist/` ni artifact qiladi (muddati bilan); `unit` va `lint` — test stage da parallel; `deploy` — faqat `main` branch da.' $'Биринчи pipeline\n`~/gitlab-lab/ci/c3/.gitlab-ci.yml` ёзинг: stage лар `build`, `test`, `deploy`; барча job лар учун image — `python:3.12-slim` (бир марта, `default:` да). `build` — `dist/` ни artifact қилади (муддати билан); `unit` ва `lint` — test stage да parallel; `deploy` — фақат `main` branch да.' ;;
    C4) t $'Buzilgan pipeline\n`~/gitlab-lab/ci/c4/.gitlab-ci.yml` da 6 ta xato bor: GitLab uni qabul qilmaydi. Hammasini tuzating. Job larni oʻchirmang va nomlarini oʻzgartirmang.' $'Бузилган pipeline\n`~/gitlab-lab/ci/c4/.gitlab-ci.yml` да 6 та хато бор: GitLab уни қабул қилмайди. Ҳаммасини тузатинг. Job ларни ўчирманг ва номларини ўзгартирманг.' ;;
    C5) t $'rules: qaysi hodisada nima ishlaydi\n`~/gitlab-lab/ci/c5/.gitlab-ci.yml` ga `rules` qoʻshing:\n• `test` — MR da va `main` ga push da;\n• `build-image` — `main` da va har qanday teg da;\n• `deploy-staging` — faqat `main` da, avtomatik;\n• `deploy-prod` — faqat `v1.2.3` koʻrinishidagi teg da, qoʻlda, va bosilmaguncha pipeline «passed» boʻlmasin;\n• `nightly-report` — faqat schedule da; schedule da boshqa hech narsa ishlamasin.\nBoshqa branch lar (masalan `feature/login`) ga push — pipeline siz.' $'rules: қайси ҳодисада нима ишлайди\n`~/gitlab-lab/ci/c5/.gitlab-ci.yml` га `rules` қўшинг:\n• `test` — MR да ва `main` га push да;\n• `build-image` — `main` да ва ҳар қандай тег да;\n• `deploy-staging` — фақат `main` да, автоматик;\n• `deploy-prod` — фақат `v1.2.3` кўринишидаги тег да, қўлда, ва босилмагунча pipeline «passed» бўлмасин;\n• `nightly-report` — фақат schedule да; schedule да бошқа ҳеч нарса ишламасин.\nБошқа branch лар (масалан `feature/login`) га push — pipeline сиз.' ;;
    C6) t $'needs: DAG\n`~/gitlab-lab/ci/c6/.gitlab-ci.yml` — monorepo. `api` qismi `web` ning sekin build ini kutmasin: `test-api` faqat `build-api` ni, `deploy-api` faqat `test-api` ni kutsin (web uchun ham xuddi shunday). `lint` pipeline boshlanishi bilan ishlasin. Stage lar oʻzgarmasin.' $'needs: DAG\n`~/gitlab-lab/ci/c6/.gitlab-ci.yml` — monorepo. `api` қисми `web` нинг секин build ини кутмасин: `test-api` фақат `build-api` ни, `deploy-api` фақат `test-api` ни кутсин (web учун ҳам худди шундай). `lint` pipeline бошланиши билан ишласин. Stage лар ўзгармасин.' ;;
    C7) t $'★ extends: takrorlanishsiz\n`~/gitlab-lab/ci/c7/.gitlab-ci.yml` dagi uchta deploy job deyarli bir xil. Umumiy qismni yashirin shablonga (`.deploy`) chiqaring va `extends` bilan ishlating. Natijaviy konfiguratsiya (extends dan keyin) aslidan farq qilmasin, fayl esa kamida 30% qisqarsin.' $'★ extends: такрорланишсиз\n`~/gitlab-lab/ci/c7/.gitlab-ci.yml` даги учта deploy job деярли бир хил. Умумий қисмни яширин шаблонга (`.deploy`) чиқаринг ва `extends` билан ишлатинг. Натижавий конфигурация (extends дан кейин) аслидан фарқ қилмасин, файл эса камида 30% қисқарсин.' ;;
    C8) t $'★ workflow: ikki pipeline oʻrniga bitta\n`~/gitlab-lab/ci/c8/.gitlab-ci.yml` ga `workflow: rules` yozing: MR uchun — MR pipeline; MR ochiq branch ga push — pipeline siz (dublikat yoʻq); MR siz branch — branch pipeline; teg — teg pipeline. `test` va `build` barcha shu pipeline larda ishlasin, `deploy` — faqat `main` da.' $'★ workflow: икки pipeline ўрнига битта\n`~/gitlab-lab/ci/c8/.gitlab-ci.yml` га `workflow: rules` ёзинг: MR учун — MR pipeline; MR очиқ branch га push — pipeline сиз (дубликат йўқ); MR сиз branch — branch pipeline; тег — тег pipeline. `test` ва `build` барча шу pipeline ларда ишласин, `deploy` — фақат `main` да.' ;;
    C9) t $'★ cache va artifacts\n`~/gitlab-lab/ci/c9/.gitlab-ci.yml` da cache va artifact joyini almashtirib qoʻyishgan. Tuzating: `node_modules/` — cache (kaliti `package-lock.json` dan, `install`, `build`, `test` da); `dist/` — `build` ning artifact i (muddati bilan), `deploy` uni `needs` orqali olsin.' $'★ cache ва artifacts\n`~/gitlab-lab/ci/c9/.gitlab-ci.yml` да cache ва artifact жойини алмаштириб қўйишган. Тузатинг: `node_modules/` — cache (калити `package-lock.json` дан, `install`, `build`, `test` да); `dist/` — `build` нинг artifact и (муддати билан), `deploy` уни `needs` орқали олсин.' ;;
    C10) t $'★ Qaysi oʻrnatish usuli?\n`~/gitlab-lab/ci/c10/stsenariylar.md` — beshta kompaniya. Har biri uchun GitLab ni qanday ishlatish kerak: `saas`, `omnibus`, `docker`, `hybrid` yoki `ha`? Javob: `javoblar1.txt` → `C10: a=… b=… c=… d=… e=…`.' $'★ Қайси ўрнатиш усули?\n`~/gitlab-lab/ci/c10/stsenariylar.md` — бешта компания. Ҳар бири учун GitLab ни қандай ишлатиш керак: `saas`, `omnibus`, `docker`, `hybrid` ёки `ha`? Жавоб: `javoblar1.txt` → `C10: a=… b=… c=… d=… e=…`.' ;;
  esac
}

task_hint() {
  case "$1" in
    C1) t $'`stages:` roʻyxatini sanang. Job — nuqta bilan boshlanmaydigan va `stages`, `default`, `variables`, `workflow`, `include` kabi kalit soʻz boʻlmagan har bir yuqori darajadagi kalit. `.node-cache` — shablon, job emas.' $'`stages:` рўйхатини сананг. Job — нуқта билан бошланмайдиган ва `stages`, `default`, `variables`, `workflow`, `include` каби калит сўз бўлмаган ҳар бир юқори даражадаги калит. `.node-cache` — шаблон, job эмас.' ;;
    C2) t $'Hafta — 4. Lead time: har qatorda `deployed_at − commit_at` (soat), keyin mediana. CFR: `failed` / barcha × 100. MTTR: faqat `failed` qatorlar, `restored_at − deployed_at` (daqiqa), mediana. Python: `statistics.median`, yoki LibreOffice. Format: `lead_time_hours = 20.5`.' $'Ҳафта — 4. Lead time: ҳар қаторда `deployed_at − commit_at` (соат), кейин медиана. CFR: `failed` / барча × 100. MTTR: фақат `failed` қаторлар, `restored_at − deployed_at` (дақиқа), медиана. Python: `statistics.median`, ёки ЛибреОффисе. Формат: `lead_time_hours = 20.5`.' ;;
    C3) t $'`stages: [build, test, deploy]` · `default:` → `image: python:3.12-slim` · `artifacts:` → `paths: [dist/]`, `expire_in: 1 week` · `rules:` → `- if: $CI_COMMIT_BRANCH == "main"`. Sinash: `--plan ~/gitlab-lab/ci/c3/.gitlab-ci.yml push:main` va `push:feature/login`.' $'`stages: [build, test, deploy]` · `default:` → `image: python:3.12-slim` · `artifacts:` → `paths: [dist/]`, `expire_in: 1 week` · `rules:` → `- if: $CI_COMMIT_BRANCH == "main"`. Синаш: `--plan ~/gitlab-lab/ci/c3/.gitlab-ci.yml push:main` ва `push:feature/login`.' ;;
    C4) t $'Avval YAML ning oʻzi: tabulyatsiya (Tab) — YAML da taqiqlangan. Keyin: kalit nomlari (`artifacts`, `script`), stage nomi `stages:` roʻyxatidagidek, `needs` dagi job nomi, `if:` da taqqoslash — `==`. `--check C4` xatolarni birma-bir koʻrsatadi.' $'Аввал YAML нинг ўзи: табуляция (Таб) — YAML да тақиқланган. Кейин: калит номлари (`artifacts`, `script`), stage номи `stages:` рўйхатидагидек, `needs` даги job номи, `if:` да таққослаш — `==`. `--check C4` хатоларни бирма-бир кўрсатади.' ;;
    C5) t $'`$CI_PIPELINE_SOURCE == "merge_request_event"`, `$CI_COMMIT_BRANCH == "main"`, `$CI_COMMIT_TAG`, `$CI_COMMIT_TAG =~ /^v\\d+\\.\\d+\\.\\d+$/`, `$CI_PIPELINE_SOURCE == "schedule"`. Schedule da ham `CI_COMMIT_BRANCH=main` — `test` ni schedule dan ajrating (`when: never` yoki `&&`). Qoidalar yuqoridan pastga, birinchi mos kelgani ishlaydi. Sinash: `--plan … schedule`.' $'`$CI_PIPELINE_SOURCE == "merge_request_event"`, `$CI_COMMIT_BRANCH == "main"`, `$CI_COMMIT_TAG`, `$CI_COMMIT_TAG =~ /^v\\d+\\.\\d+\\.\\d+$/`, `$CI_PIPELINE_SOURCE == "schedule"`. Schedule да ҳам `CI_COMMIT_BRANCH=main` — `test` ни schedule дан ажратинг (`when: never` ёки `&&`). Қоидалар юқоридан пастга, биринчи мос келгани ишлайди. Синаш: `--plan … schedule`.' ;;
    C6) t $'`needs: [build-api]` — job stage ni kutmasdan, faqat koʻrsatilgan job lar tugashi bilan boshlanadi. `needs: []` — hech kimni kutmaydi. Sinash: `--plan ~/gitlab-lab/ci/c6/.gitlab-ci.yml push:main` (needs ustunda koʻrinadi).' $'`needs: [build-api]` — job stage ни кутмасдан, фақат кўрсатилган job лар тугаши билан бошланади. `needs: []` — ҳеч кимни кутмайди. Синаш: `--plan ~/gitlab-lab/ci/c6/.gitlab-ci.yml push:main` (needs устунда кўринади).' ;;
    C7) t $'`.deploy:` — nuqta bilan boshlangan yashirin job, pipeline da ishlamaydi. Unga `stage`, `image`, `variables` (umumiy qismi), `before_script`, `script`, `retry`, `timeout` ni koʻchiring. Har job da: `extends: .deploy`, oʻz `variables: {TARGET_ENV: …}`, `environment`, `rules`. `variables` xaritalari birlashadi (merge), roʻyxatlar (`script`) — almashtiriladi.' $'`.deploy:` — нуқта билан бошланган яширин job, pipeline да ишламайди. Унга `stage`, `image`, `variables` (умумий қисми), `before_script`, `script`, `retry`, `timeout` ни кўчиринг. Ҳар job да: `extends: .deploy`, ўз `variables: {TARGET_ENV: …}`, `environment`, `rules`. `variables` хариталари бирлашади (merge), рўйхатлар (`script`) — алмаштирилади.' ;;
    C8) t $'GitLab hujjatidagi «Switch between branch pipelines and merge request pipelines» namunasi: MR hodisasi → ha; `$CI_COMMIT_BRANCH && $CI_OPEN_MERGE_REQUESTS` → `when: never`; `$CI_COMMIT_BRANCH` → ha. Teg uchun alohida qoida kerak. Sinash: `--plan … push:feature/login:mr` (MR ochiq) va `push:feature/login`.' $'GitLab ҳужжатидаги «Switch бетвеэн branch pipelines and merge request pipelines» намунаси: MR ҳодисаси → ha; `$CI_COMMIT_BRANCH && $CI_OPEN_MERGE_REQUESTS` → `when: never`; `$CI_COMMIT_BRANCH` → ha. Тег учун алоҳида қоида керак. Синаш: `--plan … push:feature/login:mr` (MR очиқ) ва `push:feature/login`.' ;;
    C9) t $'Artifact — job natijasi, keyingi job larga kafolatlangan holda uzatiladi. Cache — tezlashtirish uchun, boʻlmasligi ham mumkin. `cache: {key: {files: [package-lock.json]}, paths: [node_modules/]}` — uni shablonga (`.npm-cache`) chiqarib, `extends` bilan uchala job ga bering.' $'Artifact — job натижаси, кейинги job ларга кафолатланган ҳолда узатилади. Cache — тезлаштириш учун, бўлмаслиги ҳам мумкин. `cache: {key: {files: [package-lock.json]}, paths: [node_modules/]}` — уни шаблонга (`.npm-cache`) чиқариб, `extends` билан учала job га беринг.' ;;
    C10) t $'30-dars: bitta server — `omnibus` (1 000–2 000 foydalanuvchigacha, zaxira bilan); 3 000+ va toʻxtash qabul qilinmaydi — HA; Kubernetes jamoasi bor boʻlsa — Cloud Native Hybrid; ops jamoasi yoʻq va kod bulutda boʻlishi mumkin — SaaS; oʻrganish — Docker.' $'30-дарс: битта сервер — `omnibus` (1 000–2 000 фойдаланувчигача, захира билан); 3 000+ ва тўхташ қабул қилинмайди — HA; Kubernetes жамоаси бор бўлса — Cloud Native Hybrid; опс жамоаси йўқ ва код булутда бўлиши мумкин — SaaS; ўрганиш — Docker.' ;;
  esac
}

# ================================================================ helpers
GL="$HOME/gitlab-lab"
CI="$GL/ci"
ANS="$GL/javoblar1.txt"
ST="$GL/.lab1"

SIMPY=""
IFS= read -r -d '' SIMPY <<'PYEOF' || true
"""FBA mini-CI: .gitlab-ci.yml (JSON koʻrinishida stdin dan) ni GitLab qoidalari boʻyicha tekshiradi va pipeline ni simulyatsiya qiladi.
Ishlatish: ci_sim.py lint|plan EVENT_JSON  < config.json
  lint  → xatolar roʻyxati (har qatorda bittasi), boʻsh boʻlsa — toʻgʻri
  plan  → {"created": bool, "jobs": {name: {"stage":…, "when":…, "needs":[…], "allow_failure":…}}, "errors": […]}
EVENT_JSON: {"CI_PIPELINE_SOURCE": "push", "CI_COMMIT_BRANCH": "main", ...}
"""
import copy
import json
import re
import sys

RESERVED = {"stages", "default", "variables", "workflow", "include", "image", "services", "cache",
            "before_script", "after_script", "spec"}
DEFAULT_KEYS = {"image", "services", "cache", "before_script", "after_script", "artifacts", "tags",
                "retry", "timeout", "interruptible", "hooks", "id_tokens"}
JOB_KEYS = {"script", "stage", "image", "services", "before_script", "after_script", "variables", "rules",
            "only", "except", "needs", "dependencies", "artifacts", "cache", "when", "allow_failure",
            "environment", "extends", "tags", "trigger", "parallel", "retry", "timeout", "coverage",
            "interruptible", "resource_group", "release", "start_in", "inherit", "id_tokens", "secrets",
            "pages", "manual_confirmation", "hooks", "identity", "dast_configuration", "run"}
DEF_STAGES = [".pre", "build", "test", "deploy", ".post"]


# ---------------------------------------------------------------- expressions
TOK = re.compile(r"""\s*(?:(\$\{?[A-Za-z_][A-Za-z0-9_]*\}?)|("(?:[^"\\]|\\.)*"|'(?:[^'\\]|\\.)*')|(/(?:[^/\\]|\\.)*/[a-z]*)|(==|!=|=~|!~|&&|\|\||\(|\))|(null))""")


def tokenize(s):
    pos, out = 0, []
    s = s.strip()
    while pos < len(s):
        m = TOK.match(s, pos)
        if not m or m.end() == pos:
            raise ValueError(f"ifoda tushunarsiz: «{s[pos:pos + 20]}»")
        v, st, rx, op, nl = m.groups()
        if v:
            out.append(("var", v.strip("${}")))
        elif st:
            out.append(("str", st[1:-1]))
        elif rx:
            out.append(("re", rx))
        elif op:
            out.append(("op", op))
        else:
            out.append(("null", None))
        pos = m.end()
    return out


def evaluate(expr, env):
    toks = tokenize(expr)
    i = [0]

    def peek():
        return toks[i[0]] if i[0] < len(toks) else (None, None)

    def take():
        t = peek()
        i[0] += 1
        return t

    def operand():
        k, v = take()
        if k == "var":
            return ("val", env.get(v))
        if k == "str":
            return ("val", v)
        if k == "null":
            return ("val", None)
        if k == "re":
            return ("re", v)
        if (k, v) == ("op", "("):
            r = orx()
            if take() != ("op", ")"):
                raise ValueError("«)» yetishmaydi")
            return ("val", r)
        raise ValueError(f"kutilmagan: {v}")

    def rx_match(val, rx):
        body, flags = rx[1:rx.rindex("/")], rx[rx.rindex("/") + 1:]
        if val is None:
            return False
        return re.search(body, str(val), re.I if "i" in flags else 0) is not None

    def cmp():
        k, a = operand()
        t = peek()
        if t[0] == "op" and t[1] in ("==", "!=", "=~", "!~"):
            take()
            k2, b = operand()
            if t[1] in ("==", "!="):
                eq = (a or None) == (b or None) if (a is None or b is None) else a == b
                return eq if t[1] == "==" else not eq
            if k2 == "val" and isinstance(b, str) and b.startswith("/"):
                k2 = "re"
            if k2 != "re":
                raise ValueError("=~ dan keyin /regex/ kerak")
            m = rx_match(a, b)
            return m if t[1] == "=~" else not m
        if k == "re":
            raise ValueError("regex yolgʻiz turibdi")
        return bool(a)

    def andx():
        r = cmp()
        while peek() == ("op", "&&"):
            take()
            r2 = cmp()
            r = r and r2
        return r

    def orx():
        r = andx()
        while peek() == ("op", "||"):
            take()
            r2 = andx()
            r = r or r2
        return r

    res = orx()
    if i[0] != len(toks):
        raise ValueError(f"ortiqcha: {toks[i[0]][1]}")
    return bool(res)


# ---------------------------------------------------------------- config
def deep_merge(a, b):
    if isinstance(a, dict) and isinstance(b, dict):
        r = dict(a)
        for k, v in b.items():
            r[k] = deep_merge(a[k], v) if k in a else copy.deepcopy(v)
        return r
    return copy.deepcopy(b)


def resolve_extends(cfg, errors):
    out = {}

    def res(name, depth, seen):
        if name in out:
            return out[name]
        job = cfg.get(name)
        if not isinstance(job, dict):
            errors.append(f"{name}: extends — bunday job/shablon yoʻq")
            return {}
        ext = job.get("extends")
        base = {}
        if ext:
            if depth > 11:
                errors.append(f"{name}: extends juda chuqur (>11)")
                return job
            for e in ([ext] if isinstance(ext, str) else ext):
                if e in seen:
                    errors.append(f"{name}: extends sikl hosil qiladi ({e})")
                    continue
                base = deep_merge(base, res(e, depth + 1, seen | {e}))
        r = deep_merge(base, {k: v for k, v in job.items() if k != "extends"})
        out[name] = r
        return r

    jobs = {}
    for k, v in cfg.items():
        if k in RESERVED:
            continue
        if not isinstance(v, dict):
            errors.append(f"«{k}»: job boʻlishi uchun xarita (map) kerak, hozir {type(v).__name__}")
            continue
        jobs[k] = res(k, 0, {k})
    return jobs


def lint(cfg):
    errors = []
    if not isinstance(cfg, dict):
        return ["fayl boʻsh yoki YAML xarita emas"], {}, DEF_STAGES
    stages = cfg.get("stages", DEF_STAGES[1:4])
    if not isinstance(stages, list) or not all(isinstance(s, str) for s in stages):
        errors.append("stages — satrlar roʻyxati boʻlishi kerak")
        stages = []
    allst = [".pre"] + [s for s in stages if s not in (".pre", ".post")] + [".post"]
    dflt = cfg.get("default", {}) or {}
    if not isinstance(dflt, dict):
        errors.append("default — xarita boʻlishi kerak")
        dflt = {}
    for k in dflt:
        if k not in DEFAULT_KEYS:
            errors.append(f"default: «{k}» kaliti default da ishlatilmaydi")
    jobs_all = resolve_extends(cfg, errors)
    jobs = {k: v for k, v in jobs_all.items() if not k.startswith(".")}
    if not jobs:
        errors.append("birorta ham job yoʻq (nuqta bilan boshlangan nomlar — shablon, job emas)")
    for name, j in jobs.items():
        for k in j:
            if k not in JOB_KEYS:
                errors.append(f"{name}: nomaʼlum kalit «{k}»")
        if "script" not in j and "trigger" not in j and "run" not in j:
            errors.append(f"{name}: script yoki trigger kerak")
        sc = j.get("script")
        if sc is not None and not (isinstance(sc, str) or (isinstance(sc, list) and sc)):
            errors.append(f"{name}: script — satr yoki boʻsh boʻlmagan roʻyxat")
        st = j.get("stage", "test")
        if st not in allst:
            errors.append(f"{name}: stage «{st}» stages roʻyxatida yoʻq")
        if "rules" in j and ("only" in j or "except" in j):
            errors.append(f"{name}: rules ni only/except bilan birga ishlatib boʻlmaydi")
        for r in j.get("rules") or []:
            if not isinstance(r, dict):
                errors.append(f"{name}: rules elementi xarita boʻlishi kerak")
                continue
            if "if" in r:
                try:
                    evaluate(r["if"], {})
                except ValueError as e:
                    errors.append(f"{name}: rules:if «{r['if']}» — {e}")
            if r.get("when", "on_success") not in ("on_success", "on_failure", "always", "never", "manual", "delayed"):
                errors.append(f"{name}: rules:when «{r.get('when')}» notoʻgʻri")
        if j.get("when", "on_success") not in ("on_success", "on_failure", "always", "never", "manual", "delayed"):
            errors.append(f"{name}: when «{j.get('when')}» notoʻgʻri")
        for n in needs_of(j):
            if n not in jobs:
                errors.append(f"{name}: needs — «{n}» degan job yoʻq")
            elif allst.index(jobs[n].get("stage", "test")) > allst.index(st) if st in allst and jobs[n].get("stage", "test") in allst else False:
                errors.append(f"{name}: needs — «{n}» keyingi stage da")
        a = j.get("artifacts")
        if a is not None and not isinstance(a, dict):
            errors.append(f"{name}: artifacts — xarita (paths: …)")
        c = j.get("cache")
        if c is not None and not isinstance(c, (dict, list)):
            errors.append(f"{name}: cache — xarita (key, paths)")
    # needs sikli
    graph = {n: needs_of(j) for n, j in jobs.items()}
    state = {}

    def dfs(n):
        state[n] = 1
        for m in graph.get(n, []):
            if m in graph and state.get(m) == 1:
                return True
            if m in graph and m not in state and dfs(m):
                return True
        state[n] = 2
        return False
    for n in graph:
        if n not in state and dfs(n):
            errors.append("needs sikl hosil qiladi")
            break
    wf = cfg.get("workflow")
    if wf is not None:
        if not isinstance(wf, dict) or not isinstance(wf.get("rules", []), list):
            errors.append("workflow: rules roʻyxati kerak")
        else:
            for r in wf.get("rules", []):
                if isinstance(r, dict) and "if" in r:
                    try:
                        evaluate(r["if"], {})
                    except ValueError as e:
                        errors.append(f"workflow:rules:if «{r['if']}» — {e}")
    return errors, jobs, allst


def needs_of(j):
    out = []
    for n in j.get("needs") or []:
        if isinstance(n, str):
            out.append(n)
        elif isinstance(n, dict) and "job" in n and not n.get("optional"):
            out.append(n["job"])
    return out


def env_for(ev, cfg):
    env = {k: (str(v) if not isinstance(v, dict) else str(v.get("value", ""))) for k, v in (cfg.get("variables") or {}).items()}
    env.update({k: v for k, v in ev.items() if v is not None})
    if ev.get("CI_COMMIT_BRANCH") and "CI_DEFAULT_BRANCH" not in env:
        env["CI_DEFAULT_BRANCH"] = "main"
    env.setdefault("CI_DEFAULT_BRANCH", "main")
    if "CI_COMMIT_REF_NAME" not in env:
        env["CI_COMMIT_REF_NAME"] = ev.get("CI_COMMIT_TAG") or ev.get("CI_COMMIT_BRANCH") or ev.get("CI_MERGE_REQUEST_SOURCE_BRANCH_NAME")
    return env


def rules_decide(rules, env, base_when):
    for r in rules:
        if not isinstance(r, dict):
            continue
        ok = True
        if "if" in r:
            ok = evaluate(r["if"], env)
        if ok and "changes" in r:
            ok = bool(set(env.get("_CHANGED", "").split()) & set(r["changes"] if isinstance(r["changes"], list) else r["changes"].get("paths", [])))
        if ok and "exists" in r:
            ok = True
        if ok:
            if "when" in r:
                af = r.get("allow_failure", False)   # rules:when: manual → allow_failure: false (GitLab)
                return r["when"], af
            return (base_when if base_when != "never" else "on_success"), r.get("allow_failure")
    return "never", None


def only_decide(j, env):
    src = env.get("CI_PIPELINE_SOURCE")
    only = j.get("only")
    exc = j.get("except")

    def match(lst):
        if isinstance(lst, dict):
            lst = lst.get("refs", [])
        for x in lst or []:
            if x == "branches" and env.get("CI_COMMIT_BRANCH") and src != "merge_request_event":
                return True
            if x == "tags" and env.get("CI_COMMIT_TAG"):
                return True
            if x in ("merge_requests",) and src == "merge_request_event":
                return True
            if x in ("schedules",) and src == "schedule":
                return True
            if x in ("pushes",) and src == "push":
                return True
            if x in ("web",) and src == "web":
                return True
            if x.startswith("/") and x.count("/") >= 2 and env.get("CI_COMMIT_REF_NAME") and src != "merge_request_event":
                if re.search(x[1:x.rindex("/")], env["CI_COMMIT_REF_NAME"]):
                    return True
            if x == env.get("CI_COMMIT_REF_NAME") and src != "merge_request_event":
                return True
        return False
    inc = match(only) if only is not None else (src != "merge_request_event")
    if inc and exc is not None and match(exc):
        inc = False
    return inc


def plan(cfg, ev):
    errors, jobs, allst = lint(cfg)
    env = env_for(ev, cfg)
    res = {"created": False, "jobs": {}, "errors": errors, "stages": allst}
    if errors:
        return res
    wf = (cfg.get("workflow") or {}).get("rules")
    if wf is not None:
        w, _ = rules_decide(wf, env, "always")
        if w == "never":
            return res
    elif env.get("CI_PIPELINE_SOURCE") == "merge_request_event" and not any("rules" in j or j.get("only") for j in jobs.values()):
        return res
    for n, j in jobs.items():
        base_when = j.get("when", "on_success")
        if "rules" in j:
            w, af = rules_decide(j["rules"], env, base_when)
        elif wf is not None and "only" not in j and "except" not in j:
            w, af = base_when, None              # workflow:rules bor — job pipeline ga kiradi
        else:
            w, af = (base_when if only_decide(j, env) else "never"), None
        if w == "never":
            continue
        if af is None:
            af = j.get("allow_failure", w == "manual")
        res["jobs"][n] = {"stage": j.get("stage", "test"), "when": w, "needs": needs_of(j), "allow_failure": bool(af),
                          "environment": (j.get("environment") or {}).get("name") if isinstance(j.get("environment"), dict) else j.get("environment"),
                          "artifacts": (j.get("artifacts") or {}).get("paths", []) if isinstance(j.get("artifacts"), dict) else [],
                          "expire_in": (j.get("artifacts") or {}).get("expire_in") if isinstance(j.get("artifacts"), dict) else None,
                          "cache": j.get("cache"), "image": j.get("image", (cfg.get("default") or {}).get("image", cfg.get("image"))),
                          "script": j.get("script"), "extends": None}
    for n, j in list(res["jobs"].items()):
        for m in j["needs"]:
            if m not in res["jobs"]:
                res["errors"].append(f"{n}: needs «{m}», lekin «{m}» bu pipeline da yoʻq")
    res["created"] = bool(res["jobs"]) and not res["errors"]
    if res["created"] and all(allst.index(j["stage"]) in (0, len(allst) - 1) for j in res["jobs"].values()):
        res["created"] = False
        res["errors"].append("pipeline da faqat .pre/.post joblar — GitLab bunday pipeline yaratmaydi")
    return res


if __name__ == "__main__":
    mode = sys.argv[1]
    try:
        cfg = json.load(sys.stdin)
    except Exception:
        print(json.dumps({"created": False, "jobs": {}, "errors": ["YAML oʻqilmadi"]}) if mode == "plan" else "YAML oʻqilmadi")
        sys.exit(0)
    if mode == "lint":
        print("\n".join(lint(cfg)[0]))
    elif mode == "resolved":
        e = []
        print(json.dumps(resolve_extends(cfg, e) if isinstance(cfg, dict) else {}, ensure_ascii=False))
    else:
        print(json.dumps(plan(cfg, json.loads(sys.argv[2])), ensure_ascii=False))

PYEOF

YQ_IMG="mikefarah/yq:4"
y2j() {  # y2j FILE → JSON (stdout); YAML xatosi → stderr, rc=1
  [[ -s "$1" ]] || { echo "fayl yoʻq yoki boʻsh" >&2; return 1; }
  if python3 -I -c 'import yaml' 2>/dev/null; then
    python3 -I -c '
import json, sys, yaml
try:
    d = yaml.safe_load(open(sys.argv[1], encoding="utf-8"))
except yaml.YAMLError as e:
    m = getattr(e, "problem_mark", None)
    print((getattr(e, "problem", None) or str(e).splitlines()[0]) + (f" ({m.line + 1}-qator, {m.column + 1}-ustun)" if m else ""), file=sys.stderr)
    sys.exit(1)
print(json.dumps(d, default=str))' "$1"
  elif command -v docker >/dev/null 2>&1 && docker info >/dev/null 2>&1; then
    docker image inspect "$YQ_IMG" >/dev/null 2>&1 || docker pull -q "$YQ_IMG" >/dev/null 2>&1
    docker run --rm -i "$YQ_IMG" --yaml-fix-merge-anchor-to-spec=true -o=json 'explode(.)' - < "$1" 2> >(grep -v level=WARN | sed 's/^Error: //; s/^bad file .-.: //; s/go-yaml load error in scanner //' >&2)
  else
    echo "YAML oʻquvchi yoʻq: sudo apt install -y python3-yaml (yoki dnf install python3-pyyaml), yoki docker" >&2
    return 1
  fi
}
SIM_ERR=""
sim() {  # sim lint|plan|resolved FILE [EVENT] → JSON/matn; YAML xatosi → SIM_ERR
  local j
  SIM_ERR=""
  j="$(y2j "$2" 2>"$ST/y2j.err")" || { SIM_ERR="$(head -1 "$ST/y2j.err")"; return 1; }
  printf '%s' "$j" | python3 -I -c "$SIMPY" "$1" "${3:-{\}}"
}
# ev NAME → hodisa JSON
ev() {
  case "$1" in
    mr)          printf '{"CI_PIPELINE_SOURCE":"merge_request_event","CI_MERGE_REQUEST_SOURCE_BRANCH_NAME":"feature/login","CI_MERGE_REQUEST_TARGET_BRANCH_NAME":"main","CI_MERGE_REQUEST_IID":"7","CI_OPEN_MERGE_REQUESTS":"fba/shop!7"}' ;;
    push:*:mr)   local b="${1#push:}"; b="${b%:mr}"; printf '{"CI_PIPELINE_SOURCE":"push","CI_COMMIT_BRANCH":"%s","CI_OPEN_MERGE_REQUESTS":"fba/shop!7"}' "$b" ;;
    push:*)      printf '{"CI_PIPELINE_SOURCE":"push","CI_COMMIT_BRANCH":"%s"}' "${1#push:}" ;;
    tag:*)       printf '{"CI_PIPELINE_SOURCE":"push","CI_COMMIT_TAG":"%s"}' "${1#tag:}" ;;
    schedule)    printf '{"CI_PIPELINE_SOURCE":"schedule","CI_COMMIT_BRANCH":"main"}' ;;
    web)         printf '{"CI_PIPELINE_SOURCE":"web","CI_COMMIT_BRANCH":"main"}' ;;
    *) return 1 ;;
  esac
}
EVNAME() {
  case "$1" in
    mr) t "merge request" "merge request" ;;
    push:*:mr) local b="${1#push:}"; printf 'push %s (MR %s)' "${b%:mr}" "$(t "ochiq" "очиқ")" ;;
    push:*) printf 'push %s' "${1#push:}" ;;
    tag:*) printf 'tag %s' "${1#tag:}" ;;
    *) printf '%s' "$1" ;;
  esac
}
# pyd JSON PYCODE → python kodi (d — JSON)
pyd() { python3 -I -c "import json,sys
d=json.loads(sys.argv[1])
$2" "$1" 2>/dev/null; }
# q JSON PYEXPR → python ifoda natijasi (d — JSON)
q() { python3 -I -c "import json,sys; d=json.loads(sys.argv[1]); print($2)" "$1" 2>/dev/null; }

answer_f() {
  local line
  [[ -f "$ANS" ]] || { printf ''; return; }
  line="$(grep -E "^[[:space:]]*$1[[:space:]]*:" "$ANS" | head -1 || true)"
  trim "${line#*:}"
}
need_answer() {
  ANSWER="$(answer_f "$1")"
  if [[ ! -f "$ANS" ]]; then why "$(t "~/gitlab-lab/javoblar1.txt topilmadi — avval --setup C" "~/gitlab-lab/javoblar1.txt топилмади — аввал --setup C")"; return 1; fi
  if [[ -z "$ANSWER" ]]; then why "$(t "javoblar1.txt dagi «$1:» qatori boʻsh" "javoblar1.txt даги «$1:» қатори бўш")"; return 1; fi
  return 0
}
need_setup() { [[ -d "$CI" && -f "$ST/state" ]] || { why "$(t "muhit yoʻq — avval $PROG --setup C" "муҳит йўқ — аввал $PROG --setup C")"; return 1; }; }
st_get() { [[ -f "$ST/state" ]] && sed -n "s/^$1=//p" "$ST/state" | tail -1; return 0; }
st_set() { mkdir -p "$ST"; touch "$ST/state"; sed -i "/^$1=/d" "$ST/state"; printf '%s=%s\n' "$1" "$2" >> "$ST/state"; }

# need_file FILE → mavjud, YAML toʻgʻri va lint xatosiz
LINT=""
need_ci() {
  local f="$1" e
  [[ -s "$f" ]] || { why "$(t "${f/#$HOME/\~} yoʻq yoki boʻsh" "${f/#$HOME/\~} йўқ ёки бўш")"; return 1; }
  LINT="$(sim lint "$f")" || { SIM_ERR="$(head -1 "$ST/y2j.err" 2>/dev/null)"; why "$(t "YAML xatosi: $SIM_ERR" "YAML хатоси: $SIM_ERR")"; return 1; }
  if [[ -n "$LINT" ]]; then
    while IFS= read -r e; do why "lint: $e"; done <<<"$(head -4 <<<"$LINT")"
    return 1
  fi
  return 0
}
# jobs_for FILE EVENT → «created job1 job2 …» yoki «none»
PLAN=""
plan_of() { PLAN="$(sim plan "$1" "$(ev "$2")")"; }
jobs_of() {  # PLAN dan saralangan job nomlari
  q "$PLAN" '" ".join(sorted(d["jobs"])) if d["created"] else "—"'
}
expect_jobs() {  # expect_jobs FILE EVENT "job1 job2" (boʻsh = pipeline yaratilmasin)
  local got want
  plan_of "$1" "$2"
  got="$(jobs_of)"; want="$(tr ' ' '\n' <<<"$3" | sort | tr '\n' ' ')"; want="$(trim "$want")"; [[ -z "$want" ]] && want="—"
  [[ "$got" == "$want" ]] && return 0
  why "$(t "$(EVNAME "$2"): kutilgan job lar «$want», hozir «$got»" "$(EVNAME "$2"): кутилган job лар «$want», ҳозир «$got»")"
  return 1
}
jobattr() { q "$PLAN" "d['jobs'].get('$1',{}).get('$2')"; }

# ================================================================ CHECKS
chk_C1() {
  need_setup || return
  need_answer C1 || return
  local a s j
  a="$(tr -c '0-9' ' ' <<<"$ANSWER")"; read -r s j _ <<<"$a"
  [[ -n "${j:-}" ]] || { why "$(t "C1: ikki son kerak — «stage lar soni job lar soni», masalan «C1: 4 9»" "C1: икки сон керак — «stage лар сони job лар сони», масалан «C1: 4 9»")"; return; }
  [[ "$s" == "$(st_get C1S)" ]] || why "$(t "C1: stage lar soni notoʻgʻri (stages: roʻyxatiga qarang)" "C1: stage лар сони нотўғри (stages: рўйхатига қаранг)")"
  if [[ "$j" != "$(st_get C1J)" ]]; then
    if [[ "$j" == "$(( $(st_get C1J) + 1 ))" ]]; then why "$(t "C1: job lar soni — nuqta bilan boshlangan nom (.shablon) job emas" "C1: job лар сони — нуқта билан бошланган ном (.shablon) job эмас")"
    else why "$(t "C1: job lar soni notoʻgʻri" "C1: job лар сони нотўғри")"; fi
  fi
}

chk_C2() {
  need_setup || return
  local f="$CI/c2/dora.txt" k v want tol ok_n=0
  [[ -s "$f" ]] || { why "$(t "~/gitlab-lab/ci/c2/dora.txt yoʻq" "~/gitlab-lab/ci/c2/dora.txt йўқ")"; return; }
  for k in deploys_per_week lead_time_hours change_failure_rate mttr_minutes; do
    v="$(sed -n "s/^[[:space:]]*${k}[[:space:]]*=[[:space:]]*//p" "$f" | head -1 | tr -d ' %\r' | tr ',' '.')"
    want="$(st_get "D_$k")"
    case $k in deploys_per_week) tol=0.15 ;; lead_time_hours) tol=0.6 ;; change_failure_rate) tol=1.1 ;; mttr_minutes) tol=2.1 ;; esac
    if [[ ! "$v" =~ ^[0-9]+(\.[0-9]+)?$ ]]; then why "$(t "$k: son yozilmagan («${v:-—}»)" "$k: сон ёзилмаган («${v:-—}»)")"; continue; fi
    if awk -v a="$v" -v b="$want" -v t="$tol" 'BEGIN{d=a-b; if(d<0)d=-d; exit !(d<=t)}'; then ok_n=$((ok_n + 1))
    else
      case $k in
        deploys_per_week) why "$(t "deploys_per_week = $v — notoʻgʻri: barcha deploy lar (muvaffaqiyatsizi ham) / hafta soni" "deploys_per_week = $v — нотўғри: барча deploy лар (муваффақиятсизи ҳам) / ҳафта сони")" ;;
        lead_time_hours) why "$(t "lead_time_hours = $v — notoʻgʻri: commit_at → deployed_at, soatlarda, mediana (oʻrtacha emas)" "lead_time_hours = $v — нотўғри: commit_at → deployed_at, соатларда, медиана (ўртача эмас)")" ;;
        change_failure_rate) why "$(t "change_failure_rate = $v — notoʻgʻri: failed deploy lar / barcha deploy lar × 100" "change_failure_rate = $v — нотўғри: failed deploy лар / барча deploy лар × 100")" ;;
        mttr_minutes) why "$(t "mttr_minutes = $v — notoʻgʻri: faqat failed deploy lar, deployed_at → restored_at, daqiqada, mediana" "mttr_minutes = $v — нотўғри: фақат failed deploy лар, deployed_at → restored_at, дақиқада, медиана")" ;;
      esac
    fi
  done
  [[ $ok_n -eq 4 ]] && note "deploys/week=$(st_get D_deploys_per_week) · lead=$(st_get D_lead_time_hours) h · CFR=$(st_get D_change_failure_rate)% · MTTR=$(st_get D_mttr_minutes) min"
}

chk_C3() {
  need_setup || return
  local f="$CI/c3/.gitlab-ci.yml" cfg
  need_ci "$f" || return
  cfg="$(y2j "$f")"
  [[ "$(q "$cfg" 'd.get("stages")')" == "['build', 'test', 'deploy']" ]] || why "$(t "stages: aynan [build, test, deploy] (shu tartibda)" "stages: айнан [build, test, deploy] (шу тартибда)")"
  [[ "$(q "$cfg" '(d.get("default") or {}).get("image") or d.get("image")')" == "python:3.12-slim" ]] || why "$(t "default: image: python:3.12-slim boʻlsin (har job da takrorlamang)" "default: image: python:3.12-slim бўлсин (ҳар job да такрорламанг)")"
  expect_jobs "$f" push:main "build unit lint deploy" || return
  [[ "$(jobattr build stage)" == build ]] || why "$(t "build — build stage da" "build — build stage да")"
  [[ "$(jobattr unit stage)" == test && "$(jobattr lint stage)" == test ]] || why "$(t "unit va lint — test stage da (parallel ishlaydi)" "unit ва lint — test stage да (parallel ишлайди)")"
  [[ "$(jobattr deploy stage)" == deploy ]] || why "$(t "deploy — deploy stage da" "deploy — deploy stage да")"
  [[ "$(q "$PLAN" 'any(p.rstrip("/")=="dist" for p in d["jobs"]["build"]["artifacts"])')" == True ]] || why "$(t "build: artifacts: paths: [dist/] — keyingi stage lar dist/ ni olsin" "build: artifacts: paths: [dist/] — кейинги stage лар dist/ ни олсин")"
  [[ "$(jobattr build expire_in)" != None ]] || why "$(t "build: artifacts: expire_in (masalan 1 week) — artifact lar abadiy saqlanmasin" "build: artifacts: expire_in (масалан 1 веэк) — artifact лар абадий сақланмасин")"
  expect_jobs "$f" push:feature/login "build unit lint"
}

C4_JOBS="build lint unit integration deploy"
chk_C4() {
  need_setup || return
  local f="$CI/c4/.gitlab-ci.yml"
  need_ci "$f" || return
  expect_jobs "$f" push:main "$C4_JOBS" || return
  [[ "$(jobattr integration needs)" == "['build']" ]] || why "$(t "integration: needs — build (nomini toʻgʻrilang, oʻchirmang)" "интегратион: needs — build (номини тўғриланг, ўчирманг)")"
  [[ "$(q "$PLAN" '[p.rstrip("/") for p in d["jobs"]["build"]["artifacts"]]')" == "['dist']" ]] || why "$(t "build: artifacts (dist/) — kalit nomi artifacts" "build: artifacts (dist/) — калит номи artifacts")"
  expect_jobs "$f" push:feature/login "build lint unit integration"
}

chk_C5() {
  need_setup || return
  local f="$CI/c5/.gitlab-ci.yml" n=0
  need_ci "$f" || return
  c5_same "$f" || return
  expect_jobs "$f" mr "test" || n=1
  expect_jobs "$f" push:feature/login "" || n=1
  expect_jobs "$f" push:main "test build-image deploy-staging" || n=1
  [[ $n -eq 0 && "$(jobattr deploy-staging when)" != on_success ]] && why "$(t "deploy-staging main da avtomatik ishlasin (manual emas)" "deploy-staging main да автоматик ишласин (manual эмас)")"
  expect_jobs "$f" tag:v2.3.1 "build-image deploy-prod" || n=1
  if [[ $n -eq 0 ]]; then
    [[ "$(jobattr deploy-prod when)" == manual ]] || why "$(t "deploy-prod — qoʻlda (when: manual)" "deploy-prod — қўлда (when: manual)")"
    [[ "$(jobattr deploy-prod allow_failure)" == False ]] || why "$(t "deploy-prod: manual job standartda allow_failure: true — pipeline «passed» boʻlib ketadi. allow_failure: false qoʻying" "deploy-prod: manual job стандартда allow_failure: true — pipeline «passed» бўлиб кетади. allow_failure: false қўйинг")"
  fi
  expect_jobs "$f" tag:v2.3 "build-image" || n=1
  expect_jobs "$f" tag:release-2023 "build-image" || n=1
  expect_jobs "$f" schedule "nightly-report" || n=1
}
c5_same() {  # job lar oʻchirilmagan / script lar oʻzgarmagan
  local r
  r="$(sim resolved "$1")"
  [[ "$(q "$r" '" ".join(sorted(k for k in d if not k.startswith(".")))')" == "build-image deploy-prod deploy-staging nightly-report test" ]] || { why "$(t "c5: job lar toʻplami oʻzgargan — faqat rules qoʻshing" "c5: job лар тўплами ўзгарган — фақат rules қўшинг")"; return 1; }
  [[ "$(q "$r" 'd["deploy-prod"]["script"]')" == "['./deploy.sh production']" ]] || { why "$(t "c5: script larni oʻzgartirmang — faqat rules" "c5: script ларни ўзгартирманг — фақат rules")"; return 1; }
  return 0
}

chk_C6() {
  need_setup || return
  local f="$CI/c6/.gitlab-ci.yml" j w got n=0
  need_ci "$f" || return
  plan_of "$f" push:main
  [[ "$(jobs_of)" == "build-api build-web deploy-api deploy-web lint test-api test-web" ]] || { why "$(t "c6: job lar toʻplami oʻzgargan («$(jobs_of)»)" "c6: job лар тўплами ўзгарган («$(jobs_of)»)")"; return; }
  for j in "lint:" "test-api:build-api" "test-web:build-web" "deploy-api:test-api" "deploy-web:test-web"; do
    w="${j#*:}"; j="${j%%:*}"
    if [[ "$(q "$PLAN" "' '.join(sorted(d['jobs']['$j']['needs']))")" != "$w" ]]; then
      n=1
      if [[ -z "$w" ]]; then why "$(t "lint hech kimni kutmasin — needs: [] (pipeline boshlanishi bilan)" "lint ҳеч кимни кутмасин — needs: [] (pipeline бошланиши билан)")"
      else got="$(q "$PLAN" "' '.join(d['jobs']['$j']['needs']) or '—'")"; why "$(t "$j faqat «$w» ni kutsin (needs), hozir: «$got»" "$j фақат «$w» ни кутсин (needs), ҳозир: «$got»")"; fi
    fi
  done
  [[ $n -eq 0 ]] && [[ "$(q "$(y2j "$f")" 'd.get("stages")')" != "['build', 'test', 'deploy']" ]] && why "$(t "stages oʻzgarmasin — needs stage larni bekor qilmaydi, faqat kutishni qisqartiradi" "stages ўзгармасин — needs stage ларни бекор қилмайди, фақат кутишни қисқартиради")"
}

chk_C7() {
  need_setup || return
  local f="$CI/c7/.gitlab-ci.yml" r j lines orig
  need_ci "$f" || return
  r="$(sim resolved "$f")"
  [[ "$(q "$r" 'json.dumps({k:v for k,v in d.items() if not k.startswith(".")}, sort_keys=True)')" == "$(cat "$ST/c7.resolved")" ]] \
    || { why "$(t "c7: natijaviy (extends dan keyingi) konfiguratsiya aslidan farq qiladi — xatti-harakat oʻzgarmasin" "c7: натижавий (extends дан кейинги) конфигурация аслидан фарқ қилади — хатти-ҳаракат ўзгармасин")"; return; }
  for j in deploy-dev deploy-stage deploy-prod; do
    [[ "$(q "$(y2j "$f")" "str(d['$j'].get('extends',''))")" == *.* ]] || why "$(t "$j: extends: .shablon (nuqta bilan boshlanadigan yashirin job) dan foydalanmayapti" "$j: extends: .shablon (нуқта билан бошланадиган яширин job) дан фойдаланмаяпти")"
  done
  lines="$(grep -cvE '^[[:space:]]*(#|$)' "$f")"; orig="$(st_get C7L)"
  (( lines * 10 <= orig * 7 )) || why "$(t "c7: $lines qator (aslida $orig) — kamida 30% qisqarsin: umumiy qism shablonga" "c7: $lines қатор (аслида $orig) — камида 30% қисқарсин: умумий қисм шаблонга")"
}

chk_C8() {
  need_setup || return
  local f="$CI/c8/.gitlab-ci.yml"
  need_ci "$f" || return
  [[ "$(q "$(y2j "$f")" '"workflow" in d')" == True ]] || { why "$(t "workflow: rules yoʻq — pipeline turini workflow hal qiladi" "workflow: rules йўқ — pipeline турини workflow ҳал қилади")"; return; }
  expect_jobs "$f" mr "test build"
  expect_jobs "$f" push:feature/login:mr ""
  expect_jobs "$f" push:feature/login "test build"
  expect_jobs "$f" push:main "test build deploy"
  expect_jobs "$f" tag:v1.0.0 "test build"
}

chk_C9() {
  need_setup || return
  local f="$CI/c9/.gitlab-ci.yml" r
  need_ci "$f" || return
  r="$(sim resolved "$f")"
  [[ "$(q "$r" '" ".join(sorted(k for k in d if not k.startswith(".")))')" == "build deploy install test" ]] || { why "$(t "c9: job lar toʻplami oʻzgargan" "c9: job лар тўплами ўзгарган")"; return; }
  pyd "$r" '
def ps(x): return [p.rstrip("/") for p in (x or {}).get("paths", [])]
def cs(j):
    c = d[j].get("cache") or []
    return c if isinstance(c, list) else [c]
bad = [j for j in d if "node_modules" in ps(d[j].get("artifacts"))]
print("ART_NM" if bad else "")
ok = all(any("node_modules" in ps(c) and "package-lock.json" in ((c.get("key") or {}).get("files", []) if isinstance(c.get("key"), dict) else []) for c in cs(j)) for j in ("install", "build", "test"))
print("" if ok else "NO_CACHE")
print("CACHE_DIST" if any("dist" in ps(c) for j in d for c in cs(j)) else "")
print("" if "dist" in ps(d["build"].get("artifacts")) and (d["build"].get("artifacts") or {}).get("expire_in") else "NO_ART")
n = d["deploy"].get("needs") or []
print("" if any((x if isinstance(x, str) else x.get("job")) == "build" for x in n) or "build" in (d["deploy"].get("dependencies") or []) else "NO_NEEDS")
' > "$ST/c9.out"
  grep -q ART_NM "$ST/c9.out" && why "$(t "node_modules artifact sifatida uzatilmasin (har pipeline da yuzlab MB yuklanadi) — bu cache ning ishi" "node_modules artifact сифатида узатилмасин (ҳар pipeline да юзлаб MB юкланади) — бу cache нинг иши")"
  grep -q NO_CACHE "$ST/c9.out" && why "$(t "install, build, test: cache — paths: [node_modules/], key: files: [package-lock.json]" "install, build, test: cache — paths: [node_modules/], key: филес: [package-lock.json]")"
  grep -q CACHE_DIST "$ST/c9.out" && why "$(t "dist/ cache da boʻlmasin — cache kafolatlanmaydi, build natijasi — artifact" "dist/ cache да бўлмасин — cache кафолатланмайди, build натижаси — artifact")"
  grep -q NO_ART "$ST/c9.out" && why "$(t "build: artifacts: paths: [dist/] va expire_in" "build: artifacts: paths: [dist/] ва expire_in")"
  grep -q NO_NEEDS "$ST/c9.out" && why "$(t "deploy build artifact ini olsin: needs: [build]" "deploy build artifact ини олсин: needs: [build]")"
}

chk_C10() {
  need_setup || return
  need_answer C10 || return
  local k v want n=0
  for k in a b c d e; do
    v="$(grep -oiE "(^|[^a-z])${k}[[:space:]]*=[[:space:]]*[a-z-]+" <<<"$ANSWER" | head -1 | sed 's/.*=[[:space:]]*//' | tr '[:upper:]' '[:lower:]')"
    want="$(st_get "C10_$k")"
    [[ "$v" == "$want" ]] || n=$((n + 1))
  done
  [[ $n -eq 0 ]] || why "$(t "C10: $n ta stsenariy notoʻgʻri (format: a=saas b=omnibus …; variantlar: saas, omnibus, docker, hybrid, ha)" "C10: $n та стсенарий нотўғри (формат: а=saas б=omnibus …; вариантлар: saas, omnibus, docker, hybrid, ha)")"
}

# ================================================================ SETUP
g_c1() {
  local n i
  n=$((2 + RANDOM % 3))
  {
    cat <<'EOF'
# FBA shop — asosiy pipeline
stages:
  - lint
  - build
  - test
  - package
  - deploy

default:
  image: node:22-alpine

.node-cache:
  cache:
    key:
      files: [package-lock.json]
    paths: [node_modules/]

eslint:
  stage: lint
  extends: .node-cache
  script:
    - npm ci
    - npx eslint .

build:
  stage: build
  extends: .node-cache
  script:
    - npm ci
    - npm run build
  artifacts:
    paths: [dist/]
    expire_in: 1 week
EOF
    for i in $(seq 1 "$n"); do
      printf '\ntest-shard-%s:\n  stage: test\n  extends: .node-cache\n  script:\n    - npm ci\n    - npx jest --shard=%s/%s\n' "$i" "$i" "$n"
    done
    cat <<'EOF'

docker-image:
  stage: package
  image: docker:27
  script:
    - docker build -t "$CI_REGISTRY_IMAGE:$CI_COMMIT_SHORT_SHA" .

deploy-prod:
  stage: deploy
  script:
    - ./deploy.sh production
  when: manual
EOF
  } > "$CI/c1/.gitlab-ci.yml"
  st_set C1S 5; st_set C1J $((n + 4))
}

g_c2() {
  python3 -I - "$CI/c2/deploys.csv" "$ST/state" <<'PY'
import datetime as dt, random, statistics, sys
r = random.Random()
n = r.choice([13, 15, 17, 19, 21])
fails = r.choice([3, 5]) if n < 17 else r.choice([3, 5, 7])
start = dt.datetime(2026, 9, 7, 9, 0)
rows, leads, mttrs = [], [], []
days = sorted(r.sample(range(28), n))
fail_idx = set(r.sample(range(n), fails))
for i, dday in enumerate(days):
    dep = start + dt.timedelta(days=dday, hours=r.randint(1, 8), minutes=r.choice([0, 10, 20, 30, 40, 50]))
    lead_h = r.choice([3, 5, 7, 9, 14, 20, 26, 31, 40, 52, 66, 75])
    com = dep - dt.timedelta(hours=lead_h, minutes=r.choice([0, 30]))
    leads.append((dep - com).total_seconds() / 3600)
    if i in fail_idx:
        m = r.choice([18, 25, 34, 47, 62, 85, 120, 160, 240])
        res = dep + dt.timedelta(minutes=m)
        mttrs.append(m)
        rows.append((i + 101, com, dep, "failed", res))
    else:
        rows.append((i + 101, com, dep, "success", None))
f = "%Y-%m-%d %H:%M"
with open(sys.argv[1], "w") as o:
    o.write("deploy_id,commit_at,deployed_at,result,restored_at\n")
    for i, c, d_, s, re_ in rows:
        o.write(f"{i},{c.strftime(f)},{d_.strftime(f)},{s},{re_.strftime(f) if re_ else ''}\n")
with open(sys.argv[2], "a") as st:
    st.write(f"D_deploys_per_week={n / 4:.2f}\n")
    st.write(f"D_lead_time_hours={statistics.median(leads):.1f}\n")
    st.write(f"D_change_failure_rate={fails / n * 100:.1f}\n")
    st.write(f"D_mttr_minutes={statistics.median(mttrs):.0f}\n")
PY
  printf '# 2026-09-07 … 2026-10-04 (4 hafta) davridagi deploy lar boʻyicha:\ndeploys_per_week =\nlead_time_hours =\nchange_failure_rate =\nmttr_minutes =\n' > "$CI/c2/dora.txt"
}

g_c3() {
  mkdir -p "$CI/c3/app"
  printf 'def add(a, b):\n    return a + b\n' > "$CI/c3/app/calc.py"
  printf 'from calc import add\n\n\ndef test_add():\n    assert add(2, 3) == 5\n' > "$CI/c3/app/test_calc.py"
  printf 'pytest==8.3.3\nruff==0.7.1\n' > "$CI/c3/requirements.txt"
  printf '# Bu yerga .gitlab-ci.yml yozing (topshiriq: %s --task C3)\n' "$PROG" > "$CI/c3/README.md"
}

g_c4() {
  cat > "$CI/c4/.gitlab-ci.yml" <<'EOF'
stages: [build, test, deploy]

default:
  image: python:3.12-slim

build:
  stage: build
  script:
    - pip install build
    - python -m build --outdir dist/
  artifact:
    paths: [dist/]
    expire_in: 1 week

lint:
  stage: test
  script:
    - pip install ruff
	- ruff check .

unit:
  stage: tests
  script:
    - pip install pytest
    - pytest -q

integration:
  stage: test
  needs: [biuld]
  scripts:
    - pip install dist/*.whl
    - python -m shop.selftest

deploy:
  stage: deploy
  script:
    - ./deploy.sh staging
  rules:
    - if: $CI_COMMIT_BRANCH = "main"
EOF
}

g_c5() {
  cat > "$CI/c5/.gitlab-ci.yml" <<'EOF'
# Talablar: ./gitlab-part1-lab.sh --task C5
stages: [test, build, deploy, report]

test:
  stage: test
  image: python:3.12-slim
  script:
    - pytest -q

build-image:
  stage: build
  image: docker:27
  script:
    - docker build -t "shop:$CI_COMMIT_SHORT_SHA" .

deploy-staging:
  stage: deploy
  script:
    - ./deploy.sh staging
  environment: staging

deploy-prod:
  stage: deploy
  script:
    - ./deploy.sh production
  environment: production

nightly-report:
  stage: report
  script:
    - ./report.sh --since 24h
EOF
}

g_c6() {
  cat > "$CI/c6/.gitlab-ci.yml" <<'EOF'
# Monorepo: api/ va web/. Hozir hamma narsa stage boʻyicha navbat kutadi:
# web ning sekin build i (12 daqiqa) api ning test va deploy ini ham ushlab turadi.
stages: [build, test, deploy]

default:
  image: alpine:3.20

lint:
  stage: test
  script: ["echo lint 1m"]

build-api:
  stage: build
  script: ["echo build api 2m"]

build-web:
  stage: build
  script: ["echo build web 12m"]

test-api:
  stage: test
  script: ["echo test api 3m"]

test-web:
  stage: test
  script: ["echo test web 4m"]

deploy-api:
  stage: deploy
  script: ["echo deploy api"]

deploy-web:
  stage: deploy
  script: ["echo deploy web"]
EOF
}

g_c7() {
  local e
  {
    printf '# Uchta deploy job — deyarli bir xil. Takrorlanishni olib tashlang (xatti-harakat oʻzgarmasin).\nstages: [deploy]\n'
    for e in dev stage prod; do
      cat <<EOF

deploy-$e:
  stage: deploy
  image: alpine:3.20
  variables:
    APP: shop
    REGION: tashkent-1
    TARGET_ENV: $e
  before_script:
    - apk add --no-cache curl openssh-client
    - mkdir -p ~/.ssh && chmod 700 ~/.ssh
  script:
    - ./deploy.sh "\$APP" "\$TARGET_ENV" "\$REGION"
    - curl -fsS "https://\$TARGET_ENV.shop.fba.uz/health"
  environment:
    name: $e
    url: https://$e.shop.fba.uz
  retry: 1
  timeout: 15m
EOF
      case $e in
        dev) printf '  rules:\n    - if: $CI_COMMIT_BRANCH\n' ;;
        stage) printf '  rules:\n    - if: $CI_COMMIT_BRANCH == "main"\n' ;;
        prod) printf '  rules:\n    - if: $CI_COMMIT_TAG\n      when: manual\n      allow_failure: false\n' ;;
      esac
    done
  } > "$CI/c7/.gitlab-ci.yml"
  sim resolved "$CI/c7/.gitlab-ci.yml" | python3 -I -c 'import json,sys; d=json.load(sys.stdin); print(json.dumps({k:v for k,v in d.items() if not k.startswith(".")}, sort_keys=True))' > "$ST/c7.resolved"
  st_set C7L "$(grep -cvE '^[[:space:]]*(#|$)' "$CI/c7/.gitlab-ci.yml")"
}

g_c8() {
  cat > "$CI/c8/.gitlab-ci.yml" <<'EOF'
# Muammo: feature branch ga push qilinganda MR ochiq boʻlsa — ikki pipeline (branch + MR),
# MR pipeline esa umuman yaratilmaydi. Talablar: ./gitlab-part1-lab.sh --task C8
stages: [test, build, deploy]

default:
  image: alpine:3.20

test:
  stage: test
  script: ["echo test"]

build:
  stage: build
  script: ["echo build"]

deploy:
  stage: deploy
  script: ["echo deploy"]
  rules:
    - if: $CI_COMMIT_BRANCH == "main"
EOF
}

g_c9() {
  cat > "$CI/c9/.gitlab-ci.yml" <<'EOF'
# Pipeline sekin: har job 400 MB node_modules ni artifact sifatida yuklab oladi,
# deploy esa ba'zan boʻsh dist/ bilan chiqadi.
stages: [install, build, test, deploy]

default:
  image: node:22-alpine

install:
  stage: install
  script:
    - npm ci
  artifacts:
    paths: [node_modules/]
    expire_in: 1 day

build:
  stage: build
  script:
    - npm run build
  cache:
    key: dist
    paths: [dist/]

test:
  stage: test
  script:
    - npm test

deploy:
  stage: deploy
  script:
    - ./deploy.sh dist/
  cache:
    key: dist
    paths: [dist/]
EOF
}

g_c10() {
  python3 -I - "$CI/c10/stsenariylar.md" "$ST/state" <<'PY'
import random, sys
S = [
 ("saas", "Startap: 9 dasturchi, alohida DevOps muhandisi yoʻq. Kod bulutda saqlanishiga hech qanday cheklov yoʻq. Server sotib olish va yangilash bilan shugʻullanishni xohlamaydi."),
 ("omnibus", "Bank: 350 dasturchi. Qonun boʻyicha kod va CI loglari faqat oʻz data-markazida. Bitta Linux admin bor, Kubernetes yoʻq. Kunlik zaxira nusxa yetarli, qisqa toʻxtashlar (yangilash vaqtida) maqbul."),
 ("hybrid", "Telekom: 4 500 dasturchi, GitLab toʻxtashi ishni butunlay toʻxtatadi. Kuchli Kubernetes jamoasi bor va yuklama oʻzgaruvchan qismlarni (webservice, sidekiq) avtomatik kengaytirmoqchi."),
 ("docker", "Oʻquv stend: bitta noutbukda GitLab va runner ni oʻrganish, tajriba qilish va keyin hammasini bir buyruq bilan oʻchirib tashlash."),
 ("ha", "Davlat tizimi: 3 500 dasturchi, oʻz data-markazi, toʻxtash qabul qilinmaydi. Kubernetes tajribasi yoʻq, jamoa klassik Linux serverlarni boshqaradi."),
]
r = random.Random(); r.shuffle(S)
with open(sys.argv[1], "w") as o:
    o.write("# C10 · Qaysi oʻrnatish usuli?\n\nHar stsenariy uchun bittasini tanlang: `saas`, `omnibus`, `docker`, `hybrid`, `ha`.\n")
    o.write("(`omnibus` — bitta Linux server, Linux package; `ha` — koʻp serverli HA reference architecture; `hybrid` — Cloud Native Hybrid, Kubernetes + VM; `docker` — bitta konteyner; `saas` — gitlab.com)\n\n")
    for k, (a, t) in zip("abcde", S):
        o.write(f"**{k})** {t}\n\n")
    o.write("Javob: `~/gitlab-lab/javoblar1.txt` → `C10: a=… b=… c=… d=… e=…`\n")
with open(sys.argv[2], "a") as st:
    for k, (a, _) in zip("abcde", S):
        st.write(f"C10_{k}={a}\n")
PY
}

setup_C() {
  command -v python3 >/dev/null || { bad "$(t "python3 yoʻq: sudo apt install -y python3 python3-yaml / sudo dnf install -y python3 python3-pyyaml" "python3 йўқ: sudo apt install -y python3 python3-yaml / sudo dnf install -y python3 python3-pyyaml")"; exit 1; }
  if ! python3 -I -c 'import yaml' 2>/dev/null; then
    if command -v docker >/dev/null 2>&1 && docker info >/dev/null 2>&1; then
      warn "$(t "python3-yaml yoʻq — YAML ni docker orqali oʻqiymiz ($YQ_IMG). Tezroq: sudo apt install -y python3-yaml" "python3-yaml йўқ — YAML ни docker орқали ўқиймиз ($YQ_IMG). Тезроқ: sudo apt install -y python3-yaml")"
      docker pull -q "$YQ_IMG" >/dev/null 2>&1 || { bad "$(t "$YQ_IMG yuklab boʻlmadi" "$YQ_IMG юклаб бўлмади")"; exit 1; }
    else
      bad "$(t "YAML oʻquvchi yoʻq: sudo apt install -y python3-yaml (Rocky: sudo dnf install -y python3-pyyaml)" "YAML ўқувчи йўқ: sudo apt install -y python3-yaml (Роскй: sudo dnf install -y python3-pyyaml)")"; exit 1
    fi
  fi
  rm -rf "$CI" "$ST"; mkdir -p "$ST" "$CI"/c{1,2,3,4,5,6,7,8,9,10}
  touch "$ST/state"
  g_c1; g_c2; g_c3; g_c4; g_c5; g_c6; g_c7; g_c8; g_c9; g_c10
  mkdir -p "$GL"
  local k
  [[ -f "$ANS" ]] || printf '# GitLab · 1-qism javoblari\n' > "$ANS"
  for k in C1 C10; do grep -q "^$k:" "$ANS" 2>/dev/null || printf '%s:\n' "$k" >> "$ANS"; done
  head1 "$(t "GitLab · 1-qism — muhit tayyor" "GitLab · 1-қисм — муҳит тайёр")"
  ok "~/gitlab-lab/ci/c1 … c10"
  ok "~/gitlab-lab/javoblar1.txt (C1, C10)"
  say "$(t "Simulyator:" "Симулятор:") ${C_B}$PROG --plan ~/gitlab-lab/ci/c5/.gitlab-ci.yml tag:v2.3.1${C_0}"
  say "$(t "Keyingi qadam:" "Кейинги қадам:") ${C_B}$PROG --task C1${C_0}"
}

do_plan() {  # --plan FILE EVENT
  local f="${1:-}" e="${2:-}" out
  [[ -n "$f" && -n "$e" ]] || { say "$PROG --plan FILE mr|push:BRANCH|push:BRANCH:mr|tag:TAG|schedule|web"; exit 2; }
  ev "$e" >/dev/null || { bad "$(t "hodisa notoʻgʻri" "ҳодиса нотўғри"): $e (mr | push:main | push:feature/x:mr | tag:v1.2.3 | schedule | web)"; exit 2; }
  mkdir -p "$ST"
  out="$(sim plan "$f" "$(ev "$e")")" || { bad "$(t "YAML xatosi" "YAML хатоси"): $(head -1 "$ST/y2j.err" 2>/dev/null)"; exit 1; }
  head1 "$(t "Simulyatsiya" "Симуляция") · $(EVNAME "$e") · ${f/#$HOME/\~}"
  python3 -I -c '
import json, sys
d = json.loads(sys.argv[1])
for e in d["errors"]:
    print("  ✗ " + e)
if not d["created"]:
    print("  — " + sys.argv[2]); sys.exit()
st = {}
for n, j in d["jobs"].items():
    st.setdefault(j["stage"], []).append((n, j))
for s, js in sorted(st.items(), key=lambda x: d["stages"].index(x[0]) if x[0] in d["stages"] else 99):
    print(f"  [{s}]")
    for n, j in js:
        extra = []
        if j["when"] != "on_success": extra.append(j["when"])
        if j["allow_failure"]: extra.append("allow_failure")
        if j["needs"]: extra.append("needs: " + ", ".join(j["needs"]))
        if j["environment"]: extra.append("env: " + str(j["environment"]))
        print(f"     • {n}" + ("   (" + "; ".join(extra) + ")" if extra else ""))
' "$out" "$(t "pipeline yaratilmaydi" "pipeline яратилмайди")"
}

# ================================================================ CHECK RUNNER
valid_id() { local x; for x in "${TASKS[@]}"; do [[ "$x" == "$1" ]] && return 0; done; return 1; }
die_bad_id() { bad "$(t "notoʻgʻri topshiriq raqami" "нотўғри топшириқ рақами"): $1 (C1–C10)"; exit 2; }

do_setup() {
  case "${1:-}" in
    C|c) setup_C ;;
    *) bad "--setup C"; exit 2 ;;
  esac
}

do_clean() {
  rm -rf "$CI" "$ST" "$ANS"
  ok "$(t "1-qism: ~/gitlab-lab/ci va javoblar1.txt oʻchirildi" "1-қисм: ~/gitlab-lab/ci ва javoblar1.txt ўчирилди")"
}

check_one() {
  local id="$1" title r
  REASONS=(); CHK_NOTE=""
  "chk_$id"
  title="$(task_text "$id" | head -1)"
  if [[ ${#REASONS[@]} -eq 0 ]]; then
    ok "${C_B}$id${C_0}  $title"
    [[ -n "$CHK_NOTE" ]] && say "      ${C_DIM}$CHK_NOTE${C_0}"
    return 0
  fi
  bad "${C_B}$id${C_0}  $title"
  for r in "${REASONS[@]:0:6}"; do say "      ${C_DIM}→${C_0} ${r//$HOME/\~}"; done
  return 1
}

do_check() {
  local sel="${1:-all}" ids_=() id pass=0 total=0 proof
  case "${sel^^}" in
    ALL|C) ids_=("${TASKS[@]}") ;;
    *) valid_id "${sel^^}" || die_bad_id "$sel"; ids_=("${sel^^}") ;;
  esac
  mkdir -p "$ST"
  head1 "$(t "Tekshiruv" "Текширув") · $ME@$(hostname) · $(date '+%F %T')"
  for id in "${ids_[@]}"; do
    total=$((total + 1))
    check_one "$id" && pass=$((pass + 1))
  done
  if [[ ${#ids_[@]} -gt 1 ]]; then
    proof="$(printf '%s|%s|%s|%s|%s' "$ME" "$(hostname)" "$(date +%F)" "$pass/$total" "$LAB_ID" | sha256sum | cut -c1-10)"
    say ""
    say "${C_B}$(t "Natija" "Натижа"): $pass/$total${C_0}   ${C_DIM}$(t "kod" "код"): $proof${C_0}"
    mkdir -p "$STATE_DIR"
    printf '%s %s %s %s/%s %s %s\n' "$(date '+%F %T')" "$ME" "$(hostname)" "$pass" "$total" "$proof" "$LAB_ID" >> "$STATE_DIR/labs.log"
  fi
  [[ $pass -eq $total ]]
}

show_task() {
  local id="${1^^}"
  valid_id "$id" || die_bad_id "$1"
  head1 "$id"; task_text "$id"; say ""
  say "${C_DIM}$(t "Maslahat:" "Маслаҳат:") $PROG --hint $id   ·   $(t "Tekshirish:" "Текшириш:") $PROG --check $id${C_0}"
}

show_hint() {
  local id="${1^^}"
  valid_id "$id" || die_bad_id "$1"
  head1 "$(t "Maslahat" "Маслаҳат") · $id"; task_hint "$id"; say ""
}

list_tasks() {
  head1 "$(t "Topshiriqlar — GitLab CI/CD · 1-qism" "Топшириқлар — GitLab CI/CD · 1-қисм")"
  local id
  for id in "${TASKS[@]}"; do printf '  %s%-4s%s %s\n' "$C_B" "$id" "$C_0" "$(task_text "$id" | head -1)"; done
  say ""
  say "${C_DIM}C1–C4 — $(t "CI/CD nazariyasi (29-dars)" "CI/CD назарияси (29-дарс)"); C5–C10 — $(t "imkoniyatlar va oʻrnatish (30-dars)" "имкониятлар ва ўрнатиш (30-дарс)"); ★ — $(t "murakkab" "мураккаб")${C_0}"
}

usage() {
  cat <<EOF
${C_B}Fido-Biznes Academy · GitLab CI/CD · 1-qism lab${C_0}  v$LAB_VERSION

  $PROG --setup C           $(t "muhitni tayyorlash (~/gitlab-lab/ci)" "муҳитни тайёрлаш (~/gitlab-lab/ci)")
  $PROG --clean             $(t "1-qism fayllarini oʻchirish" "1-қисм файлларини ўчириш")
  $PROG --list              $(t "topshiriqlar roʻyxati" "топшириқлар рўйхати")
  $PROG --task C3           $(t "topshiriq matni" "топшириқ матни")
  $PROG --hint C3           $(t "maslahat" "маслаҳат")
  $PROG --check C3          $(t "bitta topshiriqni tekshirish" "битта топшириқни текшириш")
  $PROG --check C|all       $(t "hammasini tekshirish" "ҳаммасини текшириш")
  $PROG --plan FILE EVENT   $(t "qaysi job lar ishlaydi" "қайси job лар ишлайди"): mr | push:main | push:feature/x:mr | tag:v1.2.3 | schedule
  $PROG --kirill …          $(t "kirill yozuvida (yoki FBA_YOZUV=cyrl)" "кирилл ёзувида (ёки FBA_YOZUV=cyrl)")
EOF
}

# ================================================================ MAIN
ARGS=()
for a in "$@"; do
  case "$a" in
    --kirill|--cyrl|-k) SC=cyrl ;;
    --lotin|--latn) SC=latn ;;
    *) ARGS+=("$a") ;;
  esac
done
set -- "${ARGS[@]+"${ARGS[@]}"}"

case "${1:-}" in
  --setup|setup) do_setup "${2:-}" ;;
  --clean|clean) do_clean ;;
  --list|list) list_tasks ;;
  --task|task) [[ -n "${2:-}" ]] || { usage; exit 2; }; show_task "$2" ;;
  --hint|hint) [[ -n "${2:-}" ]] || { usage; exit 2; }; show_hint "$2" ;;
  --check|check) do_check "${2:-all}" ;;
  --plan|plan) do_plan "${2:-}" "${3:-}" ;;
  ""|-h|--help|help) usage ;;
  *) usage; exit 2 ;;
esac
