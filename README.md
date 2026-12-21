# Herrcht — Client

### About the Project
**Herrcht** is an open-source, self-hosted multiplayer strategy and civilization management game inspired by titles like Ikariam and OGame.

- **Architecture:** Decoupled multi-repository setup (Java/Spring Boot backend at [`herrcht-server`](https://github.com/herrcht/herrcht-server), Flutter/Dart client at `herrcht-client`).
- **Philosophy:** Server-authoritative rules, independent self-hosted instances, and an AGPLv3 open-source core.
- **Game Guide & Mechanics:** Check the [**Herrcht Client Wiki**](https://github.com/herrcht/herrcht-client/wiki) for detailed explanations of resources, colony economy, and all 10 structures.

### Playing & Downloads
- **Official Web Client (GitHub Pages):** Play directly in your browser at **[https://herrcht.github.io/herrcht-client/](https://herrcht.github.io/herrcht-client/)**.
- **Desktop Binaries (Linux & Windows):** Download pre-built standalone packages from the [**Releases**](https://github.com/herrcht/herrcht-client/releases) page.

### Connecting to Instances & Metaserver
- **Public Server Discovery:** The client automatically fetches the curated list of public instances from [`herrcht-metaserver`](https://github.com/herrcht/herrcht-metaserver) (`https://herrcht.github.io/herrcht-metaserver/servers.json`).
- **Manual Servers:** You can also add any private or community-hosted instance manually via URL.
- **Connection Security:** To protect player credentials and session tokens (`X-Auth-Token`) against Man-in-the-Middle (MitM) interception, public servers must use **HTTPS** (unencrypted `HTTP` is only permitted for local development hosts such as `localhost` or `127.0.0.1`).

### Building from Source

#### Prerequisites
- Flutter SDK `3.47.9` (or compatible stable release)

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

### Community Standards & Governance

Please read our [Code of Conduct](CODE_OF_CONDUCT.md) before participating in this repository.

We adopt a **Just-In-Time (JIT)** community governance model. As the core is currently under early active development, contribution guidelines and governance models will be established collaboratively based on actual demand.

If you are interested in contributing, co-defining governance standards, or building the project from the ground up:

* Open an **Issue** or **Discussion** in this repository.
* Contact the maintainer: `@cosmosurtada`

### License

This project is licensed under the **GNU Affero General Public License v3.0 (AGPL-3.0)** — see the [LICENSE](LICENSE) file for details.
