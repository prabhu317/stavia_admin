import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stavia_admin/issues/riverpod/issue_provider.dart';
import 'package:stavia_admin/models/issue.dart';

final issueProvider = StateNotifierProvider<IssueProvider, IssueState>((ref) {
  return IssueProvider();
});

class IssueState {
  const IssueState({
    required this.successMessage,
    required this.errorMessage,
    this.issues = const [],
    this.counts = const IssueCounts(),
    this.status = '',
    this.currentPage = 1,
    this.hasMore = false,
  });

  final String successMessage;
  final String errorMessage;
  final List<Issue> issues;
  final IssueCounts counts;
  final String status;
  final int currentPage;
  final bool hasMore;
}

class IssueInitial extends IssueState {
  const IssueInitial() : super(successMessage: '', errorMessage: '');
}

class IssueStateLoading extends IssueState {
  const IssueStateLoading({
    required super.successMessage,
    required super.errorMessage,
    super.issues,
    super.counts,
    super.status,
    super.currentPage,
    super.hasMore,
  });
}

class IssueAvailable extends IssueState {
  const IssueAvailable({
    required super.successMessage,
    required super.errorMessage,
    super.issues,
    super.counts,
    super.status,
    super.currentPage,
    super.hasMore,
  });
}

class IssueNotAvailable extends IssueState {
  const IssueNotAvailable({
    required super.successMessage,
    required super.errorMessage,
    super.issues,
    super.counts,
    super.status,
    super.currentPage,
    super.hasMore,
  });
}
