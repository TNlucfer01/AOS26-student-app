// AOS26: the messages, newest first, new ones marked (M-1), or none yet (M-3).

import 'package:material_ui/material_ui.dart';

import '../../../domain/models/message.dart';
import '../../../routing/routes.dart';
import '../../../utils/dates.dart';
import '../../core/command_api_error.dart';
import '../../core/themes/app_theme.dart';
import '../../core/ui/callout.dart';
import '../../core/ui/empty_state.dart';
import '../../core/ui/load_view.dart';
import '../view_models/messages_viewmodel.dart';
import 'message_pill.dart';

class MessagesScreen extends StatelessWidget {
  const MessagesScreen({super.key, required this.viewModel});

  final MessagesViewModel viewModel;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([viewModel, viewModel.load]),
    builder: (context, _) => Scaffold(
      appBar: AppBar(title: const Text('Messages')),
      body: switch (viewModel.messages) {
        final messages? => RefreshIndicator(
          onRefresh: viewModel.load.execute,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              if (viewModel.load.failed) _NotNewest(offline: viewModel.load.offline),
              if (messages.isEmpty)
                const EmptyState(
                  icon: Icons.mail_outline,
                  title: 'No messages yet',
                  body: 'News about tests, competitions and levels comes here.',
                ),
              for (final message in messages) _MessageRow(message, isNew: viewModel.isNew(message)),
            ],
          ),
        ),
        null => LoadPage(load: viewModel.load),
      },
    ),
  );
}

/// Pulling down didn't work: the messages under it may not be all.
class _NotNewest extends StatelessWidget {
  const _NotNewest({required this.offline});

  final bool offline;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppSizes.space4),
    child: Semantics(
      liveRegion: true,
      child: Callout(
        icon: offline ? Icons.wifi_off_outlined : Icons.warning_amber_rounded,
        child: Text(
          "${offline ? "You're offline." : "That didn't load."} There may be newer messages. "
          'Pull down to try again.',
        ),
      ),
    ),
  );
}

class _MessageRow extends StatelessWidget {
  const _MessageRow(this.message, {required this.isNew});

  final Message message;
  final bool isNew;

  @override
  Widget build(BuildContext context) => Material(
    color: isNew ? AppColors.bgBrandSubtle : AppColors.bgSurface,
    shape: const Border(bottom: BorderSide(color: AppColors.borderSubtle)),
    child: InkWell(
      key: Key('message-${message.id}'),
      onTap: () => Navigator.pushNamed(context, Routes.message(message.id)),
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                MessagePill(message.kind),
                const Spacer(),
                Text(
                  isSameDay(message.sentAt, DateTime.now())
                      ? 'Today'
                      : formatDayMonth(message.sentAt),
                  style: AppText.secondary,
                ),
                if (isNew)
                  Semantics(
                    label: 'new',
                    child: Container(
                      width: 10,
                      height: 10,
                      margin: const EdgeInsets.only(left: AppSizes.space2),
                      decoration: const BoxDecoration(
                        color: AppColors.bgBrand,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSizes.space2),
            Text(message.title, style: AppText.label),
            const SizedBox(height: AppSizes.space1),
            Text(
              message.preview,
              style: AppText.secondary,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    ),
  );
}
