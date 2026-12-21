#!/usr/bin/env python3
"""RU sayt: site/ru/<modul>/index.html dagi «Файлы» blokini make_lab_zips.py ro'yxatidan yig'adi (faqat TITLES_RU da bor modullar).
Ishlatish: python3 tools/site_lab_files_ru.py [modul ...]   (zip lar avval tools/site_lab_files.py bilan site/<modul>/files/ ga nusxalangan bo'lsin)"""
import os, re, sys
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
src = open(os.path.join(R, "tools", "make_lab_zips.py")).read().split("for mod, folder, n, title")[0]
ns = {"__file__": os.path.join(R, "tools", "make_lab_zips.py")}; exec(src, ns)
TITLES_RU = {
 "gitlab": {1: "стенд GitLab", 2: "установка Omnibus (VM)", 3: "управление, бэкап, способ установки", 4: "Runner и первый pipeline",
            5: "rules, needs, variable, MR, cache", 6: "Package Registry, SSH-деплой, schedule", 7: "стратегии deploy: blue-green, canary", 8: "GitHub Actions и Jenkins", 9: "качество pipeline: отчёты, monorepo, child pipeline"},
 "iac": {1: "основы Terraform", 2: "variables, outputs, data, locals, for_each / count", 3: "state: remote (GitLab), import, drift",
         4: "модули, окружения, workspaces, CI", 5: "основы Ansible", 6: "roles, templates, handlers, Vault, Terraform → inventory", 7: "итоговая лаба"},
 "kubernetes": {1: "кластер и kubectl", 2: "Pod и манифест", 3: "Deployment, rolling update, rollback", 4: "Services и DNS", 5: "Namespace, ConfigMap, Secret",
                6: "Gateway API, TLS", 7: "PV/PVC, StatefulSet", 8: "Probes, resources, HPA", 9: "DaemonSet, Job, CronJob, RBAC", 10: "Helm",
                11: "GitOps (ArgoCD), troubleshooting", "final": "все темы модуля в одном"},
}
START, END = "<!--fayllar-->", "<!--/fayllar-->"
want = set(sys.argv[1:]) or set(TITLES_RU)
def size(n): return f"{n/1024:.1f} KB"
by = {}
for mod, folder, n, title, parts, pre, note in ns["L"]: by.setdefault(folder.lower(), []).append((n, parts))
for folder, items in by.items():
    if folder not in TITLES_RU or folder not in want: continue
    fd = os.path.join(R, "site", folder, "files"); cards = []
    for n, parts in items:
        name = f"{folder}-dars{n}-lab.zip" if n != "final" else f"{folder}-final-lab.zip"
        ids = ", ".join(f"{p[2][0]}–{p[2][-1]}" if len(p[2]) > 1 else p[2][0] for p in parts)
        lbl = f"Урок {n}" if n != "final" else "Итоговая лаба"
        cards.append(f'<div class="dl"><span class="dl-ic">ZIP</span><div class="dl-body"><b>{name}</b>'
                     f'<span>{lbl} — {TITLES_RU[folder][n]}. Задания: <code>{ids}</code>. Внутри: README, скрипт лабы, <code>check.sh</code>.</span>'
                     f'<small>{size(os.path.getsize(os.path.join(fd, name)))} · <code>unzip</code> → <code>README.md</code> → <code>./check.sh</code></small></div>'
                     f'<a class="dl-btn" href="../../{folder}/files/{name}" download>⬇ Скачать</a></div>')
    block = (f'{START}\n<details class="files" id="fayllar">\n<summary><h3>Файлы — проекты для лабы</h3></summary>\n'
             f'<p class="muted">Для каждого урока отдельный zip. Распакуйте, работайте по <code>README.md</code>, результат проверяйте сами через <code>./check.sh</code>.</p>\n'
             + "\n".join(cards) + f'\n</details>\n{END}\n')
    p = os.path.join(R, "site", "ru", folder, "index.html"); s = open(p, encoding="utf-8").read()
    if START in s: s = re.sub(re.escape(START) + ".*?" + re.escape(END) + "\n", lambda m: block, s, flags=re.S)
    else:
        i = s.find('<section class="sec'); s = s[:i] + block + "\n" + s[i:]
    open(p, "w", encoding="utf-8").write(s); print("ru", folder, len(cards))
