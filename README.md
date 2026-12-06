# Herrcht Client

Cliente oficial em **Flutter / Dart** do **Herrcht**, um jogo MMO de estratégia e administração de civilização *open-source* e *autohospedável*.

Este cliente foi projetado para ser **multi-instância**: ele não é vinculado a um único servidor central, permitindo que o jogador adicione, gerencie e conecte-se a diferentes instâncias independentes do [`herrcht-server`](https://github.com/herrcht/herrcht-server), cada uma com seu próprio mundo, contas e regras.

## Principais Funcionalidades (Etapa 3 — Fundação & Identidade)

- **Gerenciamento Multi-Servidor**: Adição, remoção e verificação em tempo real (`GET /api/v1/status`) de múltiplas instâncias.
- **Autenticação por Instância**: Cadastro (`POST /api/v1/auth/register`), login (`POST /api/v1/auth/login`) e encerramento de sessão (`POST /api/v1/auth/logout`) isolados por servidor.
- **Sessão Persistente via Token**: Armazenamento local seguro do `X-Auth-Token` por servidor para reconexão automática.
- **Perfil do Jogador**: Consulta aos dados gerais da conta autenticada (`GET /api/v1/auth/me`) e tratamento padronizado de erros **RFC 9457** (`application/problem+json`).


## Requisitos

- **Flutter SDK**: 3.24+ (Dart 3.5+)
- **Servidor compatível**: [`herrcht-server`](https://github.com/herrcht/herrcht-server) em execução (API `/api/v1`)

## Como Executar

1. **Instale as dependências:**
```bash
   flutter pub get
```

2. **Execute no dispositivo desejado:**

```bash
# Linux / Windows / macOS
flutter run -d linux

# Web (Chrome)
flutter run -d chrome

# Android / Emulador (use [http://10.0.2.2:8080](http://10.0.2.2:8080) para acessar o localhost da máquina host)
flutter run -d android
```


3. **Execute os testes:**
```bash
flutter test

```


## Estrutura de Módulos (`lib/`)

```text
lib/
├── main.dart                  # Ponto de entrada e tema da aplicação
├── models/                    # Modelos de domínio e DTOs da API v1
│   ├── api_problem.dart       # Parser de erros RFC 9457 (Problem Details)
│   ├── server_entry.dart      # Configuração persistida de cada servidor
│   ├── server_status.dart     # Resposta de GET /api/v1/status
│   └── user_profile.dart      # Resposta de GET /api/v1/auth/me
├── services/                  # Comunicação HTTP e persistência local
│   ├── herrcht_api_client.dart
│   └── server_storage.dart
└── screens/                   # Interface gráfica (Telas)
    ├── servers_screen.dart    # Lista e cadastro de servidores
    ├── auth_screen.dart       # Login e criação de conta na instância
    └── profile_screen.dart    # Dados gerais do jogador e logout

```
## Licença

Consulte o arquivo `LICENSE` na raiz do repositório.