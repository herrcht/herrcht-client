# Herrcht --- Consolidação do Escopo v0.4.0 e Roadmap Futuro

> **Critério de consolidação:** este documento reúne as informações do
> material de origem, elimina repetições e trata as definições mais
> recentes como autoridade quando existem versões anteriores
> conflitantes. Portanto, decisões registradas nas seções finais do
> material prevalecem sobre propostas e hipóteses apresentadas
> anteriormente.

## 1. Diretriz geral

A v0.4.0 concentra-se em operação da instância, identidade e segurança
de contas, recursos sociais e moderação, além de melhorias na
experiência do cliente. A reformulação econômica permanece fora deste
recorte.

O escopo de identidade e e-mail foi amadurecido ao longo das discussões.
Para esta consolidação, vale o desenho final:

-   **Nickname + senha** são as credenciais de autenticação.
-   O **e-mail é opcional** no cadastro e funciona como atributo de
    segurança e comunicação.
-   Uma conta pode jogar normalmente sem e-mail ou com e-mail ainda não
    verificado.
-   A recuperação de senha por autoatendimento depende de e-mail
    verificado.
-   A troca de e-mail de uma conta verificada exige confirmação nos dois
    endereços e abre uma janela de reversão de 3 dias.

## 2. Escopo da v0.4.0

### 2.1 Operação e administração

#### HR-13 --- Spring Boot Shell / CLI Administrativa (`herrcht-server`)

Implementar comandos administrativos locais por socket `127.0.0.1` e/ou
API Key local para gestão da instância.

Responsabilidades previstas:

-   Atribuição de cargos `ADMIN` e `GAMEMASTER`.
-   Ações de moderação:
    -   `mod-mute`
    -   `mod-ban`
    -   `mod-revoke`
-   Avisos globais:
    -   `sys-broadcast`

#### HR-14 --- `ServerUpdateCheckService` (`herrcht-server`)

Implementar um job agendado diariamente para consultar o `version.json`
remoto.

O serviço deverá:

-   Detectar atualizações disponíveis.
-   Deduplicar alertas para evitar notificações repetidas.
-   Enviar notificação automática por mensagem `SYSTEM` aos usuários com
    permissão `ADMIN` ou `GAMEMASTER`.

### 2.2 Cliente e localização

#### HR-16 --- Envio de idioma nos documentos (`herrcht-client`) --- parcial

O cliente Flutter deverá enviar o parâmetro `?language=` nas requisições
de documentos localizados, por exemplo:

`GET /api/status?language=`

**Limite deste escopo:** esta consolidação inclui somente a parte de
localização/envio do idioma. A outra parte da HR-16, relacionada ao
consumo de coeficientes econômicos dinâmicos, pertence à reformulação
econômica e está fora deste recorte.

### 2.3 Moderação

#### HR-29 --- Desacoplamento de apelações (`moderation` ↔ `messaging`)

Remover do módulo `messaging`:

-   `ChannelType.MODERATION_APPEAL`
-   `ModerationAppealController`

Criar no módulo `moderation` uma estrutura própria para apelações,
incluindo dados, entidades e ciclo de vida dedicados.

**Restrição arquitetural:** não reutilizar `MessageThread` para
representar apelações de moderação.

#### HR-30 --- Social e Moderação v0.4.0 (`herrcht-server` / `herrcht-client`)

O escopo reúne os seguintes recursos:

1.  **Bloqueio de usuários (`user_blocks`)**
    -   Impedir o envio de mensagens diretas (DMs) entre usuários que se
        bloquearam.
    -   Filtrar no Chat Global as mensagens dos usuários bloqueados,
        conforme a regra de bloqueio definida pelo produto.
2.  **Evidências de denúncias**
    -   Criar snapshot imutável de mensagens privadas denunciadas.
    -   Preservar evidências auditáveis para análise da moderação.
3.  **Remoção de mensagens do Chat Global**
    -   Permitir remoção em tempo real por eventos STOMP no tópico
        `/topic/chat.{channel}`.
    -   Manter trilha de auditoria das operações de moderação.
4.  **Templates de mensagens diretas**
    -   Disponibilizar modelos de mensagens diretas.
    -   A distribuição e a prioridade dos templates podem ser definidas
        durante o detalhamento da entrega.

### 2.4 Comunicados do sistema

#### HR-31 --- Suporte a Markdown nos comunicados (`herrcht-client` / `herrcht-server`)

Adicionar renderização segura de Markdown na visualização de comunicados
`ChannelType.SYSTEM` no cliente Flutter.

Recursos previstos:

-   Negrito e itálico.
-   Listas.
-   Links externos.
-   Blocos de código.

A implementação deverá reaproveitar o padrão sanitizado já utilizado em
`welcome.md`, `motd.md` e `rules.md`, quando aplicável.

Requisitos de segurança e apresentação:

-   Tratar corretamente o título do comunicado.
-   Sanitizar rigorosamente o conteúdo.
-   Impedir injeção de HTML ou markup não permitido.
-   Não confiar em conteúdo recebido do servidor como HTML seguro sem
    sanitização.

## 3. IAM --- Identidade, e-mail e privacidade

### 3.1 Modelo definitivo de autenticação e cadastro

O nickname passa a ser a credencial principal de identidade e
autenticação. Essa decisão é coerente com o sistema existente de
histórico de nicknames, cooldown de 7 dias e quarentena de 90 dias.

#### Login

O login deverá utilizar:

-   `nickname`
-   `password`

Endpoint de referência:

`POST /api/iam/auth/login` (ou o endpoint vigente equivalente).

A busca pelo nickname deverá respeitar a política de normalização do
módulo `iam` (case/trim). Falhas de autenticação devem manter resposta
neutra, evitando enumeração de contas.

O login sempre deverá resolver a identidade pelo **nickname ativo
atual** da conta, considerando que o jogador pode alterá-lo conforme as
regras de cooldown e quarentena.

#### Cadastro

Endpoint de referência:

`POST /api/iam/auth/register`

Campos:

-   `nickname`: obrigatório.
-   `password`: obrigatório.
-   `email`: opcional, `nullable = true`.

O e-mail deverá manter unicidade quando informado, por meio de
índice/restrição única que permita múltiplos valores nulos.

Se o jogador criar uma conta sem e-mail, a interface deverá informar
claramente que:

-   Não será possível recuperar a conta por autoatendimento caso a senha
    seja perdida.
-   A recuperação dependerá de intervenção administrativa/GM.
-   Alertas externos de segurança não poderão ser enviados.

### 3.2 Persistência e privacidade

Quando informado, o e-mail será persistido em texto claro no banco de
dados, normalizado com:

`trim().toLowerCase()`

A entidade de usuário deverá contemplar:

-   `email`: nullable.
-   `emailVerified`: boolean, padrão `false`.
-   `emailVerifiedAt`: `Instant`, nullable.

A unicidade do e-mail deverá ser aplicada aos valores não nulos.

#### Proteção de dados pessoais nos logs --- HR-21

A persistência do e-mail no banco **não autoriza sua exposição nos
logs**.

Os logs estruturados dos contextos `iam`, `security_moderation`,
`application` e `error` não devem registrar o endereço completo. Para
rastreabilidade, utilizar somente:

-   E-mail mascarado, por exemplo `u***@dominio.com`; ou
-   `emailHash` associado ao `userId` (UUID).

O objetivo é preservar a rastreabilidade auditável sem expor PII em
arquivos de log, Grafana ou Loki.

### 3.3 Estados de vínculo do e-mail

A conta terá três estados possíveis:

  --------------------------------------------------------------------------
  Estado                  Condição                   Consequências
  ----------------------- -------------------------- -----------------------
  **Sem e-mail**          `email == null`            Pode jogar, usar chat e
                                                     social normalmente. Não
                                                     possui recuperação de
                                                     senha por SMTP nem
                                                     alertas externos. Pode
                                                     vincular e verificar um
                                                     e-mail posteriormente.

  **E-mail não            `email != null` e          Pode jogar normalmente,
  verificado**            `emailVerified == false`   com aviso de conta
                                                     desprotegida na
                                                     interface. Pode
                                                     verificar o endereço.
                                                     Recuperação de senha e
                                                     alertas externos
                                                     permanecem bloqueados.

  **E-mail verificado**   `email != null` e          Habilita os recursos de
                          `emailVerified == true`    segurança e comunicação
                                                     dependentes de endereço
                                                     comprovado, incluindo a
                                                     futura recuperação de
                                                     senha, notificações
                                                     configuráveis e troca
                                                     de e-mail com dupla
                                                     confirmação e janela de
                                                     reversão.
  --------------------------------------------------------------------------

### 3.4 Matriz de permissões e comportamentos

  -----------------------------------------------------------------------------
  Capacidade           Sem e-mail        E-mail não        E-mail verificado
                                         verificado        
  -------------------- ----------------- ----------------- --------------------
  Acesso ao jogo, chat Liberado          Liberado, com     Liberado
  e social                               aviso na UI       

  Vincular/verificar   Disponível        Disponível        Já concluído
  e-mail                                                   

  Troca de senha       Conforme fluxo    Exige senha atual Poderá exigir
  autenticada          normal, com senha                   confirmação
                       atual                               adicional por OTP

  Troca de e-mail      Vincular um       Senha atual +     Senha atual +
                       endereço e        código enviado ao `Dual Check Email`
                       verificá-lo       novo endereço     

  Recuperação de senha Indisponível      Indisponível      Habilitada em etapa
  por autoatendimento                                      futura

  Notificações         Bloqueados        Bloqueados        Habilitados conforme
  externas e alertas                                       preferências e
                                                           implementação
  -----------------------------------------------------------------------------

### 3.5 Fluxo de vinculação e verificação (`Check Email`)

O fluxo estará disponível em dois momentos:

-   Durante o cadastro, caso o jogador informe um e-mail.
-   Posteriormente, nas configurações da conta, caso tenha se cadastrado
    sem e-mail.

Comportamento:

1.  Gerar OTP numérico de 6 dígitos.
2.  Definir TTL de 15 minutos.
3.  Armazenar o OTP como hash seguro, nunca em texto claro.
4.  Enviar o código por SMTP.
5.  Receber e validar o código.
6.  Após validação bem-sucedida, definir `emailVerified = true` e gravar
    `emailVerifiedAt`.

Endpoints de referência:

-   `POST /api/iam/email/verify`
-   `POST /api/iam/email/verify/resend`

Proteções antiabuso:

-   Cooldown de reenvio, com referência inicial de 60 segundos.
-   Limite de tentativas inválidas; a proposta consolidada é invalidar o
    OTP após 5 falhas.
-   Aplicar limites de solicitação e validação para reduzir abuso e
    envio de spam.

### 3.6 Fluxo de troca de e-mail

A regra depende do estado de verificação do endereço atual.

#### Caso A --- Conta sem e-mail ou com e-mail não verificado

Como o endereço anterior não foi comprovado, não se exige confirmação
nele.

Fluxo:

1.  Exigir autenticação e senha atual.
2.  Validar o novo endereço e sua disponibilidade.
3.  Enviar código de verificação somente ao novo endereço.
4.  Efetivar o vínculo após a validação do código.

#### Caso B --- Conta com e-mail verificado (`Dual Check Email`)

A troca exige confirmação dos dois endereços para reduzir o risco de
sequestro de conta (*account takeover*).

**Fase 1 --- Solicitação e dupla confirmação**

1.  O usuário autenticado solicita a troca, informando `newEmail`.
2.  Validar a senha atual.
3.  Validar a unicidade do novo endereço e garantir que
    `newEmail != currentEmail`.
4.  Criar uma solicitação pendente em `email_change_requests`, com
    estado `PENDING_DUAL_VERIFICATION`.
5.  Gerar dois códigos independentes, ambos com TTL de 30 minutos:
    -   `oldEmailCode`: enviado ao e-mail atual.
    -   `newEmailCode`: enviado ao novo e-mail.
6.  A troca só poderá prosseguir quando os dois códigos forem validados
    dentro do prazo.

**Fase 2 --- Efetivação e janela de reversão**

Após a validação dos dois códigos:

-   Atualizar `user.email` para `newEmail`.
-   Manter `emailVerified = true`.
-   Criar registro auditável em `email_change_history`, contendo:
    -   `oldEmail`
    -   `newEmail`
    -   `changedAt`
    -   `reversionExpiresAt`
    -   `reversionToken`
    -   `status = REVERTIBLE`
-   Definir `reversionExpiresAt = changedAt + 3 days`.
-   O token de reversão deverá ser criptograficamente seguro e de uso
    único.

**Notificações durante a janela de reversão**

-   **Imediatamente após a troca:** enviar aviso ao `oldEmail`, com
    link/código de emergência para reverter a alteração, explicando a
    janela de 3 dias. Enviar também confirmação simples ao `newEmail`.
-   **Dias 1, 2 e 3:** job agendado envia um lembrete diário ao
    `oldEmail`, enquanto o registro estiver `REVERTIBLE` e
    `now < reversionExpiresAt`.
-   **Expiração:** quando `now >= reversionExpiresAt`, alterar o estado
    para `FINALIZED`, invalidar o token e cessar os avisos.

A cadência definida é, portanto, **uma notificação imediata e até três
lembretes diários durante a janela de 72 horas**.

#### Reversão de uma troca não reconhecida

Endpoint de referência:

`POST /api/iam/email/revert`

Se o token válido for acionado dentro da janela:

1.  Restaurar `user.email` para `oldEmail`.
2.  Revogar imediatamente todas as sessões ativas (`X-Auth-Token` /
    Spring Session).
3.  Marcar a conta para troca obrigatória de senha ou aplicar bloqueio
    preventivo de segurança.
4.  Alterar o registro para `status = REVERTED`.
5.  Invalidar o token para impedir reutilização.

### 3.7 SMTP e degradação segura

A infraestrutura SMTP ficará no módulo `iam`, com configuração por
variáveis de ambiente e propriedades `spring.mail.*`/flag de
habilitação.

Comportamento esperado:

-   SMTP habilitado: enviar os códigos e notificações transacionais.
-   SMTP desabilitado: não simular envio bem-sucedido.
-   Em ambientes sem SMTP, os fluxos que dependem de envio deverão
    retornar erro de domínio específico, como `SMTP_NOT_CONFIGURED`, ou
    utilizar fallback controlado e explicitamente habilitado para o
    perfil de desenvolvimento.
-   Um eventual modo de desenvolvimento poderá expor códigos em ambiente
    local de forma controlada, sem levar esse comportamento para
    produção.

Os templates transacionais deverão contemplar localização `en-US` e
`pt-BR`.

## 4. Integração no `herrcht-client`

### 4.1 Login

-   Substituir o campo principal de e-mail por **Nickname**.
-   Manter o campo de senha.
-   Enviar `nickname` e `password` ao endpoint de autenticação.

### 4.2 Cadastro

-   Campos obrigatórios: nickname e senha.
-   Campo de e-mail opcional.
-   Exibir aviso discreto e explícito sobre a impossibilidade de
    recuperação automática da conta quando o cadastro ocorrer sem
    e-mail.

### 4.3 Configurações da conta e perfil

Exibir o estado do e-mail:

-   Sem e-mail vinculado.
-   Aguardando verificação.
-   Verificado.

Disponibilizar ações coerentes com o estado:

-   Vincular e-mail.
-   Solicitar/re-enviar código OTP.
-   Confirmar código.
-   Iniciar troca de e-mail.
-   Informar os dois códigos no fluxo de dupla confirmação, quando
    aplicável.

### 4.4 Avisos de segurança

-   Conta sem e-mail ou com e-mail não verificado deverá exibir
    indicação de proteção incompleta.
-   Não bloquear o acesso ao jogo, chat ou recursos sociais por falta de
    verificação.
-   Explicar de forma objetiva quais recursos ficam indisponíveis até a
    verificação.

## 5. Roadmap de IAM

### Etapa 1 --- v0.4.0: Core IAM e e-mail

1.  Migração Liquibase para:
    -   `email` nullable e único para valores não nulos.
    -   `email_verified`.
    -   `email_verified_at`.
    -   `email_verification_codes`.
    -   `email_change_requests`.
    -   `email_change_history`.
2.  Garantir mascaramento de PII nos logs.
3.  Implementar infraestrutura SMTP transacional no `iam`.
4.  Implementar templates localizados `en-US` e `pt-BR`.
5.  Implementar degradação segura quando SMTP não estiver configurado.
6.  Alterar autenticação para `nickname + password`.
7.  Tornar o e-mail opcional no cadastro.
8.  Implementar vinculação/verificação de e-mail (`Check Email`) e
    reenvio com cooldown.
9.  Implementar troca de e-mail conforme o estado de verificação:
    -   Novo endereço apenas, para e-mail não verificado.
    -   Dupla confirmação, para e-mail verificado.
10. Implementar janela de reversão de 3 dias, lembretes diários,
    revogação de sessões e proteção da conta em caso de reversão.
11. Integrar os fluxos no cliente Flutter.

### Etapa 2 --- próxima entrega, sobre a mesma base

1.  **Recuperação de senha (`Password Recovery`)**
    -   Disponível somente para contas com `emailVerified = true`.
    -   Solicitação por e-mail/usuário com resposta neutra, evitando
        enumeração de contas.
    -   Envio de código/token de curta duração.
    -   Redefinição de senha.
    -   Revogação de todas as sessões ativas (`X-Auth-Token` / Spring
        Session).
    -   Relacionada ao planejamento futuro da HR-19.
2.  **Confirmação adicional na troca de senha**
    -   Para contas com e-mail verificado, avaliar/exigir confirmação
        por OTP conforme política de segurança.
3.  **Motor de alertas e notificações configuráveis**
    -   Avisos de mensagens no INBOX quando o usuário estiver offline.
    -   Alertas de segurança, como login em novo dispositivo/IP e troca
        de senha/e-mail.
    -   Notificações de jogo, comunicados importantes e alertas críticos
        da colônia.
    -   Preferências de recebimento configuráveis pelo usuário.

## 6. Escopo futuro --- pós-v0.4.0

### HR-17 --- Módulo `universe` (`herrcht-server`)

Implementar a hierarquia espacial:

`Galáxias → Sistemas Estelares → Órbitas e Corpos Celestes`

Incluir coordenadas e cálculo de distância tridimensional.

### HR-18 --- Expansão das mecânicas de jogo (`herrcht-server`)

Evoluir as mecânicas com:

-   Árvore de pesquisas e tecnologias.
-   Colonização de múltiplos corpos celestes.
-   Gerenciamento e movimentação de frotas.
-   Exploração.
-   Comércio interestelar.
-   Diplomacia.
-   Combate persistente.

### HR-19 --- Extensibilidade e identidade avançada (`herrcht-server`)

Planejar:

-   SDK e ecossistema de plugins comunitários.
-   Isolamento seguro dos plugins.
-   Autenticação federada via OIDC.
-   Recuperação de senha via SMTP, construída sobre a base de e-mail
    verificado.

### HR-24 --- Responsividade multi-tela e empacotamento Android (`herrcht-client`)

Adaptar layouts, grids, `AppBar` e componentes Flutter para múltiplos
tamanhos de tela e orientações, preparando a distribuição nativa em
`.APK` Android.

### HR-25 --- Limpeza de Cache Storage e Service Worker no auto-update Web (`herrcht-client`)

Aprimorar o `UpdateCheckService` do cliente Web/PWA para, ao detectar
nova versão no `version.json`:

-   Limpar o `CacheStorage`.
-   Atualizar ou desregistrar o Service Worker antigo.
-   Utilizar `package:web` diretamente, antes de
    `window.location.reload()`.

### HR-26 --- Separação entre Multi-Launcher e Game Client (`herrcht-client` / Arquitetura)

Evolução de longo prazo para desacoplar o cliente atual em dois
componentes:

1.  **Multi-Launcher multiplataforma**
    -   Descoberta federada de instâncias por `servers.json`.
    -   Checagem de versão.
    -   Orquestração da inicialização e seleção de servidores.
2.  **Cliente do jogo**
    -   Empacotado como asset versionado.
    -   Obtido sob demanda conforme a versão exigida por cada instância.

**Nota de rastreabilidade:** este item aparece como HR-26 no Documento
Mestre e no ADR-08, mas como HR-31 na planilha de tarefas. Nesta
consolidação, utiliza-se HR-26 como identificador principal, preservando
a divergência documental para conferência.

### Portal de documentação técnica (`herrcht-docs`)

Planejar um portal unificado de documentação arquitetural e guias da
comunidade, utilizando Sphinx e publicação via GitHub Pages e/ou
ReadTheDocs.

## 7. Exclusões e ressalvas de escopo

-   Itens ligados à reformulação econômica --- HR-15, HR-16 (parte de
    coeficientes dinâmicos), HR-26, HR-27 e HR-28 --- não fazem parte do
    recorte inicial descrito para a v0.4.0.
-   A parte de localização da HR-16 permanece incluída, conforme
    descrito na seção 2.2.
-   A HR-26 de separação Multi-Launcher/Game Client é mantida aqui como
    evolução arquitetural futura, conforme a descrição específica do
    item. A referência à HR-26 entre os itens econômicos excluídos
    representa uma divergência de classificação nos materiais de origem
    e deve ser conferida no backlog oficial antes de gerar tarefas.
-   A numeração HR-31 aparece associada tanto ao suporte a Markdown nos
    comunicados quanto, na planilha, à separação Multi-Launcher/Game
    Client. Para evitar ambiguidade, este documento identifica o
    primeiro como HR-31 (comunicados) e registra a divergência do
    segundo na seção HR-26.
-   Os identificadores, nomes de endpoints e estruturas citados são os
    definidos ou propostos no material de origem; devem ser comparados
    com a implementação vigente antes da abertura de tarefas técnicas.

## 8. Resultado consolidado

A direção funcional da v0.4.0 fica definida em torno de operação
administrativa, atualização do servidor, localização de documentos,
moderação/social, comunicados com Markdown seguro e fortalecimento do
IAM.

No IAM, a decisão final é inequívoca: **nickname é a identidade de
login; e-mail é opcional e serve como mecanismo adicional de segurança e
comunicação**. A ausência de e-mail não impede o jogador de utilizar o
jogo, mas limita recuperação de conta e notificações externas. Quando o
e-mail está verificado, sua troca exige prova de controle do endereço
antigo e do novo, seguida por uma janela de reversão de 72 horas.

As propostas anteriores que tratavam o e-mail como obrigatório ou como
credencial de login ficam superadas por esse desenho final.

## 9. Questões relação ao núclero economico vão ficar para versão 0.5.0 ou 0.6.0
