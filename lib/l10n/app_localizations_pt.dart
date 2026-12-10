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
  String get passwordLabel => 'Senha';

  @override
  String get passwordLengthError =>
      'A senha deve ter entre 6 e 100 caracteres.';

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
  String get passwordReqMinLength => '6+ caracteres';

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
}
