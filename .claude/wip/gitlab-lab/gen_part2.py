import re, sys
S = open("old/part1.src.sh", encoding="utf-8").read()

def sub(pat, rep, count=None, flags=0, must=True):
    global S
    new, n = re.subn(pat, rep, S, flags=flags)
    if must and n == 0:
        sys.exit(f"NO MATCH: {pat}")
    S = new

def lit(old, new, must=True):
    global S
    if must and old not in S:
        sys.exit(f"NO MATCH: {old!r}")
    S = S.replace(old, new)

# 1) task C10 bo'lagi: task_text, hint, chk, g_c10
sub(r"^    C10\) t .*\n", "", flags=re.M)          # task_text + hint entries (2 ta qator)
# chk_C10 funksiyasi
sub(r"^chk_C10\(\) \{\n.*?^\}\n\n", "", flags=re.M | re.S)
# g_c10 funksiyasi
sub(r"^g_c10\(\) \{\n.*?^\}\n\n", "", flags=re.M | re.S)

# 2) setup / ro'yxatlar
lit("TASKS=(C1 C2 C3 C4 C5 C6 C7 C8 C9 C10)", "TASKS=(C1 C2 C3 C4 C5 C6 C7 C8 C9)")
lit("c{1,2,3,4,5,6,7,8,9,10}", "c{1,2,3,4,5,6,7,8,9}")
lit("g_c8; g_c9; g_c10", "g_c8; g_c9")
lit("for k in C1 C10; do", "for k in C1; do")
lit('ok "~/gitlab-lab/ci/c1 … c10"', 'ok "~/gitlab-lab/ci/c1 … c9"')
lit('ok "~/gitlab-lab/javoblar1.txt (C1, C10)"', 'ok "~/gitlab-lab/javoblar2.txt (C1)"')
lit("(C1–C10)", "(C1–C9)")

# 3) nomlar / raqamlar
lit("gitlab-part1-lab.sh", "gitlab-part2-lab.sh")
lit('LAB_ID="fba-gitlab1"', 'LAB_ID="fba-gitlab2"')
lit('ANS="$GL/javoblar1.txt"', 'ANS="$GL/javoblar2.txt"')
lit('ST="$GL/.lab1"', 'ST="$GL/.lab2"')
lit("javoblar1", "javoblar2")
lit("1-qism — nazariya va .gitlab-ci.yml (C)", "2-qism — .gitlab-ci.yml va simulyator (C)")
lit("1-qism", "2-qism")
lit("1-қисм", "2-қисм")
lit("Роскй", "Rocky")
lit("(Rocky:", "(Rocky:", must=False)

# 4) ro'yxat izohi (dars raqamlari)
S = re.sub(r'say "\$\{C_DIM\}C1–C4 — .*?\n',
  'say "${C_DIM}C1–C4 — $(t "birinchi pipeline (GitLab · Dars 4)" "биринчи pipeline (GitLab · Дарс 4)"); C5–C9 — $(t "rules, needs, cache (GitLab · Dars 5)" "rules, needs, cache (GitLab · Дарс 5)"); ★ — $(t "murakkab" "мураккаб")${C_0}"\n', S, count=1, flags=re.S)

# 5) tekshiruv: qolgan eskirgan havolalar
for bad in ("C10", "c10", "29-dars", "30-dars", "1-qism", "javoblar1"):
    if bad in S:
        print("QOLDI:", bad, [i+1 for i,l in enumerate(S.split('\n')) if bad in l])
open("newlab/part2.src.sh", "w", encoding="utf-8").write(S)
print("part2 OK", len(S.split("\n")), "qator")
