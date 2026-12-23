// AOS26: Log in (L-1), with the red box for a login that doesn't match (L-2),
// is locked (L-3) or that the academy archived (L-4). A family that lost the password asks
// their academy: the app has no password screen (SD-7).

import 'package:material_ui/material_ui.dart';

import '../../../core/themes/app_theme.dart';
import '../../../core/ui/busy_label.dart';
import '../../../core/ui/callout.dart';
import '../view_models/login_viewmodel.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.viewModel});

  final LoginViewModel viewModel;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _rollNumber = TextEditingController();
  final _password = TextEditingController();
  bool _showPassword = false;

  @override
  void dispose() {
    _rollNumber.dispose();
    _password.dispose();
    super.dispose();
  }

  void _logIn() {
    // The keyboard's Done key gets here too.
    if (widget.viewModel.locked) return;
    widget.viewModel.login.execute((rollNumber: _rollNumber.text, password: _password.text));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSizes.space6),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: ListenableBuilder(
                listenable: widget.viewModel.login,
                builder: (context, _) => AutofillGroup(child: _form(context)),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _form(BuildContext context) {
    final viewModel = widget.viewModel;
    final problem = viewModel.problem;
    final boxes = Theme.of(context).inputDecorationTheme;
    final edge = viewModel.wrongLogin ? boxes.errorBorder : null;
    final focusedEdge = viewModel.wrongLogin ? boxes.focusedErrorBorder : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Brand(),
        const SizedBox(height: AppSizes.space6),
        if (problem != null) ...[
          Semantics(
            liveRegion: true,
            child: Callout(
              tone: CalloutTone.danger,
              icon: Icons.warning_amber_rounded,
              child: Text(problem, key: const Key('login-problem')),
            ),
          ),
          const SizedBox(height: AppSizes.space5),
        ],
        const _FieldLabel('Roll number'),
        TextField(
          key: const Key('login-roll-number'),
          controller: _rollNumber,
          onChanged: (_) => viewModel.clearLock(),
          textCapitalization: TextCapitalization.characters,
          autocorrect: false,
          enableSuggestions: false,
          autofillHints: const [AutofillHints.username],
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            enabledBorder: edge,
            focusedBorder: focusedEdge,
            errorText: viewModel.fieldError('rollNumber'),
          ),
        ),
        const SizedBox(height: AppSizes.space2),
        const Text('The username in your login message, like AB10042', style: AppText.secondary),
        const SizedBox(height: AppSizes.space5),
        const _FieldLabel('Password'),
        TextField(
          key: const Key('login-password'),
          controller: _password,
          onChanged: (_) => viewModel.clearLock(),
          obscureText: !_showPassword,
          autocorrect: false,
          enableSuggestions: false,
          autofillHints: const [AutofillHints.password],
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _logIn(),
          decoration: InputDecoration(
            enabledBorder: edge,
            focusedBorder: focusedEdge,
            errorText: viewModel.fieldError('password'),
            suffixIcon: IconButton(
              tooltip: _showPassword ? 'Hide password' : 'Show password',
              icon: Icon(_showPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined),
              onPressed: () => setState(() => _showPassword = !_showPassword),
            ),
          ),
        ),
        const SizedBox(height: AppSizes.space5),
        FilledButton(
          key: const Key('login-submit'),
          onPressed: viewModel.login.running || viewModel.locked ? null : _logIn,
          child: BusyLabel(busy: viewModel.login.running, label: 'Log in'),
        ),
        const SizedBox(height: AppSizes.space6),
        Text(
          'Forgot your password?',
          style: AppText.secondary.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSizes.space1),
        const Text(
          'Ask your academy to send a new one.',
          style: AppText.secondary,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

/// The AO mark, the app's name and the line under it.
class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) => Column(
    children: [
      ExcludeSemantics(
        child: Container(
          width: 72,
          height: 72,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.bgBrand,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text('AO', style: AppText.title.copyWith(color: AppColors.textOnBrand)),
        ),
      ),
      const SizedBox(height: AppSizes.space3),
      Text('Abacus Online', style: AppText.display.copyWith(color: AppColors.textBrand)),
      const SizedBox(height: AppSizes.space1),
      Text('Student log in', style: AppText.body.copyWith(color: AppColors.textSecondary)),
    ],
  );
}

/// A form field's name above its box, as in the design.
class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.words);

  final String words;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      words,
      style: AppText.secondary.copyWith(fontWeight: FontWeight.w600, color: AppColors.textPrimary),
    ),
  );
}
