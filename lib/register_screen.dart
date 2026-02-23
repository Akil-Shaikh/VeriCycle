import 'package:flutter/material.dart';
import 'api_service.dart';

// --- TECH THEME CONSTANTS ---
const Color cyberCyan = Color(0xFF06B6D4);
const Color cyberIndigo = Color(0xFF4F46E5);
const Color deepSpace = Color(0xFF0F172A);
const LinearGradient techGradient = LinearGradient(
  colors: [cyberCyan, cyberIndigo],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  
  final nameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final locationCtrl = TextEditingController(); 
  final passCtrl = TextEditingController();
  final confirmPassCtrl = TextEditingController();
  
  String _selectedRole = 'Consumer';
  final List<String> _roles = ['Consumer', 'Retailer', 'Service'];
  bool _isLoading = false;
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  void _handleRegister() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      
      bool isConsumer = _selectedRole == 'Consumer';

      final res = await ApiService.register(
        email: emailCtrl.text, 
        password: passCtrl.text, 
        role: _selectedRole,
        fullName: nameCtrl.text,
        location: !isConsumer ? locationCtrl.text : null,
      );
      
      setState(() => _isLoading = false);

      if (mounted) {
        if (res['status'] == 'Success') {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text("Identity Created! ID: ${res['user_id']}"), 
            backgroundColor: cyberCyan,
            duration: const Duration(seconds: 4),
          ));
          Navigator.pop(context);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['message']), backgroundColor: Colors.redAccent));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF0B0F19) : const Color(0xFFF8FAFC);
    
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0, foregroundColor: isDark ? Colors.white : Colors.black87),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            _buildHeader(isDark),
            const SizedBox(height: 30),
            _buildRegisterForm(isDark),
            const SizedBox(height: 20),
            _buildLoginRow(isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(bool isDark) {
    return Column(
      children: [
        const Text("Identity Gen", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 32, letterSpacing: 1.5)),
        const SizedBox(height: 10),
        Text("Initialize your secure ledger profile", style: TextStyle(fontSize: 14, color: isDark ? Colors.grey.shade400 : Colors.grey.shade600, fontFamily: 'monospace')),
      ],
    );
  }

  Widget _buildRegisterForm(bool isDark) {
    final cardColor = isDark ? const Color(0xFF1E293B) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;
    final inputFill = isDark ? Colors.black26 : Colors.grey.shade50;
    final borderCol = Colors.grey.withOpacity(0.2);

    bool isConsumer = _selectedRole == 'Consumer';
    String nameLabel = isConsumer ? "Alias / Full Name" : "Registered Business Name";
    IconData nameIcon = isConsumer ? Icons.badge_outlined : Icons.business;

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? Colors.grey.shade800 : Colors.grey.shade200),
        boxShadow: [BoxShadow(color: cyberIndigo.withOpacity(0.1), blurRadius: 15, spreadRadius: 1, offset: const Offset(0, 4))]
      ),
      padding: const EdgeInsets.all(24.0),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _inputLabel("Network Role", textColor),
            DropdownButtonFormField<String>(
              value: _selectedRole,
              dropdownColor: cardColor,
              style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                filled: true, fillColor: inputFill,
                prefixIcon: const Icon(Icons.hub, color: cyberIndigo),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: borderCol)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: cyberIndigo, width: 2)),
                contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
              ),
              items: _roles.map((role) => DropdownMenuItem(value: role, child: Text(role))).toList(),
              onChanged: (val) {
                setState(() {
                  _selectedRole = val!;
                  // Clear unique fields when swapping to prevent validation errors
                  locationCtrl.clear();
                });
              },
            ),

            _inputLabel(nameLabel, textColor),
            _buildTextField(nameCtrl, "Enter $nameLabel", nameIcon, cyberCyan, inputFill, borderCol, textColor, validator: (v) => v!.isEmpty ? "Required" : null),
            
            _inputLabel("Node Address (Email)", textColor),
            _buildTextField(emailCtrl, "Enter Email Address", Icons.email_outlined, cyberIndigo, inputFill, borderCol, textColor, validator: (v) => !v!.contains('@') ? "Invalid Email" : null),
            
            // DYNAMIC FIELD: Location for Business (DOB Removed for Consumer)
            if (!isConsumer) ...[
              _inputLabel("Operational Location", textColor),
              _buildTextField(locationCtrl, "Enter City / Address", Icons.location_on_outlined, cyberCyan, inputFill, borderCol, textColor, validator: (v) => v!.isEmpty ? "Required" : null),
            ],
            
            _inputLabel("Passkey", textColor),
            _buildTextField(passCtrl, "••••••••", Icons.lock_outline, cyberIndigo, inputFill, borderCol, textColor, isPass: true, isVisible: _isPasswordVisible, toggle: () => setState(() => _isPasswordVisible = !_isPasswordVisible), validator: (v) => v!.length < 6 ? "Min 6 chars" : null),
            
            _inputLabel("Verify Passkey", textColor),
            _buildTextField(confirmPassCtrl, "••••••••", Icons.lock_outline, cyberCyan, inputFill, borderCol, textColor, isPass: true, isVisible: _isConfirmPasswordVisible, toggle: () => setState(() => _isConfirmPasswordVisible = !_isConfirmPasswordVisible), validator: (v) => v != passCtrl.text ? "Mismatch" : null),
            
            const SizedBox(height: 30),
            Container(
              width: double.infinity, height: 55,
              decoration: BoxDecoration(gradient: techGradient, borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: cyberCyan.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4))]),
              child: ElevatedButton(
                onPressed: _isLoading ? null : _handleRegister,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text("INITIALIZE NODE", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 2, color: Colors.white)),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _inputLabel(String label, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, top: 16.0),
      child: Text(label, style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 12, letterSpacing: 1)),
    );
  }

  Widget _buildTextField(TextEditingController ctrl, String hint, IconData icon, Color focusCol, Color fill, Color borderCol, Color textCol, {bool isPass=false, bool isVisible=false, VoidCallback? toggle, bool readOnly=false, VoidCallback? onTap, String? Function(String?)? validator}) {
    return TextFormField(
      controller: ctrl,
      obscureText: isPass && !isVisible,
      readOnly: readOnly,
      onTap: onTap,
      style: TextStyle(color: textCol),
      decoration: InputDecoration(
        hintText: hint, hintStyle: TextStyle(color: Colors.grey.shade500),
        prefixIcon: Icon(icon, color: focusCol),
        suffixIcon: isPass ? IconButton(icon: Icon(isVisible ? Icons.visibility : Icons.visibility_off, color: Colors.grey), onPressed: toggle) : null,
        filled: true, fillColor: fill,
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: borderCol)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: focusCol, width: 2)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.redAccent)),
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
      ),
      validator: validator,
    );
  }

  Widget _buildLoginRow(bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text("Identity established?", style: TextStyle(color: isDark ? Colors.grey.shade400 : Colors.black87)),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Connect", style: TextStyle(fontWeight: FontWeight.bold, color: cyberIndigo)),
        ),
      ],
    );
  }
}