# Estrutura do Projeto VIGIA

## 1. Visão Geral

O VIGIA é um sistema doméstico de monitoramento de quedas que combina dispositivos embarcados (Raspberry Pi 5) com serviços cloud. Na borda, o bootstrap gerencia pareamento BLE, Wi-Fi e identidade do device; o fall-detection captura vídeo, executa inferência YOLO e publica telemetria. Na cloud, a API .NET gerencia usuários, devices, alertas, OTA e integração FIWARE; a stack inclui Orion, IoT Agent, MQTT, PostgreSQL, Redis, MinIO e MediaMTX para streaming. Clientes consomem via app Flutter (Android/iOS) e web Angular. Domínios de produção: API/serviços `services.vigiadeteccoes.com.br`; interface web `vigiadeteccoes.com.br`.

---

## 2. Stack Tecnológica

### Edge

- **Hardware:** Raspberry Pi 5 (8 GB RAM), Raspberry Pi OS Lite 64-bit
- **Runtime:** Python 3.12, asyncio (bootstrap), multiprocessing (fall-detection)
- **ML / Visão:** Ultralytics YOLO pose (ONNX Windows / CoreML macOS / NCNN Linux+bundle), OpenCV, ONNX Runtime (classificador GRU)
- **Comunicação:** BLE (`bless`), MQTT Ultralight (`paho-mqtt`), RTMP para MediaMTX
- **Periféricos:** LCD 16x2 (RPLCD), GPIO (gpiozero/lgpio), Wi-Fi via NetworkManager
- **Persistência local:** SQLite (fall-detection); onboard em `device.json` (identity, network, classifier, options); bootstrap/fall mantêm `identity.json`, `network.json` e `classifier.json`
- **Deploy:** PyInstaller ARM64, systemd

### Cloud / Infra

- **Orquestração:** Docker, docker-compose (local e deploy)
- **Proxy / TLS:** Traefik v3.6
- **Banco relacional:** PostgreSQL 15
- **Cache:** Redis
- **Mensageria:** RabbitMQ (sincronização de usuários do Keycloak)
- **Identidade local:** Keycloak 26
- **E-mail local:** MailHog (SMTP do Keycloak: redefinição de senha; confirmação de e-mail desligada)
- **Object storage:** MinIO (buckets `vigia-pictures`, `vigia-versions`, `vigia-releases`)
- **FIWARE:** Orion 3.11, IoT Agent Ultralight, Mosquitto, STH-Comet, MongoDB (histórico + interno)
- **Streaming:** MediaMTX (RTMP, WebRTC/WHEP, webhooks)
- **Observabilidade local:** RedisInsight, Portainer (deploy prod)

### Backend

- **Runtime:** .NET 10, ASP.NET Core
- **ORM:** Entity Framework Core + Npgsql (PostgreSQL)
- **Cache:** Redis + in-memory (`Vigia.Cache`)
- **Realtime:** SignalR
- **Auth:** access token do Keycloak (web e app Flutter); logout orquestrado em `POST /users/logout`; tokens efêmeros para frames; mTLS de cliente nas rotas da placa no deploy; Basic nos webhooks do Orion e do MediaMTX
- **Push:** Firebase Admin (Android + Web)
- **Docs API:** Swagger/OpenAPI
- **Storage:** S3-compatible via `Vigia.Cloud` (MinIO)

### Mobile

- **Framework:** Flutter ≥3.47 / Dart 3.13+; UI via pacotes `material_ui`/`cupertino_ui` (substitutos de `flutter/material.dart`/`cupertino.dart`, deprecados após v3.47.0-0.0.pre)
- **Estado:** Riverpod + code generation
- **Navegação:** go_router
- **HTTP:** dio
- **BLE:** flutter_blue_plus
- **Streaming:** flutter_webrtc (WHEP)
- **Realtime:** signalr_netcore
- **Push:** Firebase Cloud Messaging (Android only)
- **i18n:** pt, en, es

### Web

- **Framework:** Angular 22
- **UI:** Optimus UI 2 (fork comunitário MIT do PrimeNG) + Tailwind CSS 4
- **Tipografia:** Plus Jakarta Sans (Google Fonts, SIL OFL)
- **Auth:** Keycloak (Authorization Code + PKCE). Web: cliente `vigia-web`. App Flutter: cliente público `vigia-app`, página do realm numa WebView; refresh e logout no token endpoint do realm
- **i18n:** ngx-translate (pt-BR, en-US, es-ES)
- **Testes:** Vitest (`@angular/build:unit-test`)
- **Package manager:** pnpm
- **Push:** Firebase Cloud Messaging (Web + Android; iOS sem push)
- **Status:** shell autenticado via Keycloak (login, cadastro e redefinição de senha nas páginas do realm), listagem de devices, detalhes com stream WHEP, edição, sharing, SignalR e sino de notificações FCM; prod em Cloudflare Pages (`vigiadeteccoes.com.br`) sem issuer de Keycloak configurado
- **Deploy prod:** Cloudflare Pages (estático); local via Docker/nginx no Traefik `:81`

### CI/CD

- **Plataforma:** GitHub Actions
- **CI:** PRs para `develop`/`master` — quality gate por projeto (bandit, pytest, dotnet test, flutter analyze/test, Angular pnpm lint/test/build, gitleaks)
- **Releases:** manuais (`workflow_dispatch`) com tags rolling mutáveis: `service`, `web`, `worker`, `bootstrap`, `onboard`, `mobile`

---

## 3. Árvore de Diretórios (Alto Nível)

```
vigia/
├── vigia-api/              # API cloud .NET + bibliotecas compartilhadas
├── vigia-bootstrap/        # Control plane Pi: BLE, Wi-Fi, LCD, OTA, identidade
├── vigia-fall/             # Detecção de quedas: câmera, YOLO, MQTT, upload de frames
├── vigia-onboard/          # Onboard edge: captura YOLO (export on-demand) e artefatos de release
├── vigia-devices/          # Worker mock: loop de vídeo → RTMP/thumbnail/queda+clipe (demo)
├── vigia_ui/               # App mobile Flutter (Android/iOS)
├── vigia-web/              # Frontend web Angular (camadas core/pages/shared)
├── docker-compose/         # Stacks local (dev) e deploy (prod), Dockerfiles
├── .github/workflows/      # CI/CD e pipelines de release
├── seed-codes/             # Utilitários dev: frame de teste, clipe a partir de vídeo, seed do edge local
├── edge-data/              # Mock local device.json + identity/network/classifier (gerado; gitignored)
├── docs/                   # Documentação viva do projeto (este arquivo)
├── README.md               # Visão geral, execução e deploy (guias Pi/FIWARE em docs/)
├── .cursor/rules/          # Regras Cursor (project-documentation.mdc)
└── .vscode/                # Launch configs (API, UI, Bootstrap, Fall, Onboard) e tasks do workspace
```

---

## 4. Serviços e Módulos Principais

### vigia-api

**Propósito:** API REST central — autenticação, gestão de devices/usuários/grupos, integração FIWARE, alertas, OTA, upload de frames, push notifications, SignalR.

**Tecnologias:** .NET 10, ASP.NET Core, EF Core, Redis, RabbitMQ, SignalR, Firebase Admin.

**Ponto de entrada:** `vigia-api/Vigia.API/Program.cs` — base path `/vigia`, porta local `8090` (Docker: `8090:8080`).

**Bibliotecas (`vigia-api/Libraries/`):**

| Projeto | Responsabilidade |
|---------|------------------|
| `Vigia.Models` | Entidades, enums, DTOs, middlewares de auth, helpers, exceções |
| `Vigia.Database` | EF Core, DAOs, migrations, configurações de entidade |
| `Vigia.Fiware` | Cliente HTTP Orion/IoT Agent, sync de schema, subscriptions; `Fiware:ProviderUrl` = norte NGSI (`http://iot-agent:4041`) |
| `Vigia.Cache` | Abstrações Redis + in-memory |
| `Vigia.Cloud` | Storage S3-compatible (versões OTA + pictures) |
| `Vigia.AMQP` | Cliente RabbitMQ: topologia, publicação e consumo (`vigia.users.sync` para o usuário do Keycloak) |

**Controllers:**

| Controller | Responsabilidade |
|------------|------------------|
| `UserController` | Perfil (`GET`/`PUT`/`DELETE /users/me`, `PUT`/`DELETE /users/me/picture`), foto (`GET /users/{id}/picture` com token efêmero), push tokens FCM (`PUT`/`DELETE /users/push-token`) e logout orquestrado (`POST /users/logout`) |
| `DevicesController` | CRUD e registro de devices |
| `DevicesCommandController` | Comandos FIWARE para devices |
| `DevicesFrameController` | Upload e acesso a frames |
| `DevicesClipController` | POST dos frames PNG com certificado de cliente no deploy (anônimo no local) e montagem do MP4 com poster JPEG; GET da lista exige usuário autenticado; thumbnail e playback usam token efêmero e o vídeo responde `Range` |
| `DeviceShareController` | Convites e compartilhamento de grupos |
| `DevicesUsersController` | Membros do grupo / associação user-device |
| `DeviceUpdatesController` | OTA — upload e distribuição de versões |
| `AlertController` | Webhook de alertas FIWARE (queda) |
| `DevicesAlertController` | `POST /devices/{id}/alerts/acknowledge` — para reenvios e marca lidas do usuário |
| `NotificationsController` | Inbox server-side: listar, mark-read, mark-all-read |
| `InviteRedirectController` | Redirect público de convites |
| `HealthCheckController` | Health check |

**Hub SignalR:** `DeviceGroupsHub` em `/vigia/hubs/device-groups`

**Configuração:** `vigia-api/Vigia.API/appsettings.json`, `appsettings.Development.json` — sobrescritas por env vars (`__` separator); `Streaming:IngestUrl` é enviado ao edge durante o pareamento; `Fiware:ProviderUrl` é o norte NGSI do IoT Agent usado nas registrations de comando. Nunca commitar segredos.

**Testes:** `vigia-api/Tests/` — Unit (API, Models, Database, Fiware, Cache) + Integration (scaffold, majoritariamente placeholders).

---

### vigia-bootstrap

**Propósito:** Control plane do Raspberry Pi — pareamento BLE com app mobile, provisionamento Wi-Fi, LCD/GPIO, identidade do device, OTA do bootstrap.

**Tecnologias:** Python 3.12, asyncio, bless (BLE), gpiozero/lgpio, RPLCD, PyInstaller.

**Ponto de entrada:** `vigia-bootstrap/main.py`

**Módulos principais:**

| Módulo | Path | Função |
|--------|------|--------|
| `provision/` | `vigia-bootstrap/provision/` | BLE, Wi-Fi, identidade, classificador, OTA, estado |
| `ui/` | `vigia-bootstrap/ui/` | LCD 16x2, menu, GPIO buttons |
| `deploy/` | `vigia-bootstrap/deploy/` | Scripts install/uninstall, systemd unit |

**Deploy:** `/opt/vigia/bootstrap/`, systemd `vigia-bootstrap.service`

**Outputs:** `/opt/vigia/identity.json`, `/opt/vigia/network.json` (obrigatórios para fall-detection); `/opt/vigia/classifier.json` (preferência de modelo; default `math`). Em debug local: `{DATA_DIR}/` (ex.: `./data`).

**Paths de instalação vs debug:** `DATA_DIR` define identity/network; OTA usa `VIGIA_OTA_DIR` ou, se `DATA_DIR≠/opt/vigia`, `{DATA_DIR}/ota` (na placa: `/var/lib/vigia/ota`); install root = `VIGIA_INSTALL_ROOT` ou `DATA_DIR`.

**Build:** `make build-linux-arm64` → `dist/vigia-bootstrap-deploy.zip`

**Docs operacionais:** `vigia-bootstrap/docs/DEPLOY.md`

---

### vigia-fall

**Propósito:** Serviço de detecção de quedas — captura de câmera, inferência YOLO pose, detecção de queda, telemetria FIWARE via MQTT, upload de frames, streaming RTMP.

**Tecnologias:** Python 3.12, Ultralytics YOLO, OpenCV, onnxruntime, paho-mqtt, SQLite, PyInstaller.

**Ponto de entrada:** `vigia-fall/main.py` — multiprocess (capture + FIWARE + streaming sob demanda)

**Módulos principais:**

| Módulo | Path | Função |
|--------|------|--------|
| `capture/` | `vigia-fall/capture/` | Câmera full-rate, YOLO subsampled (`FRAME_RATE`) com backpressure, `CaptureFrameArchive` no ritmo de classificação, upload; SHM streaming + `EventShmRing` fall_state/logs |
| `capture/classifiers/` | `vigia-fall/capture/classifiers/` | Miolo pluggável `math` \| `gru` (`FallClassifier`) |
| `streaming/` | `vigia-fall/streaming/` | Processo RTMP sob demanda (`run_stream`); `frame_shm` + publish direto FFmpeg; `mp_compat` spawn |
| `integration/` | `vigia-fall/integration/` | Processo FIWARE com MQTT persistente (cmds + attrs); `fall_shm` (`EventShmRing`) |
| `connection/` | `vigia-fall/connection/` | Conectividade e runners auxiliares |
| `database/` | `vigia-fall/database/` | SQLite local |
| `shared/` | `vigia-fall/shared/` | Comandos FIWARE, helpers, config, `classifier.json`, `log_config`, `event_shm`, `log_bridge`, `yolo_export` (ONNX/CoreML/NCNN) |
| `models/` | `vigia-fall/models/` | GRU ONNX; exports YOLO em `models/yolo/` (gitignored, gerados on-demand) |

**IPC fall_state e logs:** `EventShmRing` (shared memory, multi-slot, drop-oldest) — captura escreve fall_state e logs de decisão sem I/O; FIWARE faz poll (50 ms) e publica MQTT; supervisor drena logs via `LogDrainThread` (~1 ms) para stdout único (`log_shm` 128 slots).

**Logging:** `shared/log_config.configure_logging` com flush imediato; decisões via `log_bridge.emit_log` → SHM → drain no `main`; logger `vigia.decision`. **`STATE_LOG_MODE`:** `verbose` (prototipação — toda decisão, warm-up, no_person), `changes` (só transições), `heartbeat` (+ ping a cada `STATE_LOG_INTERVAL_S`). Defaults dev: `LOG_LEVEL=DEBUG`, `STATE_LOG_MODE=verbose`. Fallback standalone (`python -m capture`) escreve direto em `vigia.decision`. Filtro: `journalctl -u fall-detection -f | grep vigia.decision`.

**Deploy:** `/opt/vigia/fall-detection/`, systemd `fall-detection.service`

**Pré-requisito:** bootstrap concluído (`identity.json` + `network.json`, incluindo `stream_ingest_url`); `classifier.json` opcional (default `math`)

**Build:** `make build-linux-arm64` → `ensure-model` (NCNN) → PyInstaller → `dist/vigia-fall-detection-deploy.zip` + tarball OTA (inclui NCNN + `models/gru_2classes.onnx`)

**Docs operacionais:** `vigia-fall/docs/DEPLOY.md`

---

### vigia-onboard

**Propósito:** Pacote edge de onboard — captura de câmera/vídeo com YOLO pose (export on-demand), classificação em thread, integração FIWARE/MQTT em processo isolado, streaming/clipes via Processes filhos do capture, e control plane (`interface`: BLE, Wi-Fi, LCD, gate da captura) no mesmo instalador; base para o release `onboard`.

**Tecnologias:** Python 3.12+, Ultralytics YOLO + `lap` (track/BoT-SORT), OpenCV, python-dotenv, onnx + onnxslim (export; `onnxruntime` para inferência GRU), `paho-mqtt` (WebSocket Ultralight), threading (core), multiprocessing (stream RTMP + janela de clips + thumbnail), FFmpeg → MediaMTX. Control plane: asyncio, `getmac`, `gpiozero`/`RPLCD` (LCD; degradam sem hardware), `bless` só em Linux.

**Ponto de entrada (dev):** na raiz, `Makefile` + `.env`. `make capture` / `python -m capture` sobe YOLO, a thread de classificação (`core/`) e, sob demanda, Processes filhos de stream/clips. `make integration` / `python -m integration` é processo à parte (MQTT + poll SHM + cmds). `make interface` / `python -m interface` é o control plane (BLE, Wi-Fi, LCD, gate). `make run` corre capture + integration + interface em paralelo. Só setup: `SETUP_ONLY=1`. Python >= 3.12 (no macOS evita o `python3` 3.9 do Xcode; no Windows o launcher `py`, ou `HOST_PYTHON=python`). O Makefile é portátil: GNU Make nativo no Windows (`cmd.exe`) e make no macOS/Linux (`sh`). Configuração partilhada no `.env` da raiz. `shared/__init__.py` exporta settings/provisionamento em lazy load para o host não precisar de `python-dotenv` antes do reexec.

**Pré-requisito:** secções `identity` e `network` em `{DATA_DIR}/device.json` (placa `/opt/vigia`; debug `../edge-data` via seed) e ausência de `capture.hold`. Na primeira leitura, `identity.json`, `network.json`, `classifier.json` e `options.json` (ou `clips.json`/`blur.json`) são importados para `device.json` e apagados. Capture e integration esperam essas secções; o interface escreve-as (BLE ou `WIFI_MOCK`) e abre o gate. Em debug local, `WIFI_MOCK` ligado (default quando `DEBUG=true` e a chave falta no `.env`) grava a secção `network` mock e liberta a captura. Na placa o unit força `DEBUG=false` e `WIFI_MOCK=false`. Com seed já presente e sem hold, `make capture` segue. Streaming RTMP exige `stream_ingest_url` na secção `network`. A chave `classifier` (`math`|`gru`) é a preferência de modelo; sem chave, vale `CLASSIFIER` do ambiente.

**Módulos principais (`shared/`):**

| Módulo | Função |
|--------|--------|
| `runtime.py` | Venv na raiz, deps, Python >= 3.12, reexec por módulo; export YOLO opcional |
| `paths.py` | Raiz do onboard, `capture/`, `core/`, `integration/`, `interface/`, `.venv` e `requirements.txt` |
| `settings.py` | `CAPTURE_*` / `SHOW_*` / `YOLO_*` / `CLASSIFIER` / `DATA_DIR` / `FALL_SHM_NAME` / `STREAM_*` / `CLIP_*` / `BLE_ENABLED` / `WIFI_MOCK`; `DeviceIdentity` / `NetworkSettings` / `resolve_ota_dir` / `resolve_install_root` / `device.json` |
| `capture_gate.py` | `capture.hold` (bloqueia), `capture.restart` (releitura do modelo), `capture.pid` (CPU/RAM e “serviço activo”) |
| `yolo_export.py` | Resolve/exporta ONNX (Win) / CoreML (macOS, fallback ONNX) / NCNN (Linux) em `capture/models/yolo/` |
| `event_shm.py` / `fall_ipc.py` | Ring SHM de `fall_state` (core → integration); `enqueue` / `attach_fall_shm` + aliases canónicos |
| `stream_control.py` | ControlShm named (`stream_on`, `clips_enabled`, `blur_enabled`); integration escreve, capture/workers leem |
| `device_config.py` | `{DATA_DIR}/device.json`: secções `identity`, `network`, `classifier` e `options`. Escrita com lock e replace atómico; leitura sem lock. Migra os JSON legados uma vez |
| `options_config.py` | Preferências na secção `options` (`clips`, `blur`); cada comando grava só a sua chave. Sem a chave, clipes ficam desligados e o blur segue `BLUR_VIDEO` |
| `live_frame_shm.py` | LiveFrameShm latest-only (capture → stream + clips + thumbnail) |
| `clip_frame_shm.py` | ClipFrameRing multi-slot (~`CLIP_WINDOW_S` × fps da câmera; fallback `FRAME_RATE`); escrito pelo Process de clips |

**Módulos principais (`capture/`):**

| Módulo | Função |
|--------|--------|
| `__main__.py` | `python -m capture`: runtime + (opcional) YOLO + `run_capture` |
| `capture_runner.py` | Loop YOLO pose + preview; blur nas pessoas da live SHM quando `blur_enabled` (fps da fonte, fallback `FRAME_RATE`); supervisão dos workers `stream/` numa thread à parte |
| `pose_extract.py` | Cópia `person_id` + keypoints `(17, 3)` + timestamp (sem imagem) |
| `yolo_model.py` | Carrega o YOLO pose exportado (singleton) |

**Módulos principais (`core/`):** pacote no mesmo processo da captura, thread dedicada.

| Módulo | Função |
|--------|--------|
| `frame_worker.py` | `save_points` (fila) + worker: filtra/valida → classifica → enqueue `fall_state` |
| `frame_queue.py` | Fila in-process (`FRAME_RATE`, max 2, backpressure) |
| `classifiers/` | `math` (default) e `gru`; lê a chave `classifier` de `device.json` no arranque da sessão (fallback `CLASSIFIER` se a chave não existir); restart via `capture.restart`, sem hot-swap |
| `models/` | Kalman, janela por ID, FallDetector, PersonRuntimeStore, ONNX GRU 37 (`pose_features` + `resample` @ 10 fps) |

**Artefatos ML (`models/` na raiz do onboard):** `models/gru37/gru_v3_f37_candidato.onnx` (cópia versionada do candidato `vigia-lab/models/gru38`); o classificador `gru` e o PyInstaller leem este path.

**Módulos principais (`stream/`):** biblioteca do capture (não é serviço Make).

| Módulo | Função |
|--------|--------|
| `__init__.py` | `start_supervisor` (thread) / `ensure_*` / `stop_*` — ciclo de vida dos Processes fora do loop YOLO; thumbnail fica ligada na sessão |
| `stream_runner.py` | Process RTMP: live SHM (frame nativo) → FFmpeg CRF 18 / `veryfast` → MediaMTX enquanto `stream_on` |
| `thumbs_runner.py` | Process thumbnail: live SHM → JPEG a cada 60s |
| `frame_uploader.py` | POST do JPEG (`frameFile`) em `/devices/{id}/frame`, com certificado de cliente quando `device.crt` existe |
| `clips_runner.py` | Process janela: live SHM → JPEG na resolução da câmera (slot `CLIP_MAX_PAYLOAD`, default 2 MiB) no fps da câmera; na entrada em `fall`, exporta nesse fps |
| `clip_export.py` | PNG sem perdas via FFmpeg e POST dos frames numerados para a API, com certificado de cliente quando `device.crt` existe |
| `rtmp.py` | Publisher FFmpeg (BGR raw → libx264/FLV) |
| `mp_compat.py` | `freeze_support` + stop de filhos |

**Módulos principais (`integration/`):**

| Módulo | Função |
|--------|--------|
| `__main__.py` | `python -m integration`: runtime (sem YOLO) + `run_integration` |
| `integration_runner.py` | MQTT persistente (attrs `fall\|{state}` + cmds); poll SHM; `device_update` → OTA pending; `stream_on`/`off` → ControlShm; `clips_on`/`off` e `blur_on`/`off` → secção `options` de `device.json` + ControlShm; no arranque aplica essa secção; espera o provisionamento e não publica com o gate fechado |

**Módulos principais (`interface/`):** control plane no mesmo instalador (porte do `vigia-bootstrap`). `python -m interface` não exporta YOLO.

| Módulo | Função |
|--------|--------|
| `__main__.py` / `interface_runner.py` | Runtime + loop asyncio: LCD e supervisor de provisionamento |
| `provision/` | BLE, Wi-Fi, identidade, chave `classifier` em `device.json`, estado de pareamento, OTA do pacote `onboard/`, gate (hold/release/restart) no lugar de `systemctl` do fall |
| `ui/` | LCD 16x2, menu (CPU/RAM, Wi-Fi, serviço, modelo, OTA), GPIO; sem hardware degrada para no-op |

**IPC:** core escreve `EventShmRing` nomeado (`FALL_SHM_NAME`); integration anexa/cria o ring e publica cada evento no Mosquitto. O processo de clips só observa o último `fall_state` (`peek_latest`, sem consumir a fila). Capture escreve LiveFrameShm enquanto o supervisor está ativo; Processes filhos de `stream/` consomem (RTMP, janela de clips e thumbnail). Flags FIWARE via ControlShm. Na entrada em `fall`, com clips ativos, o snapshot da janela segue em PNG para `POST /devices/{id}/clips`.

**Testes:** `tests/shared/`, `tests/capture/`, `tests/core/`, `tests/integration/`, `tests/stream/`, `tests/interface/` — pytest na raiz (`pythonpath` = `.`).

O `vigia-bootstrap` permanece o release `bootstrap` da placa. O `interface` é o control plane do instalador `onboard`.

**Deploy:** `/opt/vigia/onboard/`, systemd `vigia.service` (nome **Vigia**). Um processo pai (`main.py`, binário `vigia`) arranca captura, integração e interface. O unit fixa `DATA_DIR=/opt/vigia`. A instalação manual desactiva `vigia-bootstrap` e `fall-detection` se existirem.

**Build:** `make ensure-model` (NCNN em `capture/models/yolo/`) → `make build-linux-arm64` (nativo em linux/arm64, Docker nos outros hosts) → `dist/vigia-onboard-deploy.zip` + tarball OTA. O bundle inclui `models/yolo/yolo26s-pose_ncnn_model`. Linux ELF aarch64 (Raspberry Pi OS).

**Docs operacionais:** `vigia-onboard/docs/DEPLOY.md`

---

### vigia_ui

**Propósito:** App mobile para usuários finais — auth, pareamento BLE, live stream (WebRTC/WHEP), gestão de devices, compartilhamento, lista e playback de clipes de queda, push FCM (Android) e inbox server-side (sino + lista).

**Tecnologias:** Flutter, Riverpod, go_router, dio, flutter_blue_plus, permission_handler, device_info_plus, flutter_webrtc, signalr_netcore, Firebase (Android only).

**Ponto de entrada:** `vigia_ui/lib/main.dart`

**Arquitetura de pastas:**

| Pasta | Responsabilidade |
|-------|------------------|
| `lib/core/` | Router, providers base, config |
| `lib/domain/` | DTOs, enums, models de UI |
| `lib/data/` | Services, repositories, API client |
| `lib/presentation/` | Pages, widgets, providers de UI |
| `packages/firebase_*_android/` | Overrides path de `firebase_core` / `firebase_messaging` sem plataforma iOS (evita firebase-ios-sdk no SPM) |
| `packages/wifi_scan/` | Fork local com Swift Package Manager |

**Env:** `homolog.env` (debug), `production.env` (release) — `API_URL`, `STREAM_BASE_URL`, `KEYCLOAK_URL`, `KEYCLOAK_REALM`, `KEYCLOAK_CLIENT_ID`; a URL de publicação RTMP é recebida da API durante o pareamento BLE. Login: tela com logo e "Entrar"; o bottom sheet abre o authorize do Keycloak (`vigia://auth/callback`, PKCE). O issuer do host em `KEYCLOAK_URL` precisa estar em `Keycloak:ValidIssuer` ou, no dev, em `Keycloak:AdditionalValidIssuers` (`appsettings.Development.json` e `docker-compose/local/default.env`)

**iOS (device físico / LAN):** `Info.plist` declara `NSLocalNetworkUsageDescription` + `NSAllowsLocalNetworking` para HTTP ao IP local do Mac (ex.: `10.x`). Sem “Rede Local” permitido em Ajustes, o app não alcança a API e nenhum request aparece nos logs.

**Plataformas:** Android + iOS (push/FCM apenas Android; plugins Firebase não entram no build iOS)

---

### vigia-web

**Propósito:** Frontend web Angular — autenticação Keycloak (Authorization Code + PKCE), shell autenticado (layout), listagem e detalhes de devices (stream WHEP, edição, usuários/compartilhamento), página home. Camadas `core` / `pages` / `shared` com path aliases.

**Tecnologias:** Angular 22, Optimus UI 2 (MIT, Community do PrimeNG), Tailwind 4, Plus Jakarta Sans (Google Fonts), ngx-translate, Vitest, pnpm.

**Ponto de entrada:** `vigia-web/src/main.ts` → `AppComponent` + `appConfig` (`src/app/app.config.ts`).

**Aliases TypeScript** (`vigia-web/tsconfig.json`): `@core`, `@pages`, `@shared`, `@environments`.

**Arquitetura de pastas:**

| Pasta | Responsabilidade |
|-------|------------------|
| `src/app/core/` | Guards, interceptors (`ApiBaseUrl`, Bearer + refresh Keycloak), entities/DTOs, mappers, services HTTP/sessão, usecases |
| `src/app/pages/` | Rotas/features: redirect Keycloak (`/login`), layout, devices, home, `main.routes.ts` |
| `src/app/shared/` | Componentes reutilizáveis (input, message, device-card, toolbar superior), preset de tema Optimus UI (`vigia.theme.ts`) |
| `src/environments/` | `environment.ts` (local `localhost:81`, Keycloak `http://localhost:81/auth`) / `environment.prod.ts` (`services.vigiadeteccoes.com.br`, Keycloak ainda vazio) — `apiUrl`, `streamBaseUrl`, `keycloak` |
| `public/i18n/` | Traduções JSON (pt-BR, en-US, es-ES) |
| `public/_redirects` | SPA fallback Cloudflare Pages (`/invite/*`, `/*` → `/index.html` 200) |

**Rotas:** `/login` (`guestGuard`, redireciona ao Keycloak; `?mode=register` abre o cadastro do realm); `/register` → redirect `/login?mode=register`; `/invite/:token` (aceitar convite; sessão já aberta entra direto; `inviteEntryGuard` persiste o token e manda só o anônimo ao Keycloak com volta para o convite); `/` → layout + `authGuard` → `/devices` (default); `/devices/:deviceId` (detalhe + stream); `/devices/:deviceId/clips` (lista com thumbnail e reprodução por faixas HTTP); `/home` (idioma); `/profile` (nome, e-mail, telefone, foto e prévia mockada do plano). Shell: toolbar full-bleed (logo + avatar com nome/foto e logout). Tema claro only (como Flutter). Sem cadastro BLE de devices na web. Login: o tema Keycloak fixa o logo, some com o formulário (POST com submitter `login`) e o shell continua o morph (véu `#669CEE` encolhe até a toolbar, logo 780ms; bridge só cai após o véu pintar). Logout: o morph inverso termina no logo do Keycloak; o tema revela o formulário. O handoff usa o cookie `vigia_auth_handoff` (mesmo site / origin `:81`) e `sessionStorage` na volta do logout. `login-page-expired` do tema auto-segue “continuar” quando possível.

**Status:** sessão Keycloak (PKCE, `check-sso`, tokens no `localStorage` para recarregar sem novo login); listagem de devices; detalhe com live stream WHEP (`streamBaseUrl`; o MediaMTX dispara `stream_on`), edição owner, usuários/compartilhamento (gerar link + aceitar convite via `/invite/:token`), SignalR `device-groups`; push FCM web (sino + inbox server-side via `/notifications`); clips de queda (thumbnail na lista; playback por faixas HTTP).

---

### vigia-devices

**Propósito:** Worker mock de dispositivos para demos acadêmicas — loop de vídeo local, RTMP sob demanda (MediaMTX), thumbnail periódica, quedas aleatórias via MQTT Ultralight + upload de clipe. Sem YOLO/BLE/LCD/OTA.

**Tecnologias:** Python 3.12+, OpenCV (headless), FFmpeg, paho-mqtt (WebSocket), Redis (claim de ID), python-dotenv.

**Ponto de entrada:** `vigia-devices/main.py`

**Pool:** 7 IDs exclusivos em `device_pool.json` (= `MockDevicesSeed`). O `TestDeviceSeed` (`Vigia-a1b2c3d4`) fica só para edge/seed-codes e está em `reserved_edge_ids` — o worker recusa claimá-lo. No arranque claima um ID livre (`SET vigia:mock-device:{id} NX`) e escolhe 1 MP4 em `assets/videos/`.

**Módulos (`worker/`):** `claim`, `playback`, `rtmp`, `mqtt`, `thumbs`, `clips`, `fall_sim`, `frame_bus`, `settings`.

**Contratos:** mesmos do edge — RTMP `/live/{deviceId}`, `POST /devices/{id}/frame`, `POST /devices/{id}/clips` + frames PNG, attrs `fall|{state}`, cmds `stream_on`/`stream_off`.

**Testes:** `vigia-devices/tests/` (pytest). CI: quality gate Python em `continuos-integration.yml` quando a pasta muda.

**Release:** `worker-release.yml` → Docker Hub `pedroreis16/vigia-devices:latest` (MP4s de `assets/videos/` embutidos) → Portainer (`PORTAINER_DEVICES_WEBHOOK_URL`) → tag rolling `worker`. Dockerfile: `docker-compose/dockerfiles/vigia-devices.dockerfile`.

---

### seed-codes

**Propósito:** Utilitários de desenvolvimento — frame de teste, clipe a partir de um vídeo e mock do edge local (sem Pi/BLE).

**Ponto de entrada (dev):** `Makefile` na pasta. `make seed` / `make publish-frame` / `make publish-clip INPUT=video.mp4` / `make convert INPUT=video.avi` / `make extract-seed-frames` / `make deps` / `make test`. Portátil Windows (`py`) e macOS/Linux (`python3`). Se existir `.venv` na pasta, os alvos usam esse Python. `.env` opcional (`VIGIA_API_BASE_URL`, `VIGIA_FIWARE_API_KEY`, `VIGIA_STREAM_INGEST_URL`).

| Script | Função |
|--------|--------|
| `seed-codes/publish_frame.py` | POST de JPEG de teste em `/devices/{id}/frame` |
| `seed-codes/publish_clip.py` | Extrai PNG de um vídeo (ffmpeg) e envia a sessão anônima `POST /devices/{id}/clips` + frames numerados |
| `seed-codes/seed_local_edge.py` | Gera `device.json` (onboard) e `identity.json` + `network.json` + `classifier.json` (bootstrap/fall) em `edge-data/`, alinhados ao device DEBUG da API |
| `seed-codes/video_converter.py` | Converte AVI → MP4 via ffmpeg (reencode H.264/AAC ou `--copy`) |
| `seed-codes/extract_seed_frames.py` | Extrai JPEGs dos AVI de captura para `Vigia.API/Seed/Frames/` (pool mock DEBUG) |

**Edge mock local:** `edge-data/` (gitignored exceto README). Bootstrap/fall usam `DATA_DIR=../edge-data`. Device: `Vigia-a1b2c3d4` / admin group. Login app: `admin` / `admin123`.

---

### docker-compose

**Propósito:** Orquestração de infra local (dev) e deploy (prod).

| Path | Uso |
|------|-----|
| `docker-compose/local/docker-compose.yaml` | Stack completa de desenvolvimento (API, web SPA, Postgres, Keycloak, MailHog, RabbitMQ, Redis, MinIO, Traefik, FIWARE, MediaMTX) |
| `docker-compose/local/postgres/init/` | Init do Postgres local: schema `keycloak` isolado no database `vigia` |
| `docker-compose/local/keycloak/themes/vigia/` | Tema de login `vigia` (parent `keycloak`): CSS, logo e bundles `messages_{en,pt,pt_BR,es}`; o seletor de idioma fica oculto; páginas e campos continuam os do Keycloak. No submit da web o logo é pinado, o formulário some e o cookie `enter` é gravado (POST com submitter); no logout o formulário entra a partir desse ponto. O user agent `VigiaApp` (WebView do app) não faz esse handoff e o submit segue direto. Sem prefetch de login-actions (GET em `reset-credentials` invalida a sessão); `login-page-expired` reinicia o fluxo OIDC se a URL for `reset-credentials`, senão auto-continua |
| `docker-compose/local/keycloak/realm-export.json` | Export do realm `vigia`; montado como `vigia-realm.json` e importado no start (`--import-realm`) se o realm ainda não existir |
| `docker-compose/local/keycloak/apply-login-theme.sh` | Aplica `loginTheme=vigia` no realm `master` via `kcadm` |
| `docker-compose/local/keycloak/vigia-webhook/` | Provider Keycloak `vigia-webhook`: publica ações de usuário no RabbitMQ |
| `docker-compose/local/keycloak/user-profile.json` | Perfil declarativo do usuário: `username`, `email`, `firstName`, `lastName` e `phone` (obrigatório, até 16 caracteres) |
| `docker-compose/local/keycloak/apply-user-events.sh` | Liga eventos no realm `master`, registra o listener `vigia-webhook` e aplica `user-profile.json` nos realms `master` e `vigia` |
| `docker-compose/local/keycloak/apply-smtp.sh` | Aponta o SMTP do realm `vigia` para o MailHog, desliga `verifyEmail` e reaplica o perfil de usuário; o compose roda uma vez após o Keycloak subir |
| `docker-compose/local/keycloak/apply-web-client.sh` | Reaplica redirects, PKCE S256 e audience `vigia-api` no cliente `vigia-web`; o compose roda uma vez após o Keycloak subir |
| `docker-compose/local/keycloak/apply-app-client.sh` | Cria ou reaplica o cliente público `vigia-app` (redirect `vigia://auth/callback`, PKCE S256, audience `vigia-api`); o compose roda uma vez após o Keycloak subir |
| `docker-compose/local/keycloak/apply-realm-admin.sh` | Garante o usuário `admin` do realm `vigia` (UUID do antigo super usuário, papel `realm-admin`) e liga os eventos de sync; o compose roda uma vez após o Keycloak subir |
| `docker-compose/local/keycloak/apply-locales.sh` | Liga `en` e `pt-BR` no realm `vigia`, com padrão `pt-BR`; o compose roda uma vez após o Keycloak subir |
| `docker-compose/local/default.env` | Variáveis de ambiente da API em dev |
| `docker-compose/deploy/docker-compose.yaml` | Deploy mínimo — `vigia-api` com Traefik TLS (web em Cloudflare Pages) |
| `docker-compose/deploy/infra.sh` | Deploy completo via `docker run` individual (prod) |
| `docker-compose/deploy/infrastructure-compose.yaml` | Compose alternativo com stack completa + Portainer |
| `docker-compose/deploy/.env.example` | Template de env de produção |
| `docker-compose/dockerfiles/` | Dockerfiles (`vigia-api.dockerfile`, `vigia-devices.dockerfile`, `vigia-web.dockerfile` + nginx SPA local, `mediamtx.dockerfile`) |

**Rede Docker:** `vigia-network` (externa no deploy)

**Postgres local:** um único `postgres:15`, database `vigia`. A API usa o schema `public` (usuário `vigia`). O Keycloak usa o role e o schema `keycloak` (`postgres/init/01-keycloak-schema.sql`); UI via Traefik em `http://localhost/auth` (também `:81`) e direto em `http://localhost:8081/auth`. O tema de login `vigia` é montado em `/opt/keycloak/themes/vigia`; `keycloak/apply-login-theme.sh` grava esse tema no realm `master`. O realm `vigia` entra por `realm-export.json` montado em `/opt/keycloak/data/import/vigia-realm.json` e `start-dev --import-realm` (só na primeira vez; realm já existente é ignorado). A imagem local `vigia-keycloak` inclui o provider `vigia-webhook`. `apply-user-events.sh` liga o listener no realm `master`. `keycloak-web-client` reaplica o cliente público `vigia-web` (redirects locais, PKCE e audience `vigia-api`) quando o realm já existe. `keycloak-app-client` cria ou reaplica o cliente público `vigia-app` (redirect `vigia://auth/callback`) no mesmo caso. `keycloak-realm-admin` garante o usuário `admin` desse realm (mesmo UUID do antigo super usuário da API, papel Keycloak `realm-admin`) e liga o listener `vigia-webhook` no realm `vigia`. `keycloak-realm-locales` liga os locales `en` e `pt-BR` (padrão `pt-BR`) quando o realm já existe.

**MailHog local:** `mailhog/mailhog` na rede `vigia-network` (SMTP `1025`, UI `http://localhost:8025`). O realm `vigia` envia a redefinição de senha para `mailhog:1025`, sem autenticação nem TLS; a confirmação de e-mail fica desligada (`verifyEmail` e a required action `VERIFY_EMAIL`). O SMTP está no `realm-export.json`; `keycloak-realm-smtp` reaplica essa config e o perfil de usuário com o atributo `phone` quando o realm já existe. O cadastro do tema `vigia` exibe o telefone entre o e-mail e a senha.

**RabbitMQ local:** `rabbitmq:3-management` na rede `vigia-network` (`5672`, management `15672`). O provider publica em `vigia.users.direct_exchange` / `users.sync`. A API declara a fila `vigia.users.sync` (quorum + DLQ) e grava o usuário com o UUID do Keycloak (`users.id`, o `sub` do access token). `upsert` em cadastro, login e atualização de perfil; `delete` faz soft-delete do usuário e dos push tokens. No upsert, o usuário entra nos grupos dos quais já é `owner`.

**FIWARE local (dev):** proxy Traefik na porta `81` → `http://host.docker.internal:81/vigia/fiware/`. Routers Traefik aceitam Host `localhost`, `127.0.0.1`, `host.docker.internal` e IPs. A API local é buildada em **Debug** para seed do edge de teste + pool mock (`TestDeviceSeed` + `MockDevicesSeed`) e `EnsureSeedDeviceAsync`. Web SPA local em `http://localhost:81/` (priority Traefik baixa); API em `/vigia`, stream em `/live`, Keycloak em `/auth`.

---

### CI/CD (`.github/workflows/`)

| Workflow | Gatilho | Artefato / Ação |
|----------|---------|-----------------|
| `continuos-integration.yml` | PR → `develop`/`master` | Quality gate por projeto (Python incl. `vigia-devices`, .NET, Flutter, Angular), gitleaks, AI attribution check |
| `service-release.yml` | Manual | Build Docker → Docker Hub `pedroreis16/vigia-api:latest` → deploy Portainer → tag rolling `service` |
| `worker-release.yml` | Manual | Build Docker (com `assets/videos/`) → Docker Hub `pedroreis16/vigia-devices:latest` → Portainer (`PORTAINER_DEVICES_WEBHOOK_URL`) → tag rolling `worker` |
| `web-release.yml` | Manual | Build Angular → Cloudflare Pages (`vigia-web` / `vigiadeteccoes.com.br`) → tag rolling `web` |
| `bootstrap-pipeline.yml` | Manual | Test amd64 → build ARM64 → `vigia-bootstrap-deploy.zip` → tag rolling `bootstrap` |
| `onboard-release.yml` | Manual | Build ARM64 → deploy zip + OTA tarball → tag rolling `onboard`; upload opcional para API |
| `mobile-release.yml` | Manual | Preflight → security → quality → tests → APK assinado → tag rolling `mobile` |
| `validate-project.yml` | Reusable (`workflow_call`) | Validação SemVer de tags para projetos `onboard`/`api` |

**Scripts auxiliares:** `.github/scripts/install-liblgpio.sh`, `hydrate-firebase-options.sh`

---

## 5. Decisões Arquiteturais

1. **Schema FIWARE em appsettings como fonte da verdade** — Atributos e comandos definidos em `Fiware:Devices`; sincronizados automaticamente no startup via `FiwareServiceJob`. Evita drift entre API e IoT Agent.

2. **Provisionamento FIWARE antes do banco** — No registro de device, FIWARE é provisionado primeiro; se a persistência no PostgreSQL falhar, o provisionamento é revertido (`DevicesService.RegisterDeviceAsync`).

3. **Ordem de instalação edge** — bootstrap → pareamento via app → fall-detection. O fall só inicia com `identity.json` e `network.json` presentes. O pacote `onboard` é a alternativa de placa única: serviço systemd `vigia` (captura + integração + interface) em `/opt/vigia/onboard/`, com o YOLO pose NCNN no bundle.

4. **Autenticação multi-esquema** — Access token do Keycloak (issuer público, JWKS interno) para o vigia-web (`vigia-web`) e para o app Flutter (`vigia-app`, PKCE na WebView). Logout via `POST /users/logout` (API revoga refresh no Keycloak e remove o push token do aparelho). Tokens efêmeros para frames e para mídia de clipes; token de serviço para dev (`AllowAnonymous` handler, IP privado). A placa usa certificado de cliente ECDSA P-256 emitido no registro e entregue no pareamento BLE; `DeviceAuth:RequireClientCertificate` só liga no deploy, onde o Traefik exige o certificado nas rotas de frame, clipe e OTA. Webhooks do Orion e o hook do MediaMTX usam Basic (`ServiceBasic`), em local e deploy. O scheme padrão escolhe pelo `iss` do Bearer. No dev, `Keycloak:AdditionalValidIssuers` aceita o host da LAN usado pelo app.

5. **Tags rolling no CI** — Tags `service`, `web`, `bootstrap`, `onboard`, `mobile` são sobrescritas a cada release. Sem SemVer no GitHub para esses artefatos; simplifica deploy operacional.

6. **Deploy cloud separado por camada** — API/infra em compose mínimo EC2 + Traefik (`services.…`); web estático em Cloudflare Pages (`vigiadeteccoes.com.br`). Local: SPA no Traefik `:81` via container nginx.

7. **Migrations automáticas no startup** — `MigrationStartupFilter` aplica EF migrations ao iniciar. Em DEBUG, seeda `TestDeviceSeed` (edge) + `MockDevicesSeed` (7 workers) no grupo do admin; `EnsureSeedDeviceAsync` provisiona ambos no FIWARE. O worker `vigia-devices` só claima o pool mock. `SeedDeviceFramesWorker` preenche thumbnails no Redis só para o pool mock (JPEG embutidos de capturas) quando o frame ainda não existe; o edge/real só mostra thumbnail quando a placa envia o frame.

8. **Push notifications** — Firebase/FCM para Android e Web (`platform: web`); iOS sem push por enquanto. Inbox server-side (`GET /notifications`) sincroniza lidas entre clientes; FCM continua como entrega. Web: service worker + sino; Flutter Android: tray + sino no AppBar.

9. **Ultralight + MQTT** — Comandos entregues via MQTT, não poll. Collection `commands` vazia no MongoDB do IoT Agent é comportamento esperado.

10. **Base path `/vigia`** — Toda a API, hubs SignalR e endpoints FIWARE proxy ficam sob `/vigia` via Traefik e `BasePath` config.

11. **Soft-delete** — Entidades estendem `BaseEntity` com `DeletedAt`; registros não são removidos fisicamente.

12. **Compartilhamento via grupos** — Devices pertencem a grupos; owner gerencia convites; limite de membros imposto na API.

13. **UI web com PrimeNG Community (MIT)** — `primeng` 22+ é comercial (PrimeUI) e exige chave de licença. O vigia-web usa `@openng/optimus-ui` v2, fork comunitário MIT do último PrimeNG open-source, com tema Aura customizado em `src/app/shared/theme/vigia.theme.ts` (primary `#669CEE`, light-only como Flutter `ThemeMode.light`; `darkModeSelector: false`).

14. **YOLO pose por formato de plataforma (sem `.pt` no produto)** — `YOLO_POSE_MODEL` é o stem Ultralytics; em dev exporta on-demand para `models/yolo/` (Windows ONNX, macOS CoreML, Linux NCNN). O instalador PyInstaller empacota só NCNN; exports não vão no git (`shared/yolo_export.py`).

---

## 6. Regras de Negócio

| Regra | Onde é aplicada |
|-------|-----------------|
| Nome do device deve seguir `^Vigia-[0-9a-f]{8}$` (ex.: `Vigia-a1b2c3d4`) | `DevicesService`, `vigia-bootstrap/provision/identity.py`, `vigia_ui/lib/domain/constants.dart` |
| Classificador de queda: `math` (padrão) ou `gru`; persistido em `classifier.json`; seleção via LCD (guia Modelo); fall lê no start e instancia `FallClassifier`; unlink/clear Wi-Fi não apagam o ficheiro | `vigia-bootstrap/provision/classifier.py`, `ui/menu.py`; `vigia-fall/capture/classifiers/` |
| Registro duplicado é idempotente (request ignorada) | `DevicesService.RegisterDeviceAsync` |
| Máximo **10 usuários por grupo** | `DeviceShareService.MaxGroupUsers` |
| Listagem de membros do device usa o e-mail como nome: `users` persiste só e-mail e telefone | `UserDao.GetUsersByGroupAsync`, `DeviceUsersService` |
| Convite expira em **5 minutos**; apenas o owner pode gerar | `DeviceShareService.InviteLifetime` |
| JWT access token: **10 min**; refresh token: **7 dias** com rotação e revogação | `appsettings.json` (JWT) + `AuthService` |
| Alerta de queda: subscription Orion `fall_state==fall` → webhook API → 1 episódio Active + inbox por membro + 1 FCM; webhooks repetidos enquanto Active são ignorados; reenvio via `FallAlertRetryWorker` até ack/expire | `AlertService`, `FallAlertEpisode`, `UserNotification`, `Alerts:*` |
| Ack de queda: abrir detalhe do device (`POST .../alerts/acknowledge`) por membro do grupo para o episódio e marca lidas só desse usuário | `NotificationInboxService`, web `AcknowledgeDeviceAlertsService`, Flutter `device_details_page` |
| Inbox de notificações sincronizado na API (histórico + lido por usuário); web e mobile consomem `GET /notifications` | `NotificationsController`, vigia-web store/use cases, vigia_ui `NotificationsInbox` |
| Comandos FIWARE: `stream_on`, `stream_off`, `device_on`, `device_off`, `device_update` | `appsettings.json` + enum `DeviceCommands` |
| Comando FIWARE falhou (entidade ausente ou registration apontando para o path Traefik `/iot` em vez de `:4041`) → HTTP 502 `FIWARE_COMMAND_FAILED` | `DeviceCommandsService` + `Fiware:ProviderUrl` |
| Provisionamento FIWARE falhou no registro → HTTP 502 `FIWARE_PROVISION_FAILED` (não persiste no Postgres) | `DevicesService.RegisterDeviceAsync` |
| Startup reconcilia devices do Postgres ausentes no FIWARE; remove clones MQTT `Sensor:{id}` e garante apikey no device canónico | `FiwareServiceJob` + `RegisterSensorAsync` |
| Device IoT Agent sem apikey → MQTT Ultralight auto-cria clone e atualiza `fall` na entidade errada (webhook não dispara) | `Fiware:Services:ApiKey` no POST `/iot/devices` |
| Atributos FIWARE: `system_status`, `network_status`, `stream_status`, `detected_person`, `fall_state` | `appsettings.json` (`Fiware:Devices:Attributes`) |
| `ObjectId` Ultralight deve ser único e curto; `Type` NGSI com capitalização correta (`Text`, `Boolean`, `Number`) | README seção FIWARE + validação no sync |
| Formato MQTT Ultralight no edge: `{deviceId}@{command}\|{value}` | `vigia-fall/shared/fiware_commands.py` |
| OTA pendente gravado em `/var/lib/vigia/ota/pending.json` (placa); em debug local com `DATA_DIR` ≠ `/opt/vigia` → `{DATA_DIR}/ota/pending.json` | `vigia-fall` / `vigia-bootstrap` (`resolve_ota_dir`) |
| Seed DEBUG: `TestDeviceSeed` (edge) + 7 `MockDevicesSeed` no grupo do `admin`; `vigia-devices` só claima o pool mock (nunca o ID do edge) | `TestDeviceSeed`, `MockDevicesSeed`, `TestDeviceLocalSeed`, `device_pool.json` (`reserved_edge_ids`) |
| Deep link de convite: `vigia://invite/{token}` | `appsettings.json` (`Invite:DeepLinkBase`) |
| Landing de convite: `Invite:WebInviteBase` + token. Produção `https://vigiadeteccoes.com.br/invite/{token}`; local `http://localhost:4200/invite/{token}` (`ng serve`). Desktop recebe redirect HTTP; celular tenta o app e cai na web sem página de escolha | `appsettings.json`, `appsettings.Development.json`, `docker-compose/local/default.env`; `InviteRedirectController` |
| Salas de device mapeadas via enum `DeviceRooms` (API + Flutter) | `Vigia.Models/Enums/DeviceRooms.cs`, `vigia_ui/lib/domain/enums/device_rooms.dart` |
| Códigos de erro espelhados entre API e Flutter | `ErrorCodes.cs` ↔ `error_codes.dart` |
| Token FCM: plataformas `android`, `ios`, `web` | `UserPushTokenService` |
| Token FCM: upsert reativa registro soft-deleted (logout→login sem chave duplicada no índice único de `token`) | `UserPushTokenDao.UpsertAsync` |
| Logout: cliente chama `POST /users/logout` (refresh + push opcional); a API revoga no Keycloak e só então soft-delete do push token daquele aparelho; web pode receber `endSessionUrl` para limpar SSO | `UserLogoutService`, `KeycloakSessionClient` |
| Usuário local usa o UUID do Keycloak; cadastro, login e alteração de perfil fazem upsert de nome, e-mail e telefone sem apagar a foto; exclusão faz soft-delete, remove a foto e desativa push tokens | Fila `vigia.users.sync` + `KeycloakUserSyncService` |
| Edição de nome e telefone e exclusão da conta passam pela Admin API do Keycloak (`Keycloak:AdminUsername` / `AdminPassword`, client `admin-cli`) e atualizam o usuário local na mesma requisição | `KeycloakAdminClient`, `PUT`/`DELETE /users/me` |
| Foto de perfil: JPEG, PNG ou WebP até 2 MB em `vigia-pictures` (`users/{id}/avatar`). `GET /users/me` e a lista de membros devolvem `pictureUrl` com token de 1 h; o GET da imagem exige esse token | `UserProfileService`, `PictureAccessTokenProvider` |
| Realm local `vigia` já traz o usuário `admin` com o UUID do antigo super usuário; no startup DEBUG e no upsert ele é membro do grupo do device de teste | `TestDeviceLocalSeed`, `realm-export.json`, `GroupDao.EnsureOwnerMembershipAsync` |

**Referência detalhada FIWARE:** tutorial operacional de schema (adicionar comandos/atributos, env vars, verificação MongoDB) permanece em [`README.md`](../README.md) seção FIWARE.

---

## 7. Padrões de Código

### C# (vigia-api)

- **Camadas:** Controller → Service (`I*Service` em `Vigia.API/Contracts/`) → DAO (`I*Dao` em `Vigia.Database/Contracts/`) → EF Core
- **Rotas:** kebab-case via `SlugifyParameterTransformer` (`Vigia.API/Config/`)
- **Erros:** `EntityValidationException` + enum `ErrorCodes`; `GlobalExceptionHandler` retorna JSON padronizado
- **DI:** services e DAOs transient; cache, JWT converter e notifiers singleton
- **EF Core:** snake_case (tabelas/colunas), UUID como PK, soft-delete (`DeletedAt`), enums mapeados para PostgreSQL
- **JSON:** enums serializados como string (`JsonStringEnumConverter`)
- **Scopes:** services usam `IServiceScopeFactory` para acesso scoped a DAOs
- **Swagger:** OpenAPI v1 (`Vigia API`); Bearer auth documentado; uploads `multipart/form-data` sem `[FromForm]` em `IFormFile`

### Python (edge)

- Docstrings em português
- **bootstrap:** asyncio (loop UI + supervisor de provisionamento)
- **fall-detection:** multiprocessing (capture + FIWARE sempre; streaming sob demanda via shared memory); classificação ~`FRAME_RATE`; stream full-rate com `stream_on`; fall_state via fila leve de strings; logging centralizado; compatível com `spawn`/`fork` (`mp_compat`, ffmpeg cross-platform)
- **Testes:** pytest; naming `*_tests.py` (fall) e `test_*.py` (bootstrap)
- **Build:** Makefile → PyInstaller ARM64 → zip de deploy + systemd unit
- **Config:** `.env.example` por serviço; placa: `DATA_DIR=/opt/vigia`, OTA em `/var/lib/vigia/ota`; debug local: `DATA_DIR=./data` (OTA → `{DATA_DIR}/ota`)

### Flutter (vigia_ui)

- **Arquitetura:** clean architecture — `presentation/` → `domain/` → `data/` → `core/`
- **Estado:** Riverpod com code generation (`*.g.dart`)
- **Navegação:** go_router com guards de auth
- **i18n:** arquivos `.arb` (pt, en, es)
- **Enums:** espelhados da API (`error_codes.dart`, `device_rooms.dart`)
- **HTTP:** dio provider centralizado com interceptors de auth
- **Auth:** Authorization Code + PKCE no cliente `vigia-app`; "Entrar" abre a página do realm numa WebView (user agent `VigiaApp`, sem o handoff visual da web). No iOS o redirect `vigia://auth/callback` também vale quando o WKWebView reporta erro. Logout limpa a sessão local na hora (redirect imediato) e revoga o refresh na API em best-effort
- **Push:** `firebase_core` / `firebase_messaging` via path overrides Android-only (`packages/firebase_*_android`); runtime guard em `firebase_bootstrap` + `PushNotificationCoordinator`

### Angular (vigia-web)

- **Camadas:** `pages/` (features/rotas) → `core/usecases` → `core/services` → `shared/` (UI reutilizável)
- **Imports:** path aliases `@core`, `@pages`, `@shared`, `@environments` via barrels `index.ts`
- **Componentes:** standalone; prefixo `app`
- **Auth:** `keycloak-js` (PKCE) via `KeycloakAuthService`; `AuthSessionService` lê o access token; use cases `BeginKeycloakAuth`/`Logout` (`LogoutSession` → `POST /users/logout`, depois `endSessionUrl` ou `keycloak.logout` para SSO); `authGuard`/`guestGuard`; `/login` só redireciona ao realm; `ApiBaseUrlInterceptor` + `AuthInterceptor` (Bearer + `updateToken` em 401)
- **i18n:** arquivos em `public/i18n/*.json` carregados via `TranslateHttpLoader`
- **Testes:** Vitest via `@angular/build:unit-test`

### Infra / Config

- `.env.example` por serviço edge e deploy
- Override ASP.NET via env vars com separador `__` (ex.: `Fiware__Devices__Commands__0__Name`)
- Segredos (Firebase, keystores, service accounts, JWT) nunca commitados — usar `.example` e secrets CI

### Testes (estado atual)

| Projeto | Cobertura |
|---------|-----------|
| vigia-fall | pytest com testes unitários (classifiers math/gru, frame worker/processor, uploader, frame_shm/stream_runner, event_shm/fall_shm/log_bridge/state_log, FIWARE loop/OTA, identity) |
| vigia-bootstrap | pytest (provision, menu, OTA, sysenv) |
| vigia_ui | ~14 testes widget/domain/router/push Android-only |
| vigia_ui | ~13 testes widget/domain/router |
| vigia-api | projetos scaffold — placeholders, sem cobertura significativa |
| vigia-web | Vitest: sessão Keycloak, guards, interceptor, login/logout + devices list/mapper + layout/toolbar/home |
| vigia-api | unitários em Database (`UserPushTokenDao`), API (`KeycloakUserSyncService`, `UserLogoutService`) e Fiware (`OrionRegistrationSync`); demais projetos ainda scaffold |
| vigia-web | boilerplate em camadas; Vitest configurado; stubs de auth/layout |

---

## 8. Fluxos de Dados

### Diagrama geral

```mermaid
flowchart LR
    subgraph edge [RaspberryPi]
        Bootstrap[bootstrap]
        Fall[fallDetection]
        Bootstrap --> Fall
    end
    subgraph cloud [Cloud]
        API[vigiaApi]
        FIWARE[FIWARE]
        MTX[MediaMTX]
        PG[(PostgreSQL)]
        S3[(MinIO)]
    end
    subgraph clients [Clientes]
        App[vigiaUi]
        Web[vigiaWeb]
    end
    Fall -->|"MQTT Ultralight"| FIWARE
    Fall -->|RTMP| MTX
    Fall -->|"frames JPEG"| API
    FIWARE -->|"webhook fall_state"| API
    MTX -->|webhook| API
    API --> PG
    API --> S3
    App -->|"REST JWT"| API
    App -->|"WebRTC WHEP"| MTX
    App -->|SignalR| API
    App -->|"BLE pairing"| Bootstrap
    Web -->|"REST OAuth2"| API
```

### 1. Provisioning (primeiro uso)

1. App Flutter escaneia BLE e conecta ao bootstrap (nome `Vigia-…`)
2. App envia credenciais Wi-Fi via BLE; bootstrap conecta à rede
3. Bootstrap gera identidade → grava `identity.json` e `network.json`
4. App registra device na API (nome, MAC e metadados)
5. API provisiona device no FIWARE (atributos + comandos do schema) → persiste no PostgreSQL
6. Se persistência falhar, provisionamento FIWARE é revertido

### 2. Detecção de queda

1. Câmera/vídeo: leitura **full-rate** (`cap.read()` sem throttle)
2. Subsample ~`FRAME_RATE` com **backpressure**: só enfileira quando `FrameWorker` está livre (`try_insert_raw_frame`, fila max 2, skip sem drop-oldest); um `frame.copy()` por tick de classificação alimenta archive + YOLO
3. YOLO pose (`extract_poses`): `YOLO_IMGSZ` (default 320), tracker `bytetrack.yaml` → `FallClassifier` (`math` ou `gru`); warmup loga `p{id}=k/N` (preenchimento real da janela); métricas periódicas `yolo_ms`, `enqueue_fps`, `window_fps`, `queue_skips`
4. O FrameWorker escreve classificações em `EventShmRing` (fall); o processo FIWARE publica UltraLight `fall|{state}` **só em mudança de estado** (`apply_fall_label`); logs de decisão vão para SHM separado
5. Orion detecta `fall_state==fall` (subscription configurada)
6. Webhook POST para `/vigia/devices/alert`
7. API cria `FallAlertEpisode` Active (idempotente), `UserNotification` por membro do grupo e envia **1** FCM multicast (`alertId` + collapse key); `FallAlertRetryWorker` reenvia até ack/expire
8. Abrir `/devices/:id` (web ou app) chama acknowledge: para reenvios e marca lidas do usuário que abriu

### 3. Streaming ao vivo

1. O player (web ou app) só conecta WHEP em `/live/{deviceId}`. Sem publisher, o MediaMTX segura o pedido e dispara `runOnDemand` (`runOnDemandStartTimeout` 30s)
2. O hook chama `PATCH /devices/{id}/command/demand` com Basic da conta `mediamtx`. A API envia `stream_on` via FIWARE; o IoT Agent publica no MQTT e o processo de integração liga o stream
3. O supervisor sobe o processo de streaming. A captura escreve frames na shared memory quando `stream_on` e o processo publica RTMP em `stream_ingest_url` (`rtmp://` local ou `rtmps://` produção). O MediaMTX então libera o WHEP
4. Mídia WebRTC usa `webrtcAdditionalHosts` (local: `127.0.0.1` + `10.0.2.2` para o emulador Android; aparelho físico precisa do IPv4 da LAN). Se o peer ICE falhar após o negotiate, o cliente marca erro (retry) em vez de tela preta
5. O último leitor sair espera `runOnDemandCloseAfter` (10s). Se ninguém volta, `runOnUnDemand` chama `PATCH .../command/undemand` com Basic e a API envia `stream_off`
6. `stream_off` (ou falhas RTMP) encerra o processo de streaming

### 4. OTA (atualização de firmware)

1. Pipeline `onboard-release.yml` gera tarball OTA (+ upload opcional para API)
2. API armazena versão no MinIO (`vigia-versions` bucket)
3. Comando `device_update` enviado via FIWARE/MQTT
4. Edge grava `/var/lib/vigia/ota/pending.json` e reinicia serviço
5. Bootstrap/fall aplicam update conforme lógica OTA de cada serviço

### 5. Compartilhamento de device

1. Owner gera convite via API → recebe link HTTPS (`/vigia/i/{code}`), válido por 5 minutos. Um link novo revoga o convite ativo anterior
2. `GET /vigia/i/{code}` é anônimo e não mostra página de escolha. No computador responde redirect para `Invite:WebInviteBase`. No celular tenta `vigia://invite/{code}` e, se o app não abrir, segue para a web
3. Convidado web: `/invite/{token}` → `AcceptShareInviteService` (`POST /devices/share/accept`). Sessão já aberta (tokens no `localStorage`) aceita sem novo login; anônimo persiste o token em `sessionStorage` e faz login antes. Falha no aceite mantém o token e permite tentar de novo
4. Convidado aceita → entra no grupo (validação: max 10 membros, convite não expirado). O grupo do owner é criado no sync do Keycloak
5. Membros do grupo recebem alertas e podem visualizar devices compartilhados
6. SignalR `DeviceGroupsHub` envia `GroupMembershipChanged` uma vez por destinatário em join, remove e ao vincular ou desvincular um device (`devices_changed`). O cliente web negocia sem cookies. Quem foi removido sai da página do device (e dos clipes) sem recarregar

### 6. Upload de frames

1. No onboard, um Process filho lê o último frame da live SHM e envia um JPEG a cada 60s. O fall-detection envia no próprio loop de captura
2. POST para `/devices/{id}/frame`. No deploy a placa apresenta o certificado de cliente; no local, sem os ficheiros, o POST segue anônimo
3. A API guarda o JPEG em cache (TTL 120s). A listagem e o `GET /devices/{id}` devolvem `thumbnailUrl` com token efêmero; o GET do frame exige esse token

### 7. Montagem de clipes

1. O update do device com `IsClipsEnabled` diferente envia `clips_on` ou `clips_off` pelo FIWARE. Falha no envio não desfaz a gravação no Postgres
2. O onboard grava a chave `clips` na secção `options` de `{DATA_DIR}/device.json` e espelha-a no ControlShm. No arranque da captura (e da integração) a secção volta a ligar ou a deixar desligado o processo de armazenamento, sem um comando novo
3. Com clipes activos, o processo mantém a janela (`CLIP_WINDOW_S` × fps da câmera, o mesmo da live SHM; fallback `FRAME_RATE`)
4. Na entrada em `fall`, a placa comprime o snapshot com ffmpeg para PNG sem perdas, abre a sessão e envia os frames em paralelo (até 4) em `POST /devices/{id}/clips` e `POST /devices/{id}/clips/{clipId}/frames/{index}`, com o certificado de cliente quando ele existe
5. A API grava cada PNG pelo índice, fora da ordem de chegada. Quando a sequência fecha, copia os frames em ordem (`ordered/`) e o ffmpeg gera H.264 CRF 18 nesse fps, mais um JPEG do último frame (largura máxima 480)
6. O MP4 e o JPEG sobem para o bucket de pictures (`clips/{deviceId}/{clipId}.mp4` e `.jpg`). `GET /devices/{id}/clips` exige usuário autenticado e, no clipe pronto, devolve `thumbnailUrl` e `playbackUrl` com token efêmero de 1 h. A web e o app mostram o JPEG e, ao escolher o clipe, pedem o MP4 por faixas (`Range` / `206`). Clipe antigo sem JPEG ganha o poster na primeira leitura do thumbnail, extraído do MP4

### 8. Blur nas capturas

1. O update do device com `IsBlurEnabled` diferente envia `blur_on` ou `blur_off` pelo FIWARE. Falha no envio não desfaz a gravação no Postgres
2. O onboard grava a chave `blur` na secção `options` de `{DATA_DIR}/device.json` e espelha-a no ControlShm. Sem a chave, vale `BLUR_VIDEO`. No arranque da captura e da integração a flag volta ao ControlShm
3. Com a flag ligada, o loop de captura borra as caixas de pessoa antes de escrever a live SHM, por isso stream, clipes e thumbnail saem desfocados

### 9. Perfil do usuário

1. O Keycloak continua dono de nome, e-mail e telefone. `PUT /users/me` grava nome e telefone na Admin API e na base local; o e-mail permanece somente leitura. O upsert da fila não apaga a foto
2. A foto sobe em `PUT /users/me/picture` e fica no bucket de pictures. Sem foto, o nome de exibição cai no e-mail
3. `DELETE /users/me` apaga o usuário no Keycloak, a foto, os push tokens e faz soft-delete local. O super admin (`admin@vigia.local`) não pode apagar a conta. Web e app encerram a sessão em seguida
4. Web (`/profile`) e o app (guia Perfil) abrem em leitura e podem apagar a conta. Editar revela nome, sobrenome e telefone. Na web, a foto nova ou a remoção permanece como prévia até salvar; cancelar restaura a foto anterior. No app, a troca da foto ocorre no toque do avatar e a remoção fica pendente até salvar. Abaixo dos dados, a prévia mostra o plano ativo (pacote, uso, cartão e faturas); a web ainda separa a simulação de troca, sem cobrança. A barra inferior do app usa a foto do perfil. A lista de membros do device usa o mesmo nome e a mesma URL

---

## 9. Changelog Técnico

- [2026-12-03] vigia_ui: teste `production_env_test` alinhado ao desenho do secret — o arquivo versionado é fallback e pode trazer `KEYCLOAK_URL` vazio (o valor vem de `MOBILE_PRODUCTION_ENV`); o teste exige as chaves declaradas e os defaults não-secretos preenchidos, e o gate do APK final continua na hidratação do `mobile-release.yml` (`vigia_ui/test/domain/production_env_test.dart`)
- [2026-12-03] vigia_ui: fix login na build instalada — `production.env` trazia `KEYCLOAK_URL` vazio (issuer prod `https://vigiadeteccoes.com.br/auth` já existia no deploy) e o app mostrava só o erro genérico ao tocar em Entrar; `mobile-release.yml` passa a exigir `API_URL`/`STREAM_BASE_URL`/`KEYCLOAK_URL`/`KEYCLOAK_REALM`/`KEYCLOAK_CLIENT_ID` não vazios no env final, com teste de regressão do arquivo (`vigia_ui/production.env`, `vigia_ui/test/domain/production_env_test.dart`, `.github/workflows/mobile-release.yml`)
- [2026-12-03] Mobile release: removido o upload do APK para o Google Drive; publicação só na Release rolling `mobile` (`.github/workflows/mobile-release.yml`, `.github/scripts/upload-apk-gdrive.py` removido)
- [2026-12-03] vigia_ui: l10n no Flutter 3.50 — `flutter.generate: false`→`true` (a build falha no target `gen_localizations` sem a flag) e `header` com ignore de `deprecated_member_use` no `l10n.yaml`; arquivos `lib/l10n` regenerados (a lista legada volta ao gerado, sem uso); delegates do app seguem em `l10n_extension.dart` (`vigia_ui/pubspec.yaml`, `l10n.yaml`, `lib/l10n/`)
- [2026-12-03] vigia_ui: SAST l10n — removida a lista `localizationsDelegates` do `app_localizations.dart` gerado (usos deprecados de `GlobalMaterial/CupertinoLocalizations`); delegates ficam só em `l10n_extension.dart`, prefixados (`material_ui.`/`cupertino_ui.`) (`vigia_ui/lib/l10n/`)
- [2026-12-03] vigia_ui: fix teste `auth_page` no CI — delegates de localização montados em arquivo não gerado (`l10n_extension.dart`: `appLocalizationsDelegates`, usados por `main`/`pump_app`) e `flutter.generate: false` (arquivos `lib/l10n` versionados; regeneração automática no checkout limpo revertia os delegates para os legados e o locale `pt` ficava sem suporte) (`vigia_ui/pubspec.yaml`, `l10n.yaml`, `lib/l10n/`, `lib/main.dart`, `test/helpers/pump_app.dart`)
- [2026-12-03] vigia_ui: migração `flutter/material.dart`→`material_ui` e `flutter/cupertino.dart`→`cupertino_ui` (deps + piso Flutter ≥3.47/Dart ^3.13; delegates Material/Cupertino do l10n gerado vêm dos pacotes novos, `flutter_localizations` só com `hide` deles) (`vigia_ui/pubspec.yaml`, `lib/`, `test/`)
- [2026-11-20] Stream local no emulador Android: MediaMTX anuncia `10.0.2.2` nos candidatos ICE; WHEP marca erro se o peer falhar após o negotiate (`mediamtx.yml`, `whep_live_session` Flutter/web)
- [2026-11-20] Listagem de devices: `TestDeviceSeed` (Câmera Teste) sempre primeiro (`DevicesDao.GetUserDevicesAsync`)
- [2026-11-20] API DEBUG: seed de thumbnails só para o pool mock, com JPEGs de capturas reais; edge sem seed (`SeedDeviceFramesWorker`, `Seed/Frames`, `extract_seed_frames.py`)
- [2026-10-27] Mobile release: upload do APK via script Python com `supportsAllDrives` (Shared Drive; `upload-apk-gdrive.py`)
- [2026-10-26] Mobile release: APK assinado publicado no Google Drive ao final do pipeline (`GDRIVE_CREDENTIALS`, `GDRIVE_FOLDER_ID`)
- [2026-10-26] vigia-web: `apiKey`/`vapidKey` Firebase fora do tree versionado (placeholders em `environment.ts` / `firebase-config.js`; prod via `FIREBASE_WEB_CONFIG_JSON_BASE64`)
- [2026-11-14] Onboard: GRU 37 em `models/gru37/` (path + features 37-D / resample 10 fps; cópia de `vigia-lab/models/gru38`)
- [2026-11-20] App: logout marca a sessão falsa na hora; limpeza de tokens, revogação Keycloak e cookies WebView são best-effort e não bloqueiam o redirect (`vigia_ui` `AuthSession.signOut`, `SettingsPage`)
- [2026-11-07] vigia-devices: release Docker Hub `pedroreis16/vigia-devices` via `worker-release.yml` (vídeos embutidos, tag rolling `worker`)
- [2026-11-07] MediaMTX hooks: normalizar LF + `.gitattributes` `*.sh eol=lf` (CRLF quebrava `runOnDemand` / `stream_on`)
- [2026-11-07] API DEBUG: seed de thumbnails JPEG embutidos no Redis para edge + pool mock (`SeedDeviceFramesWorker`, `Seed/Frames/*.jpg`)
- [2026-11-07] vigia-devices: worker mock não claima `TestDeviceSeed` (edge); pool só `MockDevicesSeed` (7) + `reserved_edge_ids`
- [2026-11-07] vigia-devices: worker mock (RTMP/thumbnail/queda+clipe) + seed DEBUG (`TestDeviceSeed` + `MockDevicesSeed`) + gate CI Python
- [2026-10-18] App: guia de perfil alinhada à web (edição, exclusão e prévia do plano ativo) e a barra inferior usa a foto (`vigia_ui`)
- [2026-10-18] Perfil web aplica troca ou remoção da foto só ao salvar; cancelar descarta a prévia (`vigia-web /profile`)
- [2026-10-18] App: lista e reprodução dos clipes de queda a partir do detalhe do dispositivo (`vigia_ui`)
- [2026-10-18] App: refresh inválido ou logout com access token morto limpa a sessão e volta ao overlay (`vigia_ui`)
- [2026-10-18] App: o redirect do Keycloak no WebView fecha o sheet no iPhone e o tema ignora o handoff do user agent VigiaApp (`vigia_ui`, tema `vigia`)
- [2026-10-18] Keycloak local: confirmação de e-mail desligada no realm `vigia` (`realm-export.json`, `apply-smtp.sh`)
- [2026-10-18] Prévia do plano no perfil separa Plano ativo e Editar meu plano (`vigia-web /profile`)
- [2026-10-18] Perfil web ganha prévia do plano com pacotes, uso e pagamentos de exemplo (`vigia-web /profile`)
- [2026-10-18] Streaming: MediaMTX `runOnDemand` pede `stream_on` e `runOnUnDemand` pede `stream_off` após 10s sem leitores (`mediamtx.yml`, `command/demand`)
- [2026-10-18] Convite não mostra mais a página "Abrir no aplicativo / Continuar na web": desktop recebe redirect HTTP e o celular tenta o app em página vazia (`InviteRedirectController`)
- [2026-10-18] Convite web reaproveita a sessão já aberta em vez de mandar de novo ao Keycloak (`KeycloakAuthService`, `localStorage`)
- [2026-10-18] Funcionamento do dispositivo suspenso: sem heartbeat MQTT, sem subscrição `system_status`, sem aviso `device_offline` e sem selo online/offline na web e no app. A coluna `last_heartbeat_at` permanece
- [2026-10-18] Thumbnail do device também sai em `GET /devices/{id}` (`DevicesService`)
- [2026-10-15] Auth da placa por mTLS no deploy (certificado emitido no registro e entregue no BLE) e Basic nos webhooks do Orion e do MediaMTX (`DeviceCertificate`, `ServiceBasic`, vigia-onboard, vigia_ui)
- [2026-10-15] O super admin não pode apagar a conta (`DELETE /users/me`, vigia-web `/profile`)
- [2026-10-15] Perfil web abre em leitura; editar revela o formulário e a foto troca pelo toque no avatar (`vigia-web /profile`)
- [2026-10-15] Perfil editável no web: nome, telefone e exclusão da conta via Admin API do Keycloak (`PUT`/`DELETE /users/me`, vigia-web `/profile`)
- [2026-10-15] Perfil: nome vindo do Keycloak e foto no MinIO (`User`, `UserProfileService`, `GET /users/me`, vigia-web `/profile`, vigia_ui Configurações)
- [2026-10-15] Status do dispositivo: health-check MQTT `system_status` no onboard, `LastHeartbeatAt`/`IsRunning` e um aviso `device_offline` quando o sinal some (`integration_runner.py`, `DeviceHealthService`, `DeviceHealthWorker`, vigia-web, vigia_ui)
- [2026-10-15] vigia-web: transição suave entre o detalhe do device e a página de clipes (`DevicePageTransitionService`, `withViewTransitions`)
- [2026-10-16] SignalR do compartilhamento chega no browser (negotiate sem cookies) e a remoção tira o usuário da página do device na hora (`DeviceGroupsRealtimeService`, `LayoutComponent`, `DeviceGroupsHub`, vigia_ui)
- [2026-10-15] Compartilhamento: landing anônima com app e web, convite de 5 minutos, grupo do owner no sync do Keycloak, SignalR também em track/untrack (`InviteRedirectController`, `DeviceShareService`, `GroupDao`, `GroupRealtimeNotifier`, vigia-web, vigia_ui)
- [2026-10-14] Onboard: identity, network, classifier e options num só `{DATA_DIR}/device.json`; JSON legados migram na primeira leitura (`shared/device_config.py`, seed `device.json`)
- [2026-10-12] Keycloak local: `ValidIssuer` = `localhost:81`; `LogoutRealmBaseUrl` + Host do iss para revoke no Docker; `:80`/LAN em `AdditionalValidIssuers` (`default.env`, `KeycloakSessionClient`)
- [2026-10-12] Logout orquestrado na API (`POST /users/logout`): revoga refresh no Keycloak e só então remove o push token do aparelho; restaura `PUT`/`DELETE /users/push-token` (`UserController`, `UserLogoutService`, vigia-web, vigia_ui)
- [2026-10-12] Alertas: 1 FCM por episódio de queda, reenvio até abrir o device, inbox server-side sincronizado (edge `apply_fall_label`, `FallAlertEpisode`/`UserNotification`, `FallAlertRetryWorker`, web + Flutter)
- [2026-10-12] Tema Keycloak `vigia`: remove prefetch hover de login-actions (evita page-expired em `reset-credentials` após login) e reinicia o fluxo OIDC nesse caso (`vigia-fields.js`)
- [2026-10-12] vigia-web: morph enter pinta o véu antes de soltar o bridge (`afterNextRender` + sem `display:contents`); handoff também em `sessionStorage` no tema Keycloak (`auth-to-shell-transition`, `index.html`, `vigia-fields.js`)
- [2026-10-12] vigia-web ↔ Keycloak: leave/submit sem double-POST, logo pinado no leave, morph enter sem flash de bridge, issuer local em `:81/auth`; override `login-page-expired` com auto-continue (`vigia-fields.js`, `auth-to-shell-transition`, `environment.ts`, tema `vigia`)
- [2026-10-09] Blur opcional: `IsBlurEnabled` envia `blur_on`/`blur_off`; clipes e blur ficam em `options.json` e o blur aplica-se na live SHM (`DevicesService`, `options_config.py`, `stream_control.py`, `capture_runner.py`, vigia-web, vigia_ui)
- [2026-10-08] App Flutter autentica no Keycloak (cliente `vigia-app`, PKCE na WebView); refresh e logout saem da API (`vigia_ui`, `apply-app-client.sh`, `OAuthExtension`)
- [2026-10-08] Clipes: thumbnail e playback saem na lista do clipe pronto; poster ausente é gerado a partir do MP4 na primeira leitura (`ClipIngestService`, `device-clips`)
- [2026-10-08] Clipes: poster JPEG na montagem; a lista devolve thumbnail e playback com token efêmero; o MP4 sai por faixas HTTP (`DevicesClipController`, `device-clips`)
- [2026-10-08] Onboard: thumbnail sai do loop YOLO e vira Process filho, como stream e clips (`thumbs_runner.py`, `stream/__init__.py`)
- [2026-10-06] Thumbnails: a captura volta a enviar o JPEG a cada 60s; POST do frame é anônimo e o GET usa o token efêmero (`frame_uploader.py`, `capture_runner.py`, `DevicesFrameController`)
- [2026-10-06] vigia-web: lista e reprodução dos clipes de queda no detalhe; GET de clips autenticado (`DevicesClipController`, `device-clips`)
- [2026-10-06] vigia-web ↔ Keycloak: morph de login (callback arma o véu) e logout (tema revela o formulário); cookie `vigia_auth_handoff` (`auth-page-handoff`, `index.html`, `themes/vigia/login`)
- [2026-10-06] Tema de login `vigia`: seletor de idioma oculto no login, cadastro e redefinição de senha; o realm continua com `en` e `pt-BR` (`vigia.css`, `vigia-fields.js`)
- [2026-10-06] Keycloak local: realm `vigia` com locales `en` e `pt-BR`, padrão `pt-BR` (`realm-export.json`, `apply-locales.sh`)
- [2026-10-06] DEBUG: o startup vincula o usuário `admin` ao device de teste `Vigia-a1b2c3d4` (`TestDeviceLocalSeed`)
- [2026-10-06] Keycloak local: usuário `admin` do realm `vigia` (UUID do antigo super usuário, papel `realm-admin`); o upsert o vincula ao grupo que já possui (`realm-export.json`, `apply-realm-admin.sh`, `KeycloakUserSyncService`)
- [2026-10-06] Onboard: stream em CRF 18 no processo RTMP; clips guardam JPEG na resolução da câmera, fora do ciclo do YOLO (`rtmp.py`, `clips_runner.py`, `clip_frame_shm.py`)
- [2026-10-06] Onboard: o processo de clips reduz o frame ao vivo para caber em `CLIP_MAX_PAYLOAD` antes do ring (`clips_runner.py`, `clip_frame_shm.py`)
- [2026-10-06] vigia-web autentica com Keycloak (PKCE); a API aceita esse access token além do JWT do app (`keycloak-js`, `OAuthExtension`, `apply-web-client.sh`)
- [2026-10-05] Clipes: a placa envia os PNG em paralelo e a API reordena a sequência antes do MP4 (`clip_export.py`, `ClipIngestService`, `ClipStaging`, `ClipAssemblyWorker`)
- [2026-10-05] Onboard: a janela de clipes e o fps do MP4 seguem a taxa da câmera, como o stream (`clips_runner.py`, `capture_runner.py`, `settings.py`)
- [2026-10-05] Clipes: `IsClipsEnabled` envia `clips_on`/`clips_off`; o onboard persiste `clips.json` e aplica a flag no arranque da captura (`DevicesService`, `clips_config.py`, `integration_runner.py`, `capture_runner.py`)
- [2026-10-05] API: consultas de membros do grupo religadas sobre `users` (e-mail e telefone) — alerta, SignalR, claim e listagem (`UserDao`, `AlertService`, `GroupRealtimeNotifier`, `DevicesService`, `DeviceUsersService`)
- [2026-10-05] seed-codes: o Makefile usa o `.venv` local quando ele existe (`Makefile`)
- [2026-10-05] seed-codes: `publish_clip.py` extrai frames de um vídeo e envia o clipe para a API (`publish_clip.py`, `Makefile`)
- [2026-10-04] Clipes: a placa envia a janela de queda em PNG sem perdas e a API monta o MP4 (`DevicesClipController`, `stream/clip_export.py`, `clips_runner.py`)
- [2026-10-04] Remove a sign key Ed25519 do registro, da identidade edge e do upload de frames (`vigia-api`, `vigia-bootstrap`, `vigia-fall`, `seed-codes`)
- [2026-10-04] App: pareamento BLE sem desafio Ed25519; registro de device sem `signPublicKey` obrigatória (`vigia_ui`, `DevicesService`)
- [2026-10-04] Onboard: pareamento BLE sem desafio Ed25519 nem chaves privadas em `identity.json` (`interface/provision/`, `shared/settings.py`)
- [2026-10-04] Onboard: o stream publica no fps da fonte (`CAP_PROP_FPS`); `FRAME_RATE` fica na classificação (`capture_runner.py`)
- [2026-10-04] Onboard: instalador Linux ARM64 do serviço único `vigia` com YOLO NCNN no bundle (`vigia-onboard/deploy/`, `Makefile`, `onboard-release.yml`)
- [2026-10-04] Onboard: em debug local, `WIFI_MOCK` segue `DEBUG` quando não está no `.env` — o interface grava `network.json` e abre o gate da captura (`shared/settings.py`)
- [2026-10-04] Onboard: módulo `interface` (porte do control plane do bootstrap no mesmo instalador); gate `capture.hold`/`restart`/`pid` bloqueia captura e integração até o provisionamento; `classifier.json` (`interface/`, `shared/capture_gate.py`, `capture_runner`, `integration_runner`)
- [2026-10-04] Keycloak: telefone obrigatório no perfil do usuário e no cadastro do tema `vigia` (`user-profile.json`, `themes/vigia/login/`, `apply-smtp.sh`)
- [2026-10-04] Compose local: MailHog recebe e-mails do Keycloak (verificação e redefinição de senha) (`docker-compose/local/docker-compose.yaml`, `keycloak/apply-smtp.sh`, `realm-export.json`)
- [2026-10-04] Compose local: Keycloak importa o realm `vigia` no start a partir de `realm-export.json` (`docker-compose/local/docker-compose.yaml`)
- [2026-10-04] Keycloak publica ações de usuário no RabbitMQ; a API sincroniza `users` e desativa push tokens na exclusão (`vigia-webhook`, `Vigia.AMQP`, `KeycloakUserSyncService`)
- [2026-10-04] Tema de login `vigia`: rótulos de lembrar/esqueci/voltar seguem o locale do Keycloak (`themes/vigia/login/messages/`, `footer.ftl`)
- [2026-10-03] Compose local: tema de login Keycloak `vigia` (cores/logo do auth web e Flutter) (`docker-compose/local/keycloak/`, `docker-compose.yaml`)
- [2026-10-03] Compose local: Keycloak atrás do Traefik em `/auth` (`docker-compose/local/docker-compose.yaml`)
- [2026-10-03] Compose local: Keycloak no mesmo Postgres da API, isolado no schema `keycloak` (`docker-compose/local/docker-compose.yaml`, `postgres/init/01-keycloak-schema.sql`)
- [2026-09-30] Onboard: supervisão de stream/clips sai do loop YOLO (thread + Event); escrita live SHM sem cópia extra (`stream/__init__.py`, `capture_runner.py`, `live_frame_shm.py`)
- [2026-09-28] Onboard: módulo `stream/` (lib do capture) — Processes isolados RTMP/FFmpeg→MediaMTX e janela de clips 30s; ControlShm + LiveFrameShm + ClipFrameRing; cmds FIWARE `stream_*`/`clips_*` (`stream/`, `shared/stream_control.py`, `capture_runner`, `integration_runner`)
- [2026-09-28] seed-codes: Makefile ponto de entrada (`seed`, `publish-frame`, `convert`, `deps`, `test`); `.env` opcional (`Makefile`)
- [2026-09-28] Onboard: integração FIWARE/MQTT no processo `integration` (poll SHM → Ultralight attrs; cmds `device_update`/stream stub); `DATA_DIR` identity/network; `paho-mqtt` (`integration_runner`, `fall_ipc`, `settings`)
- [2026-09-27] Onboard: classificação no `core/` (thread no capture); `save_points` só points brutos; math+GRU; SHM `fall_state`; sem `python -m core` (`.vscode` alinhado)
- [2026-09-27] Onboard: `python -m integration` — `integration_root`, lazy `get_settings` no `shared`, Makefile + testes
- [2026-09-27] Onboard: testes em `tests/` por módulo (`tests/shared/`, `tests/capture/`, `tests/core/`)
- [2026-09-27] Onboard: inicialização individual `python -m capture` / `python -m core`; runtime e venv na raiz (`shared/runtime.py`, `Makefile`)
- [2026-09-27] Docs: remove `vigia-services` (Go), `vigia-onboard-test` (C++) e integração Go do onboard; estrutura atual é Python (`docs/project-structure.md`, `.cursor/rules/project-documentation.mdc`, `.vscode`)
- [2026-09-27] Onboard: `paths`, `settings` e `yolo_export` passam para `shared/` (`shared/`, `capture/src/`)
- [2026-09-27] Onboard capture: `lap` para YOLO `track`/BoT-SORT (`capture/requirements.txt`)
- [2026-09-26] Onboard: compound `Debug Onboard` + tarefa `onboard: run` (`.vscode/launch.json`, `.vscode/tasks.json`)
- [2026-09-26] Onboard: Makefile deixa de fazer `export` global do `.env` (rebentava `require_file` no 2.º `make`) (`Makefile`)
- [2026-09-26] Onboard: Makefile portátil Windows (`cmd`) e macOS/Linux (`sh`); bootstrap também procura `py`/`python` (`Makefile`, `capture/src/bootstrap.py`)
- [2026-09-25] Onboard: `make capture` prepara o runtime e executa o loop OpenCV+YOLO (`src/bootstrap.py`, `src/capture_runner.py`, `src/settings.py`, `src/yolo_model.py`)
- [2026-09-25] Onboard: export YOLO instala `onnx`/`onnxslim`, coloca o venv no PATH e desliga o AutoUpdate do Ultralytics (`Makefile`, `capture/requirements.txt`, `src/bootstrap.py`)
- [2026-09-24] Onboard: raiz só Makefile + `.env`; `make capture` inicializa o venv/deps/YOLO de `capture/` (`src/bootstrap.py`)
- [2026-09-23] API FIWARE: registration de comandos usa `Fiware:ProviderUrl` (`http://iot-agent:4041`); remove registrations órfãs no path Traefik `/iot` que faziam `START_STREAMING` retornar 502 (`FiwareService`, `OrionRegistrationSync`)
- [2026-09-20] AlertService: resolve entity Orion `Sensor:{deviceId}` (clone IoT Agent) além de `urn:ngsi-ld:{name}`; Firebase local via `firebase-service-account.json` montado (`CredentialPath`)
- [2026-09-19] API FIWARE: provisionamento MQTT inclui `apikey` do serviço; startup remove clones `Sensor:{deviceId}` e reprovisiona se faltar apikey (`FiwareService.RegisterSensorAsync`)
- [2026-09-19] Fall: em SUSPECT, score na zona morna (≥ low) confirma FALL após `persistence_frames` (pós-impacto); só score < low aborta para NORMAL (`fall_detector.py`)
- [2026-09-19] Fall: FrameWorker enfileira todas as classificações para o FIWARE (sem dedupe por estado); MQTT continua a publicar cada evento da SHM (`frame_worker`)
- [2026-09-14] Onboard capture: YOLO pose por plataforma (ONNX/CoreML/NCNN) com export on-demand, alinhado ao fall (`vigia-capture/src/yolo_export.py`, `yolo_model.py`, `capture_runner.py`)
- [2026-09-12] Fall: `FallDetector.update` completa transições SUSPECT→FALL/NORMAL/FALSE_POSITIVE por score persistente/timeout (`fall_detector.py`)
- [2026-09-12] Fall: publicação FIWARE contínua em `suspect`/`fall` (todo frame do percurso NORMAL→SUSPECT→FALL); dedupe no capture só para `normal`/outros; FIWARE publica cada evento da SHM (`frame_worker`, `fiware_runner`)
- [2026-09-12] Bootstrap: `WIFI_MOCK=true` grava `network.json` automaticamente em debug (`ensure_mock_network`, `MOCK_*` env)
- [2026-09-12] Bootstrap: BLE opcional em debug (`BLE_ENABLED=false`); `bless` só em Linux/deploy; lazy import (`provision/ble.py`, `runner.py`, `requirements.txt`)
- [2026-09-12] seed-codes: conversor AVI → MP4 via ffmpeg (`video_converter.py`)
- [2026-09-12] Fall: export YOLO alinhado a `YOLO_IMGSZ` (input fixo ONNX/NCNN); `track` usa imgsz do artefato; reexport automático se divergir (`yolo_export`, `frame_processor`)
- [2026-09-12] Fall: YOLO pose por plataforma (ONNX/CoreML/NCNN) com export on-demand; bundle só NCNN; GRU em `models/`; sem `.pt` no produto (`shared/yolo_export.py`, `ensure_yolo_model.py`, `.spec`, Dockerfile)
- [2026-08-28] vigia_ui: não exige localização para scan BLE no Android 12+; localização permanece apenas no Android 11 e anteriores (`ble_pairing_service.dart`, `device_info_plus`)
- [2026-08-28] Streaming: URL de publicação separada da API e entregue no provisionamento BLE, com fallback para payloads antigos (`Streaming:IngestUrl`, `stream_ingest_url`, FFmpeg)
- [2026-08-27] Deploy prod: Mosquitto WebSocket em subdomínio dedicado `mosquitto.vigiadeteccoes.com.br` (WSS :443); edge deriva host/porta/path em `fiware_runner.py` (`docker-compose/deploy/infra.sh`, `infrastructure-compose.yaml`)
- [2026-08-26] vigia-api Swagger: correção geração OpenAPI (upload OTA `IFormFile`), metadados `Vigia API v1`, remoção de `TagDescriptionsDocumentFilter` (`Program.cs`, `DeviceUpdatesController.cs`)
- [2026-08-25] Seed local do edge: `seed-codes/seed_local_edge.py` + `edge-data/` (TestDeviceSeed); bootstrap/fall `.env.example` com `DATA_DIR=../edge-data`
- [2026-08-25] vigia_ui iOS: `NSLocalNetworkUsageDescription` no `Info.plist` para HTTP à API na LAN; probe debug `debug_api_connectivity_probe.dart`; parsing seguro de erros Dio no login
- [2026-08-24] vigia_ui: Firebase/FCM fora do build iOS — overrides path `packages/firebase_*_android` (só plataforma Android); teste `push_notification_android_only_test.dart`
- [2026-08-24] Edge debug local: OTA/install derivados de `DATA_DIR` (placa mantém `/var/lib/vigia/ota`); launch configs Python; `.env` local sem paths de instalação (`provision/settings.py`, `shared/settings.py`, `ota.py`, `fiware_runner.py`, `.vscode/launch.json`)
- [2026-08-24] Fall: pipeline captura→YOLO com backpressure (skip vs drop-oldest), archive no ritmo de classificação, YOLO `YOLO_IMGSZ`/`YOLO_TRACKER`, warmup `p{id}=k/N` e métricas `capture metrics` (`capture_runner`, `frame_worker`, `frame_processor`, `settings`, classifiers)
- [2026-08-24] Fall: captura full-rate desacoplada — todos os frames arquivados (`CaptureFrameArchive`); classificação subsampled em `FRAME_RATE`; sem throttle no loop (`capture_runner`, `frame_archive`, `settings`)
- [2026-08-23] vigia-fall: STATE_LOG_MODE verbose + fallback standalone + fix perda SHM (`log_bridge`, `frame_worker`, `settings`, `main.py`)
- [2026-08-23] vigia-fall: fall_state e logs via EventShmRing (padrão streaming); LogDrain no supervisor; Queue removida (`shared/event_shm.py`, `integration/fall_shm.py`, `shared/log_bridge.py`, `frame_worker`, `main.py`)
- [2026-08-23] Fall: streaming low-latency — shared memory (`frame_shm`), captura full-rate com `stream_on`, YOLO em `FRAME_RATE`, publish direto FFmpeg low-delay (`capture_runner`, `streaming/rtmp.py`, `main.py`)
- [2026-08-23] vigia-fall: logging centralizado + fall state IPC leve + MQTT persistente no processo FIWARE (`shared/log_config.py`, `integration/fall_ipc.py`, `fiware_runner`, `frame_worker`)
- [2026-08-23] Fall: IPC/streaming cross-platform (Windows/macOS spawn) — `freeze_support`, stop graceful da Queue, ffmpeg PATH/Homebrew, `close_fds` só em Unix (`streaming/mp_compat.py`, `rtmp.py`, `main.py`)
- [2026-08-23] Fall: streaming RTMP isolado em processo sob demanda (`streaming/`); frames via Queue IPC só com `stream_on`; captura sem FFmpeg (`main.py`, `capture_runner`, `streaming/`)
- [2026-08-23] Fall: publicar todos os `fall_state` (normal/suspect/fall/…) com dedupe; payload UltraLight canónico para Orion (`notify_fall` + `normalize_fall_state`)
- [2026-08-23] Fall: miolo pluggável `math`/`gru` (`capture/classifiers/`), leitura de `classifier.json`, port ONNX GRU, `notify_fall`, YOLO partilhado via `extract_poses`
- [2026-08-23] Bootstrap: seleção de classificador no LCD (`MODELO`/`MODELO_PICK`), persistência `classifier.json` (default `math`), `ensure_classifier_config` antes do auto-start do fall (`provision/classifier.py`, `ui/menu.py`, `ui/status.py`)
- [2026-08-26] vigia-web: aceitar convite de compartilhamento (`/invite/:token`, `AcceptShareInviteService`, `PendingInviteService`, redirect pós-login/register); `_redirects` `/invite/*`; API landing com link web (`Invite:WebInviteBase`)
- [2026-08-26] vigia-web: logout morph no shell (toolbar expande até tela cheia, logo centraliza; navega para `/login` após animação)
- [2026-08-26] vigia-web: transição login→shell estilo Flutter (véu primário encolhe para toolbar, logo voa 780ms; `AuthExitTransitionService`, `AuthToShellTransitionComponent`)
- [2026-08-26] vigia-web: push FCM web (Firebase SDK, service worker, token `platform: web`, sino na toolbar, histórico local, navegação para `/devices/:id`); API aceita `web` + `WebpushConfig` no multicast (`UserPushTokenService`, `FirebasePushNotificationService`)
- [2026-08-25] vigia-web prod: Cloudflare Pages (Wrangler) em `vigiadeteccoes.com.br`; remove container web do compose deploy; `web-release.yml` sem Docker Hub/Portainer; `_redirects` SPA
- [2026-08-25] Deploy vigia-web: Dockerfile nginx SPA, Traefik local (`localhost:81/`) e prod (`vigiadeteccoes.com.br`), Docker Hub `pedroreis16/vigia-web`, `web-release.yml`, CI Angular no quality gate de PR
- [2026-08-25] vigia-web: auth unificada estilo Flutter (`/login` com toggle login/cadastro, fundo `#669CEE`, logo dark, CTA verde); `/register` → `/login?mode=register`
- [2026-08-25] vigia-web: tema claro only (como Flutter); remove toggle dark, `darkModeSelector: false`
- [2026-08-25] vigia-web: fundo da página e cards alinhados ao Flutter (surface-50/950 + content); corrige escala dark do Aura
- [2026-08-25] vigia-web: tema alinhado ao Flutter (`#669CEE`, default light); ThemeService inicia no AppComponent
- [2026-08-25] vigia-web: toolbar full-bleed com logo Vigia à esquerda e avatar/logout à direita (sem links de nav)
- [2026-08-25] vigia-web: shell com toolbar superior (cores primary do VigiaTheme, nav Dispositivos/Home, avatar + popover logout); remove sidebar; logout sai da Home
- [2026-08-25] vigia-web: detalhes do device (`/devices/:id`, `/devices/:id/clips`), stream WHEP, edição, usuários/sharing, SignalR; `streamBaseUrl` nos environments; use cases e services de device detail
- [2026-08-25] docker-compose local: CORS no Traefik para rota `vigia-api` (`cors@file`), permitindo o web Angular em `localhost:4200` sem alterar a API (`/devices`, cards, `GetDevicesService` → `GET /devices/list`); default pós-login `/devices`
- [2026-08-23] vigia-web: `apiUrl` absoluto nos environments (sem `proxy.conf.json`); services usam paths relativos + `ApiBaseUrlInterceptor`
- [2026-08-23] vigia-web: auth JWT (login/cadastro) no lugar de OAuth2; use cases, sessão, interceptors, `/login` `/register`
- [2026-08-23] Regras Cursor: `project-documentation.mdc` no formato conciso (mapa + testes); restaurar `vigia-web-usecases.mdc` e `vigia-web-api-urls.mdc`
- [2026-08-23] Fix upsert de push token: reativar soft-delete no re-login (`UserPushTokenDao.UpsertAsync`); testes unitários em `Vigia.Database.UnitTests`
- [2026-08-23] Fix stream/comandos 404: reconciliar devices órfãos DB→FIWARE no startup; `RegisterSensorAsync` idempotente; falha real em registro/comando (`FIWARE_PROVISION_FAILED` / `FIWARE_COMMAND_FAILED`)
- [2026-08-23] Fix local FIWARE: Traefik passa a aceitar Host `host.docker.internal` (API usava essa URL e recebia 404); build local da API em Debug para seed FIWARE (`docker-compose/local/docker-compose.yaml`)
- [2026-08-23] vigia-web: trocar Euclid Circular A (paga/CDNFonts) por Plus Jakarta Sans via Google Fonts; remover `public/fonts/` e scripts de download/conversão
- [2026-08-23] vigia-web: restaurar PrimeNG Community via `@openng/optimus-ui` 2.0.1 (MIT), sem `primeng` comercial (`vigia.theme.ts`, provideOptimus, input/message/home)
- [2026-08-23] vigia-web: remover PrimeNG (licença comercial) e passar a HTML nativo + Tailwind 4 (`shared/theme/vigia.theme.css`, input, message, home)
- [2026-08-23] vigia-web: documentar boilerplate em camadas (`core`/`pages`/`shared`) e corrigir referências (barrels, OAuth, rotas, builders `@angular/build`)
- [2026-08-23] Regra Cursor atualizada para referenciar seções extras 6–8 (`.cursor/rules/project-documentation.mdc`)
- [2026-08-23] Documentação inicial completa da estrutura do repositório (`docs/project-structure.md`)
