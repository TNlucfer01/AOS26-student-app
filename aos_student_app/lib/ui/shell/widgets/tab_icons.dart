// AOS26: the bell and the Profile icon at the top of every tab (SD-1).

import 'package:material_ui/material_ui.dart';

import '../../../routing/routes.dart';
import '../../core/themes/app_theme.dart';
import '../view_models/bell_viewmodel.dart';

class TabIcons extends StatelessWidget {
  const TabIcons({super.key, required this.viewModel});

  final BellViewModel viewModel;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) {
          final count = viewModel.newCount;
          return IconButton(
            key: const Key('messages'),
            tooltip: count == 0 ? 'Messages' : 'Messages, $count new',
            color: AppColors.textOnBrand,
            // The bell doesn't grow with the letters, so its count hardly does.
            icon: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.2,
              child: Badge.count(
                count: count,
                isLabelVisible: count > 0,
                backgroundColor: AppColors.bgAccent,
                textColor: AppColors.textOnAccent,
                textStyle: AppText.caption,
                child: const Icon(Icons.notifications_none),
              ),
            ),
            onPressed: () => Navigator.pushNamed(context, Routes.messages),
          );
        },
      ),
      IconButton(
        key: const Key('profile'),
        tooltip: 'Profile',
        color: AppColors.textOnBrand,
        icon: const Icon(Icons.person_outline),
        onPressed: () => Navigator.pushNamed(context, Routes.profile),
      ),
    ],
  );
}
