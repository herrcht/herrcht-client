# Herrcht — Client

[ English ](#-english) | [ Português ](#-português)

---

## 🇺🇸 English

### About the Project
**Herrcht** is an open-source, self-hosted multiplayer strategy and civilization management game inspired by titles like Ikariam and OGame.

* **Architecture:** Decoupled multi-repository setup (Java/Spring Boot backend at [`herrcht-server`](https://github.com/herrcht/herrcht-server), Flutter/Dart client at `herrcht-client`).
* **Philosophy:** Server-authoritative rules, independent self-hosted instances, and an AGPLv3 open-source core.
* **Game Guide & Mechanics:** Check the [**Herrcht Client Wiki**](https://github.com/herrcht/herrcht-client/wiki) for detailed explanations of resources, colony economy, and all 10 structures.

### Playing & Downloads
* **Official Web Client (GitHub Pages):** Play directly in your browser at **[https://herrcht.github.io/herrcht-client/](https://herrcht.github.io/herrcht-client/)**.
* **Desktop Binaries (Linux & Windows):** Download pre-built standalone packages from the [**Releases**](https://github.com/herrcht/herrcht-client/releases) page.

### Connecting to Instances & Metaserver
* **Public Server Discovery:** The client automatically fetches the curated list of public instances from [`herrcht-metaserver`](https://github.com/herrcht/herrcht-metaserver) (`https://herrcht.github.io/herrcht-metaserver/servers.json`).
* **Manual Servers:** You can also add any private or community-hosted instance manually via URL.
* **Connection Security:** To protect player credentials and session tokens (`X-Auth-Token`) against Man-in-the-Middle (MitM) interception, public servers must use **HTTPS** (unencrypted `HTTP` is only permitted for local development hosts such as `localhost` or `127.0.0.1`).

### Building from Source

#### Prerequisites
* Flutter SDK `3.47.9` (or compatible stable release)

#### Run & Build Commands
```bash
# Install dependencies and generate localization files
flutter pub get
dart run tool/sync_l10n.dart
flutter gen-l10n

# Run tests and static analysis
flutter analyze
flutter test

# Build for Web
flutter build web --release --base-href "/"

# Build for Linux Desktop
flutter build linux --release

# Build for Windows Desktop
flutter build windows --release

```

### Contributing & Governance (JIT Approach)

We adopt a **Just-In-Time (JIT)** community governance model. As the core is currently under early active development, community standards, contribution guidelines, and governance models will be established collaboratively based on actual demand.

If you are interested in contributing, co-defining governance standards, or building the project from the ground up:

* Open an **Issue** or **Discussion** in this repository.
* Contact the maintainer: `@cosmosurtada`

### License

This project is licensed under the **GNU Affero General Public License v3.0 (AGPL-3.0)** — see the [LICENSE](./LICENSE) file for details.

---

## 🇧🇷 Português

### Sobre o Projeto

**Herrcht** é um jogo multiplayer open-source e autohospedado de estratégia e gerenciamento de civilizações, inspirado em clássicos como Ikariam e OGame.

* **Arquitetura:** Estrutura multirepositório desacoplada (backend em Java/Spring Boot no [`herrcht-server`](https://github.com/herrcht/herrcht-server), cliente em Flutter/Dart no `herrcht-client`).
* **Filosofia:** Autoridade máxima do servidor, instâncias autohospedadas independentes e núcleo open-source sob licença AGPLv3.
* **Guia do Jogo & Estruturas:** Acesse a **[Wiki do Herrcht Client](https://github.com/herrcht/herrcht-client/wiki)** para explicações detalhadas sobre recursos, economia da colônia e todas as 10 construções.

### Como Jogar & Downloads

* **Cliente Web Oficial (GitHub Pages):** Jogue diretamente pelo navegador em **[https://herrcht.github.io/herrcht-client/](https://herrcht.github.io/herrcht-client/)**.
* **Binários Desktop (Linux & Windows):** Baixe os pacotes compilados na página de **[Releases](https://github.com/herrcht/herrcht-client/releases)**.

### Conexão com Instâncias & Metaserver

* **Descoberta de Servidores Públicos:** O cliente carrega automaticamente a lista curada de instâncias públicas do [`herrcht-metaserver`](https://github.com/herrcht/herrcht-metaserver) (`https://herrcht.github.io/herrcht-metaserver/servers.json`).
* **Servidores Manuais:** Também é possível adicionar qualquer instância privada ou comunitária manualmente através da URL.
* **Segurança de Conexão:** Para proteger as credenciais e tokens de sessão (`X-Auth-Token`) contra interceptação (*Man-in-the-Middle*), servidores públicos devem utilizar **HTTPS** (`HTTP` sem criptografia é permitido apenas para desenvolvimento local, como `localhost` ou `127.0.0.1`).

### Compilando a partir do Código-Fonte

#### Pré-requisitos

* Flutter SDK `3.47.9` (ou versão stable compatível)

#### Comandos de Execução e Build

```bash
# Instalar dependências e gerar arquivos de localização
flutter pub get
dart run tool/sync_l10n.dart
flutter gen-l10n

# Rodar análise estática e testes
flutter analyze
flutter test

# Compilar para Web
flutter build web --release --base-href "/"

# Compilar para Desktop Linux
flutter build linux --release

# Compilar para Desktop Windows
flutter build windows --release

```

### Contribuição & Governança (Abordagem JIT)

Adotamos uma governança de comunidade **Just-In-Time (JIT)**. Como o núcleo está na fase inicial de desenvolvimento ativo, padrões de comunidade, guias de contribuição e modelos de governança serão definidos colaborativamente conforme a demanda surgir.

Se você tem interesse em contribuir, ajudar a estruturar as diretrizes da comunidade ou construir o projeto desde a base:

* Abra uma **Issue** ou **Discussion** neste repositório.
* Entre em contato com a mantenedora: `@cosmosurtada`

### Licença

Este projeto está licenciado sob a **GNU Affero General Public License v3.0 (AGPL-3.0)** — consulte o arquivo [LICENSE](./LICENSE) para mais detalhes.
