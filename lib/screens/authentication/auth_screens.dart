import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/localization/l10n.dart';
import '../../core/routing/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/colors.dart';
import '../../data/demo_data.dart';
import '../../providers/app_state.dart';
import '../../widgets/widgets.dart';

/// Shared scaffold for the authentication screens.
class _AuthScaffold extends StatelessWidget {
  final String overline;
  final String title;
  final String subtitle;
  final List<Widget> children;
  final bool back;
  const _AuthScaffold(
      {required this.overline,
      required this.title,
      required this.subtitle,
      required this.children,
      this.back = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              if (back)
                CircleIconButton(Icons.arrow_back,
                    onPressed: () => Navigator.of(context).maybePop())
              else
                const SizedBox(height: 44),
              const Spacer(),
              Image.asset(img.logo, height: 44),
            ]),
            const SizedBox(height: 28),
            Overline(overline),
            const SizedBox(height: 8),
            Text(title, style: WText.h1.copyWith(fontSize: 32)),
            const SizedBox(height: 8),
            Text(subtitle, style: WText.body.copyWith(fontSize: 16)),
            const SizedBox(height: 28),
            ...children,
          ]),
        ),
      ),
    );
  }
}

class _FooterLink extends StatelessWidget {
  final String text;
  final String link;
  final VoidCallback onTap;
  const _FooterLink(
      {required this.text, required this.link, required this.onTap});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 24),
        child: Center(
          child: Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [
            Text('$text ', style: WText.body),
            GestureDetector(
              onTap: onTap,
              child: Text(link,
                  style: WText.body.copyWith(
                      color: WColors.coral, fontWeight: FontWeight.w600)),
            ),
          ]),
        ),
      );
}

// ---------------------------------------------------------------------------
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _phone = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  bool _isSignUp = true;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _pass.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _goHome() =>
      Navigator.of(context).pushNamedAndRemoveUntil(Routes.main, (_) => false);

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    if (_isSignUp) {
      context.read<AppState>().updateProfile(
          _name.text.trim(), _email.text.trim(), _phone.text.trim());
      context
          .read<AppState>()
          .logIn(name: _name.text.trim(), email: _email.text.trim());
    } else {
      context.read<AppState>().logIn(email: _email.text);
    }
    _goHome();
  }

  @override
  Widget build(BuildContext context) {
    return _AuthScaffold(
      overline: context.t('auth.account'),
      title: context.t(_isSignUp ? 'auth.create' : 'auth.welcome'),
      subtitle: context.t(_isSignUp ? 'auth.createSub' : 'auth.welcomeSub'),
      children: [
        Form(
          key: _form,
          child: Column(children: [
            if (_isSignUp) ...[
              WField(
                label: context.t('field.fullName'),
                hint: context.t('field.fullNameHint'),
                controller: _name,
                capitalization: TextCapitalization.words,
                validator: Validators.required(context),
              ),
              const SizedBox(height: 16),
              WField(
                label: context.t('checkout.phone'),
                hint: '+7 701 000 00 00',
                controller: _phone,
                keyboard: TextInputType.phone,
                validator: Validators.required(context),
              ),
              const SizedBox(height: 16),
            ],
            WField(
              label: context.t('field.email'),
              hint: 'name@example.com',
              controller: _email,
              keyboard: TextInputType.emailAddress,
              validator: Validators.email(context),
            ),
            const SizedBox(height: 16),
            WField(
              label: context.t('field.password'),
              hint: context.t('field.passwordHint'),
              controller: _pass,
              obscure: _obscure,
              validator: Validators.required(context),
              suffix: IconButton(
                icon: Icon(
                    _obscure
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: WColors.muted),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
          ]),
        ),
        if (!_isSignUp)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => Navigator.of(context).pushNamed(Routes.forgot),
              child: Text(context.t('auth.forgot'),
                  style: WText.label
                      .copyWith(fontSize: 14, fontWeight: FontWeight.w600)),
            ),
          ),
        const SizedBox(height: 8),
        PrimaryButton(context.t(_isSignUp ? 'auth.create' : 'auth.login'),
            loading: _loading, onPressed: _submit),
        _FooterLink(
          text: context.t(_isSignUp ? 'auth.haveAccount' : 'auth.newTo'),
          link: context.t(_isSignUp ? 'auth.login' : 'auth.signup'),
          onTap: () => setState(() => _isSignUp = !_isSignUp),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});
  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _phone = TextEditingController();
  bool _obscure = true;
  bool _loading = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _pass.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _goHome() =>
      Navigator.of(context).pushNamedAndRemoveUntil(Routes.main, (_) => false);

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    context.read<AppState>().updateProfile(
        _name.text.trim(), _email.text.trim(), _phone.text.trim());
    context.read<AppState>().logIn(name: _name.text, email: _email.text);
    _goHome();
  }

  @override
  Widget build(BuildContext context) {
    return _AuthScaffold(
      back: true,
      overline: context.t('auth.account'),
      title: context.t('auth.create'),
      subtitle: context.t('auth.createSub'),
      children: [
        Form(
          key: _form,
          child: Column(children: [
            WField(
              label: context.t('field.fullName'),
              hint: context.t('field.fullNameHint'),
              controller: _name,
              capitalization: TextCapitalization.words,
              validator: Validators.required(context),
            ),
            const SizedBox(height: 16),
            WField(
              label: context.t('checkout.phone'),
              hint: '+7 701 000 00 00',
              controller: _phone,
              keyboard: TextInputType.phone,
            ),
            const SizedBox(height: 16),
            WField(
              label: context.t('field.email'),
              hint: 'name@example.com',
              controller: _email,
              keyboard: TextInputType.emailAddress,
              validator: Validators.email(context),
            ),
            const SizedBox(height: 16),
            WField(
              label: context.t('field.password'),
              hint: context.t('field.passwordMin'),
              controller: _pass,
              obscure: _obscure,
              validator: Validators.password(context),
              suffix: IconButton(
                icon: Icon(
                    _obscure
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: WColors.muted),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 24),
        PrimaryButton(context.t('auth.create'),
            loading: _loading, onPressed: _submit),
        _FooterLink(
          text: context.t('auth.haveAccount'),
          link: context.t('auth.login'),
          onTap: () => Navigator.of(context).maybePop(),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});
  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _AuthScaffold(
      back: true,
      overline: context.t('auth.recovery'),
      title: context.t('auth.forgot'),
      subtitle: context.t('auth.forgotSub'),
      children: [
        Form(
          key: _form,
          child: WField(
            label: context.t('field.email'),
            hint: 'name@example.com',
            controller: _email,
            keyboard: TextInputType.emailAddress,
            validator: Validators.email(context),
          ),
        ),
        const SizedBox(height: 24),
        PrimaryButton(context.t('auth.sendLink'), onPressed: () {
          if (_form.currentState!.validate()) {
            Navigator.of(context).pushReplacementNamed(Routes.checkEmail,
                arguments: _email.text.trim());
          }
        }),
        _FooterLink(
          text: context.t('auth.remember'),
          link: context.t('auth.backToLogin'),
          onTap: () => Navigator.of(context).maybePop(),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
class CheckEmailScreen extends StatelessWidget {
  final String email;
  const CheckEmailScreen({super.key, required this.email});

  @override
  Widget build(BuildContext context) {
    return _AuthScaffold(
      overline: context.t('auth.recovery'),
      title: context.t('auth.checkEmail'),
      subtitle: context.t('auth.checkEmailSub'),
      children: [
        WCard(
          color: WColors.sand,
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Icon(Icons.mark_email_read_outlined, color: WColors.deepBlue),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.t('auth.linkRequested'), style: WText.h3),
                    if (email.isNotEmpty) Text(email, style: WText.label),
                    const SizedBox(height: 4),
                    Text(context.t('auth.inboxHint'),
                        style: WText.body.copyWith(fontSize: 14)),
                  ]),
            ),
          ]),
        ),
        const SizedBox(height: 24),
        PrimaryButton(context.t('auth.backToLogin'),
            onPressed: () => Navigator.of(context)
                .pushNamedAndRemoveUntil(Routes.login, (_) => false)),
        const SizedBox(height: 12),
        OutlinePillButton(context.t('auth.resend'),
            onPressed: () => showDemoSnack(context, context.t('auth.resent'))),
      ],
    );
  }
}
