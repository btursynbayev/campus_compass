import 'package:material_ui/material_ui.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({required this.onLogin, super.key});

  final Future<void> Function() onLogin;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (_formKey.currentState?.validate() != true) return;
    setState(() => _busy = true);
    try {
      await widget.onLogin();
    } on Exception {
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not save sign-in. Please try again.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: _buildForm(context),
        ),
      ),
    ),
  );

  Widget _buildForm(BuildContext context) => Form(
    key: _formKey,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Icon(Icons.menu_book_rounded, size: 72),
        const SizedBox(height: 16),
        Text(
          'Study Buddy',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const Text(
          'Find a book. Make a plan. Keep learning.',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),
        _buildEmailField(),
        const SizedBox(height: 16),
        _buildPasswordField(),
        const SizedBox(height: 20),
        _buildSubmitButton(),
        const SizedBox(height: 8),
        const Text(
          'Demo sign-in: enter any valid email and 4 characters.',
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );

  Widget _buildEmailField() => TextFormField(
    controller: _email,
    decoration: const InputDecoration(
      labelText: 'Email',
      border: OutlineInputBorder(),
    ),
    keyboardType: TextInputType.emailAddress,
    validator: (value) =>
        value != null && value.contains('@') ? null : 'Enter a valid email.',
  );

  Widget _buildPasswordField() => TextFormField(
    controller: _password,
    decoration: const InputDecoration(
      labelText: 'Password',
      border: OutlineInputBorder(),
    ),
    obscureText: true,
    validator: (value) => value != null && value.length >= 4
        ? null
        : 'Use at least 4 characters.',
  );

  Widget _buildSubmitButton() => FilledButton(
    onPressed: _busy ? null : _signIn,
    child: _busy
        ? const SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : const Text('Sign in'),
  );
}
