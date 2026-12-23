// AOS26: Profile (U-1), opened from Home: the child's details to read, a way
// to reach the academy, and Log out with "Log out?" over the page (U-2).

import 'package:material_ui/material_ui.dart';

import '../../../domain/models/student.dart';
import '../../../utils/phone.dart';
import '../../../utils/text.dart';
import '../../core/command_api_error.dart';
import '../../core/themes/app_theme.dart';
import '../../core/ui/app_card.dart';
import '../../core/ui/bottom_panel.dart';
import '../../core/ui/page_with_button.dart';
import '../view_models/profile_viewmodel.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.viewModel});

  final ProfileViewModel viewModel;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([viewModel, viewModel.call, viewModel.whatsapp, viewModel.logout]),
    builder: (context, _) => PopScope(
      canPop: !viewModel.askingToLogOut,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) viewModel.askToLogOut(false);
      },
      child: Stack(
        children: [
          PageWithButton(
            title: 'Profile',
            button: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Another child? Log out, then log in with their roll number.',
                  style: AppText.secondary,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSizes.space3),
                OutlinedButton(
                  key: const Key('logout'),
                  style: AppTheme.dangerButton,
                  onPressed: () => viewModel.askToLogOut(true),
                  child: const Text('Log out'),
                ),
              ],
            ),
            children: [
              _Child(viewModel.student),
              const SizedBox(height: AppSizes.space4),
              _Academy(viewModel),
            ],
          ),
          if (viewModel.askingToLogOut) _LogOutPanel(viewModel),
        ],
      ),
    ),
  );
}

class _Child extends StatelessWidget {
  const _Child(this.student);

  final Student student;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(AppSizes.space6),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(
          child: CircleAvatar(
            radius: 36,
            backgroundColor: AppColors.bgBrandMuted,
            child: Text(
              initialsOf(student.name),
              style: AppText.title.copyWith(color: AppColors.textBrandStrong),
              textScaler: TextScaler.noScaling, // the circle doesn't grow
            ),
          ),
        ),
        const SizedBox(height: AppSizes.space3),
        Text(student.name, style: AppText.title, textAlign: TextAlign.center),
        const SizedBox(height: AppSizes.space1),
        Text(
          '${student.rollNumber} · ${student.levelName}',
          style: AppText.body.copyWith(color: AppColors.textSecondary),
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
}

class _Academy extends StatelessWidget {
  const _Academy(this.viewModel);

  final ProfileViewModel viewModel;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(viewModel.student.academyName, style: AppText.heading),
        const SizedBox(height: AppSizes.space1),
        Text(formatPhone(viewModel.student.academyPhone), style: AppText.secondary),
        const SizedBox(height: AppSizes.space3),
        Row(
          children: [
            Expanded(
              child: FilledButton(
                key: const Key('call'),
                style: AppTheme.softButton,
                onPressed: viewModel.call.execute,
                child: const FittedBox(child: Text('Call')),
              ),
            ),
            const SizedBox(width: AppSizes.space2),
            Expanded(
              child: FilledButton(
                key: const Key('whatsapp'),
                style: AppTheme.softButton,
                onPressed: viewModel.whatsapp.execute,
                child: const FittedBox(child: Text('WhatsApp')),
              ),
            ),
          ],
        ),
        if (viewModel.linkError case final error?) ...[
          const SizedBox(height: AppSizes.space3),
          Semantics(liveRegion: true, child: Text(error, style: AppText.error)),
        ],
        const SizedBox(height: AppSizes.space3),
        const Text(
          'Something wrong in your details? Ask your academy to change it.',
          style: AppText.secondary,
        ),
      ],
    ),
  );
}

class _LogOutPanel extends StatelessWidget {
  const _LogOutPanel(this.viewModel);

  final ProfileViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final logout = viewModel.logout;
    void stay() => viewModel.askToLogOut(false);
    return BottomPanel(
      onClose: stay,
      title: Semantics(liveRegion: true, child: const Text('Log out?', style: AppText.title)),
      body: [
        Text(
          "You'll need the roll number and password to log in again.",
          style: AppText.body.copyWith(color: AppColors.textSecondary),
        ),
        if (logout.errorMessage case final error?) ...[
          const SizedBox(height: AppSizes.space2),
          Semantics(liveRegion: true, child: Text(error, style: AppText.error)),
        ],
      ],
      buttons: [
        OutlinedButton(
          key: const Key('logout-yes'),
          style: AppTheme.dangerButton,
          onPressed: logout.running ? null : logout.execute,
          child: const Text('Log out'),
        ),
        OutlinedButton(
          key: const Key('stay-logged-in'),
          onPressed: stay,
          child: const Text('Stay logged in'),
        ),
      ],
    );
  }
}
