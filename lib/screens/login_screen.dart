import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../api/api_client.dart';
import '../theme/app_theme.dart';
import 'main_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Tabs: 0 = Sign In, 1 = Sign Up
  int _tabIndex = 0;

  // Controllers for Sign In
  final _loginUsernameController = TextEditingController();
  final _loginPasswordController = TextEditingController();

  // Controllers for Sign Up
  final _signupNameController = TextEditingController();
  final _signupPhoneController = TextEditingController();
  final _signupUsernameController = TextEditingController();
  final _signupPasswordController = TextEditingController();
  final _signupEmailController = TextEditingController();

  bool _isLoading = false;
  bool _obscureLoginPassword = true;
  bool _obscureSignupPassword = true;

  @override
  void dispose() {
    _loginUsernameController.dispose();
    _loginPasswordController.dispose();
    _signupNameController.dispose();
    _signupPhoneController.dispose();
    _signupUsernameController.dispose();
    _signupPasswordController.dispose();
    _signupEmailController.dispose();
    super.dispose();
  }

  // Handle Login
  Future<void> _handleLogin() async {
    final username = _loginUsernameController.text.trim();
    final password = _loginPasswordController.text;

    if (username.isEmpty || password.isEmpty) {
      Fluttertoast.showToast(msg: "Please enter both username and password");
      return;
    }

    setState(() => _isLoading = true);

    try {
      await ApiClient.login(username, password);
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainScreen()),
      );
    } catch (e) {
      Fluttertoast.showToast(msg: e.toString().replaceAll("Exception: ", ""));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Handle Sign Up & Auto-Login
  Future<void> _handleSignup() async {
    final name = _signupNameController.text.trim();
    final phone = _signupPhoneController.text.trim();
    final username = _signupUsernameController.text.trim();
    final password = _signupPasswordController.text;
    final email = _signupEmailController.text.trim();

    if (name.isEmpty || phone.isEmpty || username.isEmpty || password.isEmpty) {
      Fluttertoast.showToast(msg: "Please fill in all required fields (Name, Phone, Username, Password)");
      return;
    }

    if (phone.length < 10) {
      Fluttertoast.showToast(msg: "Please enter a valid phone number");
      return;
    }

    if (password.length < 6) {
      Fluttertoast.showToast(msg: "Password must be at least 6 characters");
      return;
    }

    setState(() => _isLoading = true);

    try {
      // 1. Register user on backend
      await ApiClient.register(
        name: name,
        phone: phone,
        username: username,
        password: password,
        email: email,
      );

      Fluttertoast.showToast(msg: "Account created successfully! Logging you in...");

      // 2. Automatically log in to app session
      await ApiClient.login(username, password);

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainScreen()),
      );
    } catch (e) {
      Fluttertoast.showToast(msg: e.toString().replaceAll("Exception: ", ""));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Container(
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: const Color(0xFF4A1572), width: 1.2),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x66000000),
                    blurRadius: 18,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(22.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Brand Logo Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppTheme.primary,
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: const [
                              BoxShadow(color: Color(0x669333EA), blurRadius: 8),
                            ],
                          ),
                          child: const Text(
                            "AURA",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 19,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ShaderMask(
                          shaderCallback: (bounds) => AppTheme.goldGradient.createShader(bounds),
                          child: const Text(
                            "777",
                            style: TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // Modern Tab Switcher: Sign In / Sign Up
                    Container(
                      height: 44,
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: const Color(0xFF280B45),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFF5B168C)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _tabIndex = 0),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: _tabIndex == 0 ? AppTheme.primary : Colors.transparent,
                                  borderRadius: BorderRadius.circular(10),
                                  gradient: _tabIndex == 0 ? AppTheme.purpleGradient : null,
                                ),
                                child: Center(
                                  child: Text(
                                    "Sign In",
                                    style: TextStyle(
                                      color: _tabIndex == 0 ? Colors.white : AppTheme.textMuted,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _tabIndex = 1),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: _tabIndex == 1 ? AppTheme.primary : Colors.transparent,
                                  borderRadius: BorderRadius.circular(10),
                                  gradient: _tabIndex == 1 ? AppTheme.goldGradient : null,
                                ),
                                child: Center(
                                  child: Text(
                                    "Sign Up (Register)",
                                    style: TextStyle(
                                      color: _tabIndex == 1 ? const Color(0xFF451A03) : AppTheme.textMuted,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Tab View: Sign In vs Sign Up
                    if (_tabIndex == 0) _buildLoginForm() else _buildSignupForm(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // --- SIGN IN FORM ---
  Widget _buildLoginForm() {
    return Column(
      children: [
        const Text(
          "Welcome Back!",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white),
        ),
        const SizedBox(height: 4),
        const Text(
          "Enter your player credentials to login",
          style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
        ),
        const SizedBox(height: 18),

        // Username
        TextField(
          controller: _loginUsernameController,
          style: const TextStyle(color: Colors.white, fontSize: 13),
          decoration: _inputDecoration("Username / Client ID", "e.g. user_54911560", Icons.person_outline),
        ),
        const SizedBox(height: 14),

        // Password
        TextField(
          controller: _loginPasswordController,
          obscureText: _obscureLoginPassword,
          style: const TextStyle(color: Colors.white, fontSize: 13),
          decoration: _inputDecoration(
            "Password",
            "Enter your password",
            Icons.lock_outline,
            suffixIcon: IconButton(
              icon: Icon(
                _obscureLoginPassword ? Icons.visibility_off : Icons.visibility,
                color: AppTheme.textMuted,
                size: 18,
              ),
              onPressed: () => setState(() => _obscureLoginPassword = !_obscureLoginPassword),
            ),
          ),
        ),
        const SizedBox(height: 22),

        // Login Button
        SizedBox(
          width: double.infinity,
          height: 46,
          child: Container(
            decoration: BoxDecoration(
              gradient: AppTheme.goldGradient,
              borderRadius: BorderRadius.circular(12),
              boxShadow: const [
                BoxShadow(color: Color(0x66FFB800), blurRadius: 10, offset: Offset(0, 3)),
              ],
            ),
            child: ElevatedButton(
              onPressed: _isLoading ? null : _handleLogin,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2),
                    )
                  : const Text(
                      "LOGIN TO PLAY",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF451A03),
                      ),
                    ),
            ),
          ),
        ),

        const SizedBox(height: 16),
        GestureDetector(
          onTap: () => setState(() => _tabIndex = 1),
          child: RichText(
            text: const TextSpan(
              style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
              children: [
                TextSpan(text: "Don't have an account? "),
                TextSpan(
                  text: "Register Now",
                  style: TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // --- SIGN UP FORM ---
  Widget _buildSignupForm() {
    return Column(
      children: [
        const Text(
          "Create New Account",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white),
        ),
        const SizedBox(height: 4),
        const Text(
          "Register now and get instant access to all 234 games",
          style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
        ),
        const SizedBox(height: 18),

        // Full Name
        TextField(
          controller: _signupNameController,
          style: const TextStyle(color: Colors.white, fontSize: 13),
          decoration: _inputDecoration("Full Name *", "e.g. John Doe", Icons.badge_outlined),
        ),
        const SizedBox(height: 12),

        // Phone Number
        TextField(
          controller: _signupPhoneController,
          keyboardType: TextInputType.phone,
          style: const TextStyle(color: Colors.white, fontSize: 13),
          decoration: _inputDecoration("Mobile Number *", "10-digit mobile number", Icons.phone_android),
        ),
        const SizedBox(height: 12),

        // Username
        TextField(
          controller: _signupUsernameController,
          style: const TextStyle(color: Colors.white, fontSize: 13),
          decoration: _inputDecoration("Username *", "Choose a unique username", Icons.account_circle_outlined),
        ),
        const SizedBox(height: 12),

        // Password
        TextField(
          controller: _signupPasswordController,
          obscureText: _obscureSignupPassword,
          style: const TextStyle(color: Colors.white, fontSize: 13),
          decoration: _inputDecoration(
            "Password *",
            "At least 6 characters",
            Icons.lock_outline,
            suffixIcon: IconButton(
              icon: Icon(
                _obscureSignupPassword ? Icons.visibility_off : Icons.visibility,
                color: AppTheme.textMuted,
                size: 18,
              ),
              onPressed: () => setState(() => _obscureSignupPassword = !_obscureSignupPassword),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Email (Optional)
        TextField(
          controller: _signupEmailController,
          keyboardType: TextInputType.emailAddress,
          style: const TextStyle(color: Colors.white, fontSize: 13),
          decoration: _inputDecoration("Email (Optional)", "e.g. name@example.com", Icons.email_outlined),
        ),
        const SizedBox(height: 22),

        // Register Button
        SizedBox(
          width: double.infinity,
          height: 46,
          child: Container(
            decoration: BoxDecoration(
              gradient: AppTheme.goldGradient,
              borderRadius: BorderRadius.circular(12),
              boxShadow: const [
                BoxShadow(color: Color(0x66FFB800), blurRadius: 10, offset: Offset(0, 3)),
              ],
            ),
            child: ElevatedButton(
              onPressed: _isLoading ? null : _handleSignup,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2),
                    )
                  : const Text(
                      "CREATE ACCOUNT & LOGIN",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF451A03),
                      ),
                    ),
            ),
          ),
        ),

        const SizedBox(height: 16),
        GestureDetector(
          onTap: () => setState(() => _tabIndex = 0),
          child: RichText(
            text: const TextSpan(
              style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
              children: [
                TextSpan(text: "Already have an account? "),
                TextSpan(
                  text: "Sign In",
                  style: TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration(String label, String hint, IconData prefixIcon, {Widget? suffixIcon}) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.white24, fontSize: 11),
      prefixIcon: Icon(prefixIcon, color: AppTheme.gold, size: 18),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: const Color(0xFF280B45),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF5B168C)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF5B168C)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppTheme.gold),
      ),
    );
  }
}
