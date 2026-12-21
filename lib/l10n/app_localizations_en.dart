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
  String get regionNameNA => 'North America';

  @override
  String get regionNameSA => 'South America';

  @override
  String get regionNameEU => 'Europe';

  @override
  String get regionNameAS => 'Asia';

  @override
  String get regionNameOC => 'Oceania';

  @override
  String get regionNameAF => 'Africa';

  @override
  String get regionNameME => 'Middle East';

  @override
  String get regionNameGLOBAL => 'Global';

  @override
  String get tagOfficial => 'Official';

  @override
  String get tagStandard => 'Standard';

  @override
  String get tagCommunity => 'Community';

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
  String get emailLabel => 'Email';

  @override
  String get emailOptionalLabel => 'Email (optional)';

  @override
  String get emailNotProvidedLabel => 'No email provided';

  @override
  String get invalidEmailError => 'Please enter a valid email address.';

  @override
  String get emailAlreadyInUseError => 'This email address is already in use.';

  @override
  String get registrationDisabledError =>
      'Registration is currently disabled on this server.';

  @override
  String get invalidCredentialsError =>
      'The nickname or password is incorrect.';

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
  String get accountSuspendedError => 'Your account is suspended.';

  @override
  String accountSuspendedWithReasonError(String banType, String reason) {
    return 'Your account is suspended ($banType). Reason: $reason';
  }

  @override
  String get requestValidationError =>
      'Some information is invalid. Review the fields and try again.';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordRequiredError => 'Please enter your password.';

  @override
  String get passwordLengthError =>
      'Password must be between 12 and 128 characters.';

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
  String get passwordReqMinLength => '12+ chars';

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
  String get resourceMaterials => 'Materials';

  @override
  String get resourceMinerals => 'Minerals';

  @override
  String get resourceManufacturedProducts => 'Manufactured products';

  @override
  String get buildingLegendTitle => 'Abbreviations legend';

  @override
  String get buildingLegendStorage => 'Storage: maximum warehouse capacity';

  @override
  String get buildingLegendJobs => 'Jobs: facility workforce slots';

  @override
  String get buildingLegendHousing => 'Housing: population capacity';

  @override
  String get buildingLegendAdminCap =>
      'Admin cap.: administrative capacity (reduces corruption)';

  @override
  String get buildingLegendAdminComp =>
      'Admin comp.: administrative complexity (increases efficiency load)';

  @override
  String get buildingMetricStorage => 'Storage';

  @override
  String get buildingMetricJobs => 'Jobs';

  @override
  String get buildingMetricHousing => 'Housing';

  @override
  String get buildingMetricAdminCap => 'Admin cap.';

  @override
  String get buildingMetricAdminComp => 'Admin comp.';

  @override
  String buildingDetailsPageTitle(String building) {
    return '$building — Details';
  }

  @override
  String get buildingColEnergyAfter => 'Energy (after)';

  @override
  String buildingEnergyAfterSummary(String after, String current) {
    return '$after (now $current)';
  }

  @override
  String buildingEnergyDeficitBadge(String deficit) {
    return 'Deficit $deficit';
  }

  @override
  String buildingCurrentLevelGainTitle(int level) {
    return 'Lv. $level — Current gain';
  }

  @override
  String get buildingColDeltaPrevious => 'Δ vs previous';

  @override
  String buildingDeltaResourceRate(String delta, String resource) {
    return 'Δ $delta/h $resource';
  }

  @override
  String buildingDeltaStorage(String delta) {
    return 'Δ $delta cap.';
  }

  @override
  String buildingDeltaHousing(String delta) {
    return 'Δ $delta housing';
  }

  @override
  String buildingDeltaJobs(String delta) {
    return 'Δ $delta jobs';
  }

  @override
  String get colonyCorruptionLabel => 'Corruption';

  @override
  String get colonyProductionFactorLabel => 'Production factor';

  @override
  String get colonyAdministrationLabel => 'Administration';

  @override
  String get colonyScaleBillion => 'bn';

  @override
  String get colonyScaleTrillion => 'tn';

  @override
  String get colonyScaleQuadrillion => 'qd';

  @override
  String get colonyScaleQuintillion => 'qn';

  @override
  String get colonyScaleSextillion => 'sx';

  @override
  String get colonyScaleSeptillion => 'sp';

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
  String buildingImpactEnergyProd(String amount) {
    return '+$amount Energy';
  }

  @override
  String get buildingTapHint => 'Tap card for details & next 20 levels';

  @override
  String get chatScreenTitle => 'Communications — Chat';

  @override
  String get chatStatusConnected => 'Connected';

  @override
  String get chatStatusConnecting => 'Connecting...';

  @override
  String get chatStatusReconnecting => 'Reconnecting...';

  @override
  String get chatStatusError => 'Connection error';

  @override
  String get chatStatusDisconnected => 'Disconnected';

  @override
  String get chatEmptyChannelHint =>
      'No messages in this channel yet.\nMessages are ephemeral in real time.';

  @override
  String get chatMessageInputHint => 'Type your message in the channel...';

  @override
  String get chatSendTooltip => 'Send';

  @override
  String get chatPlayerActionsTooltip => 'Player options';

  @override
  String get chatActionSendDirectMessage => 'Send direct message';

  @override
  String get chatActionReportPlayer => 'Report player';

  @override
  String get chatActionViewPlayerProfile => 'View profile';

  @override
  String chatPlayerProfileTitle(String nickname) {
    return 'Player profile: $nickname';
  }

  @override
  String get chatCloseErrorBannerButton => 'Dismiss';

  @override
  String reportDialogTitle(String nickname) {
    return 'Report $nickname';
  }

  @override
  String get reportCategoryLabel => 'Category';

  @override
  String get reportCategoryHarassment => 'Harassment / Abuse';

  @override
  String get reportCategorySpam => 'Spam / Flood';

  @override
  String get reportCategoryImpersonation => 'Impersonation';

  @override
  String get reportCategoryCheating => 'Cheating / Exploit';

  @override
  String get reportCategoryOther => 'Other reason';

  @override
  String get reportDescriptionLabel => 'Incident description';

  @override
  String get reportDescriptionHint =>
      'Explain what happened for moderation review...';

  @override
  String get reportDescriptionMinLengthError =>
      'Please describe the incident with at least 10 characters.';

  @override
  String get reportCancelButton => 'Cancel';

  @override
  String get reportSubmitButton => 'Submit report';

  @override
  String reportSubmittedSnackBar(String nickname) {
    return 'Report against $nickname submitted.';
  }

  @override
  String get inboxScreenTitle => 'Communications — Inbox';

  @override
  String get inboxNewDirectMessageTooltip => 'New direct message';

  @override
  String get inboxTabAll => 'All';

  @override
  String get inboxTabDirect => 'Direct';

  @override
  String get inboxTabSystem => 'System';

  @override
  String get inboxTabArchived => 'Archived';

  @override
  String get inboxEmptyState => 'No conversations in this view.';

  @override
  String get inboxRetryButton => 'Retry';

  @override
  String get inboxArchiveTooltip => 'Archive conversation';

  @override
  String get inboxUnarchiveTooltip => 'Restore from archive';

  @override
  String get inboxThreadArchivedSnackBar => 'Conversation archived.';

  @override
  String get inboxThreadUnarchivedSnackBar => 'Conversation restored.';

  @override
  String get inboxChannelSystemTag => 'SYSTEM';

  @override
  String get inboxChannelAppealTag => 'APPEAL';

  @override
  String get inboxChannelDirectTag => 'DIRECT';

  @override
  String get inboxThreadClosedBadge => 'CLOSED';

  @override
  String get newDmDialogTitle => 'New Direct Message';

  @override
  String get newDmRecipientLabel => 'Recipient nickname';

  @override
  String get newDmRecipientHint => 'Exact player nickname';

  @override
  String get newDmSubjectLabel => 'Subject';

  @override
  String get newDmSubjectHint => 'Conversation topic';

  @override
  String get newDmBodyLabel => 'Message';

  @override
  String get newDmBodyHint => 'Write your message...';

  @override
  String get newDmValidationError =>
      'Fill in recipient, subject (min. 3 chars) and message.';

  @override
  String get newDmSendButton => 'Send message';

  @override
  String get threadDetailReplyHint => 'Write a reply...';

  @override
  String get threadDetailClosedNotice =>
      'This conversation is closed and no longer accepts replies.';

  @override
  String get threadDetailEmptyMessages => 'No messages in this thread.';

  @override
  String get threadDetailReportSenderTooltip => 'Report sender';

  @override
  String get mySanctionsScreenTitle => 'Account Sanctions';

  @override
  String get mySanctionsEmptyState => 'No sanctions recorded on your account.';

  @override
  String get mySanctionsOpenAppealButton => 'Open appeal thread';

  @override
  String get mySanctionsAppealButton => 'Appeal sanction';

  @override
  String get mySanctionsAppealDialogTitle => 'Appeal sanction';

  @override
  String get mySanctionsAppealDialogHint =>
      'Explain why you believe this sanction should be reviewed.';

  @override
  String get mySanctionsAppealBodyLabel => 'Appeal details';

  @override
  String get mySanctionsAppealBodyRequired =>
      'Enter the details of your appeal.';

  @override
  String get mySanctionsAppealSubmitButton => 'Submit appeal';

  @override
  String mySanctionsAppealSubject(String type) {
    return 'Appeal: $type';
  }

  @override
  String mySanctionsExpiresAtLabel(String date) {
    return 'Expires at: $date';
  }

  @override
  String mySanctionsRevokedLabel(String date, String reason) {
    return 'Revoked at $date: $reason';
  }

  @override
  String get sanctionTypeWarning => 'Warning';

  @override
  String get sanctionTypeChatMute => 'Chat Mute';

  @override
  String get sanctionTypeTemporaryBan => 'Temporary Suspension';

  @override
  String get sanctionTypePermanentBan => 'Permanent Ban';

  @override
  String get sanctionStatusActive => 'ACTIVE';

  @override
  String get sanctionStatusExpired => 'EXPIRED';

  @override
  String get sanctionStatusRevoked => 'REVOKED';

  @override
  String get nicknameHistoryTitle => 'Nickname History';

  @override
  String nicknameHistoryNextChangeLabel(String date) {
    return 'Next nickname change available at: $date';
  }

  @override
  String get nicknameHistoryAvailableNowLabel =>
      'Nickname change is available now.';

  @override
  String get nicknameHistoryEmptyState =>
      'No previous nickname changes recorded.';

  @override
  String nicknameHistoryQuarantineUntilLabel(String date) {
    return 'Reserved until: $date';
  }

  @override
  String get nicknameHistoryAdministrativeTag => 'Administrative';

  @override
  String get closeButton => 'Close';

  @override
  String get staffModerationTitle => 'Staff Moderation';

  @override
  String get staffSanctionTypeLabel => 'Sanction type';

  @override
  String get staffSanctionReasonLabel => 'Public reason (shown to player)';

  @override
  String get staffRevokeReasonLabel => 'Revocation reason';

  @override
  String get staffBroadcastTargetRoleLabel =>
      'Target role code (blank = all non-staff players)';

  @override
  String get staffBroadcastTargetRoleHint => 'For example, PLAYER';

  @override
  String get colonyChatTooltip => 'Real-time chat';

  @override
  String get colonyInboxTooltip => 'Inbox & Direct Messages';

  @override
  String get colonyStaffModerationTooltip => 'Staff Moderation';

  @override
  String get colonyIamStaffTooltip => 'Users & Roles (IAM)';

  @override
  String get profileRoleLabel => 'Role';

  @override
  String get profileNicknameHistoryButton => 'Nickname history';

  @override
  String get profileMySanctionsButton => 'Account sanctions';

  @override
  String get profileStaffModerationButton => 'Staff moderation panel';

  @override
  String get profileSessionsButton => 'Active sessions';

  @override
  String get profileIamStaffButton => 'Users & Roles (IAM)';

  @override
  String get sessionsScreenTitle => 'Active Sessions';

  @override
  String get sessionsRevokeOthersButton => 'Sign out all other sessions';

  @override
  String get sessionsRevokeOthersTitle => 'Sign out other sessions?';

  @override
  String get sessionsRevokeOthersConfirm =>
      'All other active sessions on your account will be immediately terminated.';

  @override
  String sessionsRevokedOthersSnack(int count) {
    return '$count other session(s) terminated.';
  }

  @override
  String get sessionsRevokeSingleTitle => 'Terminate session?';

  @override
  String get sessionsRevokeCurrentConfirm =>
      'This is your current session. Terminating it will sign you out immediately.';

  @override
  String get sessionsRevokeOtherConfirm =>
      'This session will be immediately disconnected.';

  @override
  String get sessionsRevokeAction => 'Terminate';

  @override
  String get sessionsRevokedSingleSnack => 'Session terminated.';

  @override
  String get sessionsEmptyMessage => 'No active sessions found.';

  @override
  String get sessionsCurrentBadge => 'Current';

  @override
  String get sessionsCreatedLabel => 'Created';

  @override
  String get sessionsLastAccessLabel => 'Last active';

  @override
  String get sessionsExpiresLabel => 'Expires';

  @override
  String get iamScreenTitle => 'Users & Roles (IAM)';

  @override
  String get iamNoAccessMessage => 'You do not have IAM permissions.';

  @override
  String get iamUsersTabLabel => 'Users';

  @override
  String get iamRolesTabLabel => 'Roles';

  @override
  String get iamSearchUsersHint => 'Search by nickname or email...';

  @override
  String get iamSearchAction => 'Search';

  @override
  String get iamCreateAction => 'Create';

  @override
  String get iamEditAction => 'Edit';

  @override
  String get iamDeleteAction => 'Delete';

  @override
  String get iamCreateUserTitle => 'Create User';

  @override
  String get iamUserCreatedSnack => 'User created successfully.';

  @override
  String iamAssignRoleTitle(String nickname) {
    return 'Assign role to $nickname';
  }

  @override
  String get iamRoleAssignedSnack => 'Role updated.';

  @override
  String iamAdminRenameTitle(String nickname) {
    return 'Rename $nickname';
  }

  @override
  String get iamUserRenamedSnack => 'Nickname updated.';

  @override
  String iamResetPasswordTitle(String nickname) {
    return 'Reset password for $nickname';
  }

  @override
  String get iamNewPasswordLabel => 'New password';

  @override
  String get iamPasswordResetSnack =>
      'Password reset and active sessions revoked.';

  @override
  String iamUserSessionsTitle(String nickname) {
    return 'Sessions: $nickname';
  }

  @override
  String get iamRevokeAllUserSessionsAction => 'Revoke all sessions';

  @override
  String iamDeleteUserTitle(String nickname) {
    return 'Delete user $nickname?';
  }

  @override
  String get iamDeleteUserConfirm =>
      'This action permanently removes the user account and terminates all active sessions.';

  @override
  String get iamUserDeletedSnack => 'User deleted.';

  @override
  String get iamMenuAssignRole => 'Assign role';

  @override
  String get iamMenuRenameUser => 'Change nickname';

  @override
  String get iamMenuResetPassword => 'Reset password';

  @override
  String get iamMenuViewSessions => 'Active sessions';

  @override
  String get iamMenuDeleteUser => 'Delete account';

  @override
  String get iamCreateRoleTitle => 'New Role';

  @override
  String iamEditRoleTitle(String code) {
    return 'Edit Role ($code)';
  }

  @override
  String get iamRoleCodeLabel => 'Role code';

  @override
  String get iamRoleCodeInvalidError =>
      'Must be 3-50 chars, start with a letter, and use only letters, numbers, or _.';

  @override
  String get iamRoleNameLabel => 'Display name';

  @override
  String get iamRoleDescriptionLabel => 'Description (optional)';

  @override
  String get iamRolePriorityLabel => 'Priority';

  @override
  String get iamRolePermissionsSection => 'Granular permissions';

  @override
  String get iamRoleSavedSnack => 'Role saved.';

  @override
  String get iamSystemRoleBadge => 'System';

  @override
  String iamDeleteRoleTitle(String code) {
    return 'Delete role $code?';
  }

  @override
  String get iamDeleteRoleConfirm =>
      'Are you sure you want to delete this custom role?';

  @override
  String get iamRoleDeletedSnack => 'Role deleted.';

  @override
  String get emailInvalidError => 'Enter a valid email address.';

  @override
  String get passwordInvalidError =>
      'Use a password that meets the security requirements.';

  @override
  String staffReviewReportTitle(String nickname) {
    return 'Review report about $nickname';
  }

  @override
  String get staffReportNextStatusLabel => 'New status';

  @override
  String get staffResolutionNoteLabel => 'Resolution note';

  @override
  String get staffResultingSanctionIdLabel =>
      'Resulting sanction ID (optional)';

  @override
  String get staffReportReviewedSnack => 'Report updated.';

  @override
  String get staffIssueSanctionTitle => 'Issue moderation sanction';

  @override
  String get staffTargetNicknameLabel => 'Target player nickname';

  @override
  String get staffSanctionDurationMinutesLabel => 'Duration in minutes';

  @override
  String get staffInternalNoteLabel => 'Internal staff note (optional)';

  @override
  String get staffRelatedReportIdLabel => 'Related report ID (optional)';

  @override
  String get staffIssueSanctionAction => 'Issue sanction';

  @override
  String get staffSanctionIssuedSnack => 'Sanction applied.';

  @override
  String staffRevokeSanctionTitle(String nickname) {
    return 'Revoke sanction for $nickname';
  }

  @override
  String get staffRevokeAction => 'Revoke';

  @override
  String get staffSanctionRevokedSnack => 'Sanction revoked.';

  @override
  String staffBroadcastSentSnack(int count) {
    return 'Broadcast delivered to $count recipients.';
  }

  @override
  String get reportStatusOpen => 'Open';

  @override
  String get reportStatusUnderReview => 'Under review';

  @override
  String get reportStatusResolved => 'Resolved';

  @override
  String get reportStatusDismissed => 'Dismissed';

  @override
  String get staffReportsTab => 'Reports';

  @override
  String get staffSanctionsTab => 'Sanctions';

  @override
  String get staffBroadcastTab => 'Broadcast';

  @override
  String get staffNoPermissionsMessage =>
      'You do not have permission to view this panel.';

  @override
  String get staffFilterStatusLabel => 'Filter by status';

  @override
  String get staffFilterAll => 'All';

  @override
  String get staffNoReportsMessage => 'No reports found for this filter.';

  @override
  String get staffNoSanctionsMessage => 'No sanctions found for this filter.';

  @override
  String staffReportedByLine(String reporter, String target) {
    return 'Reported by $reporter • Target: $target';
  }

  @override
  String get staffReviewReportAction => 'Review';

  @override
  String get dmSubjectLabel => 'Subject';

  @override
  String get dmBodyLabel => 'Message';

  @override
  String get staffBroadcastSendAction => 'Send broadcast';

  @override
  String get defaultRoleOption => 'PLAYER (Default)';

  @override
  String get okButton => 'OK';

  @override
  String nicknameHistoryChangedAtLabel(String date) {
    return 'Changed on: $date';
  }

  @override
  String get iamNicknameAlreadyInUseError => 'This nickname is already in use.';

  @override
  String get iamNicknameInQuarantineError =>
      'This nickname is temporarily reserved and cannot be used yet.';

  @override
  String get iamNicknameCooldownError =>
      'This nickname cannot be changed yet. Please wait before trying again.';

  @override
  String get iamNicknameValidationError =>
      'The nickname is invalid. Check the required format and try again.';

  @override
  String get iamRenameFeatureDisabledError =>
      'Nickname changes by staff are disabled on this server.';

  @override
  String get iamRenamePermissionDeniedError =>
      'You do not have permission to change this nickname.';

  @override
  String get iamRenameUserNotFoundError =>
      'This user could not be found. Refresh the list and try again.';

  @override
  String get iamRenameFailedError =>
      'Could not change the nickname. Please try again.';

  @override
  String get nicknameInQuarantineError =>
      'This nickname is temporarily reserved and cannot be used yet.';

  @override
  String get nicknameCooldownGenericError =>
      'You can change your nickname after the 7-day waiting period.';

  @override
  String nicknameChangeCooldownRemaining(String remaining) {
    return 'You can change your nickname again in $remaining.';
  }

  @override
  String nicknameCooldownDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String nicknameCooldownHours(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String nicknameCooldownMinutes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String get nicknameChangeFailedError =>
      'Could not change your nickname. Please try again.';

  @override
  String get forgotPasswordButton => 'Forgot password?';

  @override
  String get passwordRecoveryTitle => 'Recover password';

  @override
  String get passwordRecoveryNeutralMessage =>
      'If an account with that email is registered and verified, a recovery code has been sent. Enter it below.';

  @override
  String get sendRecoveryCodeButton => 'Send recovery code';

  @override
  String get securityCodeLabel => 'Security code';

  @override
  String get newPasswordLabel => 'New password';

  @override
  String get passwordResetCompleteTitle => 'Password updated';

  @override
  String get passwordResetCompleteMessage =>
      'Your password was reset. You can now sign in with the new password.';

  @override
  String get resetPasswordButton => 'Reset password';

  @override
  String get accountSecurityTitle => 'Account and security';

  @override
  String get emailAccountSectionTitle => 'Email address';

  @override
  String get emailVerifiedStatus => 'Verified email';

  @override
  String get emailNotVerifiedStatus => 'Email not verified';

  @override
  String get newEmailHint => 'Enter an email address';

  @override
  String get currentPasswordLabel => 'Current password';

  @override
  String get requestEmailChangeButton => 'Request email change';

  @override
  String get linkEmailButton => 'Add or change email';

  @override
  String get resendCodeButton => 'Resend code';

  @override
  String get confirmEmailButton => 'Confirm email';

  @override
  String get securityCodeRequiredError => 'Enter the security code.';

  @override
  String verificationCodeSentTo(String email) {
    return 'A verification code was sent to $email.';
  }

  @override
  String get verificationCodeSentMessage =>
      'A verification code was sent. Check your email.';

  @override
  String get emailVerifiedMessage => 'Email address verified.';

  @override
  String get emailUnlinkedMessage => 'Email address removed from your account.';

  @override
  String get unlinkEmailButton => 'Remove email address';

  @override
  String get resendCooldownError =>
      'Please wait before requesting another code.';

  @override
  String get noPendingEmailVerificationError =>
      'There is no pending email verification.';

  @override
  String get noEmailLinkedError =>
      'There is no email address linked to this account.';

  @override
  String get verifiedEmailRequiredError =>
      'A verified email address is required for this action.';

  @override
  String get passwordVerificationCodeRequiredError =>
      'Enter the code sent to your verified email to change your password.';

  @override
  String get passwordUnchangedError =>
      'Choose a password different from your current password.';

  @override
  String get invalidSecurityCodeError => 'That security code is invalid.';

  @override
  String get securityCodeExpiredError =>
      'That security code has expired. Request a new one.';

  @override
  String get securityCodeAttemptsExceededError =>
      'Too many failed attempts. Request a new code.';

  @override
  String get mailDeliveryDisabledError =>
      'Email delivery is disabled on this server.';

  @override
  String get securityRequestFailedError =>
      'Could not complete the request. Please try again.';

  @override
  String get passwordChangeWithoutEmailCodeMessage =>
      'Email delivery is unavailable, so you can change your password with your current password.';

  @override
  String get changePasswordTitle => 'Change password';

  @override
  String get sendPasswordCodeButton => 'Send confirmation code';

  @override
  String get changePasswordButton => 'Update password';

  @override
  String get accountLanguageTitle => 'Email and account language';

  @override
  String get accountLanguageSubtitle =>
      'Choose the language used for account emails and security pages.';

  @override
  String get languageEnglish => 'English';

  @override
  String get languagePortuguese => 'Português (Brasil)';

  @override
  String get accountLanguageUpdatedMessage => 'Account language updated.';

  @override
  String get unlinkEmailConfirmTitle => 'Remove linked email?';

  @override
  String get unlinkEmailConfirmMessage =>
      'Removing this email disables email based account recovery until a verified address is linked again.';

  @override
  String get profileChangeEmailButton => 'Change email';

  @override
  String get profileChangePasswordButton => 'Change password';

  @override
  String get emailVerificationWarningMessage =>
      'Your email is not verified. Verify it to protect your account and use email recovery.';

  @override
  String get sendVerificationEmailButton => 'Send verification email';

  @override
  String get updateAvailableTitle => 'Update available';

  @override
  String updateAvailableBody(String remoteVersion, String currentVersion) {
    return 'Version $remoteVersion is available (current: $currentVersion).';
  }

  @override
  String get updateIgnoreButton => 'Later';

  @override
  String get updateDownloadButton => 'Download';
}
