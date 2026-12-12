// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get languageNativeName => 'Português (Brasil)';

  @override
  String get connectButton => 'Conectar';

  @override
  String get cancelButton => 'Cancelar';

  @override
  String get addButton => 'Adicionar';

  @override
  String get retryButton => 'Tentar Novamente';

  @override
  String get officialBadge => 'OFICIAL';

  @override
  String get settingsTitle => 'Configurações';

  @override
  String get settingsTooltip => 'Configurações';

  @override
  String get languageSectionTitle => 'Idioma';

  @override
  String get languageSectionSubtitle =>
      'Escolha o idioma da interface ou siga o idioma do sistema (com fallback automático para Inglês se não suportado).';

  @override
  String get languageSystemDefault => 'Idioma do sistema';

  @override
  String get languageSystemDefaultSubtitle => 'Fallback automático: Inglês';

  @override
  String get serversScreenTitle => 'Herrcht — Instâncias';

  @override
  String myServersSection(int count) {
    return 'Meus Servidores ($count)';
  }

  @override
  String get addUrlButton => 'Adicionar URL';

  @override
  String get addServerButton => 'Adicionar Servidor';

  @override
  String get noSavedServersMessage =>
      'Você ainda não salvou nenhum servidor pessoal ou favorito.';

  @override
  String get publicServersSection => 'Descoberta de Servidores Públicos';

  @override
  String get filterRegionAll => 'Região: Todas';

  @override
  String filterRegionLabel(String region) {
    return 'Região: $region';
  }

  @override
  String get filterLanguageAll => 'Idioma: Todos';

  @override
  String filterLanguageLabel(String language) {
    return 'Idioma: $language';
  }

  @override
  String get sortPing => 'Ping';

  @override
  String get sortAlphabetical => 'A–Z';

  @override
  String get saveToMyServers => 'Salvar em Meus Servidores';

  @override
  String get alreadySaved => 'Salvo';

  @override
  String get pauseAutoRefreshTooltip => 'Pausar verificação automática (15s)';

  @override
  String get enableAutoRefreshTooltip => 'Ativar verificação automática (15s)';

  @override
  String get refreshAllTooltip => 'Atualizar tudo';

  @override
  String get thirdPartyDisclaimer =>
      'Aviso: Cada servidor é operado de forma independente. A moderação, regras, disponibilidade e segurança dos dados são de inteira responsabilidade da equipe administrativa de cada instância.';

  @override
  String get onlineStatus => 'Online';

  @override
  String onlineWithPing(int pingMs) {
    return 'Online • $pingMs ms';
  }

  @override
  String get activeSessionTag => ' • Sessão ativa';

  @override
  String get offlineStatus => 'Offline / Inacessível';

  @override
  String get serverStartingStatus => 'Inicializando / Em manutenção';

  @override
  String get removeFromMyServersTooltip => 'Remover dos Meus Servidores';

  @override
  String get reloadPublicDirectoryTooltip => 'Recarregar diretório público';

  @override
  String directoryLoadError(String error) {
    return 'Não foi possível carregar o diretório público:\n$error';
  }

  @override
  String get noPublicServersFiltered =>
      'Nenhum servidor público encontrado para os filtros selecionados.';

  @override
  String savedToMyServersSnack(String serverName) {
    return '\"$serverName\" salvo em Meus Servidores.';
  }

  @override
  String connectFailedSnack(String serverName, String error) {
    return 'Falha ao conectar em $serverName: $error';
  }

  @override
  String serverUnavailableConnectSnack(String serverName) {
    return '$serverName está inicializando ou em manutenção no momento. Tente novamente em instantes.';
  }

  @override
  String get addServerDialogTitle => 'Adicionar Servidor Manualmente';

  @override
  String get addServerTrustWarning =>
      'Adicione somente servidores em que você confie. Suas credenciais e dados de jogo são armazenados diretamente na instância escolhida.';

  @override
  String get serverUrlLabel => 'URL do Servidor';

  @override
  String get serverUrlHint => 'primus-herrcht.fgd-sys.site';

  @override
  String get invalidUrlError => 'Informe uma URL válida.';

  @override
  String get duplicateServerError => 'Este servidor já está na lista.';

  @override
  String get serverVersionExperimentalBadge => 'Experimental (dev)';

  @override
  String serverVersionBadge(String version) {
    return 'v$version';
  }

  @override
  String get serverIncompatibleBadge => 'Incompatível';

  @override
  String get serverIncompatibleTitle => 'Versão de Servidor Incompatível';

  @override
  String serverOutdatedBody(String serverVersion, String minVersion) {
    return 'Este servidor está na versão $serverVersion, que é anterior à versão mínima suportada por este cliente ($minVersion). Solicite ao administrador do servidor que atualize a instância.';
  }

  @override
  String clientOutdatedBody(String serverVersion, String maxVersion) {
    return 'Este servidor está na versão $serverVersion, que é mais recente que a versão máxima suportada por este cliente ($maxVersion). Atualize seu cliente Herrcht.';
  }

  @override
  String serverVersionUnknownBody(String minVersion, String maxVersion) {
    return 'Não foi possível confirmar uma versão compatível para este servidor (esperado: $minVersion – $maxVersion).';
  }

  @override
  String get serverInfoTooltip => 'Informações e Regras do Servidor';

  @override
  String get docWelcomeTitle => 'Boas-vindas';

  @override
  String get docWelcomeSubtitle => 'Apresentação e guia inicial do servidor';

  @override
  String get docMotdTitle => 'Mensagem do Dia (MOTD)';

  @override
  String get docRulesTitle => 'Regras do Servidor';

  @override
  String get docRulesSubtitle => 'Normas de conduta e convivência da instância';

  @override
  String get emptyDocumentMessage =>
      'Nenhum conteúdo disponível para este documento.';

  @override
  String get documentLinkFallbackLabel => 'Link no documento';

  @override
  String get externalLinksSectionTitle => 'Links Externos da Instância';

  @override
  String get linkHomepageLabel => 'Página Principal';

  @override
  String get linkTermsLabel => 'Termos de Serviço';

  @override
  String get linkConductLabel => 'Código de Conduta';

  @override
  String get invalidExternalLinkError => 'Link externo inválido ou inseguro.';

  @override
  String get externalRedirectTitle => 'Redirecionamento Externo';

  @override
  String externalRedirectBody(String label) {
    return 'Você está prestes a sair do cliente Herrcht e abrir \"$label\" no navegador externo.';
  }

  @override
  String get externalRedirectWarning =>
      'Este endereço é fornecido e mantido sob responsabilidade exclusiva da administração do servidor de terceiro:';

  @override
  String get confirmAndOpenButton => 'Confirmar e Abrir';

  @override
  String openBrowserFailedError(String url) {
    return 'Não foi possível abrir o navegador para: $url';
  }

  @override
  String get loginOrRegisterButton => 'Entrar / Cadastrar';

  @override
  String get signInTabLabel => 'Entrar';

  @override
  String get registerTabLabel => 'Cadastrar';

  @override
  String get nicknameLabel => 'Nickname';

  @override
  String get nicknameLengthError =>
      'O nickname deve ter entre 3 e 50 caracteres.';

  @override
  String get nicknameInvalidError =>
      'Use de 3 a 50 caracteres: letras, números, espaços simples, - ou _ (iniciando e terminando com letra/número).';

  @override
  String get nicknameAlreadyInUseError => 'Este nickname já está em uso.';

  @override
  String get emailLabel => 'E-mail';

  @override
  String get invalidEmailError => 'Informe um endereço de e-mail válido.';

  @override
  String get emailAlreadyInUseError =>
      'Este endereço de e-mail já está em uso.';

  @override
  String get registrationDisabledError =>
      'O cadastro está desativado neste servidor.';

  @override
  String get invalidCredentialsError => 'O e-mail ou a senha está incorreto.';

  @override
  String get accountSuspendedError => 'Sua conta está suspensa.';

  @override
  String accountSuspendedWithReasonError(String banType, String reason) {
    return 'Sua conta está suspensa ($banType). Motivo: $reason';
  }

  @override
  String get requestValidationError =>
      'Algumas informações são inválidas. Revise os campos e tente novamente.';

  @override
  String get passwordLabel => 'Senha';

  @override
  String get passwordRequiredError => 'Informe sua senha.';

  @override
  String get passwordLengthError =>
      'A senha deve ter entre 12 e 128 caracteres.';

  @override
  String get confirmPasswordLabel => 'Confirmar Senha';

  @override
  String get confirmPasswordRequiredError => 'Confirme sua senha.';

  @override
  String get passwordsDoNotMatchError => 'As senhas não coincidem.';

  @override
  String get holdToPeekPasswordTooltip => 'Segure para espiar a senha';

  @override
  String get passwordStrengthWeak => 'Fraca';

  @override
  String get passwordStrengthFair => 'Razoável';

  @override
  String get passwordStrengthGood => 'Boa';

  @override
  String get passwordStrengthStrong => 'Forte';

  @override
  String get passwordReqMinLength => '12+ caracteres';

  @override
  String get passwordReqUpperLower => 'A-z';

  @override
  String get passwordReqNumber => '0-9';

  @override
  String get passwordReqSymbol => '#@!';

  @override
  String get createAccountButton => 'Criar Conta';

  @override
  String get editNicknameTooltip => 'Editar nickname';

  @override
  String get editNicknameDialogTitle => 'Alterar Nickname';

  @override
  String nicknameUpdatedSnack(String nickname) {
    return 'Nickname alterado para \"$nickname\".';
  }

  @override
  String get playerProfileDefaultTitle => 'Perfil do Jogador';

  @override
  String get playerProfileTooltip => 'Perfil do Jogador';

  @override
  String get noActiveSessionError =>
      'Nenhuma sessão ativa encontrada para este servidor.';

  @override
  String get refreshDataTooltip => 'Atualizar dados';

  @override
  String get logoutTooltip => 'Sair (Logout)';

  @override
  String get backToInstancesButton => 'Voltar para Instâncias';

  @override
  String get accountIdLabel => 'ID da Conta';

  @override
  String get instanceLabel => 'Instância';

  @override
  String get createdAtLabel => 'Criado em';

  @override
  String get endSessionButton => 'Encerrar Sessão (Logout)';

  @override
  String get sessionExpiredTitle => 'Sessão Expirada';

  @override
  String sessionExpiredBody(String serverName) {
    return 'Sua sessão em $serverName expirou ou não é mais válida. Faça login novamente para continuar.';
  }

  @override
  String get colonyRenameTooltip => 'Renomear colônia';

  @override
  String get colonyRenameDialogTitle => 'Renomear Colônia';

  @override
  String get colonyNameLabel => 'Nome da Colônia';

  @override
  String get colonyNameInvalidError =>
      'Use de 3 a 40 caracteres: letras, números, espaços simples, - ou \' (iniciando e terminando com letra/número).';

  @override
  String get saveButton => 'Salvar';

  @override
  String colonyRenamedSnack(String name) {
    return 'Colônia renomeada para \"$name\".';
  }

  @override
  String get enterColonyButton => 'Entrar na Colônia Capital';

  @override
  String get colonyCapitalBadge => 'Capital';

  @override
  String get colonyCreditsLabel => 'Créditos';

  @override
  String get colonyPopulationLabel => 'População';

  @override
  String get colonyMoraleLabel => 'Moral';

  @override
  String get colonyEnergyLabel => 'Energia';

  @override
  String colonyPerHourSuffix(String rate) {
    return '$rate/h';
  }

  @override
  String colonyUpgradingToLevel(String building, int level) {
    return 'Melhorando $building para Nível $level';
  }

  @override
  String get colonyBuildingsSectionTitle => 'Estruturas & Infraestrutura';

  @override
  String colonyLevelLabel(int level) {
    return 'Nível $level';
  }

  @override
  String colonyUpgradeAction(int level) {
    return 'Melhorar p/ Nv. $level';
  }

  @override
  String get colonyQueueBusy => 'Fila Ocupada';

  @override
  String get colonyInsufficientFunds => 'Recursos Insuficientes';

  @override
  String get resourceFood => 'Comida';

  @override
  String get resourceWater => 'Água';

  @override
  String get resourceConstructionMaterials => 'Materiais';

  @override
  String get resourceMinerals => 'Minérios';

  @override
  String get buildingAdministrativeCenter => 'Centro Administrativo';

  @override
  String get buildingAdministrativeCenterDesc =>
      'Coordena a administração da colônia e reduz a corrupção.';

  @override
  String get buildingHousing => 'Habitação';

  @override
  String get buildingHousingDesc => 'Expande a capacidade máxima de população.';

  @override
  String get buildingPowerPlant => 'Usina de Energia';

  @override
  String get buildingPowerPlantDesc =>
      'Gera energia elétrica para todas as instalações da colônia.';

  @override
  String get buildingWaterTreatmentPlant => 'Estação de Tratamento de Água';

  @override
  String get buildingWaterTreatmentPlantDesc =>
      'Extrai e purifica água potável para cidadãos e fazendas.';

  @override
  String get buildingHydroponicFarm => 'Fazenda Hidropônica';

  @override
  String get buildingHydroponicFarmDesc =>
      'Produz alimentos para sustentar o crescimento populacional.';

  @override
  String get buildingMiningComplex => 'Complexo de Mineração';

  @override
  String get buildingMiningComplexDesc =>
      'Extrai minérios brutos dos depósitos planetários.';

  @override
  String get buildingMaterialFactory => 'Fábrica de Materiais';

  @override
  String get buildingMaterialFactoryDesc =>
      'Refina materiais de construção para melhorias estruturais.';

  @override
  String get buildingWarehouse => 'Armazém';

  @override
  String get buildingWarehouseDesc =>
      'Aumenta a capacidade máxima de estocagem dos recursos locais.';

  @override
  String get buildingMarket => 'Mercado';

  @override
  String get buildingMarketDesc =>
      'Impulsiona o comércio local e a geração de créditos.';

  @override
  String get buildingIndustry => 'Indústria';

  @override
  String get buildingIndustryDesc =>
      'Gera empregos industriais de alta produtividade e crescimento.';

  @override
  String get buildingNext20LevelsTitle => 'Projeção dos Próximos 20 Níveis';

  @override
  String get buildingColLevel => 'Nív.';

  @override
  String get buildingColImpact => 'Impacto / Produção';

  @override
  String get buildingColEnergy => 'Energia';

  @override
  String get buildingColCost => 'Custo Melhoria';

  @override
  String get buildingColTime => 'Tempo';

  @override
  String buildingImpactStorage(String amount) {
    return '+$amount Armazém';
  }

  @override
  String buildingImpactHousing(String amount) {
    return '+$amount Moradia';
  }

  @override
  String buildingImpactJobs(String slots, String rate) {
    return '+$slots Vagas ($rate/h)';
  }

  @override
  String buildingImpactEnergyProd(int amount) {
    return '+$amount Energia';
  }

  @override
  String get buildingTapHint =>
      'Toque no card para detalhes e próximos 20 níveis';

  @override
  String get chatScreenTitle => 'Comunicações — Chat';

  @override
  String get chatStatusConnected => 'Conectado';

  @override
  String get chatStatusConnecting => 'Conectando...';

  @override
  String get chatStatusReconnecting => 'Reconectando...';

  @override
  String get chatStatusError => 'Erro de conexão';

  @override
  String get chatStatusDisconnected => 'Desconectado';

  @override
  String get chatEmptyChannelHint =>
      'Nenhuma mensagem neste canal ainda.\nMensagens são efêmeras em tempo real.';

  @override
  String get chatMessageInputHint => 'Digite sua mensagem no canal...';

  @override
  String get chatSendTooltip => 'Enviar';

  @override
  String get chatPlayerActionsTooltip => 'Opções do jogador';

  @override
  String get chatActionSendDirectMessage => 'Enviar mensagem direta';

  @override
  String get chatActionReportPlayer => 'Denunciar jogador';

  @override
  String get chatActionViewPlayerProfile => 'Ver perfil';

  @override
  String chatPlayerProfileTitle(String nickname) {
    return 'Perfil de jogador: $nickname';
  }

  @override
  String get chatCloseErrorBannerButton => 'Fechar';

  @override
  String reportDialogTitle(String nickname) {
    return 'Denunciar $nickname';
  }

  @override
  String get reportCategoryLabel => 'Categoria';

  @override
  String get reportCategoryHarassment => 'Assédio / Ofensa';

  @override
  String get reportCategorySpam => 'Spam / Flood';

  @override
  String get reportCategoryImpersonation => 'Falsidade / Impersonação';

  @override
  String get reportCategoryCheating => 'Trapaça / Exploit';

  @override
  String get reportCategoryOther => 'Outro motivo';

  @override
  String get reportDescriptionLabel => 'Descrição da ocorrência';

  @override
  String get reportDescriptionHint =>
      'Explique o que aconteceu para análise da moderação...';

  @override
  String get reportDescriptionMinLengthError =>
      'Descreva o ocorrido com pelo menos 10 caracteres.';

  @override
  String get reportCancelButton => 'Cancelar';

  @override
  String get reportSubmitButton => 'Enviar denúncia';

  @override
  String reportSubmittedSnackBar(String nickname) {
    return 'Denúncia contra $nickname enviada.';
  }

  @override
  String get inboxScreenTitle => 'Comunicações — Caixa de Entrada';

  @override
  String get inboxNewDirectMessageTooltip => 'Nova mensagem direta';

  @override
  String get inboxTabAll => 'Todas';

  @override
  String get inboxTabDirect => 'Diretas';

  @override
  String get inboxTabSystem => 'Sistema';

  @override
  String get inboxTabArchived => 'Arquivadas';

  @override
  String get inboxEmptyState => 'Nenhuma conversa nesta visualização.';

  @override
  String get inboxRetryButton => 'Tentar novamente';

  @override
  String get inboxArchiveTooltip => 'Arquivar conversa';

  @override
  String get inboxUnarchiveTooltip => 'Restaurar do arquivo';

  @override
  String get inboxThreadArchivedSnackBar => 'Conversa arquivada.';

  @override
  String get inboxThreadUnarchivedSnackBar => 'Conversa restaurada.';

  @override
  String get inboxChannelSystemTag => 'SISTEMA';

  @override
  String get inboxChannelAppealTag => 'APELAÇÃO';

  @override
  String get inboxChannelDirectTag => 'DIRETA';

  @override
  String get inboxThreadClosedBadge => 'ENCERRADA';

  @override
  String get newDmDialogTitle => 'Nova Mensagem Direta';

  @override
  String get newDmRecipientLabel => 'Nickname do destinatário';

  @override
  String get newDmRecipientHint => 'Nickname exato do jogador';

  @override
  String get newDmSubjectLabel => 'Assunto';

  @override
  String get newDmSubjectHint => 'Tema da conversa';

  @override
  String get newDmBodyLabel => 'Mensagem';

  @override
  String get newDmBodyHint => 'Escreva sua mensagem...';

  @override
  String get newDmValidationError =>
      'Preencha destinatário, assunto (mín. 3 caracteres) e mensagem.';

  @override
  String get newDmSendButton => 'Enviar mensagem';

  @override
  String get threadDetailReplyHint => 'Escreva uma resposta...';

  @override
  String get threadDetailClosedNotice =>
      'Esta conversa está encerrada e não aceita novas respostas.';

  @override
  String get threadDetailEmptyMessages => 'Nenhuma mensagem nesta conversa.';

  @override
  String get threadDetailReportSenderTooltip => 'Denunciar remetente';

  @override
  String get mySanctionsScreenTitle => 'Sanções da Conta';

  @override
  String get mySanctionsEmptyState => 'Nenhuma sanção registrada em sua conta.';

  @override
  String get mySanctionsOpenAppealButton => 'Abrir conversa de apelação';

  @override
  String get mySanctionsAppealButton => 'Apelar da sanção';

  @override
  String get mySanctionsAppealDialogTitle => 'Apelação da sanção';

  @override
  String get mySanctionsAppealDialogHint =>
      'Explique por que você acredita que esta sanção deve ser revisada.';

  @override
  String get mySanctionsAppealBodyLabel => 'Detalhes da apelação';

  @override
  String get mySanctionsAppealBodyRequired =>
      'Informe os detalhes da apelação.';

  @override
  String get mySanctionsAppealSubmitButton => 'Enviar apelação';

  @override
  String mySanctionsAppealSubject(String type) {
    return 'Apelação: $type';
  }

  @override
  String mySanctionsExpiresAtLabel(String date) {
    return 'Expira em: $date';
  }

  @override
  String mySanctionsRevokedLabel(String date, String reason) {
    return 'Revogada em $date: $reason';
  }

  @override
  String get sanctionTypeWarning => 'Advertência';

  @override
  String get sanctionTypeChatMute => 'Silenciamento no Chat';

  @override
  String get sanctionTypeTemporaryBan => 'Suspensão Temporária';

  @override
  String get sanctionTypePermanentBan => 'Banimento Permanente';

  @override
  String get sanctionStatusActive => 'ATIVA';

  @override
  String get sanctionStatusExpired => 'EXPIRADA';

  @override
  String get sanctionStatusRevoked => 'REVOGADA';

  @override
  String get nicknameHistoryTitle => 'Histórico de Nicknames';

  @override
  String nicknameHistoryNextChangeLabel(String date) {
    return 'Próxima troca de nickname disponível em: $date';
  }

  @override
  String get nicknameHistoryAvailableNowLabel =>
      'Troca de nickname disponível agora.';

  @override
  String get nicknameHistoryEmptyState =>
      'Nenhuma alteração anterior de nickname registrada.';

  @override
  String nicknameHistoryQuarantineUntilLabel(String date) {
    return 'Reservado até: $date';
  }

  @override
  String get nicknameHistoryAdministrativeTag => 'Administrativa';

  @override
  String get closeButton => 'Fechar';

  @override
  String get staffModerationTitle => 'Moderação da Equipe';

  @override
  String get staffTabReports => 'Denúncias';

  @override
  String get staffTabSanctions => 'Sanções';

  @override
  String get staffTabBroadcast => 'Comunicado';

  @override
  String get staffReportsFilterAll => 'Todas';

  @override
  String get staffReportsFilterOpen => 'Abertas';

  @override
  String get staffReportsFilterUnderReview => 'Em Análise';

  @override
  String get staffReportsFilterResolved => 'Resolvidas';

  @override
  String get staffReportsFilterDismissed => 'Arquivadas';

  @override
  String get staffReportsEmptyState =>
      'Nenhuma denúncia encontrada para este filtro.';

  @override
  String staffReportSummaryLine(String reporter, String target) {
    return 'Autor: $reporter • Alvo: $target';
  }

  @override
  String get staffReviewReportButton => 'Analisar';

  @override
  String get staffReviewDialogTitle => 'Analisar Denúncia';

  @override
  String get staffReviewStatusLabel => 'Novo status';

  @override
  String get staffReviewResolutionNoteLabel => 'Parecer da moderação';

  @override
  String get staffReviewResolutionNoteHint => 'Explique a decisão tomada...';

  @override
  String get staffReviewSanctionIdLabel => 'ID da sanção resultante (opcional)';

  @override
  String get staffReviewValidationError =>
      'Informe um parecer (mín. 5 caracteres).';

  @override
  String get staffReviewSavedSnackBar => 'Denúncia atualizada.';

  @override
  String get staffSanctionsFilterAll => 'Todas';

  @override
  String get staffSanctionsFilterActive => 'Ativas';

  @override
  String get staffSanctionsFilterExpired => 'Expiradas';

  @override
  String get staffSanctionsFilterRevoked => 'Revogadas';

  @override
  String get staffSanctionsEmptyState =>
      'Nenhuma sanção encontrada para este filtro.';

  @override
  String get staffIssueSanctionButton => 'Aplicar Sanção';

  @override
  String get staffIssueSanctionDialogTitle => 'Aplicar Sanção de Moderação';

  @override
  String get staffSanctionTargetLabel => 'Nickname do jogador alvo';

  @override
  String get staffSanctionTypeLabel => 'Tipo de sanção';

  @override
  String get staffSanctionDurationLabel => 'Duração em minutos';

  @override
  String get staffSanctionDurationHint =>
      'Obrigatório para mute ou ban temporário';

  @override
  String get staffSanctionReasonLabel => 'Motivo público (exibido ao jogador)';

  @override
  String get staffSanctionInternalNoteLabel =>
      'Nota interna da equipe (opcional)';

  @override
  String get staffSanctionReportIdLabel =>
      'ID da denúncia relacionada (opcional)';

  @override
  String get staffSanctionValidationError =>
      'Preencha nickname, motivo (mín. 5 caracteres) e duração quando exigida.';

  @override
  String staffSanctionIssuedSnackBar(String nickname) {
    return 'Sanção aplicada a $nickname.';
  }

  @override
  String get staffRevokeSanctionButton => 'Revogar';

  @override
  String get staffRevokeDialogTitle => 'Revogar Sanção Ativa';

  @override
  String get staffRevokeReasonLabel => 'Motivo da revogação';

  @override
  String get staffRevokeValidationError =>
      'Informe o motivo da revogação (mín. 5 caracteres).';

  @override
  String get staffRevokeSuccessSnackBar => 'Sanção revogada.';

  @override
  String staffSanctionTargetLine(String target, String issuer) {
    return 'Alvo: $target • Aplicada por: $issuer';
  }

  @override
  String get staffBroadcastTitle => 'Comunicado Oficial do Sistema';

  @override
  String get staffBroadcastSubtitle =>
      'Envia um aviso oficial para a caixa de entrada dos jogadores.';

  @override
  String get staffBroadcastTargetRoleLabel =>
      'Código da role alvo (vazio = todos não-staff)';

  @override
  String get staffBroadcastTargetRoleHint => 'Por exemplo, PLAYER';

  @override
  String get staffBroadcastSubjectLabel => 'Assunto do comunicado';

  @override
  String get staffBroadcastBodyLabel => 'Mensagem do comunicado';

  @override
  String get staffBroadcastValidationError =>
      'Assunto (mín. 3 caracteres) e mensagem são obrigatórios.';

  @override
  String get staffBroadcastSendButton => 'Enviar comunicado';

  @override
  String staffBroadcastSuccessSnackBar(int count) {
    return 'Comunicado entregue para $count destinatários.';
  }

  @override
  String get colonyChatTooltip => 'Chat em tempo real';

  @override
  String get colonyInboxTooltip => 'Caixa de Entrada e DMs';

  @override
  String get colonyStaffModerationTooltip => 'Moderação da Equipe';

  @override
  String get colonyIamStaffTooltip => 'Usuários e Cargos (IAM)';

  @override
  String get profileRoleLabel => 'Cargo';

  @override
  String get profileNicknameHistoryButton => 'Histórico de nicknames';

  @override
  String get profileMySanctionsButton => 'Sanções da conta';

  @override
  String get profileStaffModerationButton => 'Painel de moderação';

  @override
  String get profileSessionsButton => 'Sessões ativas';

  @override
  String get profileIamStaffButton => 'Usuários e Cargos (IAM)';

  @override
  String get sessionsScreenTitle => 'Sessões Ativas';

  @override
  String get sessionsRevokeOthersButton => 'Encerrar todas as outras sessões';

  @override
  String get sessionsRevokeOthersTitle => 'Encerrar outras sessões?';

  @override
  String get sessionsRevokeOthersConfirm =>
      'Todas as outras sessões ativas da sua conta serão desconectadas imediatamente.';

  @override
  String get sessionsRevokeOthersAction => 'Encerrar outras';

  @override
  String sessionsRevokedOthersSnack(int count) {
    return '$count outra(s) sessão(ões) encerrada(s).';
  }

  @override
  String get sessionsRevokeSingleTitle => 'Encerrar sessão?';

  @override
  String get sessionsRevokeCurrentConfirm =>
      'Esta é a sua sessão atual. Encerrá-la fará logout imediato.';

  @override
  String get sessionsRevokeOtherConfirm =>
      'Esta sessão será desconectada imediatamente.';

  @override
  String get sessionsRevokeAction => 'Encerrar';

  @override
  String get sessionsRevokedSingleSnack => 'Sessão encerrada.';

  @override
  String get sessionsEmptyMessage => 'Nenhuma sessão ativa encontrada.';

  @override
  String get sessionsCurrentBadge => 'Atual';

  @override
  String get sessionsCreatedLabel => 'Criada em';

  @override
  String get sessionsLastAccessLabel => 'Último acesso';

  @override
  String get sessionsExpiresLabel => 'Expira em';

  @override
  String get iamScreenTitle => 'Usuários e Cargos (IAM)';

  @override
  String get iamNoAccessMessage => 'Você não possui permissões de IAM.';

  @override
  String get iamUsersTabLabel => 'Usuários';

  @override
  String get iamRolesTabLabel => 'Cargos';

  @override
  String get iamSearchUsersHint => 'Buscar por nickname ou e-mail...';

  @override
  String get iamSearchAction => 'Buscar';

  @override
  String get iamCreateAction => 'Criar';

  @override
  String get iamEditAction => 'Editar';

  @override
  String get iamDeleteAction => 'Excluir';

  @override
  String get iamCreateUserTitle => 'Criar Usuário';

  @override
  String get iamUserCreatedSnack => 'Usuário criado com sucesso.';

  @override
  String iamAssignRoleTitle(String nickname) {
    return 'Atribuir cargo para $nickname';
  }

  @override
  String get iamRoleAssignedSnack => 'Cargo atualizado.';

  @override
  String iamAdminRenameTitle(String nickname) {
    return 'Renomear $nickname';
  }

  @override
  String get iamUserRenamedSnack => 'Nickname atualizado.';

  @override
  String iamResetPasswordTitle(String nickname) {
    return 'Redefinir senha de $nickname';
  }

  @override
  String get iamNewPasswordLabel => 'Nova senha';

  @override
  String get iamPasswordResetSnack =>
      'Senha redefinida e sessões ativas encerradas.';

  @override
  String iamUserSessionsTitle(String nickname) {
    return 'Sessões: $nickname';
  }

  @override
  String get iamRevokeAllUserSessionsAction => 'Revogar todas as sessões';

  @override
  String iamDeleteUserTitle(String nickname) {
    return 'Excluir usuário $nickname?';
  }

  @override
  String get iamDeleteUserConfirm =>
      'Esta ação remove permanentemente a conta e encerra todas as sessões ativas.';

  @override
  String get iamUserDeletedSnack => 'Usuário excluído.';

  @override
  String get iamMenuAssignRole => 'Atribuir cargo';

  @override
  String get iamMenuRenameUser => 'Alterar nickname';

  @override
  String get iamMenuResetPassword => 'Redefinir senha';

  @override
  String get iamMenuViewSessions => 'Sessões ativas';

  @override
  String get iamMenuDeleteUser => 'Excluir conta';

  @override
  String get iamCreateRoleTitle => 'Novo Cargo';

  @override
  String iamEditRoleTitle(String code) {
    return 'Editar Cargo ($code)';
  }

  @override
  String get iamRoleCodeLabel => 'Código do cargo';

  @override
  String get iamRoleCodeInvalidError =>
      'Use 3 a 50 caracteres, começando com letra (apenas letras, números ou _).';

  @override
  String get iamRoleNameLabel => 'Nome de exibição';

  @override
  String get iamRoleDescriptionLabel => 'Descrição (opcional)';

  @override
  String get iamRolePriorityLabel => 'Prioridade';

  @override
  String get iamRolePermissionsSection => 'Permissões granulares';

  @override
  String get iamRoleSavedSnack => 'Cargo salvo.';

  @override
  String get iamSystemRoleBadge => 'Nativo';

  @override
  String iamDeleteRoleTitle(String code) {
    return 'Excluir cargo $code?';
  }

  @override
  String get iamDeleteRoleConfirm =>
      'Tem certeza que deseja excluir este cargo customizado?';

  @override
  String get iamRoleDeletedSnack => 'Cargo excluído.';

  @override
  String get emailInvalidError => 'Informe um endereço de e-mail válido.';

  @override
  String get passwordInvalidError =>
      'Use uma senha que atenda aos requisitos de segurança.';

  @override
  String staffReviewReportTitle(String nickname) {
    return 'Revisar denúncia sobre $nickname';
  }

  @override
  String get staffReportNextStatusLabel => 'Novo status';

  @override
  String get staffResolutionNoteLabel => 'Nota de resolução';

  @override
  String get staffResultingSanctionIdLabel =>
      'ID da sanção resultante (opcional)';

  @override
  String get staffReportReviewedSnack => 'Denúncia atualizada.';

  @override
  String get staffIssueSanctionTitle => 'Aplicar sanção de moderação';

  @override
  String get staffTargetNicknameLabel => 'Apelido do jogador alvo';

  @override
  String get staffSanctionDurationMinutesLabel => 'Duração em minutos';

  @override
  String get staffInternalNoteLabel => 'Nota interna da equipe (opcional)';

  @override
  String get staffRelatedReportIdLabel =>
      'ID da denúncia relacionada (opcional)';

  @override
  String get staffIssueSanctionAction => 'Aplicar sanção';

  @override
  String get staffSanctionIssuedSnack => 'Sanção aplicada.';

  @override
  String staffRevokeSanctionTitle(String nickname) {
    return 'Revogar sanção de $nickname';
  }

  @override
  String get staffRevokeAction => 'Revogar';

  @override
  String get staffSanctionRevokedSnack => 'Sanção revogada.';

  @override
  String staffBroadcastSentSnack(int count) {
    return 'Comunicado enviado a $count destinatários.';
  }

  @override
  String get reportStatusOpen => 'Aberta';

  @override
  String get reportStatusUnderReview => 'Em análise';

  @override
  String get reportStatusResolved => 'Resolvida';

  @override
  String get reportStatusDismissed => 'Encerrada';

  @override
  String get staffReportsTab => 'Denúncias';

  @override
  String get staffSanctionsTab => 'Sanções';

  @override
  String get staffBroadcastTab => 'Comunicado';

  @override
  String get staffNoPermissionsMessage =>
      'Você não tem permissão para acessar este painel.';

  @override
  String get staffFilterStatusLabel => 'Filtrar por status';

  @override
  String get staffFilterAll => 'Todas';

  @override
  String get staffNoReportsMessage =>
      'Nenhuma denúncia encontrada com este filtro.';

  @override
  String get staffNoSanctionsMessage =>
      'Nenhuma sanção encontrada com este filtro.';

  @override
  String staffReportedByLine(String reporter, String target) {
    return 'Denunciado por $reporter • Alvo: $target';
  }

  @override
  String get staffReviewReportAction => 'Revisar';

  @override
  String get dmSubjectLabel => 'Assunto';

  @override
  String get dmBodyLabel => 'Mensagem';

  @override
  String get staffBroadcastSendAction => 'Enviar comunicado';

  @override
  String get defaultRoleOption => 'PLAYER (Padrão)';

  @override
  String get okButton => 'OK';

  @override
  String nicknameHistoryChangedAtLabel(String date) {
    return 'Alterado em: $date';
  }

  @override
  String get iamNicknameAlreadyInUseError => 'Este nickname já está em uso.';

  @override
  String get iamNicknameInQuarantineError =>
      'Este nickname está temporariamente reservado e ainda não pode ser usado.';

  @override
  String get iamNicknameCooldownError =>
      'O nickname ainda não pode ser alterado. Aguarde antes de tentar novamente.';

  @override
  String get iamNicknameValidationError =>
      'O nickname é inválido. Confira o formato exigido e tente novamente.';

  @override
  String get iamRenameFeatureDisabledError =>
      'A alteração de nickname pela equipe está desativada neste servidor.';

  @override
  String get iamRenamePermissionDeniedError =>
      'Você não tem permissão para alterar este nickname.';

  @override
  String get iamRenameUserNotFoundError =>
      'Não foi possível encontrar este usuário. Atualize a lista e tente novamente.';

  @override
  String get iamRenameFailedError =>
      'Não foi possível alterar o nickname. Tente novamente.';

  @override
  String get nicknameInQuarantineError =>
      'Este nickname está temporariamente reservado e ainda não pode ser usado.';

  @override
  String get nicknameCooldownGenericError =>
      'Você poderá alterar seu nickname após o intervalo de 7 dias.';

  @override
  String nicknameChangeCooldownRemaining(String remaining) {
    return 'Você poderá alterar seu nickname novamente em $remaining.';
  }

  @override
  String nicknameCooldownDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '1 dia',
    );
    return '$_temp0';
  }

  @override
  String nicknameCooldownHours(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count horas',
      one: '1 hora',
    );
    return '$_temp0';
  }

  @override
  String nicknameCooldownMinutes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutos',
      one: '1 minuto',
    );
    return '$_temp0';
  }

  @override
  String get nicknameChangeFailedError =>
      'Não foi possível alterar seu nickname. Tente novamente.';
}
