// AOS26: Home, with the blue header from H-1: the academy, the student's name
// and their Level.

import 'package:material_ui/material_ui.dart';

import '../../core/command_api_error.dart';
import '../../core/themes/app_theme.dart';
import '../view_models/home_viewmodel.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.viewModel});

  final HomeViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final student = viewModel.student;
    return Scaffold(
      // No bar of its own: this only colours the phone's status bar.
      appBar: AppBar(toolbarHeight: 0),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            color: AppColors.bgBrand,
            padding: const EdgeInsets.all(AppSizes.space4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  student.academyName,
                  style: AppText.secondary.copyWith(color: AppColors.textOnBrand),
                ),
                const SizedBox(height: AppSizes.space1),
                Text(
                  'Hi, ${student.name}',
                  style: AppText.title.copyWith(color: AppColors.textOnBrand),
                ),
                const SizedBox(height: AppSizes.space4),
                Text(
                  student.levelName,
                  style: AppText.heading.copyWith(color: AppColors.textOnBrand),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSizes.space4),
            child: ListenableBuilder(
              listenable: viewModel.logout,
              builder: (context, _) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  OutlinedButton(
                    key: const Key('logout'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textDanger,
                      backgroundColor: AppColors.bgSurface,
                    ),
                    onPressed: viewModel.logout.running ? null : viewModel.logout.execute,
                    child: const Text('Log out'),
                  ),
                  if (viewModel.logout.errorMessage case final message?) ...[
                    const SizedBox(height: AppSizes.space2),
                    Text(message, style: AppText.error),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
