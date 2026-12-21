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

  /// No description provided for @regionNameNA.
  ///
  /// In en, this message translates to:
  /// **'North America'**
  String get regionNameNA;

  /// No description provided for @regionNameSA.
  ///
  /// In en, this message translates to:
  /// **'South America'**
  String get regionNameSA;

  /// No description provided for @regionNameEU.
  ///
  /// In en, this message translates to:
  /// **'Europe'**
  String get regionNameEU;

  /// No description provided for @regionNameAS.
  ///
  /// In en, this message translates to:
  /// **'Asia'**
  String get regionNameAS;

  /// No description provided for @regionNameOC.
  ///
  /// In en, this message translates to:
  /// **'Oceania'**
  String get regionNameOC;

  /// No description provided for @regionNameAF.
  ///
  /// In en, this message translates to:
  /// **'Africa'**
  String get regionNameAF;

  /// No description provided for @regionNameME.
  ///
  /// In en, this message translates to:
  /// **'Middle East'**
  String get regionNameME;

  /// No description provided for @regionNameGLOBAL.
  ///
  /// In en, this message translates to:
  /// **'Global'**
  String get regionNameGLOBAL;

  /// No description provided for @tagOfficial.
  ///
  /// In en, this message translates to:
  /// **'Official'**
  String get tagOfficial;

  /// No description provided for @tagStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get tagStandard;

  /// No description provided for @tagCommunity.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get tagCommunity;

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

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @emailOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Email (optional)'**
  String get emailOptionalLabel;

  /// No description provided for @emailNotProvidedLabel.
  ///
  /// In en, this message translates to:
  /// **'No email provided'**
  String get emailNotProvidedLabel;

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

  /// No description provided for @registrationDisabledError.
  ///
  /// In en, this message translates to:
  /// **'Registration is currently disabled on this server.'**
  String get registrationDisabledError;

  /// No description provided for @invalidCredentialsError.
  ///
  /// In en, this message translates to:
  /// **'The nickname or password is incorrect.'**
  String get invalidCredentialsError;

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

  /// No description provided for @accountSuspendedError.
  ///
  /// In en, this message translates to:
  /// **'Your account is suspended.'**
  String get accountSuspendedError;

  /// No description provided for @accountSuspendedWithReasonError.
  ///
  /// In en, this message translates to:
  /// **'Your account is suspended ({banType}). Reason: {reason}'**
  String accountSuspendedWithReasonError(String banType, String reason);

  /// No description provided for @requestValidationError.
  ///
  /// In en, this message translates to:
  /// **'Some information is invalid. Review the fields and try again.'**
  String get requestValidationError;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @passwordRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password.'**
  String get passwordRequiredError;

  /// No description provided for @passwordLengthError.
  ///
  /// In en, this message translates to:
  /// **'Password must be between 12 and 128 characters.'**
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
  /// **'12+ chars'**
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

  /// No description provided for @resourceMaterials.
  ///
  /// In en, this message translates to:
  /// **'Materials'**
  String get resourceMaterials;

  /// No description provided for @resourceMinerals.
  ///
  /// In en, this message translates to:
  /// **'Minerals'**
  String get resourceMinerals;

  /// No description provided for @resourceManufacturedProducts.
  ///
  /// In en, this message translates to:
  /// **'Manufactured products'**
  String get resourceManufacturedProducts;

  /// No description provided for @buildingLegendTitle.
  ///
  /// In en, this message translates to:
  /// **'Abbreviations legend'**
  String get buildingLegendTitle;

  /// No description provided for @buildingLegendStorage.
  ///
  /// In en, this message translates to:
  /// **'Storage: maximum warehouse capacity'**
  String get buildingLegendStorage;

  /// No description provided for @buildingLegendJobs.
  ///
  /// In en, this message translates to:
  /// **'Jobs: facility workforce slots'**
  String get buildingLegendJobs;

  /// No description provided for @buildingLegendHousing.
  ///
  /// In en, this message translates to:
  /// **'Housing: population capacity'**
  String get buildingLegendHousing;

  /// No description provided for @buildingLegendAdminCap.
  ///
  /// In en, this message translates to:
  /// **'Admin cap.: administrative capacity (reduces corruption)'**
  String get buildingLegendAdminCap;

  /// No description provided for @buildingLegendAdminComp.
  ///
  /// In en, this message translates to:
  /// **'Admin comp.: administrative complexity (increases efficiency load)'**
  String get buildingLegendAdminComp;

  /// No description provided for @buildingMetricStorage.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get buildingMetricStorage;

  /// No description provided for @buildingMetricJobs.
  ///
  /// In en, this message translates to:
  /// **'Jobs'**
  String get buildingMetricJobs;

  /// No description provided for @buildingMetricHousing.
  ///
  /// In en, this message translates to:
  /// **'Housing'**
  String get buildingMetricHousing;

  /// No description provided for @buildingMetricAdminCap.
  ///
  /// In en, this message translates to:
  /// **'Admin cap.'**
  String get buildingMetricAdminCap;

  /// No description provided for @buildingMetricAdminComp.
  ///
  /// In en, this message translates to:
  /// **'Admin comp.'**
  String get buildingMetricAdminComp;

  /// No description provided for @buildingDetailsPageTitle.
  ///
  /// In en, this message translates to:
  /// **'{building} — Details'**
  String buildingDetailsPageTitle(String building);

  /// No description provided for @buildingColEnergyAfter.
  ///
  /// In en, this message translates to:
  /// **'Energy (after)'**
  String get buildingColEnergyAfter;

  /// No description provided for @buildingEnergyAfterSummary.
  ///
  /// In en, this message translates to:
  /// **'{after} (now {current})'**
  String buildingEnergyAfterSummary(String after, String current);

  /// No description provided for @buildingEnergyDeficitBadge.
  ///
  /// In en, this message translates to:
  /// **'Deficit {deficit}'**
  String buildingEnergyDeficitBadge(String deficit);

  /// No description provided for @buildingCurrentLevelGainTitle.
  ///
  /// In en, this message translates to:
  /// **'Lv. {level} — Current gain'**
  String buildingCurrentLevelGainTitle(int level);

  /// No description provided for @buildingColDeltaPrevious.
  ///
  /// In en, this message translates to:
  /// **'Δ vs previous'**
  String get buildingColDeltaPrevious;

  /// No description provided for @buildingDeltaResourceRate.
  ///
  /// In en, this message translates to:
  /// **'Δ {delta}/h {resource}'**
  String buildingDeltaResourceRate(String delta, String resource);

  /// No description provided for @buildingDeltaStorage.
  ///
  /// In en, this message translates to:
  /// **'Δ {delta} cap.'**
  String buildingDeltaStorage(String delta);

  /// No description provided for @buildingDeltaHousing.
  ///
  /// In en, this message translates to:
  /// **'Δ {delta} housing'**
  String buildingDeltaHousing(String delta);

  /// No description provided for @buildingDeltaJobs.
  ///
  /// In en, this message translates to:
  /// **'Δ {delta} jobs'**
  String buildingDeltaJobs(String delta);

  /// No description provided for @colonyCorruptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Corruption'**
  String get colonyCorruptionLabel;

  /// No description provided for @colonyProductionFactorLabel.
  ///
  /// In en, this message translates to:
  /// **'Production factor'**
  String get colonyProductionFactorLabel;

  /// No description provided for @colonyAdministrationLabel.
  ///
  /// In en, this message translates to:
  /// **'Administration'**
  String get colonyAdministrationLabel;

  /// No description provided for @colonyScaleBillion.
  ///
  /// In en, this message translates to:
  /// **'bn'**
  String get colonyScaleBillion;

  /// No description provided for @colonyScaleTrillion.
  ///
  /// In en, this message translates to:
  /// **'tn'**
  String get colonyScaleTrillion;

  /// No description provided for @colonyScaleQuadrillion.
  ///
  /// In en, this message translates to:
  /// **'qd'**
  String get colonyScaleQuadrillion;

  /// No description provided for @colonyScaleQuintillion.
  ///
  /// In en, this message translates to:
  /// **'qn'**
  String get colonyScaleQuintillion;

  /// No description provided for @colonyScaleSextillion.
  ///
  /// In en, this message translates to:
  /// **'sx'**
  String get colonyScaleSextillion;

  /// No description provided for @colonyScaleSeptillion.
  ///
  /// In en, this message translates to:
  /// **'sp'**
  String get colonyScaleSeptillion;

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
  String buildingImpactEnergyProd(String amount);

  /// No description provided for @buildingTapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap card for details & next 20 levels'**
  String get buildingTapHint;

  /// No description provided for @chatScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Communications — Chat'**
  String get chatScreenTitle;

  /// No description provided for @chatStatusConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get chatStatusConnected;

  /// No description provided for @chatStatusConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting...'**
  String get chatStatusConnecting;

  /// No description provided for @chatStatusReconnecting.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting...'**
  String get chatStatusReconnecting;

  /// No description provided for @chatStatusError.
  ///
  /// In en, this message translates to:
  /// **'Connection error'**
  String get chatStatusError;

  /// No description provided for @chatStatusDisconnected.
  ///
  /// In en, this message translates to:
  /// **'Disconnected'**
  String get chatStatusDisconnected;

  /// No description provided for @chatEmptyChannelHint.
  ///
  /// In en, this message translates to:
  /// **'No messages in this channel yet.\nMessages are ephemeral in real time.'**
  String get chatEmptyChannelHint;

  /// No description provided for @chatMessageInputHint.
  ///
  /// In en, this message translates to:
  /// **'Type your message in the channel...'**
  String get chatMessageInputHint;

  /// No description provided for @chatSendTooltip.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get chatSendTooltip;

  /// No description provided for @chatPlayerActionsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Player options'**
  String get chatPlayerActionsTooltip;

  /// No description provided for @chatActionSendDirectMessage.
  ///
  /// In en, this message translates to:
  /// **'Send direct message'**
  String get chatActionSendDirectMessage;

  /// No description provided for @chatActionReportPlayer.
  ///
  /// In en, this message translates to:
  /// **'Report player'**
  String get chatActionReportPlayer;

  /// No description provided for @chatActionViewPlayerProfile.
  ///
  /// In en, this message translates to:
  /// **'View profile'**
  String get chatActionViewPlayerProfile;

  /// No description provided for @chatPlayerProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Player profile: {nickname}'**
  String chatPlayerProfileTitle(String nickname);

  /// No description provided for @chatCloseErrorBannerButton.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get chatCloseErrorBannerButton;

  /// No description provided for @reportDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Report {nickname}'**
  String reportDialogTitle(String nickname);

  /// No description provided for @reportCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get reportCategoryLabel;

  /// No description provided for @reportCategoryHarassment.
  ///
  /// In en, this message translates to:
  /// **'Harassment / Abuse'**
  String get reportCategoryHarassment;

  /// No description provided for @reportCategorySpam.
  ///
  /// In en, this message translates to:
  /// **'Spam / Flood'**
  String get reportCategorySpam;

  /// No description provided for @reportCategoryImpersonation.
  ///
  /// In en, this message translates to:
  /// **'Impersonation'**
  String get reportCategoryImpersonation;

  /// No description provided for @reportCategoryCheating.
  ///
  /// In en, this message translates to:
  /// **'Cheating / Exploit'**
  String get reportCategoryCheating;

  /// No description provided for @reportCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other reason'**
  String get reportCategoryOther;

  /// No description provided for @reportDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Incident description'**
  String get reportDescriptionLabel;

  /// No description provided for @reportDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Explain what happened for moderation review...'**
  String get reportDescriptionHint;

  /// No description provided for @reportDescriptionMinLengthError.
  ///
  /// In en, this message translates to:
  /// **'Please describe the incident with at least 10 characters.'**
  String get reportDescriptionMinLengthError;

  /// No description provided for @reportCancelButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get reportCancelButton;

  /// No description provided for @reportSubmitButton.
  ///
  /// In en, this message translates to:
  /// **'Submit report'**
  String get reportSubmitButton;

  /// No description provided for @reportSubmittedSnackBar.
  ///
  /// In en, this message translates to:
  /// **'Report against {nickname} submitted.'**
  String reportSubmittedSnackBar(String nickname);

  /// No description provided for @inboxScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Communications — Inbox'**
  String get inboxScreenTitle;

  /// No description provided for @inboxNewDirectMessageTooltip.
  ///
  /// In en, this message translates to:
  /// **'New direct message'**
  String get inboxNewDirectMessageTooltip;

  /// No description provided for @inboxTabAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get inboxTabAll;

  /// No description provided for @inboxTabDirect.
  ///
  /// In en, this message translates to:
  /// **'Direct'**
  String get inboxTabDirect;

  /// No description provided for @inboxTabSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get inboxTabSystem;

  /// No description provided for @inboxTabArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get inboxTabArchived;

  /// No description provided for @inboxEmptyState.
  ///
  /// In en, this message translates to:
  /// **'No conversations in this view.'**
  String get inboxEmptyState;

  /// No description provided for @inboxRetryButton.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get inboxRetryButton;

  /// No description provided for @inboxArchiveTooltip.
  ///
  /// In en, this message translates to:
  /// **'Archive conversation'**
  String get inboxArchiveTooltip;

  /// No description provided for @inboxUnarchiveTooltip.
  ///
  /// In en, this message translates to:
  /// **'Restore from archive'**
  String get inboxUnarchiveTooltip;

  /// No description provided for @inboxThreadArchivedSnackBar.
  ///
  /// In en, this message translates to:
  /// **'Conversation archived.'**
  String get inboxThreadArchivedSnackBar;

  /// No description provided for @inboxThreadUnarchivedSnackBar.
  ///
  /// In en, this message translates to:
  /// **'Conversation restored.'**
  String get inboxThreadUnarchivedSnackBar;

  /// No description provided for @inboxChannelSystemTag.
  ///
  /// In en, this message translates to:
  /// **'SYSTEM'**
  String get inboxChannelSystemTag;

  /// No description provided for @inboxChannelAppealTag.
  ///
  /// In en, this message translates to:
  /// **'APPEAL'**
  String get inboxChannelAppealTag;

  /// No description provided for @inboxChannelDirectTag.
  ///
  /// In en, this message translates to:
  /// **'DIRECT'**
  String get inboxChannelDirectTag;

  /// No description provided for @inboxThreadClosedBadge.
  ///
  /// In en, this message translates to:
  /// **'CLOSED'**
  String get inboxThreadClosedBadge;

  /// No description provided for @newDmDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'New Direct Message'**
  String get newDmDialogTitle;

  /// No description provided for @newDmRecipientLabel.
  ///
  /// In en, this message translates to:
  /// **'Recipient nickname'**
  String get newDmRecipientLabel;

  /// No description provided for @newDmRecipientHint.
  ///
  /// In en, this message translates to:
  /// **'Exact player nickname'**
  String get newDmRecipientHint;

  /// No description provided for @newDmSubjectLabel.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get newDmSubjectLabel;

  /// No description provided for @newDmSubjectHint.
  ///
  /// In en, this message translates to:
  /// **'Conversation topic'**
  String get newDmSubjectHint;

  /// No description provided for @newDmBodyLabel.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get newDmBodyLabel;

  /// No description provided for @newDmBodyHint.
  ///
  /// In en, this message translates to:
  /// **'Write your message...'**
  String get newDmBodyHint;

  /// No description provided for @newDmValidationError.
  ///
  /// In en, this message translates to:
  /// **'Fill in recipient, subject (min. 3 chars) and message.'**
  String get newDmValidationError;

  /// No description provided for @newDmSendButton.
  ///
  /// In en, this message translates to:
  /// **'Send message'**
  String get newDmSendButton;

  /// No description provided for @threadDetailReplyHint.
  ///
  /// In en, this message translates to:
  /// **'Write a reply...'**
  String get threadDetailReplyHint;

  /// No description provided for @threadDetailClosedNotice.
  ///
  /// In en, this message translates to:
  /// **'This conversation is closed and no longer accepts replies.'**
  String get threadDetailClosedNotice;

  /// No description provided for @threadDetailEmptyMessages.
  ///
  /// In en, this message translates to:
  /// **'No messages in this thread.'**
  String get threadDetailEmptyMessages;

  /// No description provided for @threadDetailReportSenderTooltip.
  ///
  /// In en, this message translates to:
  /// **'Report sender'**
  String get threadDetailReportSenderTooltip;

  /// No description provided for @mySanctionsScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Account Sanctions'**
  String get mySanctionsScreenTitle;

  /// No description provided for @mySanctionsEmptyState.
  ///
  /// In en, this message translates to:
  /// **'No sanctions recorded on your account.'**
  String get mySanctionsEmptyState;

  /// No description provided for @mySanctionsOpenAppealButton.
  ///
  /// In en, this message translates to:
  /// **'Open appeal thread'**
  String get mySanctionsOpenAppealButton;

  /// No description provided for @mySanctionsAppealButton.
  ///
  /// In en, this message translates to:
  /// **'Appeal sanction'**
  String get mySanctionsAppealButton;

  /// No description provided for @mySanctionsAppealDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Appeal sanction'**
  String get mySanctionsAppealDialogTitle;

  /// No description provided for @mySanctionsAppealDialogHint.
  ///
  /// In en, this message translates to:
  /// **'Explain why you believe this sanction should be reviewed.'**
  String get mySanctionsAppealDialogHint;

  /// No description provided for @mySanctionsAppealBodyLabel.
  ///
  /// In en, this message translates to:
  /// **'Appeal details'**
  String get mySanctionsAppealBodyLabel;

  /// No description provided for @mySanctionsAppealBodyRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the details of your appeal.'**
  String get mySanctionsAppealBodyRequired;

  /// No description provided for @mySanctionsAppealSubmitButton.
  ///
  /// In en, this message translates to:
  /// **'Submit appeal'**
  String get mySanctionsAppealSubmitButton;

  /// No description provided for @mySanctionsAppealSubject.
  ///
  /// In en, this message translates to:
  /// **'Appeal: {type}'**
  String mySanctionsAppealSubject(String type);

  /// No description provided for @mySanctionsExpiresAtLabel.
  ///
  /// In en, this message translates to:
  /// **'Expires at: {date}'**
  String mySanctionsExpiresAtLabel(String date);

  /// No description provided for @mySanctionsRevokedLabel.
  ///
  /// In en, this message translates to:
  /// **'Revoked at {date}: {reason}'**
  String mySanctionsRevokedLabel(String date, String reason);

  /// No description provided for @sanctionTypeWarning.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get sanctionTypeWarning;

  /// No description provided for @sanctionTypeChatMute.
  ///
  /// In en, this message translates to:
  /// **'Chat Mute'**
  String get sanctionTypeChatMute;

  /// No description provided for @sanctionTypeTemporaryBan.
  ///
  /// In en, this message translates to:
  /// **'Temporary Suspension'**
  String get sanctionTypeTemporaryBan;

  /// No description provided for @sanctionTypePermanentBan.
  ///
  /// In en, this message translates to:
  /// **'Permanent Ban'**
  String get sanctionTypePermanentBan;

  /// No description provided for @sanctionStatusActive.
  ///
  /// In en, this message translates to:
  /// **'ACTIVE'**
  String get sanctionStatusActive;

  /// No description provided for @sanctionStatusExpired.
  ///
  /// In en, this message translates to:
  /// **'EXPIRED'**
  String get sanctionStatusExpired;

  /// No description provided for @sanctionStatusRevoked.
  ///
  /// In en, this message translates to:
  /// **'REVOKED'**
  String get sanctionStatusRevoked;

  /// No description provided for @nicknameHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Nickname History'**
  String get nicknameHistoryTitle;

  /// No description provided for @nicknameHistoryNextChangeLabel.
  ///
  /// In en, this message translates to:
  /// **'Next nickname change available at: {date}'**
  String nicknameHistoryNextChangeLabel(String date);

  /// No description provided for @nicknameHistoryAvailableNowLabel.
  ///
  /// In en, this message translates to:
  /// **'Nickname change is available now.'**
  String get nicknameHistoryAvailableNowLabel;

  /// No description provided for @nicknameHistoryEmptyState.
  ///
  /// In en, this message translates to:
  /// **'No previous nickname changes recorded.'**
  String get nicknameHistoryEmptyState;

  /// No description provided for @nicknameHistoryQuarantineUntilLabel.
  ///
  /// In en, this message translates to:
  /// **'Reserved until: {date}'**
  String nicknameHistoryQuarantineUntilLabel(String date);

  /// No description provided for @nicknameHistoryAdministrativeTag.
  ///
  /// In en, this message translates to:
  /// **'Administrative'**
  String get nicknameHistoryAdministrativeTag;

  /// No description provided for @closeButton.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get closeButton;

  /// No description provided for @staffModerationTitle.
  ///
  /// In en, this message translates to:
  /// **'Staff Moderation'**
  String get staffModerationTitle;

  /// No description provided for @staffSanctionTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Sanction type'**
  String get staffSanctionTypeLabel;

  /// No description provided for @staffSanctionReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Public reason (shown to player)'**
  String get staffSanctionReasonLabel;

  /// No description provided for @staffRevokeReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Revocation reason'**
  String get staffRevokeReasonLabel;

  /// No description provided for @staffBroadcastTargetRoleLabel.
  ///
  /// In en, this message translates to:
  /// **'Target role code (blank = all non-staff players)'**
  String get staffBroadcastTargetRoleLabel;

  /// No description provided for @staffBroadcastTargetRoleHint.
  ///
  /// In en, this message translates to:
  /// **'For example, PLAYER'**
  String get staffBroadcastTargetRoleHint;

  /// No description provided for @colonyChatTooltip.
  ///
  /// In en, this message translates to:
  /// **'Real-time chat'**
  String get colonyChatTooltip;

  /// No description provided for @colonyInboxTooltip.
  ///
  /// In en, this message translates to:
  /// **'Inbox & Direct Messages'**
  String get colonyInboxTooltip;

  /// No description provided for @colonyStaffModerationTooltip.
  ///
  /// In en, this message translates to:
  /// **'Staff Moderation'**
  String get colonyStaffModerationTooltip;

  /// No description provided for @colonyIamStaffTooltip.
  ///
  /// In en, this message translates to:
  /// **'Users & Roles (IAM)'**
  String get colonyIamStaffTooltip;

  /// No description provided for @profileRoleLabel.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get profileRoleLabel;

  /// No description provided for @profileNicknameHistoryButton.
  ///
  /// In en, this message translates to:
  /// **'Nickname history'**
  String get profileNicknameHistoryButton;

  /// No description provided for @profileMySanctionsButton.
  ///
  /// In en, this message translates to:
  /// **'Account sanctions'**
  String get profileMySanctionsButton;

  /// No description provided for @profileStaffModerationButton.
  ///
  /// In en, this message translates to:
  /// **'Staff moderation panel'**
  String get profileStaffModerationButton;

  /// No description provided for @profileSessionsButton.
  ///
  /// In en, this message translates to:
  /// **'Active sessions'**
  String get profileSessionsButton;

  /// No description provided for @profileIamStaffButton.
  ///
  /// In en, this message translates to:
  /// **'Users & Roles (IAM)'**
  String get profileIamStaffButton;

  /// No description provided for @sessionsScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Active Sessions'**
  String get sessionsScreenTitle;

  /// No description provided for @sessionsRevokeOthersButton.
  ///
  /// In en, this message translates to:
  /// **'Sign out all other sessions'**
  String get sessionsRevokeOthersButton;

  /// No description provided for @sessionsRevokeOthersTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out other sessions?'**
  String get sessionsRevokeOthersTitle;

  /// No description provided for @sessionsRevokeOthersConfirm.
  ///
  /// In en, this message translates to:
  /// **'All other active sessions on your account will be immediately terminated.'**
  String get sessionsRevokeOthersConfirm;

  /// No description provided for @sessionsRevokedOthersSnack.
  ///
  /// In en, this message translates to:
  /// **'{count} other session(s) terminated.'**
  String sessionsRevokedOthersSnack(int count);

  /// No description provided for @sessionsRevokeSingleTitle.
  ///
  /// In en, this message translates to:
  /// **'Terminate session?'**
  String get sessionsRevokeSingleTitle;

  /// No description provided for @sessionsRevokeCurrentConfirm.
  ///
  /// In en, this message translates to:
  /// **'This is your current session. Terminating it will sign you out immediately.'**
  String get sessionsRevokeCurrentConfirm;

  /// No description provided for @sessionsRevokeOtherConfirm.
  ///
  /// In en, this message translates to:
  /// **'This session will be immediately disconnected.'**
  String get sessionsRevokeOtherConfirm;

  /// No description provided for @sessionsRevokeAction.
  ///
  /// In en, this message translates to:
  /// **'Terminate'**
  String get sessionsRevokeAction;

  /// No description provided for @sessionsRevokedSingleSnack.
  ///
  /// In en, this message translates to:
  /// **'Session terminated.'**
  String get sessionsRevokedSingleSnack;

  /// No description provided for @sessionsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'No active sessions found.'**
  String get sessionsEmptyMessage;

  /// No description provided for @sessionsCurrentBadge.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get sessionsCurrentBadge;

  /// No description provided for @sessionsCreatedLabel.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get sessionsCreatedLabel;

  /// No description provided for @sessionsLastAccessLabel.
  ///
  /// In en, this message translates to:
  /// **'Last active'**
  String get sessionsLastAccessLabel;

  /// No description provided for @sessionsExpiresLabel.
  ///
  /// In en, this message translates to:
  /// **'Expires'**
  String get sessionsExpiresLabel;

  /// No description provided for @iamScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Users & Roles (IAM)'**
  String get iamScreenTitle;

  /// No description provided for @iamNoAccessMessage.
  ///
  /// In en, this message translates to:
  /// **'You do not have IAM permissions.'**
  String get iamNoAccessMessage;

  /// No description provided for @iamUsersTabLabel.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get iamUsersTabLabel;

  /// No description provided for @iamRolesTabLabel.
  ///
  /// In en, this message translates to:
  /// **'Roles'**
  String get iamRolesTabLabel;

  /// No description provided for @iamSearchUsersHint.
  ///
  /// In en, this message translates to:
  /// **'Search by nickname or email...'**
  String get iamSearchUsersHint;

  /// No description provided for @iamSearchAction.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get iamSearchAction;

  /// No description provided for @iamCreateAction.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get iamCreateAction;

  /// No description provided for @iamEditAction.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get iamEditAction;

  /// No description provided for @iamDeleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get iamDeleteAction;

  /// No description provided for @iamCreateUserTitle.
  ///
  /// In en, this message translates to:
  /// **'Create User'**
  String get iamCreateUserTitle;

  /// No description provided for @iamUserCreatedSnack.
  ///
  /// In en, this message translates to:
  /// **'User created successfully.'**
  String get iamUserCreatedSnack;

  /// No description provided for @iamAssignRoleTitle.
  ///
  /// In en, this message translates to:
  /// **'Assign role to {nickname}'**
  String iamAssignRoleTitle(String nickname);

  /// No description provided for @iamRoleAssignedSnack.
  ///
  /// In en, this message translates to:
  /// **'Role updated.'**
  String get iamRoleAssignedSnack;

  /// No description provided for @iamAdminRenameTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename {nickname}'**
  String iamAdminRenameTitle(String nickname);

  /// No description provided for @iamUserRenamedSnack.
  ///
  /// In en, this message translates to:
  /// **'Nickname updated.'**
  String get iamUserRenamedSnack;

  /// No description provided for @iamResetPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset password for {nickname}'**
  String iamResetPasswordTitle(String nickname);

  /// No description provided for @iamNewPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get iamNewPasswordLabel;

  /// No description provided for @iamPasswordResetSnack.
  ///
  /// In en, this message translates to:
  /// **'Password reset and active sessions revoked.'**
  String get iamPasswordResetSnack;

  /// No description provided for @iamUserSessionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Sessions: {nickname}'**
  String iamUserSessionsTitle(String nickname);

  /// No description provided for @iamRevokeAllUserSessionsAction.
  ///
  /// In en, this message translates to:
  /// **'Revoke all sessions'**
  String get iamRevokeAllUserSessionsAction;

  /// No description provided for @iamDeleteUserTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete user {nickname}?'**
  String iamDeleteUserTitle(String nickname);

  /// No description provided for @iamDeleteUserConfirm.
  ///
  /// In en, this message translates to:
  /// **'This action permanently removes the user account and terminates all active sessions.'**
  String get iamDeleteUserConfirm;

  /// No description provided for @iamUserDeletedSnack.
  ///
  /// In en, this message translates to:
  /// **'User deleted.'**
  String get iamUserDeletedSnack;

  /// No description provided for @iamMenuAssignRole.
  ///
  /// In en, this message translates to:
  /// **'Assign role'**
  String get iamMenuAssignRole;

  /// No description provided for @iamMenuRenameUser.
  ///
  /// In en, this message translates to:
  /// **'Change nickname'**
  String get iamMenuRenameUser;

  /// No description provided for @iamMenuResetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get iamMenuResetPassword;

  /// No description provided for @iamMenuViewSessions.
  ///
  /// In en, this message translates to:
  /// **'Active sessions'**
  String get iamMenuViewSessions;

  /// No description provided for @iamMenuDeleteUser.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get iamMenuDeleteUser;

  /// No description provided for @iamCreateRoleTitle.
  ///
  /// In en, this message translates to:
  /// **'New Role'**
  String get iamCreateRoleTitle;

  /// No description provided for @iamEditRoleTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Role ({code})'**
  String iamEditRoleTitle(String code);

  /// No description provided for @iamRoleCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Role code'**
  String get iamRoleCodeLabel;

  /// No description provided for @iamRoleCodeInvalidError.
  ///
  /// In en, this message translates to:
  /// **'Must be 3-50 chars, start with a letter, and use only letters, numbers, or _.'**
  String get iamRoleCodeInvalidError;

  /// No description provided for @iamRoleNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get iamRoleNameLabel;

  /// No description provided for @iamRoleDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get iamRoleDescriptionLabel;

  /// No description provided for @iamRolePriorityLabel.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get iamRolePriorityLabel;

  /// No description provided for @iamRolePermissionsSection.
  ///
  /// In en, this message translates to:
  /// **'Granular permissions'**
  String get iamRolePermissionsSection;

  /// No description provided for @iamRoleSavedSnack.
  ///
  /// In en, this message translates to:
  /// **'Role saved.'**
  String get iamRoleSavedSnack;

  /// No description provided for @iamSystemRoleBadge.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get iamSystemRoleBadge;

  /// No description provided for @iamDeleteRoleTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete role {code}?'**
  String iamDeleteRoleTitle(String code);

  /// No description provided for @iamDeleteRoleConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this custom role?'**
  String get iamDeleteRoleConfirm;

  /// No description provided for @iamRoleDeletedSnack.
  ///
  /// In en, this message translates to:
  /// **'Role deleted.'**
  String get iamRoleDeletedSnack;

  /// No description provided for @emailInvalidError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get emailInvalidError;

  /// No description provided for @passwordInvalidError.
  ///
  /// In en, this message translates to:
  /// **'Use a password that meets the security requirements.'**
  String get passwordInvalidError;

  /// No description provided for @staffReviewReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Review report about {nickname}'**
  String staffReviewReportTitle(String nickname);

  /// No description provided for @staffReportNextStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'New status'**
  String get staffReportNextStatusLabel;

  /// No description provided for @staffResolutionNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Resolution note'**
  String get staffResolutionNoteLabel;

  /// No description provided for @staffResultingSanctionIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Resulting sanction ID (optional)'**
  String get staffResultingSanctionIdLabel;

  /// No description provided for @staffReportReviewedSnack.
  ///
  /// In en, this message translates to:
  /// **'Report updated.'**
  String get staffReportReviewedSnack;

  /// No description provided for @staffIssueSanctionTitle.
  ///
  /// In en, this message translates to:
  /// **'Issue moderation sanction'**
  String get staffIssueSanctionTitle;

  /// No description provided for @staffTargetNicknameLabel.
  ///
  /// In en, this message translates to:
  /// **'Target player nickname'**
  String get staffTargetNicknameLabel;

  /// No description provided for @staffSanctionDurationMinutesLabel.
  ///
  /// In en, this message translates to:
  /// **'Duration in minutes'**
  String get staffSanctionDurationMinutesLabel;

  /// No description provided for @staffInternalNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Internal staff note (optional)'**
  String get staffInternalNoteLabel;

  /// No description provided for @staffRelatedReportIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Related report ID (optional)'**
  String get staffRelatedReportIdLabel;

  /// No description provided for @staffIssueSanctionAction.
  ///
  /// In en, this message translates to:
  /// **'Issue sanction'**
  String get staffIssueSanctionAction;

  /// No description provided for @staffSanctionIssuedSnack.
  ///
  /// In en, this message translates to:
  /// **'Sanction applied.'**
  String get staffSanctionIssuedSnack;

  /// No description provided for @staffRevokeSanctionTitle.
  ///
  /// In en, this message translates to:
  /// **'Revoke sanction for {nickname}'**
  String staffRevokeSanctionTitle(String nickname);

  /// No description provided for @staffRevokeAction.
  ///
  /// In en, this message translates to:
  /// **'Revoke'**
  String get staffRevokeAction;

  /// No description provided for @staffSanctionRevokedSnack.
  ///
  /// In en, this message translates to:
  /// **'Sanction revoked.'**
  String get staffSanctionRevokedSnack;

  /// No description provided for @staffBroadcastSentSnack.
  ///
  /// In en, this message translates to:
  /// **'Broadcast delivered to {count} recipients.'**
  String staffBroadcastSentSnack(int count);

  /// No description provided for @reportStatusOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get reportStatusOpen;

  /// No description provided for @reportStatusUnderReview.
  ///
  /// In en, this message translates to:
  /// **'Under review'**
  String get reportStatusUnderReview;

  /// No description provided for @reportStatusResolved.
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get reportStatusResolved;

  /// No description provided for @reportStatusDismissed.
  ///
  /// In en, this message translates to:
  /// **'Dismissed'**
  String get reportStatusDismissed;

  /// No description provided for @staffReportsTab.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get staffReportsTab;

  /// No description provided for @staffSanctionsTab.
  ///
  /// In en, this message translates to:
  /// **'Sanctions'**
  String get staffSanctionsTab;

  /// No description provided for @staffBroadcastTab.
  ///
  /// In en, this message translates to:
  /// **'Broadcast'**
  String get staffBroadcastTab;

  /// No description provided for @staffNoPermissionsMessage.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to view this panel.'**
  String get staffNoPermissionsMessage;

  /// No description provided for @staffFilterStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Filter by status'**
  String get staffFilterStatusLabel;

  /// No description provided for @staffFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get staffFilterAll;

  /// No description provided for @staffNoReportsMessage.
  ///
  /// In en, this message translates to:
  /// **'No reports found for this filter.'**
  String get staffNoReportsMessage;

  /// No description provided for @staffNoSanctionsMessage.
  ///
  /// In en, this message translates to:
  /// **'No sanctions found for this filter.'**
  String get staffNoSanctionsMessage;

  /// No description provided for @staffReportedByLine.
  ///
  /// In en, this message translates to:
  /// **'Reported by {reporter} • Target: {target}'**
  String staffReportedByLine(String reporter, String target);

  /// No description provided for @staffReviewReportAction.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get staffReviewReportAction;

  /// No description provided for @dmSubjectLabel.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get dmSubjectLabel;

  /// No description provided for @dmBodyLabel.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get dmBodyLabel;

  /// No description provided for @staffBroadcastSendAction.
  ///
  /// In en, this message translates to:
  /// **'Send broadcast'**
  String get staffBroadcastSendAction;

  /// No description provided for @defaultRoleOption.
  ///
  /// In en, this message translates to:
  /// **'PLAYER (Default)'**
  String get defaultRoleOption;

  /// No description provided for @okButton.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get okButton;

  /// No description provided for @nicknameHistoryChangedAtLabel.
  ///
  /// In en, this message translates to:
  /// **'Changed on: {date}'**
  String nicknameHistoryChangedAtLabel(String date);

  /// No description provided for @iamNicknameAlreadyInUseError.
  ///
  /// In en, this message translates to:
  /// **'This nickname is already in use.'**
  String get iamNicknameAlreadyInUseError;

  /// No description provided for @iamNicknameInQuarantineError.
  ///
  /// In en, this message translates to:
  /// **'This nickname is temporarily reserved and cannot be used yet.'**
  String get iamNicknameInQuarantineError;

  /// No description provided for @iamNicknameCooldownError.
  ///
  /// In en, this message translates to:
  /// **'This nickname cannot be changed yet. Please wait before trying again.'**
  String get iamNicknameCooldownError;

  /// No description provided for @iamNicknameValidationError.
  ///
  /// In en, this message translates to:
  /// **'The nickname is invalid. Check the required format and try again.'**
  String get iamNicknameValidationError;

  /// No description provided for @iamRenameFeatureDisabledError.
  ///
  /// In en, this message translates to:
  /// **'Nickname changes by staff are disabled on this server.'**
  String get iamRenameFeatureDisabledError;

  /// No description provided for @iamRenamePermissionDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to change this nickname.'**
  String get iamRenamePermissionDeniedError;

  /// No description provided for @iamRenameUserNotFoundError.
  ///
  /// In en, this message translates to:
  /// **'This user could not be found. Refresh the list and try again.'**
  String get iamRenameUserNotFoundError;

  /// No description provided for @iamRenameFailedError.
  ///
  /// In en, this message translates to:
  /// **'Could not change the nickname. Please try again.'**
  String get iamRenameFailedError;

  /// No description provided for @nicknameInQuarantineError.
  ///
  /// In en, this message translates to:
  /// **'This nickname is temporarily reserved and cannot be used yet.'**
  String get nicknameInQuarantineError;

  /// No description provided for @nicknameCooldownGenericError.
  ///
  /// In en, this message translates to:
  /// **'You can change your nickname after the 7-day waiting period.'**
  String get nicknameCooldownGenericError;

  /// No description provided for @nicknameChangeCooldownRemaining.
  ///
  /// In en, this message translates to:
  /// **'You can change your nickname again in {remaining}.'**
  String nicknameChangeCooldownRemaining(String remaining);

  /// No description provided for @nicknameCooldownDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String nicknameCooldownDays(num count);

  /// No description provided for @nicknameCooldownHours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour} other{{count} hours}}'**
  String nicknameCooldownHours(num count);

  /// No description provided for @nicknameCooldownMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute} other{{count} minutes}}'**
  String nicknameCooldownMinutes(num count);

  /// No description provided for @nicknameChangeFailedError.
  ///
  /// In en, this message translates to:
  /// **'Could not change your nickname. Please try again.'**
  String get nicknameChangeFailedError;

  /// No description provided for @forgotPasswordButton.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPasswordButton;

  /// No description provided for @passwordRecoveryTitle.
  ///
  /// In en, this message translates to:
  /// **'Recover password'**
  String get passwordRecoveryTitle;

  /// No description provided for @passwordRecoveryNeutralMessage.
  ///
  /// In en, this message translates to:
  /// **'If an account with that email is registered and verified, a recovery code has been sent. Enter it below.'**
  String get passwordRecoveryNeutralMessage;

  /// No description provided for @sendRecoveryCodeButton.
  ///
  /// In en, this message translates to:
  /// **'Send recovery code'**
  String get sendRecoveryCodeButton;

  /// No description provided for @securityCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Security code'**
  String get securityCodeLabel;

  /// No description provided for @newPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPasswordLabel;

  /// No description provided for @passwordResetCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Password updated'**
  String get passwordResetCompleteTitle;

  /// No description provided for @passwordResetCompleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Your password was reset. You can now sign in with the new password.'**
  String get passwordResetCompleteMessage;

  /// No description provided for @resetPasswordButton.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get resetPasswordButton;

  /// No description provided for @accountSecurityTitle.
  ///
  /// In en, this message translates to:
  /// **'Account and security'**
  String get accountSecurityTitle;

  /// No description provided for @emailAccountSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get emailAccountSectionTitle;

  /// No description provided for @emailVerifiedStatus.
  ///
  /// In en, this message translates to:
  /// **'Verified email'**
  String get emailVerifiedStatus;

  /// No description provided for @emailNotVerifiedStatus.
  ///
  /// In en, this message translates to:
  /// **'Email not verified'**
  String get emailNotVerifiedStatus;

  /// No description provided for @newEmailHint.
  ///
  /// In en, this message translates to:
  /// **'Enter an email address'**
  String get newEmailHint;

  /// No description provided for @currentPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get currentPasswordLabel;

  /// No description provided for @requestEmailChangeButton.
  ///
  /// In en, this message translates to:
  /// **'Request email change'**
  String get requestEmailChangeButton;

  /// No description provided for @linkEmailButton.
  ///
  /// In en, this message translates to:
  /// **'Add or change email'**
  String get linkEmailButton;

  /// No description provided for @resendCodeButton.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get resendCodeButton;

  /// No description provided for @confirmEmailButton.
  ///
  /// In en, this message translates to:
  /// **'Confirm email'**
  String get confirmEmailButton;

  /// No description provided for @securityCodeRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Enter the security code.'**
  String get securityCodeRequiredError;

  /// No description provided for @verificationCodeSentTo.
  ///
  /// In en, this message translates to:
  /// **'A verification code was sent to {email}.'**
  String verificationCodeSentTo(String email);

  /// No description provided for @verificationCodeSentMessage.
  ///
  /// In en, this message translates to:
  /// **'A verification code was sent. Check your email.'**
  String get verificationCodeSentMessage;

  /// No description provided for @emailVerifiedMessage.
  ///
  /// In en, this message translates to:
  /// **'Email address verified.'**
  String get emailVerifiedMessage;

  /// No description provided for @emailUnlinkedMessage.
  ///
  /// In en, this message translates to:
  /// **'Email address removed from your account.'**
  String get emailUnlinkedMessage;

  /// No description provided for @unlinkEmailButton.
  ///
  /// In en, this message translates to:
  /// **'Remove email address'**
  String get unlinkEmailButton;

  /// No description provided for @resendCooldownError.
  ///
  /// In en, this message translates to:
  /// **'Please wait before requesting another code.'**
  String get resendCooldownError;

  /// No description provided for @noPendingEmailVerificationError.
  ///
  /// In en, this message translates to:
  /// **'There is no pending email verification.'**
  String get noPendingEmailVerificationError;

  /// No description provided for @noEmailLinkedError.
  ///
  /// In en, this message translates to:
  /// **'There is no email address linked to this account.'**
  String get noEmailLinkedError;

  /// No description provided for @verifiedEmailRequiredError.
  ///
  /// In en, this message translates to:
  /// **'A verified email address is required for this action.'**
  String get verifiedEmailRequiredError;

  /// No description provided for @passwordVerificationCodeRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Enter the code sent to your verified email to change your password.'**
  String get passwordVerificationCodeRequiredError;

  /// No description provided for @passwordUnchangedError.
  ///
  /// In en, this message translates to:
  /// **'Choose a password different from your current password.'**
  String get passwordUnchangedError;

  /// No description provided for @invalidSecurityCodeError.
  ///
  /// In en, this message translates to:
  /// **'That security code is invalid.'**
  String get invalidSecurityCodeError;

  /// No description provided for @securityCodeExpiredError.
  ///
  /// In en, this message translates to:
  /// **'That security code has expired. Request a new one.'**
  String get securityCodeExpiredError;

  /// No description provided for @securityCodeAttemptsExceededError.
  ///
  /// In en, this message translates to:
  /// **'Too many failed attempts. Request a new code.'**
  String get securityCodeAttemptsExceededError;

  /// No description provided for @mailDeliveryDisabledError.
  ///
  /// In en, this message translates to:
  /// **'Email delivery is disabled on this server.'**
  String get mailDeliveryDisabledError;

  /// No description provided for @securityRequestFailedError.
  ///
  /// In en, this message translates to:
  /// **'Could not complete the request. Please try again.'**
  String get securityRequestFailedError;

  /// No description provided for @passwordChangeWithoutEmailCodeMessage.
  ///
  /// In en, this message translates to:
  /// **'Email delivery is unavailable, so you can change your password with your current password.'**
  String get passwordChangeWithoutEmailCodeMessage;

  /// No description provided for @changePasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePasswordTitle;

  /// No description provided for @sendPasswordCodeButton.
  ///
  /// In en, this message translates to:
  /// **'Send confirmation code'**
  String get sendPasswordCodeButton;

  /// No description provided for @changePasswordButton.
  ///
  /// In en, this message translates to:
  /// **'Update password'**
  String get changePasswordButton;

  /// No description provided for @accountLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Email and account language'**
  String get accountLanguageTitle;

  /// No description provided for @accountLanguageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose the language used for account emails and security pages.'**
  String get accountLanguageSubtitle;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languagePortuguese.
  ///
  /// In en, this message translates to:
  /// **'Português (Brasil)'**
  String get languagePortuguese;

  /// No description provided for @accountLanguageUpdatedMessage.
  ///
  /// In en, this message translates to:
  /// **'Account language updated.'**
  String get accountLanguageUpdatedMessage;

  /// No description provided for @unlinkEmailConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove linked email?'**
  String get unlinkEmailConfirmTitle;

  /// No description provided for @unlinkEmailConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Removing this email disables email based account recovery until a verified address is linked again.'**
  String get unlinkEmailConfirmMessage;

  /// No description provided for @profileChangeEmailButton.
  ///
  /// In en, this message translates to:
  /// **'Change email'**
  String get profileChangeEmailButton;

  /// No description provided for @profileChangePasswordButton.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get profileChangePasswordButton;

  /// No description provided for @emailVerificationWarningMessage.
  ///
  /// In en, this message translates to:
  /// **'Your email is not verified. Verify it to protect your account and use email recovery.'**
  String get emailVerificationWarningMessage;

  /// No description provided for @sendVerificationEmailButton.
  ///
  /// In en, this message translates to:
  /// **'Send verification email'**
  String get sendVerificationEmailButton;

  /// No description provided for @updateAvailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Update available'**
  String get updateAvailableTitle;

  /// No description provided for @updateAvailableBody.
  ///
  /// In en, this message translates to:
  /// **'Version {remoteVersion} is available (current: {currentVersion}).'**
  String updateAvailableBody(String remoteVersion, String currentVersion);

  /// No description provided for @updateIgnoreButton.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get updateIgnoreButton;

  /// No description provided for @updateDownloadButton.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get updateDownloadButton;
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
