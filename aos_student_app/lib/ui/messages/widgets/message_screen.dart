// AOS26: one message in full, with a button to what it is about (M-2).

import 'package:material_ui/material_ui.dart';

import '../../../utils/dates.dart';
import '../../core/themes/app_theme.dart';
import '../../core/ui/load_view.dart';
import '../../core/ui/page_with_button.dart';
import '../view_models/message_viewmodel.dart';
import 'message_pill.dart';

class MessageScreen extends StatelessWidget {
  const MessageScreen({super.key, required this.viewModel});

  final MessageViewModel viewModel;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([viewModel, viewModel.load]),
    builder: (context, _) {
      final message = viewModel.message;
      if (message == null) {
        return Scaffold(
          appBar: AppBar(title: const Text('Messages')),
          body: LoadPage(load: viewModel.load),
        );
      }
      return PageWithButton(
        title: 'Messages',
        button: switch ((viewModel.link, viewModel.noLinkReason)) {
          (final link?, _) => FilledButton(
            key: const Key('message-open'),
            onPressed: () => Navigator.pushNamed(context, link.route),
            child: Text(link.label),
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
