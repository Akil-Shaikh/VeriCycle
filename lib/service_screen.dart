import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart'; 
import 'package:mobile_scanner/mobile_scanner.dart'; 
import 'api_service.dart';
import 'qr_scanner_screen.dart'; 

const Color cyberOrange = Color(0xFFF97316);
const Color cyberRed = Color(0xFFEF4444);
const LinearGradient serviceGradient = LinearGradient(colors: [cyberOrange, cyberRed], begin: Alignment.topLeft, end: Alignment.bottomRight);

class ServiceScreen extends StatefulWidget {
  const ServiceScreen({super.key});
  @override
  State<ServiceScreen> createState() => _ServiceScreenState();
}

class _ServiceScreenState extends State<ServiceScreen> {
  String? centerId; // Automatically loaded from Login
  final _serialCtrl = TextEditingController(), _detailsCtrl = TextEditingController();
  bool _isLoading = false, _isVerifying = false;
  Map<String, dynamic>? _scannedDevice;
  String _selectedCategory = 'Hardware Repair';
  final List<String> _categories = ['Hardware Repair', 'Screen Replacement', 'Battery Replacement', 'Software Flash', 'Water Damage'];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    centerId ??= ModalRoute.of(context)?.settings.arguments as String?;
  }

  Future<void> _verifyDevice() async {
    if (_serialCtrl.text.isEmpty) return;
    setState(() { _isVerifying = true; _scannedDevice = null; });
    try {
      final data = await ApiService.getHistory(_serialCtrl.text);
      setState(() => _isVerifying = false);
      if (data['status'] != 'Error') {
        setState(() => _scannedDevice = data);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Verified"), backgroundColor: Colors.greenAccent));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(data['message'] ?? 'Not found'), backgroundColor: cyberRed));
      }
    } catch (e) {
      setState(() => _isVerifying = false);
    }
  }

  void _log() async {
    if (_serialCtrl.text.isEmpty || _detailsCtrl.text.isEmpty) return;
    setState(() => _isLoading = true);
    try {
      // API Call now passes the exact Center ID assigned by SQL Database
      final res = await ApiService.addLog(_serialCtrl.text, "[$_selectedCategory] ${_detailsCtrl.text}", centerId ?? 'UNKNOWN');
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['message'] ?? ''), backgroundColor: res['status'] == 'Success' ? Colors.greenAccent : cyberRed));
        if(res['status'] == 'Success') { _serialCtrl.clear(); _detailsCtrl.clear(); setState(() => _scannedDevice = null); }
      }
    } catch (e) { setState(() => _isLoading = false); }
  }

  Future<void> _scanQR() async {
    final scannedCode = await Navigator.push(context, MaterialPageRoute(builder: (context) => const QRScannerScreen()));
    if (scannedCode != null) { setState(() => _serialCtrl.text = scannedCode.toString()); _verifyDevice(); }
  }

  Future<void> _uploadQR() async {
    final XFile? image = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (image != null) {
      try {
        final capture = await MobileScannerController().analyzeImage(image.path);
        if (capture != null && capture.barcodes.isNotEmpty) {
           setState(() => _serialCtrl.text = capture.barcodes.first.rawValue!);
           _verifyDevice();
        }
      } catch (e) { }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    bool isDeviceActive = _scannedDevice?['is_active'] == true;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0B0F19) : const Color(0xFFF8FAFC),
      appBar: AppBar(title: const Text("Service Entity Node", style: TextStyle(fontWeight: FontWeight.bold)), flexibleSpace: Container(decoration: const BoxDecoration(gradient: serviceGradient)), foregroundColor: Colors.white, actions: [IconButton(icon: const Icon(Icons.logout), onPressed: () => Navigator.pushNamedAndRemoveUntil(context, '/login', (r) => false))]),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(Icons.business, size: 60, color: cyberOrange),
            const SizedBox(height: 10),
            Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6), decoration: BoxDecoration(color: cyberRed.withOpacity(0.2), borderRadius: BorderRadius.circular(20), border: Border.all(color: cyberRed)), child: Text("NODE ID: ${centerId ?? 'Loading'}", style: const TextStyle(color: cyberOrange, fontFamily: 'monospace', fontWeight: FontWeight.bold))),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: isDark ? const Color(0xFF1E293B) : Colors.white, borderRadius: BorderRadius.circular(20)),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: TextField(controller: _serialCtrl, decoration: InputDecoration(labelText: "Target Hash / Serial", border: const OutlineInputBorder(), prefixIcon: const Icon(Icons.search, color: cyberOrange), suffixIcon: Row(mainAxisSize: MainAxisSize.min, children: [IconButton(icon: const Icon(Icons.image), onPressed: _uploadQR), IconButton(icon: const Icon(Icons.qr_code_scanner, color: cyberOrange), onPressed: _scanQR)])))),
                      const SizedBox(width: 10),
                      InkWell(onTap: _isVerifying ? null : _verifyDevice, child: Container(height: 55, width: 55, decoration: BoxDecoration(border: Border.all(color: cyberOrange), borderRadius: BorderRadius.circular(12)), child: _isVerifying ? const Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator(color: cyberOrange)) : const Icon(Icons.check_circle_outline, color: cyberOrange)))
                    ],
                  ),
                  if (_scannedDevice != null) Padding(padding: const EdgeInsets.only(top: 16), child: Container(padding: const EdgeInsets.all(16), color: isDeviceActive ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1), child: Text(isDeviceActive ? "WARRANTY ACTIVE" : "EXPIRED", style: TextStyle(color: isDeviceActive ? Colors.green : Colors.red, fontWeight: FontWeight.bold)))),
                  const SizedBox(height: 24),
                  DropdownButtonFormField(initialValue: _selectedCategory, items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(), onChanged: (v) => setState(() => _selectedCategory = v.toString()), decoration: const InputDecoration(labelText: "Repair Category", border: OutlineInputBorder())),
                  const SizedBox(height: 16),
                  TextField(controller: _detailsCtrl, maxLines: 3, decoration: const InputDecoration(labelText: "Technician Notes", border: OutlineInputBorder())),
                  const SizedBox(height: 24),
                  Container(width: double.infinity, height: 55, decoration: BoxDecoration(gradient: serviceGradient, borderRadius: BorderRadius.circular(12)), child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent), onPressed: _isLoading || _scannedDevice == null ? null : _log, child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text("INJECT TO LEDGER", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))))
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}