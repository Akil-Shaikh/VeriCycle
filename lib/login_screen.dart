import 'package:flutter/material.dart';
import 'api_service.dart';

const Color cyberCyan = Color(0xFF06B6D4);
const Color cyberIndigo = Color(0xFF4F46E5);
const Color deepSpace = Color(0xFF0F172A);
const LinearGradient techGradient = LinearGradient(colors: [cyberCyan, cyberIndigo], begin: Alignment.topLeft, end: Alignment.bottomRight);

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isLoading = false;

  void _handleLogin() async {
    if (_emailController.text.isEmpty) return;
    setState(() => _isLoading = true);
    final res = await ApiService.login(_emailController.text, _passwordController.text);
    setState(() => _isLoading = false);
    if (mounted) {
      if (res['status'] == 'Success') {
        String role = res['role'], userId = res['user_id']; 
        if (role == 'Retailer') Navigator.pushReplacementNamed(context, '/retailer', arguments: userId);
        else if (role == 'Service') Navigator.pushReplacementNamed(context, '/service', arguments: userId);
        else Navigator.pushReplacementNamed(context, '/consumer', arguments: userId);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['message']), backgroundColor: Colors.redAccent));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF0B0F19) : const Color(0xFFF8FAFC);
    
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(shape: BoxShape.circle, gradient: techGradient),
                child: const CircleAvatar(radius: 40, backgroundColor: deepSpace, child: Icon(Icons.hub, size: 40, color: cyberCyan)),
              ),
              const SizedBox(height: 20),
              Text("Auth Portal", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
              const SizedBox(height: 40),
              Container(
                decoration: BoxDecoration(color: isDark ? const Color(0xFF1E293B) : Colors.white, borderRadius: BorderRadius.circular(20)),
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    TextFormField(
                      controller: _emailController,
                      decoration: InputDecoration(hintText: "Node Address (Email)", prefixIcon: const Icon(Icons.account_tree_outlined, color: cyberCyan), filled: true, fillColor: isDark ? Colors.black26 : Colors.grey.shade50, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _passwordController, obscureText: !_isPasswordVisible,
                      decoration: InputDecoration(hintText: "Passkey", prefixIcon: const Icon(Icons.key_outlined, color: cyberIndigo), suffixIcon: IconButton(icon: Icon(_isPasswordVisible ? Icons.visibility : Icons.visibility_off), onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible)), filled: true, fillColor: isDark ? Colors.black26 : Colors.grey.shade50, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                    ),
                    const SizedBox(height: 30),
                    Container(
                      width: double.infinity, height: 55, decoration: BoxDecoration(gradient: techGradient, borderRadius: BorderRadius.circular(12)),
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _handleLogin,
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent),
                        child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text("CONNECT", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 2)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              TextButton(onPressed: () => Navigator.pushNamed(context, '/register'), child: const Text("Generate New Identity", style: TextStyle(color: cyberCyan, fontWeight: FontWeight.bold)))
            ],
          ),
        ),
      ),
    );
  }
}