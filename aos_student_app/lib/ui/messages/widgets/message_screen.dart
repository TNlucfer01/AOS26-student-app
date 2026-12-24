// AOS26: one message in full, with a button to what it is about (M-2).

import 'package:material_ui/material_ui.dart';

import '../../../domain/models/message.dart';
import '../../../routing/routes.dart';
import '../../../utils/dates.dart';
import '../../core/command_api_error.dart';
import '../../core/themes/app_theme.dart';
import '../../core/ui/empty_state.dart';
import '../../core/ui/load_view.dart';
import '../../core/ui/page_with_button.dart';
import '../view_models/message_viewmodel.dart';
import 'message_pill.dart';

class MessageScreen extends StatelessWidget {
  const MessageScreen({super.key, required this.viewModel});

  final MessageViewModel viewModel;

  Future<void> _open(BuildContext context, MessageLink link, Message message) async {
    await Navigator.pushNamed(context, switch (link) {
      MessageLink.openTest || MessageLink.continueTest => Routes.takeTest(message.testId!),
      MessageLink.marks => Routes.marks(message.testId!),
      MessageLink.level => Routes.levels,
      MessageLink.competition || MessageLink.result => Routes.competition(message.competitionId!),
    });
    if (context.mounted) await viewModel.reloadTests();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([viewModel, viewModel.load]),
    builder: (context, _) {
      final message = viewModel.message;
      if (message == null) {
        return Scaffold(
          appBar: AppBar(title: const Text('Messages')),
          // From an alert for another child, or one older than the list goes back.
          body: viewModel.load.completed
              ? const SingleChildScrollView(
                  child: EmptyState(
                    icon: Icons.mail_outline,
                    title: "This message isn't here",
                    body: 'It may be for another child who used this phone.',
                  ),
                )
              : LoadPage(viewModel.load.freshness, onRetry: viewModel.load.execute),
        );
      }
      return PageWithButton(
        title: 'Messages',
        button: switch ((viewModel.link, viewModel.noLinkReason)) {
          (final link?, _) => FilledButton(
            key: const Key('message-open'),
            onPressed: () => _open(context, link, message),
            child: Text(switch (link) {
              MessageLink.openTest => 'Open test',
              MessageLink.continueTest => 'Continue test',
              MessageLink.marks => 'See marks',
              MessageLink.level => 'See your Level',
              MessageLink.competition => 'See the exam',
              MessageLink.result => 'See your result',
            }),
          ),
          (_, final reason?) => Text(reason, style: AppText.secondary, textAlign: TextAlign.center),
          _ => const SizedBox.shrink(),
        },
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSizes.space2,
            runSpacing: AppSizes.space2,
            children: [
              MessagePill(message.kind),
              Text(
                '${formatDayMonth(message.sentAt)}, ${formatTime(message.sentAt)}',
                style: AppText.secondary,
              ),
            ],
          ),
          const SizedBox(height: AppSizes.space4),
          Text(message.title, style: AppText.title),
          const SizedBox(height: AppSizes.space3),
          Text(message.text, style: AppText.body),
        ],
      );
    },
  );
}
