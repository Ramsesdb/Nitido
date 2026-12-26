import 'package:flutter/material.dart';
import 'package:nitido/app/accounts/statement_import/screens/capture.page.dart';
import 'package:nitido/app/accounts/statement_import/screens/confirm.page.dart';
import 'package:nitido/app/accounts/statement_import/screens/processing.page.dart';
import 'package:nitido/app/accounts/statement_import/screens/review.page.dart';
import 'package:nitido/app/accounts/statement_import/screens/success.page.dart';
import 'package:nitido/core/database/services/account/account_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/services/statement_import/image_pivot.dart';
import 'package:nitido/core/services/statement_import/matching_engine.dart';
import 'package:nitido/core/services/statement_import/models/extracted_row.dart';
import 'package:nitido/core/services/statement_import/models/matching_result.dart';

class StatementImportFlow extends StatefulWidget {
  const StatementImportFlow({super.key, required this.account});

  final Account account;

  @override
  State<StatementImportFlow> createState() => StatementImportFlowState();

  static StatementImportFlowState of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<_StatementImportFlowScope>();
    assert(scope != null, 'StatementImportFlow.of called outside of the flow');
    return scope!.state;
  }
}

class StatementImportFlowState extends State<StatementImportFlow> {
  final _controller = PageController();

  List<ImagePivot> images = const [];
  List<int> failedImageIndices = const [];
  List<ExtractedRow>? extractedRows;
  List<MatchingResult>? matchingResults;
  List<MatchingResult>? approvedResults;
  Set<String> activeModes = <String>{};

  /// Rows that will not be imported, even if they are visible
  Set<String> deselectedRowIds = <String>{};

  /// Rows removed because another image has them too, or because the AI seems
  /// to have returned them twice
  int repeatedRows = 0;

  /// Whether some movements of the images could not be read
  bool isIncomplete = false;

  String? batchId;
  int? committedCount;

  int _currentIndex = 0;
  Account? _refreshedAccount;

  Account get account => _refreshedAccount ?? widget.account;

  /// Backwards-compatible getter for callers still on the single-image API.
  /// Phase 3 will retire this once `confirm.page.dart` no longer references it.
  String? get imageBase64 => images.isEmpty ? null : images.first.base64;

  /// Backwards-compatible getter for callers still on the single-image API.
  DateTime? get pivotDate => images.isEmpty ? null : images.first.resolvedPivot;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void goToProcessing({required List<ImagePivot> images}) {
    setState(() {
      this.images = List<ImagePivot>.unmodifiable(images);
      _clearResults();
      batchId = null;
      committedCount = null;
    });
    _goTo(1);
  }

  void backToCapture() {
    setState(() {
      images = const [];
      _clearResults();
    });
    _goTo(0);
  }

  void _clearResults() {
    failedImageIndices = const [];
    extractedRows = null;
    matchingResults = null;
    approvedResults = null;
    activeModes = <String>{};
    deselectedRowIds = <String>{};
    repeatedRows = 0;
    isIncomplete = false;
  }

  void onRowsExtracted(
    List<ExtractedRow> rows, {
    int repeatedRows = 0,
    bool isIncomplete = false,
  }) {
    setState(() {
      extractedRows = rows;
      this.repeatedRows = repeatedRows;
      this.isIncomplete = isIncomplete;
    });
  }

  void onFailedImageIndices(List<int> indices) {
    setState(() => failedImageIndices = List<int>.unmodifiable(indices));
  }

  void onMatchingComplete(List<MatchingResult> results) {
    setState(() {
      matchingResults = results;
      activeModes = <String>{};
      // The user has to decide about them: the first ones would be duplicated,
      // and the others would be saved with a wrong date
      deselectedRowIds = {
        for (final r in results)
          if (r.existsInApp || r.row.isDateUnknown) r.row.id,
      };
    });
  }

  /// Changes the date of a row, and looks for its transaction again
  Future<void> updateRowDate(String rowId, DateTime date) async {
    final previous = matchingResults ?? const <MatchingResult>[];
    final results = await MatchingEngine().matchRows(
      accountId: account.id,
      rows: [
        for (final r in previous)
          r.row.id == rowId
              ? r.row.copyWith(date: date, isDateUnknown: false)
              : r.row,
      ],
      trackedSince: account.trackedSince,
    );
    if (!mounted) return;

    final existing = {
      for (final r in previous)
        if (r.existsInApp) r.row.id,
    };

    setState(() {
      matchingResults = results;
      for (final r in results) {
        final id = r.row.id;
        if (id != rowId && r.existsInApp == existing.contains(id)) continue;

        r.existsInApp || r.row.isDateUnknown
            ? deselectedRowIds.add(id)
            : deselectedRowIds.remove(id);
      }
    });
  }

  void goToReview() {
    _goTo(2);
  }

  void backToReview() {
    _goTo(2);
  }

  void goToConfirm({
    required List<MatchingResult> approved,
    required Set<String> modes,
  }) {
    setState(() {
      approvedResults = approved;
      activeModes = Set<String>.from(modes);
    });
    _goTo(3);
  }

  void goToSuccess({required String batchId, required int count}) {
    setState(() {
      this.batchId = batchId;
      committedCount = count;
    });
    _goTo(4);
  }

  /// Refresca la cuenta desde el servicio (por ejemplo tras editar
  /// trackedSince desde el flow).
  Future<void> refreshAccount() async {
    final updated = await AccountService.instance
        .getAccountById(widget.account.id)
        .first;
    if (!mounted) return;
    if (updated != null) {
      final trackedSince = updated.trackedSince;
      setState(() {
        _refreshedAccount = updated;
        matchingResults = matchingResults
            ?.map(
              (r) => r.copyWith(
                isPreFresh:
                    trackedSince != null && r.row.date.isBefore(trackedSince),
              ),
            )
            .toList();
      });
    }
  }

  void _goTo(int index) {
    if (!mounted) return;
    _currentIndex = index;
    _controller.animateToPage(
      index,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  Future<bool> _onWillPop() async {
    if (_currentIndex == 4) {
      return true;
    }
    if (_currentIndex == 3) {
      backToReview();
      return false;
    }
    if (_currentIndex == 2 || _currentIndex == 1) {
      backToCapture();
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return _StatementImportFlowScope(
      state: this,
      child: PopScope(
        canPop: _currentIndex == 0 || _currentIndex == 4,
        onPopInvokedWithResult: (didPop, _) async {
          if (didPop) return;
          await _onWillPop();
        },
        child: Scaffold(
          body: PageView(
            controller: _controller,
            physics: const NeverScrollableScrollPhysics(),
            children: const [
              CapturePage(),
              ProcessingPage(),
              ReviewPage(),
              ConfirmPage(),
              SuccessPage(),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatementImportFlowScope extends InheritedWidget {
  const _StatementImportFlowScope({required this.state, required super.child});

  final StatementImportFlowState state;

  @override
  bool updateShouldNotify(_StatementImportFlowScope oldWidget) =>
      state != oldWidget.state;
}
