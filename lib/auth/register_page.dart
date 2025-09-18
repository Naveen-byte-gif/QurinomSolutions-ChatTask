import 'package:flutter/material.dart';
import 'package:flutter_chat_app/auth/login_page.dart';
import 'package:flutter_chat_app/styles/styles.dart';
import 'package:flutter_chat_app/utilities/network.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:intl/intl.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _dobController.dispose();
    _locationController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final signUpUrl = '${dotenv.env['API_URL']}api/users/';

    final payload = {
      "name": _nameController.text.trim(),
      "email": _emailController.text.trim(),
      "phoneNumber": _phoneController.text.trim(),
      "dob": _dobController.text.trim(),
      "location": _locationController.text.trim(),
      "password": _passwordController.text.trim(),
    };

    try {
      final response = await ServiceWithDataPostAuth(signUpUrl, payload).data();

      if (!mounted) return;

      print("📤 Payload Sent: $payload");
      print("📥 Response: $response");

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Registered Successfully")),
      );

      // ✅ Navigate to LoginPage
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("❌ Registration failed: $e")));
      print("⚠️ Error: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _selectDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(1995, 8, 20),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      _dobController.text = DateFormat('yyyy-MM-dd').format(picked);
    }
  }

  InputDecoration _inputDecoration(String label, {Widget? suffixIcon}) {
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      errorMaxLines: 2,
      suffixIcon: suffixIcon,

      // // 👇 Force error color
      // errorStyle: const TextStyle(
      //   color: Color.fromARGB(255, 238, 238, 238),
      //   fontSize: 13,
      // ),

      // // 👇 Border when error occurs
      // errorBorder: OutlineInputBorder(
      //   borderRadius: BorderRadius.circular(12),
      //   borderSide: const BorderSide(color: Colors.red, width: 1.5),
      // ),

      // // 👇 Border when error + focused
      // focusedErrorBorder: OutlineInputBorder(
      //   borderRadius: BorderRadius.circular(12),
      //   borderSide: const BorderSide(color: Colors.red, width: 2),
      // ),

      // 👇 Normal focused border
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Color.fromARGB(255, 238, 238, 238),
          width: 2,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFFE5E5E5),

      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: _inputDecoration("Full Name"),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? "Name is required"
                        : null,
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: _inputDecoration("Email"),
                    validator: (value) {
                      if (value == null || value.isEmpty)
                        return "Email is required";
                      final regex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
                      if (!regex.hasMatch(value)) return "Enter a valid email";
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: _inputDecoration("Phone Number"),
                    validator: (value) {
                      if (value == null || value.isEmpty)
                        return "Phone number is required";
                      if (value.length < 10)
                        return "Enter a valid phone number";
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _dobController,
                    readOnly: true,
                    decoration: _inputDecoration(
                      "Date of Birth",
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.calendar_today),
                        onPressed: _selectDate,
                      ),
                    ),
                    validator: (value) => value == null || value.isEmpty
                        ? "Date of Birth is required"
                        : null,
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _locationController,
                    decoration: _inputDecoration("Location"),
                    validator: (value) => value == null || value.isEmpty
                        ? "Location is required"
                        : null,
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    decoration: _inputDecoration(
                      "Password",
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                        ),
                        onPressed: () {
                          setState(() => _obscurePassword = !_obscurePassword);
                        },
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty)
                        return "Password is required";
                      if (value.length < 8)
                        return "Password must be at least 8 characters";
                      if (!RegExp(r'[A-Z]').hasMatch(value)) {
                        return "Include at least one uppercase letter";
                      }
                      if (!RegExp(r'[a-z]').hasMatch(value)) {
                        return "Include at least one lowercase letter";
                      }
                      if (!RegExp(r'[0-9]').hasMatch(value)) {
                        return "Include at least one number";
                      }
                      if (!RegExp(r'[!@#\$&*~]').hasMatch(value)) {
                        return "Include at least one special character (!@#\$&*~)";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),

                  GestureDetector(
                    onTap: _isLoading ? null : _submitForm,
                    child: Container(
                      width: double.infinity, // full width
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: _isLoading
                            ? Colors.grey
                            : Theme.of(context).primaryColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : Text(
                              "Register",
                              style: TextStyles.buttonText(context),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
