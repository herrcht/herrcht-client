import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('pt'),
  ];

  /// No description provided for @languageNativeName.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageNativeName;

  /// No description provided for @connectButton.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connectButton;

  /// No description provided for @cancelButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelButton;

  /// No description provided for @addButton.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addButton;

  /// No description provided for @retryButton.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get retryButton;

  /// No description provided for @officialBadge.
  ///
  /// In en, this message translates to:
  /// **'OFFICIAL'**
  String get officialBadge;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTooltip;

  /// No description provided for @languageSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageSectionTitle;

  /// No description provided for @languageSectionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose the interface language or follow your system language (automatically falls back to English if unsupported).'**
  String get languageSectionSubtitle;

  /// No description provided for @languageSystemDefault.
  ///
  /// In en, this message translates to:
  /// **'System language'**
  String get languageSystemDefault;

  /// No description provided for @languageSystemDefaultSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Automatic fallback: English'**
  String get languageSystemDefaultSubtitle;

  /// No description provided for @serversScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Herrcht — Instances'**
  String get serversScreenTitle;

  /// No description provided for @myServersSection.
  ///
  /// In en, this message translates to:
  /// **'My Servers ({count})'**
  String myServersSection(int count);

  /// No description provided for @addUrlButton.
  ///
  /// In en, this message translates to:
  /// **'Add URL'**
  String get addUrlButton;

  /// No description provided for @addServerButton.
  ///
  /// In en, this message translates to:
  /// **'Add Server'**
  String get addServerButton;

  /// No description provided for @noSavedServersMessage.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t saved any personal or favorite servers yet.'**
  String get noSavedServersMessage;

  /// No description provided for @publicServersSection.
  ///
  /// In en, this message translates to:
  /// **'Public Server Discovery'**
  String get publicServersSection;

  /// No description provided for @filterRegionAll.
  ///
  /// In en, this message translates to:
  /// **'Region: All'**
  String get filterRegionAll;

  /// No description provided for @filterRegionLabel.
  ///
  /// In en, this message translates to:
  /// **'Region: {region}'**
  String filterRegionLabel(String region);

  /// No description provided for @filterLanguageAll.
  ///
  /// In en, this message translates to:
  /// **'Language: All'**
  String get filterLanguageAll;

  /// No description provided for @filterLanguageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language: {language}'**
  String filterLanguageLabel(String language);

  /// No description provided for @sortPing.
  ///
  /// In en, this message translates to:
  /// **'Ping'**
  String get sortPing;

  /// No description provided for @sortAlphabetical.
  ///
  /// In en, this message translates to:
  /// **'A–Z'**
  String get sortAlphabetical;

  /// No description provided for @saveToMyServers.
  ///
  /// In en, this message translates to:
  /// **'Save to My Servers'**
  String get saveToMyServers;

  /// No description provided for @alreadySaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get alreadySaved;

  /// No description provided for @pauseAutoRefreshTooltip.
  ///
  /// In en, this message translates to:
  /// **'Pause auto-refresh (15s)'**
  String get pauseAutoRefreshTooltip;

  /// No description provided for @enableAutoRefreshTooltip.
  ///
  /// In en, this message translates to:
  /// **'Enable auto-refresh (15s)'**
  String get enableAutoRefreshTooltip;

  /// No description provided for @refreshAllTooltip.
  ///
  /// In en, this message translates to:
  /// **'Refresh all'**
  String get refreshAllTooltip;

  /// No description provided for @thirdPartyDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Notice: Each server is operated independently. Moderation, rules, availability, and data security are the sole responsibility of each instance\'s administrative team.'**
  String get thirdPartyDisclaimer;

  /// No description provided for @onlineStatus.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get onlineStatus;

  /// No description provided for @onlineWithPing.
  ///
  /// In en, this message translates to:
  /// **'Online • {pingMs} ms'**
  String onlineWithPing(int pingMs);

  /// No description provided for @activeSessionTag.
  ///
  /// In en, this message translates to:
  /// **' • Active session'**
  String get activeSessionTag;

  /// No description provided for @offlineStatus.
  ///
  /// In en, this message translates to:
  /// **'Offline / Unreachable'**
  String get offlineStatus;

  /// No description provided for @serverStartingStatus.
  ///
  /// In en, this message translates to:
  /// **'Starting up / Maintenance'**
  String get serverStartingStatus;

  /// No description provided for @removeFromMyServersTooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove from My Servers'**
  String get removeFromMyServersTooltip;

  /// No description provided for @reloadPublicDirectoryTooltip.
  ///
  /// In en, this message translates to:
  /// **'Reload public directory'**
  String get reloadPublicDirectoryTooltip;

  /// No description provided for @directoryLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load public directory:\n{error}'**
  String directoryLoadError(String error);

  /// No description provided for @noPublicServersFiltered.
  ///
  /// In en, this message translates to:
  /// **'No public servers found for the selected filters.'**
  String get noPublicServersFiltered;

  /// No description provided for @savedToMyServersSnack.
  ///
  /// In en, this message translates to:
  /// **'\"{serverName}\" saved to My Servers.'**
  String savedToMyServersSnack(String serverName);

  /// No description provided for @connectFailedSnack.
  ///
  /// In en, this message translates to:
  /// **'Failed to connect to {serverName}: {error}'**
  String connectFailedSnack(String serverName, String error);

  /// No description provided for @serverUnavailableConnectSnack.
  ///
  /// In en, this message translates to:
  /// **'{serverName} is currently starting up or under maintenance. Please try again shortly.'**
  String serverUnavailableConnectSnack(String serverName);

  /// No description provided for @addServerDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Server Manually'**
  String get addServerDialogTitle;

  /// No description provided for @addServerTrustWarning.
  ///
  /// In en, this message translates to:
  /// **'Only add servers you trust. Your account credentials and game data are stored directly on the chosen instance.'**
  String get addServerTrustWarning;

  /// No description provided for @serverUrlLabel.
  ///
  /// In en, this message translates to:
  /// **'Server URL'**
  String get serverUrlLabel;

  /// No description provided for @serverUrlHint.
  ///
  /// In en, this message translates to:
  /// **'primus-herrcht.fgd-sys.site'**
  String get serverUrlHint;

  /// No description provided for @invalidUrlError.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid URL.'**
  String get invalidUrlError;

  /// No description provided for @duplicateServerError.
  ///
  /// In en, this message translates to:
  /// **'This server is already in your list.'**
  String get duplicateServerError;

  /// No description provided for @serverVersionExperimentalBadge.
  ///
  /// In en, this message translates to:
  /// **'Experimental (dev)'**
  String get serverVersionExperimentalBadge;

  /// No description provided for @serverVersionBadge.
  ///
  /// In en, this message translates to:
  /// **'v{version}'**
  String serverVersionBadge(String version);

  /// No description provided for @serverIncompatibleBadge.
  ///
  /// In en, this message translates to:
  /// **'Incompatible'**
  String get serverIncompatibleBadge;

  /// No description provided for @serverIncompatibleTitle.
  ///
  /// In en, this message translates to:
  /// **'Incompatible Server Version'**
  String get serverIncompatibleTitle;

  /// No description provided for @serverOutdatedBody.
  ///
  /// In en, this message translates to:
  /// **'This server is running version {serverVersion}, which is older than the minimum version supported by this client ({minVersion}). Ask the server administrator to update.'**
  String serverOutdatedBody(String serverVersion, String minVersion);

  /// No description provided for @clientOutdatedBody.
  ///
  /// In en, this message translates to:
  /// **'This server is running version {serverVersion}, which is newer than the maximum version supported by this client ({maxVersion}). Please update your Herrcht client.'**
  String clientOutdatedBody(String serverVersion, String maxVersion);

  /// No description provided for @serverVersionUnknownBody.
  ///
  /// In en, this message translates to:
  /// **'Could not verify a compatible version for this server (expected {minVersion} – {maxVersion}).'**
  String serverVersionUnknownBody(String minVersion, String maxVersion);

  /// No description provided for @serverInfoTooltip.
  ///
  /// In en, this message translates to:
  /// **'Server Info & Rules'**
  String get serverInfoTooltip;

  /// No description provided for @docWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get docWelcomeTitle;

  /// No description provided for @docWelcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Server overview and getting started guide'**
  String get docWelcomeSubtitle;

  /// No description provided for @docMotdTitle.
  ///
  /// In en, this message translates to:
  /// **'Message of the Day (MOTD)'**
  String get docMotdTitle;

  /// No description provided for @docRulesTitle.
  ///
  /// In en, this message translates to:
  /// **'Server Rules'**
  String get docRulesTitle;

  /// No description provided for @docRulesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Instance conduct guidelines and rules'**
  String get docRulesSubtitle;

  /// No description provided for @emptyDocumentMessage.
  ///
  /// In en, this message translates to:
  /// **'No content available for this document.'**
  String get emptyDocumentMessage;

  /// No description provided for @documentLinkFallbackLabel.
  ///
  /// In en, this message translates to:
  /// **'Document link'**
  String get documentLinkFallbackLabel;

  /// No description provided for @externalLinksSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Instance External Links'**
  String get externalLinksSectionTitle;

  /// No description provided for @linkHomepageLabel.
  ///
  /// In en, this message translates to:
  /// **'Homepage'**
  String get linkHomepageLabel;

  /// No description provided for @linkTermsLabel.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get linkTermsLabel;

  /// No description provided for @linkConductLabel.
  ///
  /// In en, this message translates to:
  /// **'Code of Conduct'**
  String get linkConductLabel;

  /// No description provided for @invalidExternalLinkError.
  ///
  /// In en, this message translates to:
  /// **'Invalid or insecure external link.'**
  String get invalidExternalLinkError;

  /// No description provided for @externalRedirectTitle.
  ///
  /// In en, this message translates to:
  /// **'External Redirect'**
  String get externalRedirectTitle;

  /// No description provided for @externalRedirectBody.
  ///
  /// In en, this message translates to:
  /// **'You are about to leave the Herrcht client and open \"{label}\" in an external browser.'**
  String externalRedirectBody(String label);

  /// No description provided for @externalRedirectWarning.
  ///
  /// In en, this message translates to:
  /// **'This address is provided and maintained solely under the responsibility of the third-party server administration:'**
  String get externalRedirectWarning;

  /// No description provided for @confirmAndOpenButton.
  ///
  /// In en, this message translates to:
  /// **'Confirm & Open'**
  String get confirmAndOpenButton;

  /// No description provided for @openBrowserFailedError.
  ///
  /// In en, this message translates to:
  /// **'Could not open browser for: {url}'**
  String openBrowserFailedError(String url);

  /// No description provided for @loginOrRegisterButton.
  ///
  /// In en, this message translates to:
  /// **'Sign In / Register'**
  String get loginOrRegisterButton;

  /// No description provided for @signInTabLabel.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signInTabLabel;

  /// No description provided for @registerTabLabel.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get registerTabLabel;

  /// No description provided for @nicknameLabel.
  ///
  /// In en, this message translates to:
  /// **'Nickname'**
  String get nicknameLabel;

  /// No description provided for @nicknameLengthError.
  ///
  /// In en, this message translates to:
  /// **'Nickname must be between 3 and 50 characters.'**
  String get nicknameLengthError;

  /// No description provided for @nicknameInvalidError.
  ///
  /// In en, this message translates to:
  /// **'Use 3–50 characters: letters, numbers, single spaces, - or _ (must start and end with letter/number).'**
  String get nicknameInvalidError;

  /// No description provided for @nicknameAlreadyInUseError.
  ///
  /// In en, this message translates to:
  /// **'This nickname is already in use.'**
  String get nicknameAlreadyInUseError;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @invalidEmailError.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address.'**
  String get invalidEmailError;

  /// No description provided for @emailAlreadyInUseError.
  ///
  /// In en, this message translates to:
  /// **'This email address is already in use.'**
  String get emailAlreadyInUseError;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @passwordLengthError.
  ///
  /// In en, this message translates to:
  /// **'Password must be between 6 and 100 characters.'**
  String get passwordLengthError;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPasswordLabel;

  /// No description provided for @confirmPasswordRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your password.'**
  String get confirmPasswordRequiredError;

  /// No description provided for @passwordsDoNotMatchError.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get passwordsDoNotMatchError;

  /// No description provided for @holdToPeekPasswordTooltip.
  ///
  /// In en, this message translates to:
  /// **'Hold to peek password'**
  String get holdToPeekPasswordTooltip;

  /// No description provided for @passwordStrengthWeak.
  ///
  /// In en, this message translates to:
  /// **'Weak'**
  String get passwordStrengthWeak;

  /// No description provided for @passwordStrengthFair.
  ///
  /// In en, this message translates to:
  /// **'Fair'**
  String get passwordStrengthFair;

  /// No description provided for @passwordStrengthGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get passwordStrengthGood;

  /// No description provided for @passwordStrengthStrong.
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get passwordStrengthStrong;

  /// No description provided for @passwordReqMinLength.
  ///
  /// In en, this message translates to:
  /// **'6+ chars'**
  String get passwordReqMinLength;

  /// No description provided for @passwordReqUpperLower.
  ///
  /// In en, this message translates to:
  /// **'A-z'**
  String get passwordReqUpperLower;

  /// No description provided for @passwordReqNumber.
  ///
  /// In en, this message translates to:
  /// **'0-9'**
  String get passwordReqNumber;

  /// No description provided for @passwordReqSymbol.
  ///
  /// In en, this message translates to:
  /// **'#@!'**
  String get passwordReqSymbol;

  /// No description provided for @createAccountButton.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccountButton;

  /// No description provided for @editNicknameTooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit nickname'**
  String get editNicknameTooltip;

  /// No description provided for @editNicknameDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Change Nickname'**
  String get editNicknameDialogTitle;

  /// No description provided for @nicknameUpdatedSnack.
  ///
  /// In en, this message translates to:
  /// **'Nickname updated to \"{nickname}\".'**
  String nicknameUpdatedSnack(String nickname);

  /// No description provided for @playerProfileDefaultTitle.
  ///
  /// In en, this message translates to:
  /// **'Player Profile'**
  String get playerProfileDefaultTitle;

  /// No description provided for @playerProfileTooltip.
  ///
  /// In en, this message translates to:
  /// **'Player Profile'**
  String get playerProfileTooltip;

  /// No description provided for @noActiveSessionError.
  ///
  /// In en, this message translates to:
  /// **'No active session found for this server.'**
  String get noActiveSessionError;

  /// No description provided for @refreshDataTooltip.
  ///
  /// In en, this message translates to:
  /// **'Refresh data'**
  String get refreshDataTooltip;

  /// No description provided for @logoutTooltip.
  ///
  /// In en, this message translates to:
  /// **'Sign out (Logout)'**
  String get logoutTooltip;

  /// No description provided for @backToInstancesButton.
  ///
  /// In en, this message translates to:
  /// **'Back to Instances'**
  String get backToInstancesButton;

  /// No description provided for @accountIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Account ID'**
  String get accountIdLabel;

  /// No description provided for @instanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Instance'**
  String get instanceLabel;

  /// No description provided for @createdAtLabel.
  ///
  /// In en, this message translates to:
  /// **'Created at'**
  String get createdAtLabel;

  /// No description provided for @endSessionButton.
  ///
  /// In en, this message translates to:
  /// **'Sign Out (Logout)'**
  String get endSessionButton;

  /// No description provided for @sessionExpiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Session Expired'**
  String get sessionExpiredTitle;

  /// No description provided for @sessionExpiredBody.
  ///
  /// In en, this message translates to:
  /// **'Your session on {serverName} has expired or is no longer valid. Please sign in again to continue.'**
  String sessionExpiredBody(String serverName);

  /// No description provided for @colonyRenameTooltip.
  ///
  /// In en, this message translates to:
  /// **'Rename colony'**
  String get colonyRenameTooltip;

  /// No description provided for @colonyRenameDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename Colony'**
  String get colonyRenameDialogTitle;

  /// No description provided for @colonyNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Colony Name'**
  String get colonyNameLabel;

  /// No description provided for @colonyNameInvalidError.
  ///
  /// In en, this message translates to:
  /// **'Use 3–40 characters: letters, numbers, single spaces, - or \' (must start and end with letter/number).'**
  String get colonyNameInvalidError;

  /// No description provided for @saveButton.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveButton;

  /// No description provided for @colonyRenamedSnack.
  ///
  /// In en, this message translates to:
  /// **'Colony renamed to \"{name}\".'**
  String colonyRenamedSnack(String name);

  /// No description provided for @enterColonyButton.
  ///
  /// In en, this message translates to:
  /// **'Enter Capital Colony'**
  String get enterColonyButton;

  /// No description provided for @colonyCapitalBadge.
  ///
  /// In en, this message translates to:
  /// **'Capital'**
  String get colonyCapitalBadge;

  /// No description provided for @colonyCreditsLabel.
  ///
  /// In en, this message translates to:
  /// **'Credits'**
  String get colonyCreditsLabel;

  /// No description provided for @colonyPopulationLabel.
  ///
  /// In en, this message translates to:
  /// **'Population'**
  String get colonyPopulationLabel;

  /// No description provided for @colonyMoraleLabel.
  ///
  /// In en, this message translates to:
  /// **'Morale'**
  String get colonyMoraleLabel;

  /// No description provided for @colonyEnergyLabel.
  ///
  /// In en, this message translates to:
  /// **'Energy'**
  String get colonyEnergyLabel;

  /// No description provided for @colonyPerHourSuffix.
  ///
  /// In en, this message translates to:
  /// **'{rate}/h'**
  String colonyPerHourSuffix(String rate);

  /// No description provided for @colonyUpgradingToLevel.
  ///
  /// In en, this message translates to:
  /// **'Upgrading {building} to Level {level}'**
  String colonyUpgradingToLevel(String building, int level);

  /// No description provided for @colonyBuildingsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Structures & Infrastructure'**
  String get colonyBuildingsSectionTitle;

  /// No description provided for @colonyLevelLabel.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String colonyLevelLabel(int level);

  /// No description provided for @colonyUpgradeAction.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to Lv. {level}'**
  String colonyUpgradeAction(int level);

  /// No description provided for @colonyQueueBusy.
  ///
  /// In en, this message translates to:
  /// **'Queue Busy'**
  String get colonyQueueBusy;

  /// No description provided for @colonyInsufficientFunds.
  ///
  /// In en, this message translates to:
  /// **'Insufficient Resources'**
  String get colonyInsufficientFunds;

  /// No description provided for @resourceFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get resourceFood;

  /// No description provided for @resourceWater.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get resourceWater;

  /// No description provided for @resourceConstructionMaterials.
  ///
  /// In en, this message translates to:
  /// **'Materials'**
  String get resourceConstructionMaterials;

  /// No description provided for @resourceMinerals.
  ///
  /// In en, this message translates to:
  /// **'Minerals'**
  String get resourceMinerals;

  /// No description provided for @buildingAdministrativeCenter.
  ///
  /// In en, this message translates to:
  /// **'Administrative Center'**
  String get buildingAdministrativeCenter;

  /// No description provided for @buildingAdministrativeCenterDesc.
  ///
  /// In en, this message translates to:
  /// **'Governs colony administration and reduces corruption.'**
  String get buildingAdministrativeCenterDesc;

  /// No description provided for @buildingHousing.
  ///
  /// In en, this message translates to:
  /// **'Housing'**
  String get buildingHousing;

  /// No description provided for @buildingHousingDesc.
  ///
  /// In en, this message translates to:
  /// **'Expands maximum population capacity.'**
  String get buildingHousingDesc;

  /// No description provided for @buildingPowerPlant.
  ///
  /// In en, this message translates to:
  /// **'Power Plant'**
  String get buildingPowerPlant;

  /// No description provided for @buildingPowerPlantDesc.
  ///
  /// In en, this message translates to:
  /// **'Generates electrical power for all colony facilities.'**
  String get buildingPowerPlantDesc;

  /// No description provided for @buildingWaterTreatmentPlant.
  ///
  /// In en, this message translates to:
  /// **'Water Treatment Plant'**
  String get buildingWaterTreatmentPlant;

  /// No description provided for @buildingWaterTreatmentPlantDesc.
  ///
  /// In en, this message translates to:
  /// **'Extracts and purifies clean water for citizens and farms.'**
  String get buildingWaterTreatmentPlantDesc;

  /// No description provided for @buildingHydroponicFarm.
  ///
  /// In en, this message translates to:
  /// **'Hydroponic Farm'**
  String get buildingHydroponicFarm;

  /// No description provided for @buildingHydroponicFarmDesc.
  ///
  /// In en, this message translates to:
  /// **'Produces food rations to sustain population growth.'**
  String get buildingHydroponicFarmDesc;

  /// No description provided for @buildingMiningComplex.
  ///
  /// In en, this message translates to:
  /// **'Mining Complex'**
  String get buildingMiningComplex;

  /// No description provided for @buildingMiningComplexDesc.
  ///
  /// In en, this message translates to:
  /// **'Extracts raw minerals from planetary crust deposits.'**
  String get buildingMiningComplexDesc;

  /// No description provided for @buildingMaterialFactory.
  ///
  /// In en, this message translates to:
  /// **'Material Factory'**
  String get buildingMaterialFactory;

  /// No description provided for @buildingMaterialFactoryDesc.
  ///
  /// In en, this message translates to:
  /// **'Refines construction materials for structural upgrades.'**
  String get buildingMaterialFactoryDesc;

  /// No description provided for @buildingWarehouse.
  ///
  /// In en, this message translates to:
  /// **'Warehouse'**
  String get buildingWarehouse;

  /// No description provided for @buildingWarehouseDesc.
  ///
  /// In en, this message translates to:
  /// **'Increases maximum storage capacity for all local resources.'**
  String get buildingWarehouseDesc;

  /// No description provided for @buildingMarket.
  ///
  /// In en, this message translates to:
  /// **'Market'**
  String get buildingMarket;

  /// No description provided for @buildingMarketDesc.
  ///
  /// In en, this message translates to:
  /// **'Boosts commercial activity and credit generation.'**
  String get buildingMarketDesc;

  /// No description provided for @buildingIndustry.
  ///
  /// In en, this message translates to:
  /// **'Industry'**
  String get buildingIndustry;

  /// No description provided for @buildingIndustryDesc.
  ///
  /// In en, this message translates to:
  /// **'Provides high-output industrial jobs and economic growth.'**
  String get buildingIndustryDesc;

  /// No description provided for @buildingNext20LevelsTitle.
  ///
  /// In en, this message translates to:
  /// **'Next 20 Levels Projection'**
  String get buildingNext20LevelsTitle;

  /// No description provided for @buildingColLevel.
  ///
  /// In en, this message translates to:
  /// **'Lvl'**
  String get buildingColLevel;

  /// No description provided for @buildingColImpact.
  ///
  /// In en, this message translates to:
  /// **'Effect / Output'**
  String get buildingColImpact;

  /// No description provided for @buildingColEnergy.
  ///
  /// In en, this message translates to:
  /// **'Energy'**
  String get buildingColEnergy;

  /// No description provided for @buildingColCost.
  ///
  /// In en, this message translates to:
  /// **'Upgrade Cost'**
  String get buildingColCost;

  /// No description provided for @buildingColTime.
  ///
  /// In en, this message translates to:
  /// **'Build Time'**
  String get buildingColTime;

  /// No description provided for @buildingImpactStorage.
  ///
  /// In en, this message translates to:
  /// **'+{amount} Storage'**
  String buildingImpactStorage(String amount);

  /// No description provided for @buildingImpactHousing.
  ///
  /// In en, this message translates to:
  /// **'+{amount} Housing'**
  String buildingImpactHousing(String amount);

  /// No description provided for @buildingImpactJobs.
  ///
  /// In en, this message translates to:
  /// **'+{slots} Jobs ({rate}/h)'**
  String buildingImpactJobs(String slots, String rate);

  /// No description provided for @buildingImpactEnergyProd.
  ///
  /// In en, this message translates to:
  /// **'+{amount} Energy'**
  String buildingImpactEnergyProd(int amount);

  /// No description provided for @buildingTapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap card for details & next 20 levels'**
  String get buildingTapHint;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
