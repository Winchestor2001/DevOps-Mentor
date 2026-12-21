# DevOps kursi — toʻliq prezentatsiyalar rejasi

**Tamoyil:** DevOps muhandisiga kerak boʻladigan barcha mavzular boʻyicha prezentatsiyalar ketma-ket tayyorlanadi. Qaysi darsni oʻtish yoki oʻtkazib yuborishni **kurs mentori oʻzi hal qiladi**: guruh darajasi, vaqt va bozor talabiga qarab.

Har dars — 2 soat (Dars A / Dars B formati), 1 ta deck (`slaydlar/<Modul>/*.html` → latn + cyrl PDF), lab bloki va uy vazifasi bilan. Slaydlar soni har darsda har xil boʻlishi mumkin.

---

## 1. Mentor uchun belgilar

| Belgi | Maʼnosi | Oʻtkazib yuborilsa |
|---|---|---|
| **A** — asosiy | Keyingi darslar unga tayanadi | Keyingi darslar buziladi — oʻtkazib yuborilmaydi |
| **Q** — qoʻshimcha | Chuqurlashtirish, kengaytirish | Hech narsa buzilmaydi |

**Qatʼiy qoida (pazl):** hech bir **A** dars **Q** darsga tayanmaydi. Q darsdagi buyruq yoki tushuncha keyingi A darsda kerak boʻlsa — u Q emas, A boʻladi yoki A darsda qayta tushuntiriladi. Har deck boshida «Kerak boʻladi: …» roʻyxati turadi — mentor shundan nimani oʻtkazib yubora olishini koʻradi.

Holat: ✅ tayyor · 🔧 tayyor, tuzatish kerak · 🆕 yangi.

---

## 2. Modullar ketma-ketligi

```
Kirish → Linux → Networking → Scripting → Git → Docker → CI/CD
       → Cloud (AWS) → IaC → Kubernetes → Monitoring → DevSecOps → Yakuniy loyiha
```

Nega shu tartib:
- **Networking** — Linux dan keyin: Docker tarmoqlari, K8s Ingress va AWS VPC unga tayanadi.
- **Scripting** — Networking dan keyin: Python bilan API chaqirish HTTP ni bilishni talab qiladi.
- **Cloud** — IaC dan **oldin** (tartib saqlanadi), lekin IaC Cloud ga bogʻliq emas: Terraform faqat akademiya Proxmox ida VM yaratadi.
- **Kubernetes** — Docker va Cloud dan keyin: image, registry, tarmoq va bulut tushunchalari kerak.
- **Monitoring** — K8s dan keyin: Prometheus K8s ichida va servislarda koʻrsatiladi.
- **DevSecOps** — oxirida: oldingi barcha bloklar (CI, image, IaC, K8s) ning xavfsizlik qatlami. Vositalar yangi, lekin obyektlar tanish.

---

## 3. Modullar va darslar

### 0 · Kirish — 1 dars
| # | Dars | Belgi | Holat |
|---|---|---|---|
| 1 | DevOps ga kirish | A | ✅ |

### 1 · Linux — 14 dars
| # | Dars | Belgi | Holat |
|---|---|---|---|
| 1 | Linux bilan ilk qadamlar | A | ✅ |
| 2 | Fayl tizimi va paketlar | A | ✅ |
| 3 | Fayllar va oqimlar | A | ✅ |
| 4 | Matn bilan ishlash | A | ✅ |
| 5 | Foydalanuvchilar va huquqlar | A | ✅ |
| 6 | Jarayonlar | A | ✅ |
| 7 | Tarmoq (Linux darajasida) | A | ✅ |
| 7+ | **SSH va kalitlar**: `ssh-keygen`, `~/.ssh/config`, `scp`/`rsync`, `sshd` ni himoyalash, `fail2ban` | A | 🆕 — Dars 10 (zaxira) SSH ni ishlatadi, lekin hech qayerda oʻrgatilmagan |
| 8 | Bash skriptlar | A | 🔧 jadvalga alohida kun sifatida kiritish |
| 9 | Cron | A | ✅ |
| 10 | Arxivlash va zaxira | A | ✅ |
| 11 | systemd | A | ✅ |
| 12 | Disklar, LVM, RAID | Q | ✅ |
| 13 | **Troubleshooting va unumdorlik**: load, `vmstat`, `iostat`, `free`, `dmesg`, kernel asoslari, `tmux` | Q | 🆕 |

### 2 · Networking — 5 dars 🆕
Linux · Dars 7 dagi (`ip`, `ping`, `ss`, DNS, firewall) mavzular **qayta oʻtilmaydi** — «eslatma» sifatida ishlatiladi.

| # | Dars | Belgi |
|---|---|---|
| 1 | OSI va TCP/IP, TCP vs UDP, portlar va soketlar, IP manzil va **CIDR / subnet** hisoblash | A |
| 2 | DNS chuqur (yozuv turlari, TTL, `dig`), HTTP/HTTPS, status kodlar, `curl -v` | A |
| 3 | **TLS sertifikatlar**: CA, zanjir, `openssl`, Letʼs Encrypt (`certbot`), muddati tugashi | A |
| 4 | **nginx chuqurroq**: health tekshiruv, sticky, load balancer, TLS bilan; NAT, VPN va CDN — tushuncha (nginx asoslari — `proxy_pass`, `upstream`, `weight`, `nginx -t` / `reload` — GitLab · Dars 7 da oʻtilgan, qayta oʻtilmaydi) | A |
| 5 | Tarmoq diagnostikasi: `tcpdump`, `mtr`, latency va bandwidth, «sayt sekin» tergovi | Q |

### 3 · Scripting — 4 dars 🆕
| # | Dars | Belgi |
|---|---|---|
| 1 | Bash chuqur: `set -euo pipefail`, `trap`, argumentlar va flaglar, logging, idempotent skript | A |
| 2 | Maʼlumot formatlari: JSON va `jq`, YAML va `yq`, `.env` fayllar, regex takrorlash | A |
| 3 | **Python avtomatlashtirish**: fayllar, `subprocess`, `requests` bilan API, CLI skript | A |
| 4 | Makefile, `shellcheck`, skriptlarni testlash (`bats`, `pytest`), avtomatlashtirish tafakkuri | Q |

### 4 · Git — 6 dars 🔧
Barcha 6 dars: tag va branch buyruqlari oʻz darsidan oldin chiqadigan joylarni tuzatish (foydalanuvchi shikoyati), HTML ga oʻtkazish.

| # | Dars | Belgi |
|---|---|---|
| 1 | Versiya nazorati va Git | A |
| 2 | Git ichida nima bor | A |
| 3 | Tarixni oʻqish | A |
| 4 | Xatoni bekor qilish | A |
| 5 | Branchlarni birlashtirish | A |
| 6 | Remote va jamoaviy ish | A |

### 5 · Docker — 9 dars + yakuniy lab 🔧
`DevOps-UZB/Docker/KETMA-KETLIK-AUDIT.md` boʻyicha tuzatishlar; Dars 1 HTML da tayyor.

| # | Dars | Belgi |
|---|---|---|
| 1 | Konteynerlarga kirish | A |
| 2 | Docker asoslari | A |
| 3 | Image lar va registry | A |
| 4 | Dockerfile | A |
| 5 | Konteynerlar va volume | A |
| 6 | Docker networking | A |
| 7 | Docker Compose | A |
| 8 | Debugging va troubleshooting | Q |
| 9 | Optimizatsiya va production | A — K8s, CI va DevSecOps unga tayanadi (teglar, digest, scratch) |
| 10 | Yakuniy lab + mini-loyiha (slaydsiz) | A |

### 6 · GitLab va CI/CD — 9 dars
| # | Dars | Belgi | Holat |
|---|---|---|---|
| 1 | GitLab ni Docker orqali koʻtarish | A | ✅ |
| 2 | GitLab ni Dockersiz oʻrnatish (Omnibus, `gitlab.rb`) | A | ✅ |
| 3 | Boshqaruv: guruh, token, zaxira, yangilash | A | ✅ |
| 4 | CI/CD nazariyasi (DORA), runner, birinchi pipeline | A | ✅ |
| 5 | Pipeline chuqurroq: `rules`, `workflow`, `needs`, variables, `cache` | A | ✅ |
| 6 | Image yigʻish, registry, environments, rollback, schedule + oraliq loyiha | A | ✅ |
| 7 | **Deploy strategiyalari**: blue-green, canary (ikki slot + nginx asoslari va vaznlari), smoke tekshiruv, himoyalangan teg (CE da approvals — tushuncha), semver (environments va rollback — GitLab Dars 6 da oʻtilgan) | A | ✅ |
| 8 | **GitHub Actions va Jenkins** — bir xil pipeline uch vositada (self-hosted runner, environment + reviewers, `Jenkinsfile`, credentials, `input`), taqqoslash | Q | ✅ |
| 9 | **Pipeline sifati**: test va coverage hisoboti, linting qatlamlari, monorepo (`changes` + child pipeline), tezlik (oʻlchash, `cache:policy`), `resource_group` | Q | ✅ |

### 7 · Cloud (AWS) — 8 dars 🆕
Lab — ikki muhitda: **akademiya lokal serveri** (AWS API emulyatsiyasi — LocalStack, S3 uchun MinIO; har darsda) va **haqiqiy AWS** (Free Tier, budjet ogohlantirishi 1-darsda majburiy). Lab skript ikkalasini ham tekshiradi: `--target local|aws`.

| # | Dars | Belgi |
|---|---|---|
| 1 | Bulut asoslari: regions va AZ, shared responsibility, **IAM** (user, role, policy, MFA), billing va **budjet** | A |
| 2 | **EC2**: AMI, instance turlari, key pair, **Security Groups**, user data, EBS | A |
| 3 | **VPC**: subnetlar (public/private), route tables, IGW, NAT gateway, VPC tarmogʻini sxemalash | A |
| 4 | **S3** va zaxira: bucket, policy, versioning, lifecycle; EBS snapshot, AWS Backup | A |
| 5 | **ELB + Auto Scaling**, Route 53, CloudFront | A |
| 6 | Boshqariladigan servislar: RDS, DynamoDB, Secrets Manager, CloudWatch (loglar va metrikalar) | A |
| 7 | Serverless va xabarlar: Lambda, SQS/SNS, ECS/EKS ga umumiy qarash; Well-Architected va xarajatlarni boshqarish | Q |
| 8 | **Bulut arxitekturasi** (lab siz — deck + sayt): servis spektri, stateless, HA va DR (RPO/RTO, 4 strategiya), uch qatlamli va asinxron andoza, trade-off, multi-region va lock-in, ADR | A |

### 8 · IaC — 7 dars 🆕
Lab — **faqat Proxmox** (`bpg/proxmox`): har oʻquvchiga alohida API token, pool va VMID diapazoni; shablon VM (cloud-init) — mentor beradi. State — GitLab (`backend "http"`). Dars 1–2 da qoʻshimcha `--target local` (Proxmox siz mashq, `local_file`). AWS va boshqa providerlar IaC da ishlatilmaydi.

| # | Dars | Belgi |
|---|---|---|
|---|---|---|
| 1 | IaC nima, Terraform asoslari: provider (Proxmox), resource (VM clone), `init` / `plan` / `apply` / `destroy` | A |
| 2 | Variables, outputs, data sources, `locals`, `for_each` / `count`; cloud-init (ssh kalit, VM IP si) | A |
| 3 | **State**: state fayl, remote state (GitLab HTTP backend), state locking, `import` (VM), drift detection | A |
| 4 | **Modules** va muhitlar (dev/stage/prod), workspaces; Terraform ni CI da ishga tushirish | A |
| 5 | **Ansible** asoslari: inventory, ad-hoc buyruqlar, playbook, idempotency | A |
| 6 | Ansible roles, templates (Jinja2), handlers, Ansible Vault; Terraform + Ansible birga (Terraform → `inventory.ini`) | A |
| 7 | Shablon VM (`template = true`), statik IP, OpenTofu; **yakuniy lab**: Terraform + GitLab state + Ansible (nginx) | A |
| + | **Insident lab** (Bo‘lim 08, o‘qituvchi bilan ~2 soat; deck yo‘q — lab + sayt): 8 insident — state lock, drift, rename (`moved`), idempotentlik, tfstate tiklash (`import`), `sensitive`, provider versiyasi + lock fayl, nginx `validate:` + Vault. `--target local` (Proxmox siz), `iac-insident-lab.sh` | A |

### 9 · Kubernetes — 11 dars 🆕
Lab: **akademiya lokal serveri** — har oʻquvchiga alohida namespace yoki VM ichida `k3s`. EKS — faqat Cloud 7 dagi umumiy qarash.

| # | Dars | Belgi |
|---|---|---|
| 1 | K8s arxitekturasi, klaster oʻrnatish (`kind`), `kubectl` asoslari | A |
| 2 | **Pods**, YAML manifest, `kubectl apply/get/describe/logs/exec` | A |
| 3 | **Deployments** va ReplicaSets, rolling update, rollback | A |
| 4 | **Services** (ClusterIP, NodePort, LoadBalancer) va klaster DNS | A |
| 5 | **ConfigMaps va Secrets**, Namespaces | A |
| 6 | **Ingress** (nginx ingress controller), TLS (cert-manager) | A |
| 7 | Saqlash: Volumes, PV/PVC, StorageClass, **StatefulSets** | A |
| 8 | Probes (liveness/readiness/startup), resource requests/limits, **HPA** | A |
| 9 | DaemonSets, Jobs, CronJobs; **RBAC** | A |
| 10 | **Helm**: chart, values, release, rollback | A |
| 11 | **GitOps — ArgoCD**; Pod troubleshooting (CrashLoopBackOff, ImagePullBackOff, Pending) | A |

### 10 · Monitoring — 8 dars ✅
Har darsda: deck (latn+cyrl), lab (`--check`) va **loyiha zip** (`DevOps-UZB/Monitoring/projects/<N>-*.zip`); modul oxirida **insident zip** (`projects/incident.zip`, 10 ta buzilgan joy). Dars 7 — Q: boshqa darslar unga tayanmaydi.
| # | Dars | Belgi |
|---|---|---|
| 1 | Observability: metrikalar, loglar, treyslar; **SLI, SLO, SLA, error budget** | A |
| 2 | **Prometheus**: arxitektura, scrape, exporterlar (node, blackbox — uptime checks) | A |
| 3 | PromQL va recording rules | A |
| 4 | **Grafana**: datasource, dashboardlar, «yaxshi dashboard» qoidalari | A |
| 5 | **Alertmanager**: alert qoidalari, routing, on-call (Telegram/Slack) | A |
| 6 | **Loglar**: Loki + Alloy; ELK Stack — umumiy qarash | A |
| 7 | **Treyslar**: OpenTelemetry, Tempo; K8s monitoringi (kube-prometheus-stack) | Q |
| 8 | Incident response, **postmortem**, capacity planning, chaos engineering | A |

### 11 · DevSecOps — 7 dars ✅
Yangi obyekt yoʻq — oldingi bloklardagi CI, image, IaC, K8s xavfsizlik nuqtai nazaridan. Har darsda: deck (latn+cyrl), lab (`--check`) va **loyiha zip** (`DevOps-UZB/DevSecOps/projects/<N>-*.zip`); modul oxirida **insident zip** (`projects/incident.zip`, 10 ta nosozlik). Dars 7 — Q: boshqa darslar unga tayanmaydi.


| # | Dars | Belgi |
|---|---|---|
| 1 | DevSecOps va shift-left: threat modeling, OWASP Top 10, xavfsizlik pipeline da qayerda turadi | A |
| 2 | **Sirlarni boshqarish**: HashiCorp Vault (KV, dinamik sirlar), CI va K8s bilan; secret scanning (`gitleaks`) | A |
| 3 | **SAST va SCA** CI da: Semgrep, SonarQube, dependency scanning; quality gate | A |
| 4 | **Container va supply chain**: Trivy, SBOM, `cosign` imzolash, SLSA; registry siyosatlari | A |
| 5 | **IaC xavfsizligi**: `checkov`, `tfsec`/`trivy config`; **Policy as Code** (OPA / Kyverno) | A |
| 6 | **Kubernetes xavfsizligi**: Pod Security Standards, NetworkPolicy, RBAC audit, runtime (Falco) | A |
| 7 | **DAST** (OWASP ZAP), compliance va audit, xavfsiz pipeline loyihasi | Q |

### 12 · Yakuniy loyiha — 2 kun
Kod → GitLab CI (test + SAST + image skan) → registry → Terraform (Proxmox) → K8s (Helm + ArgoCD) → monitoring + alert → postmortem hujjati. Himoya: arxitektura sxemasi, demo, bitta «sindirib-tuzatish» stsenariysi.

---

## 4. Hajm

| Modul | Darslar | Holat |
|---|---|---|
| Kirish | 1 | ✅ |
| Linux | 14 | 12 ✅ · 2 🆕 |
| Networking | 5 | 🆕 |
| Scripting | 4 | 🆕 |
| Git | 6 | 🔧 |
| Docker | 9 + lab | 🔧 |
| GitLab va CI/CD | 9 | ✅ |
| Cloud | 8 | 🆕 |
| IaC | 7 | 🆕 |
| Kubernetes | 11 | 🆕 |
| Monitoring | 8 | ✅ |
| DevSecOps | 7 | ✅ |
| **Jami** | **≈ 90 dars** (≈ 45 kun, haftada 1 kun → ≈ 10 oy) | 49 tayyor · 41 yangi |

Faqat **A** darslar bilan — taxminan 75 dars (≈ 8.5 oy). Mentor Q darslarni olib tashlab yoki ikki darsni bitta kunga siqib, kursni guruhga moslaydi.

---

## 5. Tayyorlash tartibi (qaysi biri birinchi)

Hozirgi guruh qayerda boʻlsa, undan **keyingi** blok birinchi tayyorlanadi; oldingi boʻshliqlar (Networking, Scripting, Linux SSH) keyingi guruh uchun parallel toʻldiriladi.

1. **Infratuzilma tugatish:** HTML → PDF tizimi (`slaydlar/`), kirill build xatosi, Docker Dars 1 lab skripti.
2. **Docker 2–9** ni HTML ga oʻtkazish + audit tuzatishlari.
3. **Git 1–6** — ketma-ketlikni tuzatish, HTML.
4. **CI/CD 7** (deploy strategiyalari) — GitLab blokini yopadi.
5. **Cloud 1–8** → 6. **IaC 1–7** → 7. **Kubernetes 1–11** → 8. **Monitoring 1–8** → 9. **DevSecOps 1–7**.
10. **Toʻldirish:** Linux SSH va Troubleshooting, Networking 1–5, Scripting 1–4, CI/CD 8–9.
11. Yakuniy loyiha topshiriqlari va baholash mezonlari.
12. Mavjud oʻqituvchi javoblarini (rus tili) oʻzbekchaga — lotin va kirill — tarjima qilish.

Har yangi modul uchun ish tartibi `CLAUDE.md` da: avval tushunchalar xaritasi (`tools/maps/<modul>.tsv`), keyin deck lar, keyin `tools/ketma_ketlik.py` tekshiruvi, keyin lab skript va oʻqituvchi javoblari.

---

## 6. Kelishilgan qarorlar (2026-11-10)

| Savol | Qaror | Rejaga taʼsiri |
|---|---|---|
| Cloud lab | Akademiya lokal serveri **va** AWS | Har dars lokal serverda bajariladi (LocalStack, MinIO). AWS — bir xil topshiriq haqiqiy bulutda; lab skript `--target local\|aws` |
| K8s lab | Akademiya lokal serveri | Klaster lokal serverda; har oʻquvchiga alohida namespace / `k3s` VM. Lab skript kubeconfig ni shu serverga sozlaydi |
| Lab skriptlar | Hozirgi format | `--setup` / `--task` / `--hint` / `--check` / `--reset`, obfuskatsiyalangan `lab/*.sh`, har modulga yakuniy lab |
| Til | Oʻzbek tili, **lotin va kirill** | Slaydlar — latn + cyrl PDF (allaqachon shunday). Lab skript matnlari — ikki yozuvda (allaqachon shunday). Oʻqituvchi javoblari (`*_answers.md`) — **yuritilmaydi** (2026-11-12 qarori) |

### Akademiya serveri uchun tayyorlash kerak
- Cloud: LocalStack + MinIO konteynerlari, har oʻquvchiga alohida port yoki endpoint.
- IaC: Proxmox da shablon VM (cloud-init, `qemu-guest-agent`, foydalanuvchi `ubuntu`, ssh kalit bilan kirish), har oʻquvchiga pool + API token (VM.Clone, VM.Allocate, VM.Config.*, Datastore.AllocateSpace, Pool.Audit — oʻz pool i ichida) va VMID diapazoni (≥ 22 ta); GitLab da `iac-state` loyihasi (har oʻquvchiga `api` token). Haqiqiy stendda sinalmagan.
- K8s: `k3s` klasteri (yoki VM lar), oʻquvchilar uchun namespace, RBAC va kvotalar; ichki registry.
- Monitoring va DevSecOps bloklari ham shu klasterda ishlaydi (Prometheus, Grafana, Vault, ArgoCD).
- Serverning resurs talablari va oʻquvchilar soni boʻyicha hisob — Cloud bloki boshlanishidan oldin.
