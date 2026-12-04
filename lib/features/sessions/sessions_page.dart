import 'package:material_ui/material_ui.dart';

import '../../core/api/api_error_message.dart';
import '../../core/app_routes.dart';
import 'study_session.dart';
import '../../core/widgets/empty_view.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/loading_view.dart';
import '../settings/settings_controller.dart';
import 'session_card.dart';
import 'session_controller.dart';
import 'session_form_page.dart';

class SessionsPage extends StatelessWidget {
  const SessionsPage({
    required this.controller,
    required this.settings,
    super.key,
  });
  final SessionController controller;
  final SettingsController settings;

  Future<void> _delete(BuildContext context, StudySession session) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete session?'),
        content: Text('Remove “${session.title}” from your plan?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final deleted = await controller.delete(session.id);
    final error = controller.apiError;
    if (!deleted && context.mounted && error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(apiErrorMessage(error))));
    }
  }

  Future<void> _openForm(BuildContext context, {StudySession? session}) async {
    final saved = await Navigator.of(context).push<StudySession>(
      MaterialPageRoute(
        settings: const RouteSettings(name: AppRoutes.sessionForm),
        builder: (_) =>
            SessionFormPage(controller: controller, existing: session),
      ),
    );
    if (!context.mounted || saved == null) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Saved “${saved.title}”.')));
  }

  List<StudySession> _filteredSessions() {
    final filter = settings.defaultFilter;
    if (filter == 'Upcoming') {
      return controller.sessions.where((item) => item.isUpcoming).toList();
    }
    if (filter == 'Past') {
      return controller.sessions.where((item) => !item.isUpcoming).toList();
    }
    return controller.sessions;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: _buildAppBar(),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => _openForm(context),
      icon: const Icon(Icons.add),
      label: const Text('New session'),
    ),
    body: ListenableBuilder(
      listenable: settings,
      builder: (context, _) => ListenableBuilder(
        listenable: controller,
        builder: (context, _) => _buildState(context),
      ),
    ),
  );

  AppBar _buildAppBar() => AppBar(
    title: const Text('My study plan'),
    actions: [
      Padding(
        padding: const EdgeInsets.only(right: 12),
        child: DropdownButton<String>(
          value: settings.defaultFilter,
          underline: const SizedBox.shrink(),
          items: const ['All', 'Upcoming', 'Past']
              .map(
                (value) => DropdownMenuItem(value: value, child: Text(value)),
              )
              .toList(),
          onChanged: (value) {
            if (value != null) settings.setDefaultFilter(value);
          },
        ),
      ),
    ],
  );

  Widget _buildState(BuildContext context) {
    if (controller.isLoading) return const LoadingView();
    final apiError = controller.apiError;
    if (apiError != null) {
      return ErrorView(
        message: apiErrorMessage(apiError),
        onRetry: controller.load,
      );
    }
    final sessions = _filteredSessions();
    if (sessions.isEmpty) return _buildEmptyState(context);
    return RefreshIndicator(
      onRefresh: controller.load,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return constraints.maxWidth >= 600
              ? _buildGrid(context, sessions)
              : _buildList(context, sessions);
        },
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final hasItems = controller.sessions.isNotEmpty;
    return EmptyView(
      message: hasItems
          ? 'No sessions match this filter.'
          : 'Your plan is empty. Add a study session to get started.',
      actionLabel: hasItems ? 'Show all sessions' : 'Add session',
      onAction: hasItems
          ? () => settings.setDefaultFilter('All')
          : () => _openForm(context),
    );
  }

  Widget _buildGrid(BuildContext context, List<StudySession> sessions) =>
      GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 420,
          mainAxisExtent: 170,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
        ),
        itemCount: sessions.length,
        itemBuilder: (context, index) => _buildCard(context, sessions[index]),
      );

  Widget _buildList(BuildContext context, List<StudySession> sessions) =>
      ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: sessions.length,
        itemBuilder: (context, index) => _buildCard(context, sessions[index]),
      );

  Widget _buildCard(BuildContext context, StudySession session) => SessionCard(
    session: session,
    isDeleting: controller.isDeleting(session.id),
    onDelete: () => _delete(context, session),
    onEdit: () => _openForm(context, session: session),
  );
}
