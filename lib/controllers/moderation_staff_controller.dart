import 'package:flutter/foundation.dart';

import '../models/api_problem.dart';
import '../models/messaging_models.dart';
import '../models/moderation_models.dart';
import '../models/user_profile.dart';
import '../services/herrcht_api_client.dart';

/// Controller da tela de moderação (denúncias, sanções e broadcast).
///
/// Mantém os filtros, o carregamento das listas e as chamadas de API; a view
/// cuida dos formulários, diálogos e mensagens localizadas.
class ModerationStaffController extends ChangeNotifier {
  final HerrchtApiClient apiClient;
  final String baseUrl;
  final String authToken;
  final UserProfile currentUser;

  ModerationStaffController({
    required this.apiClient,
    required this.baseUrl,
    required this.authToken,
    required this.currentUser,
  });

  List<ModerationReport> _reports = const [];
  ReportStatus? _reportStatusFilter = ReportStatus.open;
  bool _loadingReports = false;
  String? _reportsError;

  List<ModerationSanction> _sanctions = const [];
  SanctionStatus? _sanctionStatusFilter = SanctionStatus.active;
  bool _loadingSanctions = false;
  String? _sanctionsError;

  bool _sendingBroadcast = false;
  bool _disposed = false;

  List<ModerationReport> get reports => _reports;
  ReportStatus? get reportStatusFilter => _reportStatusFilter;
  bool get loadingReports => _loadingReports;
  String? get reportsError => _reportsError;

  List<ModerationSanction> get sanctions => _sanctions;
  SanctionStatus? get sanctionStatusFilter => _sanctionStatusFilter;
  bool get loadingSanctions => _loadingSanctions;
  String? get sanctionsError => _sanctionsError;

  bool get sendingBroadcast => _sendingBroadcast;

  bool get hasReportsTab => currentUser.canManageReports;
  bool get hasSanctionsTab => currentUser.canIssueSanctions;
  bool get hasBroadcastTab => currentUser.canSendSystemBroadcast;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> loadReports() async {
    if (!hasReportsTab) return;
    _loadingReports = true;
    _reportsError = null;
    _notify();
    try {
      final items = await apiClient.fetchModerationReports(
        baseUrl: baseUrl,
        authToken: authToken,
        status: _reportStatusFilter,
      );
      _reports = items;
      _loadingReports = false;
      _notify();
    } on ApiProblem catch (e) {
      _reportsError = e.displayMessage;
      _loadingReports = false;
      _notify();
    } catch (e) {
      _reportsError = e.toString();
      _loadingReports = false;
      _notify();
    }
  }

  Future<void> changeReportStatusFilter(ReportStatus? status) {
    _reportStatusFilter = status;
    return loadReports();
  }

  Future<void> loadSanctions() async {
    if (!hasSanctionsTab) return;
    _loadingSanctions = true;
    _sanctionsError = null;
    _notify();
    try {
      final items = await apiClient.fetchModerationSanctions(
        baseUrl: baseUrl,
        authToken: authToken,
        status: _sanctionStatusFilter,
      );
      _sanctions = items;
      _loadingSanctions = false;
      _notify();
    } on ApiProblem catch (e) {
      _sanctionsError = e.displayMessage;
      _loadingSanctions = false;
      _notify();
    } catch (e) {
      _sanctionsError = e.toString();
      _loadingSanctions = false;
      _notify();
    }
  }

  Future<void> changeSanctionStatusFilter(SanctionStatus? status) {
    _sanctionStatusFilter = status;
    return loadSanctions();
  }

  Future<void> reviewReport({
    required String reportId,
    required ReportStatus status,
    required String resolutionNote,
    required String resultingSanctionId,
  }) {
    return apiClient.reviewModerationReport(
      baseUrl: baseUrl,
      authToken: authToken,
      reportId: reportId,
      status: status,
      resolutionNote: resolutionNote,
      resultingSanctionId: resultingSanctionId,
    );
  }

  Future<void> issueSanction({
    required String targetNickname,
    required SanctionType type,
    required int? durationMinutes,
    required String reason,
    required String internalNote,
    required String reportId,
  }) {
    return apiClient.issueModerationSanction(
      baseUrl: baseUrl,
      authToken: authToken,
      targetNickname: targetNickname,
      type: type,
      durationMinutes: durationMinutes,
      reason: reason,
      internalNote: internalNote,
      reportId: reportId,
    );
  }

  Future<void> revokeSanction({
    required String sanctionId,
    required String reason,
  }) {
    return apiClient.revokeModerationSanction(
      baseUrl: baseUrl,
      authToken: authToken,
      sanctionId: sanctionId,
      reason: reason,
    );
  }

  Future<SystemBroadcastResult> sendBroadcast({
    required String targetRoleCode,
    required String subject,
    required String body,
  }) async {
    _sendingBroadcast = true;
    _notify();
    try {
      return await apiClient.sendSystemBroadcast(
        baseUrl: baseUrl,
        authToken: authToken,
        targetRoleCode: targetRoleCode,
        subject: subject,
        body: body,
      );
    } finally {
      _sendingBroadcast = false;
      _notify();
    }
  }

  Future<List<UserProfile>> searchUsers(String query) async {
    if (!currentUser.canViewUsers) return const [];
    final trimmed = query.trim();
    if (trimmed.isEmpty) return const [];
    final result = await apiClient.fetchIamUsers(
      baseUrl: baseUrl,
      authToken: authToken,
      query: trimmed,
      page: 0,
      size: 10,
    );
    return result.content;
  }
}
