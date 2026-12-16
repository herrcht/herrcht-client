import '../l10n/app_localizations.dart';

class DirectoryLocalizationHelper {
  static String regionLabel(AppLocalizations l10n, String regionCode) {
    switch (regionCode.trim().toUpperCase()) {
      case 'NA':
        return l10n.regionNameNA;
      case 'SA':
        return l10n.regionNameSA;
      case 'EU':
        return l10n.regionNameEU;
      case 'AS':
        return l10n.regionNameAS;
      case 'OC':
        return l10n.regionNameOC;
      case 'AF':
        return l10n.regionNameAF;
      case 'ME':
        return l10n.regionNameME;
      case 'GLOBAL':
        return l10n.regionNameGLOBAL;
      default:
        return regionCode.toUpperCase();
    }
  }

  static String tagLabel(AppLocalizations l10n, String rawTag) {
    switch (rawTag.trim().toLowerCase()) {
      case 'official':
        return l10n.tagOfficial;
      case 'standard':
        return l10n.tagStandard;
      case 'community':
        return l10n.tagCommunity;
      default:
        return rawTag;
    }
  }
}