// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get languageNativeName => 'English';

  @override
  String get connectButton => 'Connect';

  @override
  String get cancelButton => 'Cancel';

  @override
  String get addButton => 'Add';

  @override
  String get retryButton => 'Try Again';

  @override
  String get officialBadge => 'OFFICIAL';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsTooltip => 'Settings';

  @override
  String get languageSectionTitle => 'Language';

  @override
  String get languageSectionSubtitle =>
      'Choose the interface language or follow your system language (automatically falls back to English if unsupported).';

  @override
  String get languageSystemDefault => 'System language';

  @override
  String get languageSystemDefaultSubtitle => 'Automatic fallback: English';

  @override
  String get serversScreenTitle => 'Herrcht — Instances';

  @override
  String myServersSection(int count) {
    return 'My Servers ($count)';
  }

  @override
  String get addUrlButton => 'Add URL';

  @override
  String get addServerButton => 'Add Server';

  @override
  String get noSavedServersMessage =>
      'You haven\'t saved any personal or favorite servers yet.';

  @override
  String get publicServersSection => 'Public Server Discovery';

  @override
  String get filterRegionAll => 'Region: All';

  @override
  String filterRegionLabel(String region) {
    return 'Region: $region';
  }

  @override
  String get filterLanguageAll => 'Language: All';

  @override
  String filterLanguageLabel(String language) {
    return 'Language: $language';
  }

  @override
  String get sortPing => 'Ping';

  @override
  String get sortAlphabetical => 'A–Z';

  @override
  String get saveToMyServers => 'Save to My Servers';

  @override
  String get alreadySaved => 'Saved';

  @override
  String get pauseAutoRefreshTooltip => 'Pause auto-refresh (15s)';

  @override
  String get enableAutoRefreshTooltip => 'Enable auto-refresh (15s)';

  @override
  String get refreshAllTooltip => 'Refresh all';

  @override
  String get thirdPartyDisclaimer =>
      'Notice: Each server is operated independently. Moderation, rules, availability, and data security are the sole responsibility of each instance\'s administrative team.';

  @override
  String get onlineStatus => 'Online';

  @override
  String onlineWithPing(int pingMs) {
    return 'Online • $pingMs ms';
  }

  @override
  String get activeSessionTag => ' • Active session';

  @override
  String get offlineStatus => 'Offline / Unreachable';

  @override
  String get serverStartingStatus => 'Starting up / Maintenance';

  @override
  String get removeFromMyServersTooltip => 'Remove from My Servers';

  @override
  String get reloadPublicDirectoryTooltip => 'Reload public directory';

  @override
  String directoryLoadError(String error) {
    return 'Could not load public directory:\n$error';
  }

  @override
  String get noPublicServersFiltered =>
      'No public servers found for the selected filters.';

  @override
  String savedToMyServersSnack(String serverName) {
    return '\"$serverName\" saved to My Servers.';
  }

  @override
  String connectFailedSnack(String serverName, String error) {
    return 'Failed to connect to $serverName: $error';
  }

  @override
  String serverUnavailableConnectSnack(String serverName) {
    return '$serverName is currently starting up or under maintenance. Please try again shortly.';
  }

  @override
  String get addServerDialogTitle => 'Add Server Manually';

  @override
  String get addServerTrustWarning =>
      'Only add servers you trust. Your account credentials and game data are stored directly on the chosen instance.';

  @override
  String get serverUrlLabel => 'Server URL';

  @override
  String get serverUrlHint => 'primus-herrcht.fgd-sys.site';

  @override
  String get invalidUrlError => 'Please enter a valid URL.';

  @override
  String get duplicateServerError => 'This server is already in your list.';

  @override
  String get serverVersionExperimentalBadge => 'Experimental (dev)';

  @override
  String serverVersionBadge(String version) {
    return 'v$version';
  }

  @override
  String get serverIncompatibleBadge => 'Incompatible';

  @override
  String get serverIncompatibleTitle => 'Incompatible Server Version';

  @override
  String serverOutdatedBody(String serverVersion, String minVersion) {
    return 'This server is running version $serverVersion, which is older than the minimum version supported by this client ($minVersion). Ask the server administrator to update.';
  }

  @override
  String clientOutdatedBody(String serverVersion, String maxVersion) {
    return 'This server is running version $serverVersion, which is newer than the maximum version supported by this client ($maxVersion). Please update your Herrcht client.';
  }

  @override
  String serverVersionUnknownBody(String minVersion, String maxVersion) {
    return 'Could not verify a compatible version for this server (expected $minVersion – $maxVersion).';
  }

  @override
  String get serverInfoTooltip => 'Server Info & Rules';

  @override
  String get docWelcomeTitle => 'Welcome';

  @override
  String get docWelcomeSubtitle => 'Server overview and getting started guide';

  @override
  String get docMotdTitle => 'Message of the Day (MOTD)';

  @override
  String get docRulesTitle => 'Server Rules';

  @override
  String get docRulesSubtitle => 'Instance conduct guidelines and rules';

  @override
  String get emptyDocumentMessage => 'No content available for this document.';

  @override
  String get documentLinkFallbackLabel => 'Document link';

  @override
  String get externalLinksSectionTitle => 'Instance External Links';

  @override
  String get linkHomepageLabel => 'Homepage';

  @override
  String get linkTermsLabel => 'Terms of Service';

  @override
  String get linkConductLabel => 'Code of Conduct';

  @override
  String get invalidExternalLinkError => 'Invalid or insecure external link.';

  @override
  String get externalRedirectTitle => 'External Redirect';

  @override
  String externalRedirectBody(String label) {
    return 'You are about to leave the Herrcht client and open \"$label\" in an external browser.';
  }

  @override
  String get externalRedirectWarning =>
      'This address is provided and maintained solely under the responsibility of the third-party server administration:';

  @override
  String get confirmAndOpenButton => 'Confirm & Open';

  @override
  String openBrowserFailedError(String url) {
    return 'Could not open browser for: $url';
  }

  @override
  String get loginOrRegisterButton => 'Sign In / Register';

  @override
  String get signInTabLabel => 'Sign In';

  @override
  String get registerTabLabel => 'Register';

  @override
  String get nicknameLabel => 'Nickname';

  @override
  String get nicknameLengthError =>
      'Nickname must be between 3 and 50 characters.';

  @override
  String get nicknameInvalidError =>
      'Use 3–50 characters: letters, numbers, single spaces, - or _ (must start and end with letter/number).';

  @override
  String get nicknameAlreadyInUseError => 'This nickname is already in use.';

  @override
  String get emailLabel => 'Email';

  @override
  String get invalidEmailError => 'Please enter a valid email address.';

  @override
  String get emailAlreadyInUseError => 'This email address is already in use.';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordLengthError =>
      'Password must be between 6 and 100 characters.';

  @override
  String get confirmPasswordLabel => 'Confirm Password';

  @override
  String get confirmPasswordRequiredError => 'Please confirm your password.';

  @override
  String get passwordsDoNotMatchError => 'Passwords do not match.';

  @override
  String get holdToPeekPasswordTooltip => 'Hold to peek password';

  @override
  String get passwordStrengthWeak => 'Weak';

  @override
  String get passwordStrengthFair => 'Fair';

  @override
  String get passwordStrengthGood => 'Good';

  @override
  String get passwordStrengthStrong => 'Strong';

  @override
  String get passwordReqMinLength => '6+ chars';

  @override
  String get passwordReqUpperLower => 'A-z';

  @override
  String get passwordReqNumber => '0-9';

  @override
  String get passwordReqSymbol => '#@!';

  @override
  String get createAccountButton => 'Create Account';

  @override
  String get editNicknameTooltip => 'Edit nickname';

  @override
  String get editNicknameDialogTitle => 'Change Nickname';

  @override
  String nicknameUpdatedSnack(String nickname) {
    return 'Nickname updated to \"$nickname\".';
  }

  @override
  String get playerProfileDefaultTitle => 'Player Profile';

  @override
  String get playerProfileTooltip => 'Player Profile';

  @override
  String get noActiveSessionError => 'No active session found for this server.';

  @override
  String get refreshDataTooltip => 'Refresh data';

  @override
  String get logoutTooltip => 'Sign out (Logout)';

  @override
  String get backToInstancesButton => 'Back to Instances';

  @override
  String get accountIdLabel => 'Account ID';

  @override
  String get instanceLabel => 'Instance';

  @override
  String get createdAtLabel => 'Created at';

  @override
  String get endSessionButton => 'Sign Out (Logout)';

  @override
  String get sessionExpiredTitle => 'Session Expired';

  @override
  String sessionExpiredBody(String serverName) {
    return 'Your session on $serverName has expired or is no longer valid. Please sign in again to continue.';
  }

  @override
  String get colonyRenameTooltip => 'Rename colony';

  @override
  String get colonyRenameDialogTitle => 'Rename Colony';

  @override
  String get colonyNameLabel => 'Colony Name';

  @override
  String get colonyNameInvalidError =>
      'Use 3–40 characters: letters, numbers, single spaces, - or \' (must start and end with letter/number).';

  @override
  String get saveButton => 'Save';

  @override
  String colonyRenamedSnack(String name) {
    return 'Colony renamed to \"$name\".';
  }

  @override
  String get enterColonyButton => 'Enter Capital Colony';

  @override
  String get colonyCapitalBadge => 'Capital';

  @override
  String get colonyCreditsLabel => 'Credits';

  @override
  String get colonyPopulationLabel => 'Population';

  @override
  String get colonyMoraleLabel => 'Morale';

  @override
  String get colonyEnergyLabel => 'Energy';

  @override
  String colonyPerHourSuffix(String rate) {
    return '$rate/h';
  }

  @override
  String colonyUpgradingToLevel(String building, int level) {
    return 'Upgrading $building to Level $level';
  }

  @override
  String get colonyBuildingsSectionTitle => 'Structures & Infrastructure';

  @override
  String colonyLevelLabel(int level) {
    return 'Level $level';
  }

  @override
  String colonyUpgradeAction(int level) {
    return 'Upgrade to Lv. $level';
  }

  @override
  String get colonyQueueBusy => 'Queue Busy';

  @override
  String get colonyInsufficientFunds => 'Insufficient Resources';

  @override
  String get resourceFood => 'Food';

  @override
  String get resourceWater => 'Water';

  @override
  String get resourceConstructionMaterials => 'Materials';

  @override
  String get resourceMinerals => 'Minerals';

  @override
  String get buildingAdministrativeCenter => 'Administrative Center';

  @override
  String get buildingAdministrativeCenterDesc =>
      'Governs colony administration and reduces corruption.';

  @override
  String get buildingHousing => 'Housing';

  @override
  String get buildingHousingDesc => 'Expands maximum population capacity.';

  @override
  String get buildingPowerPlant => 'Power Plant';

  @override
  String get buildingPowerPlantDesc =>
      'Generates electrical power for all colony facilities.';

  @override
  String get buildingWaterTreatmentPlant => 'Water Treatment Plant';

  @override
  String get buildingWaterTreatmentPlantDesc =>
      'Extracts and purifies clean water for citizens and farms.';

  @override
  String get buildingHydroponicFarm => 'Hydroponic Farm';

  @override
  String get buildingHydroponicFarmDesc =>
      'Produces food rations to sustain population growth.';

  @override
  String get buildingMiningComplex => 'Mining Complex';

  @override
  String get buildingMiningComplexDesc =>
      'Extracts raw minerals from planetary crust deposits.';

  @override
  String get buildingMaterialFactory => 'Material Factory';

  @override
  String get buildingMaterialFactoryDesc =>
      'Refines construction materials for structural upgrades.';

  @override
  String get buildingWarehouse => 'Warehouse';

  @override
  String get buildingWarehouseDesc =>
      'Increases maximum storage capacity for all local resources.';

  @override
  String get buildingMarket => 'Market';

  @override
  String get buildingMarketDesc =>
      'Boosts commercial activity and credit generation.';

  @override
  String get buildingIndustry => 'Industry';

  @override
  String get buildingIndustryDesc =>
      'Provides high-output industrial jobs and economic growth.';

  @override
  String get buildingNext20LevelsTitle => 'Next 20 Levels Projection';

  @override
  String get buildingColLevel => 'Lvl';

  @override
  String get buildingColImpact => 'Effect / Output';

  @override
  String get buildingColEnergy => 'Energy';

  @override
  String get buildingColCost => 'Upgrade Cost';

  @override
  String get buildingColTime => 'Build Time';

  @override
  String buildingImpactStorage(String amount) {
    return '+$amount Storage';
  }

  @override
  String buildingImpactHousing(String amount) {
    return '+$amount Housing';
  }

  @override
  String buildingImpactJobs(String slots, String rate) {
    return '+$slots Jobs ($rate/h)';
  }

  @override
  String buildingImpactEnergyProd(int amount) {
    return '+$amount Energy';
  }

  @override
  String get buildingTapHint => 'Tap card for details & next 20 levels';
}
