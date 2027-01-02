// AOS26: Log in (L-1), with the red box for a login that doesn't match (L-2),
// is locked (L-3), archived (L-4), not approved yet or paused. A family that
// lost the password asks their academy: the app has no password screen (SD-7).

import 'package:material_ui/material_ui.dart';

import '../../../core/themes/app_theme.dart';
import '../../../core/ui/callout.dart';
import '../../../core/ui/command_button.dart';
import '../../../core/ui/labelled_box.dart';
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
    if (widget.viewModel.locked || widget.viewModel.busy) return;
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
                listenable: widget.viewModel,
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
        LabelledBox(
          name: 'Roll number',
          hint: 'Your login message calls it Username. Example: AB10042',
          error: viewModel.fieldError('rollNumber'),
          wrong: viewModel.wrongLogin,
          boxKey: const Key('login-roll-number'),
          controller: _rollNumber,
          onChanged: (_) => viewModel.clearLock(),
          textCapitalization: TextCapitalization.characters,
          autocorrect: false,
          enableSuggestions: false,
          autofillHints: const [AutofillHints.username],
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: AppSizes.space5),
        LabelledBox(
          name: 'Password',
          error: viewModel.fieldError('password'),
          wrong: viewModel.wrongLogin,
          boxKey: const Key('login-password'),
          controller: _password,
          onChanged: (_) => viewModel.clearLock(),
          obscureText: !_showPassword,
          autocorrect: false,
          enableSuggestions: false,
          autofillHints: const [AutofillHints.password],
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _logIn(),
          end: IconButton(
            tooltip: _showPassword ? 'Hide password' : 'Show password',
            icon: Icon(_showPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined),
            onPressed: () => setState(() => _showPassword = !_showPassword),
          ),
        ),
        const SizedBox(height: AppSizes.space5),
        CommandButton(
          buttonKey: const Key('login-submit'),
          label: 'Log in',
          busy: viewModel.busy,
          onPressed: viewModel.locked ? null : _logIn,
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
      Text(
        'Abacus Online',
        style: AppText.display.copyWith(color: AppColors.textBrand),
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: AppSizes.space1),
      Text(
        'Student log in',
        style: AppText.body.copyWith(color: AppColors.textSecondary),
        textAlign: TextAlign.center,
      ),
    ],
  );
}
