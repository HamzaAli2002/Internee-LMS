import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:internee_lms/providers/auth_provider.dart';
import 'package:internee_lms/utils/app_theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _hide = true;

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final ok = await context
        .read<AuthProvider>()
        .login(_email.text.trim(), _pass.text);
    if (ok && mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final w = MediaQuery.sizeOf(context).width;
    final isWide = w >= 800;

    Widget form = SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Form(
        key: _form,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SizedBox(height: 56),
          _Logo().animate().scale(
              begin: const Offset(0.7, 0.7),
              duration: 500.ms,
              curve: Curves.elasticOut),
          const SizedBox(height: 36),
          Text('Welcome back 👋',
                  style: Theme.of(context)
                      .textTheme
                      .headlineMedium
                      ?.copyWith(fontWeight: FontWeight.w800))
              .animate()
              .fadeIn(delay: 100.ms)
              .slideX(begin: -0.2),
          const SizedBox(height: 6),
          Text('Sign in to continue learning',
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: AppTheme.txt2))
              .animate()
              .fadeIn(delay: 150.ms),
          const SizedBox(height: 36),
          _Field(
                  ctrl: _email,
                  label: 'Email',
                  icon: Icons.email_outlined,
                  type: TextInputType.emailAddress,
                  action: TextInputAction.next,
                  onSubmitted: (_) => FocusScope.of(context).nextFocus(),
                  validator: (v) =>
                      (v?.contains('@') != true) ? 'Enter valid email' : null)
              .animate()
              .fadeIn(delay: 200.ms)
              .slideY(begin: 0.2),
          const SizedBox(height: 14),
          _Field(
              ctrl: _pass,
              label: 'Password',
              icon: Icons.lock_outline,
              obscure: _hide,
              action: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              suffix: IconButton(
                  icon: Icon(_hide ? Icons.visibility_off : Icons.visibility,
                      size: 20),
                  onPressed: () => setState(() => _hide = !_hide)),
              validator: (v) => (v?.length ?? 0) < 6
                  ? 'Min 6 characters'
                  : null).animate().fadeIn(delay: 250.ms).slideY(begin: 0.2),
          if (auth.error != null) ...[
            const SizedBox(height: 12),
            _ErrorBanner(auth.error!)
                .animate()
                .fadeIn()
                .shakeX(hz: 3, amount: 6),
          ],
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: auth.loading ? null : _submit,
              child: auth.loading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2.5))
                  : const Text('Sign In'),
            ),
          ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.2),
          const SizedBox(height: 20),
          Center(
              child: _ToggleLink(
            text: "Don't have an account? ",
            action: 'Sign Up',
            onTap: () => context.push('/register'),
          )).animate().fadeIn(delay: 350.ms),
          const SizedBox(height: 40),
        ]),
      ),
    );

    if (isWide) {
      return Scaffold(
        body: Row(children: [
          Expanded(child: _SidePanel()),
          Expanded(
              child: Center(
                  child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 480),
                      child: form))),
        ]),
      );
    }
    return Scaffold(body: SafeArea(child: form));
  }
}

// ─── Register ─────────────────────────────────────────────────────────────────
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _confirm = TextEditingController();
  bool _hide = true, _hideC = true;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _pass.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final ok = await context
        .read<AuthProvider>()
        .register(_name.text.trim(), _email.text.trim(), _pass.text);
    if (ok && mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final w = MediaQuery.sizeOf(context).width;
    Widget form = SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Form(
          key: _form,
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SizedBox(height: 48),
            IconButton(
                icon: const Icon(Icons.arrow_back_ios),
                onPressed: () => context.pop(),
                style: IconButton.styleFrom(
                    backgroundColor: Colors.grey.shade100,
                    padding: const EdgeInsets.all(10))),
            const SizedBox(height: 20),
            Text('Create Account 🚀',
                    style: Theme.of(context)
                        .textTheme
                        .headlineMedium
                        ?.copyWith(fontWeight: FontWeight.w800))
                .animate()
                .fadeIn()
                .slideX(begin: -0.2),
            const SizedBox(height: 6),
            Text('Join thousands of learners today',
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(color: AppTheme.txt2))
                .animate()
                .fadeIn(delay: 100.ms),
            const SizedBox(height: 32),
            ...([
              _Field(
                  ctrl: _name,
                  label: 'Full Name',
                  icon: Icons.person_outline,
                  validator: (v) =>
                      (v?.length ?? 0) < 2 ? 'Enter your name' : null),
              const SizedBox(height: 14),
              _Field(
                  ctrl: _email,
                  label: 'Email',
                  icon: Icons.email_outlined,
                  type: TextInputType.emailAddress,
                  validator: (v) =>
                      (v?.contains('@') != true) ? 'Enter valid email' : null),
              const SizedBox(height: 14),
              _Field(
                  ctrl: _pass,
                  label: 'Password',
                  icon: Icons.lock_outline,
                  obscure: _hide,
                  suffix: IconButton(
                      icon: Icon(
                          _hide ? Icons.visibility_off : Icons.visibility,
                          size: 20),
                      onPressed: () => setState(() => _hide = !_hide)),
                  validator: (v) =>
                      (v?.length ?? 0) < 6 ? 'Min 6 characters' : null),
              const SizedBox(height: 14),
              _Field(
                  ctrl: _confirm,
                  label: 'Confirm Password',
                  icon: Icons.lock_outline,
                  obscure: _hideC,
                  suffix: IconButton(
                      icon: Icon(
                          _hideC ? Icons.visibility_off : Icons.visibility,
                          size: 20),
                      onPressed: () => setState(() => _hideC = !_hideC)),
                  validator: (v) =>
                      v != _pass.text ? 'Passwords do not match' : null),
            ].asMap().entries.map((e) => e.value is SizedBox
                ? e.value
                : e.value
                    .animate()
                    .fadeIn(delay: Duration(milliseconds: 150 + e.key * 50))
                    .slideY(begin: 0.2))),
            if (auth.error != null) ...[
              const SizedBox(height: 12),
              _ErrorBanner(auth.error!).animate().fadeIn().shakeX(),
            ],
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: auth.loading ? null : _submit,
                child: auth.loading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2.5))
                    : const Text('Create Account'),
              ),
            ).animate().fadeIn(delay: 400.ms),
            const SizedBox(height: 20),
            Center(
                    child: _ToggleLink(
                        text: 'Already have an account? ',
                        action: 'Sign In',
                        onTap: () => context.pop()))
                .animate()
                .fadeIn(delay: 450.ms),
            const SizedBox(height: 40),
          ])),
    );

    if (w >= 800) {
      return Scaffold(
          body: Row(children: [
        Expanded(child: _SidePanel()),
        Expanded(
            child: Center(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: form))),
      ]));
    }
    return Scaffold(body: SafeArea(child: form));
  }
}

// ─── Shared auth widgets ──────────────────────────────────────────────────────
class _Logo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
              color: AppTheme.primary, borderRadius: BorderRadius.circular(14)),
          child: const Center(
              child: Text('I',
                  style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      height: 1)))),
      const SizedBox(width: 10),
      Text('Internee LMS',
          style: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(fontWeight: FontWeight.w700)),
    ]);
  }
}

class _SidePanel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
          gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)])),
      child: Padding(
        padding: const EdgeInsets.all(48),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('I',
                  style: TextStyle(
                      fontSize: 72,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      height: 1)),
              const SizedBox(height: 24),
              Text('Learn from the best.',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      color: Colors.white, fontWeight: FontWeight.w800)),
              const SizedBox(height: 16),
              Text(
                  'Access 6 premium IT courses, track your progress, and earn certificates — all for free.',
                  style: Theme.of(context)
                      .textTheme
                      .bodyLarge
                      ?.copyWith(color: Colors.white70, height: 1.6)),
              const SizedBox(height: 40),
              ...[
                '6 Free IT Courses',
                '100% Practical Content',
                'Quizzes & Certificates',
                'Learn at Your Pace'
              ].map((t) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(children: [
                      Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              shape: BoxShape.circle),
                          child: const Icon(Icons.check,
                              size: 14, color: Colors.white)),
                      const SizedBox(width: 10),
                      Text(t,
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w500)),
                    ]),
                  )),
            ]),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final TextEditingController ctrl;
  final String label;
  final IconData icon;
  final bool obscure;
  final Widget? suffix;
  final TextInputType type;
  final TextInputAction? action;
  final void Function(String)? onSubmitted;
  final String? Function(String?)? validator;
  const _Field(
      {required this.ctrl,
      required this.label,
      required this.icon,
      this.obscure = false,
      this.suffix,
      this.type = TextInputType.text,
      this.action,
      this.onSubmitted,
      this.validator});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: ctrl,
      obscureText: obscure,
      keyboardType: type,
      textInputAction: action,
      onFieldSubmitted: onSubmitted,
      decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, size: 20),
          suffixIcon: suffix),
      validator: validator,
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String msg;
  const _ErrorBanner(this.msg);
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
          color: AppTheme.error.withOpacity(0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppTheme.error.withOpacity(0.2))),
      child: Row(children: [
        const Icon(Icons.error_outline, color: AppTheme.error, size: 18),
        const SizedBox(width: 8),
        Expanded(
            child: Text(msg,
                style: const TextStyle(color: AppTheme.error, fontSize: 13))),
      ]),
    );
  }
}

class _ToggleLink extends StatelessWidget {
  final String text, action;
  final VoidCallback onTap;
  const _ToggleLink(
      {required this.text, required this.action, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return RichText(
        text: TextSpan(
      text: text,
      style: Theme.of(context)
          .textTheme
          .bodyMedium
          ?.copyWith(color: AppTheme.txt2),
      children: [
        WidgetSpan(
            child: GestureDetector(
                onTap: onTap,
                child: Text(action,
                    style: const TextStyle(
                        color: AppTheme.primary,
                        fontWeight: FontWeight.w700)))),
      ],
    ));
  }
}
