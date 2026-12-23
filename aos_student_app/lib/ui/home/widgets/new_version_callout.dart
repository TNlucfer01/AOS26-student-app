// AOS26: "A new version is ready" on Home (#15), with a button to the download
// page. Shows nothing on the newest version.

import 'package:material_ui/material_ui.dart';

import '../../core/command_api_error.dart';
import '../../core/themes/app_theme.dart';
import '../../core/ui/callout.dart';
import '../view_models/home_viewmodel.dart';

class NewVersionCallout extends StatelessWidget {
  const NewVersionCallout({super.key, required this.viewModel});

  final HomeViewModel viewModel;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: viewModel.download,
    builder: (context, _) {
      if (!viewModel.newVersionReady) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.fromLTRB(AppSizes.space4, AppSizes.space4, AppSizes.space4, 0),
        child: Callout(
          tone: CalloutTone.info,
          icon: Icons.system_update,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                liveRegion: true,
                child: const Text('A new version is ready', style: AppText.label),
              ),
              const SizedBox(height: AppSizes.space3),
              OutlinedButton(
                key: const Key('download-new-version'),
                style: OutlinedButton.styleFrom(backgroundColor: AppColors.bgSurface),
                onPressed: viewModel.download.execute,
                child: const Text('Download'),
              ),
              if (viewModel.download.errorMessage case final error?) ...[
                const SizedBox(height: AppSizes.space2),
                Semantics(liveRegion: true, child: Text(error, style: AppText.error)),
              ],
            ],
          ),
        ),
      );
    },
  );
}
