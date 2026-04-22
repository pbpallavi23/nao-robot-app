import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nao/services/auth_service.dart';
import 'package:nao/screens/user_list.dart';

class LogIn extends StatefulWidget {
  const LogIn({super.key});

  @override
  State<LogIn> createState() => _LogInState();
}

class _LogInState extends State<LogIn> {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final FocusNode _usernameFocusNode = FocusNode();
  final FocusNode _passwordFocusNode = FocusNode();

  final AuthService _authService = AuthService();

  bool isChecked = false;
  bool isLoading = false;

  Future<void> handleLogin() async {
    final username = usernameController.text.trim();
    final password = passwordController.text.trim();

    setState(() => isLoading = true);

    final success = await _authService.login(username, password);

    if (!mounted) return;

    setState(() => isLoading = false);

    if (success) {
      Navigator.pushReplacementNamed(context, '/sleep');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid username or password')),
      );
    }
  }

  @override
  void dispose() {
    _usernameFocusNode.dispose();
    _passwordFocusNode.dispose();
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            const _LoginBackground(),
            _LoginHeader(screenHeight: screenHeight, screenWidth: screenWidth),
            Align(
              alignment: Alignment.bottomCenter,
              child: _LoginForm(
                screenHeight: screenHeight,
                screenWidth: screenWidth,
                formKey: formKey,
                usernameController: usernameController,
                passwordController: passwordController,
                usernameFocusNode: _usernameFocusNode,
                passwordFocusNode: _passwordFocusNode,
                isChecked: isChecked,
                isLoading: isLoading,
                onCheckboxChanged: (val) {
                  setState(() => isChecked = val ?? false);
                },
                onLogin: handleLogin,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoginBackground extends StatelessWidget {
  const _LoginBackground();

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Image.asset(
        'assets/images/background_login.jpg',
        fit: BoxFit.cover,
      ),
    );
  }
}

class _LoginHeader extends StatelessWidget {
  final double screenHeight;
  final double screenWidth;

  const _LoginHeader({
    required this.screenHeight,
    required this.screenWidth,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: screenHeight * 0.1,
      left: screenWidth * 0.05,
      right: screenWidth * 0.05,
      child: Text(
        'Welcome back',
        textAlign: TextAlign.center,
        style: GoogleFonts.alatsi(
          fontSize: screenWidth * 0.1,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          shadows: [
            Shadow(
              blurRadius: 10,
              color: Colors.black.withOpacity(0.5),
              offset: const Offset(2, 2),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoginForm extends StatelessWidget {
  final double screenHeight;
  final double screenWidth;
  final GlobalKey<FormState> formKey;
  final TextEditingController usernameController;
  final TextEditingController passwordController;
  final FocusNode usernameFocusNode;
  final FocusNode passwordFocusNode;
  final bool isChecked;
  final bool isLoading;
  final Function(bool?) onCheckboxChanged;
  final VoidCallback onLogin;

  const _LoginForm({
    required this.screenHeight,
    required this.screenWidth,
    required this.formKey,
    required this.usernameController,
    required this.passwordController,
    required this.usernameFocusNode,
    required this.passwordFocusNode,
    required this.isChecked,
    required this.isLoading,
    required this.onCheckboxChanged,
    required this.onLogin,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: screenWidth,
      padding: EdgeInsets.symmetric(
        vertical: screenHeight * 0.02,
        horizontal: screenWidth * 0.05,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFEBF4FF), Color(0xFFE5ECFF)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Column(
            children: [
              Text(
                'LOG IN',
                style: GoogleFonts.alatsi(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF0F4C7D),
                ),
              ),
              SizedBox(height: screenHeight * 0.02),

              TextFormField(
                controller: usernameController,
                focusNode: usernameFocusNode,
                validator: (value) =>
                    value == null || value.isEmpty ? 'Username required' : null,
                decoration: InputDecoration(
                  labelText: 'Username',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  prefixIcon: const Icon(Icons.person),
                  filled: true,
                  fillColor: Colors.white,
                ),
                onFieldSubmitted: (_) =>
                    FocusScope.of(context).requestFocus(passwordFocusNode),
              ),

              SizedBox(height: screenHeight * 0.015),

              TextFormField(
                controller: passwordController,
                focusNode: passwordFocusNode,
                obscureText: true,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Password required';
                  }
                  if (value.length < 6) {
                    return 'Min 6 characters';
                  }
                  return null;
                },
                decoration: InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  prefixIcon: const Icon(Icons.lock),
                  filled: true,
                  fillColor: Colors.white,
                ),
                onFieldSubmitted: (_) {
                  if (formKey.currentState?.validate() ?? false) {
                    onLogin();
                  }
                },
              ),

              Row(
                children: [
                  Checkbox(
                    value: isChecked,
                    onChanged: onCheckboxChanged,
                  ),
                  const Text("Remember me"),
                ],
              ),

              SizedBox(
                width: double.infinity,
                height: screenHeight * 0.06,
                child: ElevatedButton(
                  onPressed: isLoading
                      ? null
                      : () {
                          if (formKey.currentState?.validate() ?? false) {
                            onLogin();
                          }
                        },
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Sign In'),
                ),
              ),

              Text.rich(
                TextSpan(
                  text: "Don't have an account? ",
                  children: [
                    TextSpan(
                      text: 'Sign up',
                      style: const TextStyle(
                        decoration: TextDecoration.underline,
                        fontWeight: FontWeight.bold,
                      ),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () =>
                            Navigator.pushNamed(context, '/signup'),
                    ),
                  ],
                ),
              ),

              SizedBox(height: screenHeight * 0.02),

              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const UserList(),
                    ),
                  );
                },
                child: const Text('User List'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}