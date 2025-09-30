import 'package:flutter/material.dart';
import 'package:quizapp/admin/admin_screen/add_quiz_screen.dart';
import 'package:quizapp/authenticator.dart';
import 'package:quizapp/auth/register_screen.dart';
import 'package:quizapp/models/account.dart';
import 'package:quizapp/screens/home_screen.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final Authenticator _authenticator = Authenticator();
  bool _isLoading = false;

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      Account? account = await _authenticator.loginUser(
        email: emailController.text.trim(),
        password: passController.text.trim(),
      );

      if (account == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("No account found")),
        );
        return;
      }

      // 🔑 Role-based navigation
      if (account.role == UserRole.admin) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const AddQuizScreen()),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Login failed: $e")),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFdeedeb),
      body: SingleChildScrollView(
        child: Container(
          margin: const EdgeInsets.only(top: 80, left: 40, right: 40),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const Text(
                  "Welcome, please log in!",
                  style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: 25),
                ),
                const SizedBox(height: 30),

                // Email
                _buildInputField(
                  controller: emailController,
                  hint: "Email",
                  validator: (v) => v == null || v.isEmpty ? "Enter email" : null,
                ),
                const SizedBox(height: 20),

                // Password
                _buildInputField(
                  controller: passController,
                  hint: "Password",
                  isPassword: true,
                  validator: (v) => v == null || v.isEmpty ? "Enter password" : null,
                ),
                const SizedBox(height: 40),

                // Login Button
                _isLoading
                    ? const CircularProgressIndicator()
                    : GestureDetector(
                        onTap: _login,
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          margin: const EdgeInsets.symmetric(horizontal: 20),
                          width: MediaQuery.of(context).size.width,
                          decoration: BoxDecoration(
                              color: Colors.black,
                              borderRadius: BorderRadius.circular(10)),
                          child: const Center(
                            child: Text(
                              "LogIn",
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20),
                            ),
                          ),
                        ),
                      ),
                const SizedBox(height: 20),

                // Register link
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const RegisterScreen()),
                    );
                  },
                  child: const Text(
                    "Don’t have an account? Register here",
                    style: TextStyle(
                      color: Colors.blue,
                      fontSize: 16,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String hint,
    String? Function(String?)? validator,
    bool isPassword = false,
  }) {
    return Container(
      padding: const EdgeInsets.only(top: 5, bottom: 5, left: 20),
      decoration: BoxDecoration(
          border: Border.all(color: const Color.fromARGB(255, 160, 160, 147)),
          borderRadius: BorderRadius.circular(10)),
      child: Center(
        child: TextFormField(
          controller: controller,
          validator: validator,
          obscureText: isPassword,
          decoration: InputDecoration(
            border: InputBorder.none,
            hintText: hint,
            hintStyle: const TextStyle(
              color: Color.fromARGB(255, 160, 160, 147),
            ),
          ),
        ),
      ),
    );
  }
}
