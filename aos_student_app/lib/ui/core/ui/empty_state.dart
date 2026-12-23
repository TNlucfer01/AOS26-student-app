// AOS26: an icon in a circle, a short title and one sentence, for a page with
// nothing on it yet or one that didn't load. With [onRetry] it has Try again.

import 'package:material_ui/material_ui.dart';

import '../themes/app_theme.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.onRetry,
  });

  final IconData icon;
  final String title;
  final String body;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 72, horizontal: AppSizes.space6),
    child: Column(
      children: [
        ExcludeSemantics(
          child: Container(
            width: 88,
            height: 88,
            decoration: const BoxDecoration(color: AppColors.bgBrandMuted, shape: BoxShape.circle),
            child: Icon(icon, size: 40, color: AppColors.textBrand),
          ),
        ),
        const SizedBox(height: AppSizes.space5),
        Text(title, style: AppText.title, textAlign: TextAlign.center),
        const SizedBox(height: AppSizes.space3),
        Text(
          body,
          style: AppText.body.copyWith(color: AppColors.textSecondary),
          textAlign: TextAlign.center,
        ),
        if (onRetry != null) ...[
          const SizedBox(height: AppSizes.space6),
          SizedBox(
            width: 200,
            child: FilledButton(
              key: const Key('load-retry'),
              onPressed: onRetry,
              child: const Text('Try again'),
            ),
          ),
        ],
      ],
    ),
  );
}
