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
  String get appTitle => 'Herrcht';

  @override
  String get serversScreenTitle => 'Herrcht — Instances';

  @override
  String get settingsTitle => 'Settings';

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
  String get officialBadge => 'OFFICIAL';

  @override
  String get saveToMyServers => 'Save to My Servers';

  @override
  String get alreadySaved => 'Saved';

  @override
  String get connectButton => 'Connect';

  @override
  String get cancelButton => 'Cancel';

  @override
  String get addButton => 'Add';

  @override
  String get retryButton => 'Try Again';

  @override
  String get pauseAutoRefreshTooltip => 'Pause auto-refresh (15s)';

  @override
  String get enableAutoRefreshTooltip => 'Enable auto-refresh (15s)';

  @override
  String get refreshAllTooltip => 'Refresh all';

  @override
  String get settingsTooltip => 'Settings';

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
  String get invalidUrlFormatError => 'Invalid URL format.';

  @override
  String get duplicateServerError => 'This server is already in your list.';

  @override
  String connectionFailedError(String error) {
    return 'Connection failed: $error';
  }

  @override
  String get mitmBlockedTitle =>
      'Insecure HTTP Blocked (Man-in-the-Middle Risk)';

  @override
  String mitmBlockedMessage(String host) {
    return 'Unencrypted HTTP is not allowed for public hosts ($host) because credentials and session tokens could be intercepted. Use HTTPS or search about Man-in-the-Middle attacks.';
  }

  @override
  String get searchOnGoogleButton => 'Search on Google';

  @override
  String get continueSessionButton => 'Continue Session';

  @override
  String get loginOrRegisterButton => 'Sign In / Register';

  @override
  String get docWelcomeTitle => 'Welcome';

  @override
  String get docWelcomeSubtitle => 'Server overview and getting started guide';

  @override
  String get docMotdTitle => 'Message of the Day (MOTD)';

  @override
  String get docMotdSubtitle =>
      'Recent announcements and news from administration';

  @override
  String get docRulesTitle => 'Server Rules';

  @override
  String get docRulesSubtitle => 'Instance conduct guidelines and rules';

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
  String get emptyDocumentMessage => 'No content available for this document.';

  @override
  String get documentLinkFallbackLabel => 'Document link';

  @override
  String get noActiveSessionError => 'No active session found for this server.';

  @override
  String get playerProfileDefaultTitle => 'Player Profile';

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
  String get signInTabLabel => 'Sign In';

  @override
  String get registerTabLabel => 'Register';

  @override
  String get nicknameLabel => 'Nickname';

  @override
  String get nicknameLengthError =>
      'Nickname must be between 3 and 50 characters.';

  @override
  String get emailLabel => 'Email';

  @override
  String get invalidEmailError => 'Please enter a valid email address.';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordLengthError =>
      'Password must be between 6 and 100 characters.';

  @override
  String get createAccountButton => 'Create Account';
}
