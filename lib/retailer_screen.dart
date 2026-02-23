import 'package:flutter/material.dart';
import 'api_service.dart';
import 'qr_scanner_screen.dart';

const Color cyberCyan = Color(0xFF06B6D4);
const Color cyberIndigo = Color(0xFF4F46E5);
const Color deepSpace = Color(0xFF0F172A);

const LinearGradient techGradient = LinearGradient(
  colors: [cyberCyan, cyberIndigo],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

class RetailerScreen extends StatefulWidget {
  const RetailerScreen({super.key});
  @override
  State<RetailerScreen> createState() => _RetailerScreenState();
}

class _RetailerScreenState extends State<RetailerScreen> {
  String? retailerId; // Automatically loaded from Login
  final _serialCtrl = TextEditingController(),
      _walletIdCtrl = TextEditingController(),
      _modelCtrl = TextEditingController();
  bool _isLoading = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    retailerId ??= ModalRoute.of(context)?.settings.arguments as String?;
  }

  void _mint() async {
    if (_serialCtrl.text.isEmpty || _walletIdCtrl.text.isEmpty) return;
    setState(() => _isLoading = true);

    // API Call now passes the Consumer's Wallet ID instead of Email
    final res = await ApiService.mintWarranty(
      _serialCtrl.text,
      _walletIdCtrl.text,
      _modelCtrl.text.isEmpty ? "Generic Product" : _modelCtrl.text,
      retailerId ?? 'UNKNOWN',
    );

    setState(() => _isLoading = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res['message']),
          backgroundColor: res['status'] == 'Success'
              ? cyberCyan
              : Colors.redAccent,
        ),
      );
      if (res['status'] == 'Success') {
        _serialCtrl.clear();
        _walletIdCtrl.clear();
        _modelCtrl.clear();
      }
    }
  }

  // Modified to target a specific text controller and message
  void _scanQR(
    TextEditingController targetController,
    String successMessage,
  ) async {
    final scannedCode = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const QRScannerScreen()),
    );
    if (scannedCode != null) {
      setState(() => targetController.text = scannedCode);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(successMessage), backgroundColor: cyberCyan),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF0B0F19)
          : const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          "Retailer Node",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: techGradient),
        ),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => Navigator.pushNamedAndRemoveUntil(
              context,
              '/login',
              (r) => false,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(Icons.storefront, size: 60, color: cyberCyan),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: cyberIndigo.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: cyberIndigo),
              ),
              child: Text(
                "NODE ID: ${retailerId ?? 'Loading'}",
                style: const TextStyle(
                  color: cyberCyan,
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              "Deploy Smart Contract",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 30),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  TextField(
                    controller: _serialCtrl,
                    style: TextStyle(color: textColor, fontFamily: 'monospace'),
                    decoration: InputDecoration(
                      labelText: "Device Hash / Serial",
                      border: const OutlineInputBorder(),
                      prefixIcon: const Icon(Icons.qr_code, color: cyberCyan),
                      suffixIcon: IconButton(
                        icon: const Icon(
                          Icons.qr_code_scanner,
                          color: cyberCyan,
                        ),
                        onPressed: () =>
                            _scanQR(_serialCtrl, "Device Hash Acquired!"),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _modelCtrl,
                    style: TextStyle(color: textColor),
                    decoration: const InputDecoration(
                      labelText: "Asset Definition (Model)",
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.memory, color: cyberIndigo),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _walletIdCtrl,
                    style: TextStyle(color: textColor, fontFamily: 'monospace'),
                    decoration: InputDecoration(
                      labelText: "Recipient Wallet ID (CON-...)",
                      border: const OutlineInputBorder(),
                      prefixIcon: const Icon(
                        Icons.account_balance_wallet,
                        color: cyberCyan,
                      ),
                      suffixIcon: IconButton(
                        icon: const Icon(
                          Icons.qr_code_scanner,
                          color: cyberCyan,
                        ),
                        onPressed: () =>
                            _scanQR(_walletIdCtrl, "Wallet ID Scanned!"),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    width: double.infinity,
                    height: 55,
                    decoration: BoxDecoration(
                      gradient: techGradient,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _mint,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                      ),
                      child: _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              "MINT TO LEDGER",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
