// AOS26: one message in full, with a button to what it is about (M-2).

import 'package:material_ui/material_ui.dart';

import '../../../domain/models/found.dart';
import '../../../domain/models/message.dart';
import '../../../routing/routes.dart';
import '../../../utils/dates.dart';
import '../../core/themes/app_theme.dart';
import '../../core/ui/empty_state.dart';
import '../../core/ui/load_view.dart';
import '../../core/ui/page_with_button.dart';
import '../view_models/message_viewmodel.dart';
import 'message_pill.dart';

class MessageScreen extends StatefulWidget {
  const MessageScreen({super.key, required this.viewModel});

  final MessageViewModel viewModel;

  @override
  State<MessageScreen> createState() => _MessageScreenState();
}

class _MessageScreenState extends State<MessageScreen> {
  MessageViewModel get viewModel => widget.viewModel;

  @override
  void initState() {
    super.initState();
    viewModel.addListener(_goOn);
  }

  @override
  void dispose() {
    viewModel.removeListener(_goOn);
    super.dispose();
  }

  /// A pressed alert opens the test itself, so Back from it is Home.
  void _goOn() {
    final next = viewModel.takeNext();
    if (next == null || !(ModalRoute.of(context)?.isCurrent ?? false)) return;
    if (viewModel.message case Here(value: final message)) {
      Navigator.pushReplacementNamed(context, _pageOf(next, message));
    }
  }

  String _pageOf(MessageLink link, Message message) => switch (link) {
    MessageLink.openTest || MessageLink.continueTest => Routes.takeTest(message.testId!),
    MessageLink.marks => Routes.marks(message.testId!),
    MessageLink.answers => Routes.notRight(message.testId!),
    MessageLink.level => Routes.levels,
    MessageLink.competition || MessageLink.result => Routes.competition(message.competitionId!),
  };

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: viewModel,
    builder: (context, _) => switch (viewModel.message) {
      Here(value: final message) => _page(context, message),
      // From an alert for another child, or one older than the list goes back.
      Gone() => _instead(
        const EmptyState(
          icon: Icons.mail_outline,
          title: "This message isn't here",
          body: 'It may be for another child who used this phone.',
        ),
      ),
      NotKnownYet(:final freshness) => _instead(
        LoadView(freshness, onRetry: viewModel.load.execute),
      ),
    },
  );

  Widget _instead(Widget child) => Scaffold(
    appBar: AppBar(title: const Text('Messages')),
    body: SingleChildScrollView(padding: const EdgeInsets.all(AppSizes.space4), child: child),
  );

  Widget _page(BuildContext context, Message message) => PageWithButton(
    title: 'Messages',
    button: switch (viewModel.leadsTo(message)) {
      Door(:final link) => FilledButton(
        key: const Key('message-open'),
        onPressed: () => Navigator.pushNamed(context, _pageOf(link, message)),
        child: Text(switch (link) {
          MessageLink.openTest => 'Open test',
          MessageLink.continueTest => 'Continue test',
          MessageLink.marks => 'See marks',
          MessageLink.answers => 'See the right answers',
          MessageLink.level => 'See your Level',
          MessageLink.competition => 'See the exam',
          MessageLink.result => 'See your result',
        }),
      ),
      ShutDoor(:final reason) => Text(
        reason,
        style: AppText.secondary,
        textAlign: TextAlign.center,
      ),
      NotSureYet() => const SizedBox.shrink(),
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
}
