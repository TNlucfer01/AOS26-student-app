// AOS26: a login is saved but the server can't be reached. The login is kept;
// Try again asks the server once more.

import 'package:material_ui/material_ui.dart';

import '../../../domain/models/app_error.dart';
import '../../core/themes/app_theme.dart';
import '../../core/ui/error_message.dart';
import '../view_models/offline_viewmodel.dart';

class OfflineScreen extends StatelessWidget {
  const OfflineScreen({super.key, required this.viewModel});

  final OfflineViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.space6),
          child: Center(
            child: ErrorMessage(
              message: offlineErrorMessage,
              retryKey: const Key('offline-retry'),
              onRetry: viewModel.retry.execute,
            ),
          ),
        ),
      ),
    );
  }
}
