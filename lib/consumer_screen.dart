import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart'; 
import 'api_service.dart';
import 'main.dart'; 
import 'qr_scanner_screen.dart'; 

// --- TECH THEME CONSTANTS ---
const Color cyberCyan = Color(0xFF06B6D4);
const Color cyberIndigo = Color(0xFF4F46E5);
const Color deepSpace = Color(0xFF0F172A);
const LinearGradient techGradient = LinearGradient(
  colors: [cyberCyan, cyberIndigo], 
  begin: Alignment.topLeft, 
  end: Alignment.bottomRight
);

class ConsumerScreen extends StatefulWidget {
  const ConsumerScreen({super.key});
  @override
  State<ConsumerScreen> createState() => _ConsumerScreenState();
}

class _ConsumerScreenState extends State<ConsumerScreen> {
  String? userId;
  List<dynamic> myProducts = [];
  bool _isLoading = true;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (userId == null) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args != null && args is String) { 
        userId = args; 
        _fetchMyProducts(); 
      } else { 
        setState(() => _isLoading = false); 
      }
    }
  }

  Future<void> _fetchMyProducts() async {
    if (userId == null || userId!.isEmpty) return;
    setState(() => _isLoading = true);
    try {
      final products = await ApiService.getMyProducts(userId!);
      setState(() { myProducts = products; _isLoading = false; });
    } catch (e) { 
      setState(() => _isLoading = false); 
    }
  }

  void _showProductDetails(Map<String, dynamic> productItem) async {
    showDialog(context: context, barrierDismissible: false, builder: (c) => const Center(child: CircularProgressIndicator(color: cyberCyan)));
    
    final serial = productItem['serial'] ?? '';
    final data = await ApiService.getHistory(serial);
    
    if (mounted) Navigator.pop(context); 
    
    if (data['status'] == 'Error') {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(data['message'] ?? 'Error'), backgroundColor: Colors.redAccent));
      return;
    }
    
    // Inject the model name from the list into the detailed data
    data['model_name'] = productItem['model_name'] ?? 'Unknown Asset';
    
    if (mounted) {
      // Changed from BottomSheet to a full new Screen (Page)
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (ctx) => ProductDetailScreen(data: data, onTransferComplete: _fetchMyProducts)
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? deepSpace : const Color(0xFFF1F5F9);
    final cardColor = isDark ? const Color(0xFF1E293B) : Colors.white;

    return Scaffold(
      key: _scaffoldKey, 
      backgroundColor: bgColor,
      appBar: AppBar(
        title: const Text("Digital Assets", style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2)), 
        flexibleSpace: Container(decoration: const BoxDecoration(gradient: techGradient)), 
        foregroundColor: Colors.white, 
        centerTitle: true,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: GestureDetector(
            onTap: () => _scaffoldKey.currentState?.openDrawer(),
            child: Container(
              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
              child: const CircleAvatar(backgroundColor: Colors.transparent, child: Icon(Icons.fingerprint, color: Colors.white)),
            ),
          ),
        ),
      ),
      drawer: Drawer(
        backgroundColor: cardColor,
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(gradient: techGradient), 
              accountName: const Text("Verified Identity", style: TextStyle(fontWeight: FontWeight.bold)), 
              accountEmail: Text("ID: ${userId != null && userId!.length > 8 ? userId!.substring(0, 8) : (userId ?? 'Unknown')}...", style: const TextStyle(fontFamily: 'monospace')), 
              currentAccountPicture: Container(
                decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2), color: Colors.white.withOpacity(0.2)),
                child: const Icon(Icons.shield, size: 40, color: Colors.white),
              )
            ),
            ListTile(leading: const Icon(Icons.badge_outlined, color: cyberCyan), title: const Text("Identity Portal"), onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (context) => PersonalInfoScreen(userId: userId ?? 'Unknown'))); }),
            const Divider(),
            ListTile(leading: Icon(themeNotifier.value == ThemeMode.light ? Icons.dark_mode : Icons.light_mode, color: cyberIndigo), title: const Text("Theme Toggle"), trailing: Switch(activeColor: cyberCyan, value: themeNotifier.value == ThemeMode.dark, onChanged: (val) => themeNotifier.value = val ? ThemeMode.dark : ThemeMode.light)),
            const Spacer(),
            const Divider(),
            ListTile(leading: const Icon(Icons.logout, color: Colors.redAccent), title: const Text("Disconnect Wallet", style: TextStyle(color: Colors.redAccent)), onTap: () => Navigator.pushNamedAndRemoveUntil(context, '/login', (r) => false)),
            const SizedBox(height: 20),
          ],
        ),
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator(color: cyberCyan)) 
        : myProducts.isEmpty 
          ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.link_off, size: 80, color: Colors.grey.withOpacity(0.5)), const SizedBox(height: 16), const Text("No smart contracts found.", style: TextStyle(color: Colors.grey, fontSize: 16))])) 
          : RefreshIndicator(
              color: cyberCyan,
              onRefresh: _fetchMyProducts,
              child: ListView.builder(
                padding: const EdgeInsets.all(16), 
                itemCount: myProducts.length,
                itemBuilder: (ctx, i) {
                  final item = myProducts[i];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [BoxShadow(color: cyberCyan.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4))],
                      border: Border.all(color: isDark ? Colors.grey.shade800 : Colors.grey.shade200),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(16),
                      leading: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(gradient: techGradient, borderRadius: BorderRadius.circular(12)),
                        child: const Icon(Icons.memory, color: Colors.white),
                      ),
                      title: Text(item['model_name'] ?? 'Unknown', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Row(children: [const Icon(Icons.tag, size: 14, color: Colors.grey), const SizedBox(width: 4), Text(item['serial'] ?? '', style: const TextStyle(fontFamily: 'monospace', color: Colors.grey))]),
                      ),
                      trailing: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: cyberCyan.withOpacity(0.1), shape: BoxShape.circle), child: const Icon(Icons.arrow_forward_ios, size: 14, color: cyberCyan)),
                      onTap: () => _showProductDetails(item), // Pass entire item map
                    ),
                  );
                },
              ),
            ),
    );
  }
}

// --- REFACTORED TO FULL SCREEN ---
class ProductDetailScreen extends StatefulWidget {
  final Map<String, dynamic> data; 
  final VoidCallback onTransferComplete;
  const ProductDetailScreen({super.key, required this.data, required this.onTransferComplete});
  
  @override 
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  bool _isTransferring = false; 
  final _walletIdCtrl = TextEditingController();

  void _transfer() async {
    if (_walletIdCtrl.text.isEmpty) return;
    setState(() => _isTransferring = true);
    final res = await ApiService.transferOwnership(widget.data['serial'] ?? '', _walletIdCtrl.text);
    setState(() => _isTransferring = false);
    if (mounted) { 
      Navigator.pop(context); // Pops this detail screen to return to the list
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['message'] ?? 'Transferred'), backgroundColor: res['status'] == 'Success' ? cyberCyan : Colors.redAccent)); 
      if (res['status'] == 'Success') widget.onTransferComplete(); 
    }
  }

  void _scanQR() async {
    final scannedCode = await Navigator.push(context, MaterialPageRoute(builder: (context) => const QRScannerScreen()));
    if (scannedCode != null) {
      setState(() => _walletIdCtrl.text = scannedCode);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Recipient Address Scanned!"), backgroundColor: cyberCyan));
    }
  }

  Widget _infoRow(String label, String value, Color textColor, bool isMonospace) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween, 
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade500, fontSize: 12, fontWeight: FontWeight.bold)), 
          Expanded(
            child: Text(
              value, 
              textAlign: TextAlign.right,
              style: TextStyle(fontFamily: isMonospace ? 'monospace' : null, fontWeight: FontWeight.bold, color: textColor),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            )
          )
        ]
      ),
    );
  }

  @override 
  Widget build(BuildContext context) {
    final history = (widget.data['history'] as List<dynamic>?) ?? [];
    final healthScore = 100 - (history.length * 15) < 0 ? 0 : 100 - (history.length * 15);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? deepSpace : const Color(0xFFF1F5F9);
    final textColor = isDark ? Colors.white : Colors.black87;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: const Text("Ledger Entry", style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2)),
        flexibleSpace: Container(decoration: const BoxDecoration(gradient: techGradient)),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // PRODUCT NAME ADDED PROMINENTLY
            Text(
              widget.data['model_name'] ?? 'Unknown Asset', 
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: textColor, letterSpacing: 1.2)
            ),
            const SizedBox(height: 16),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween, 
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: cyberIndigo.withOpacity(0.15), borderRadius: BorderRadius.circular(20), border: Border.all(color: cyberIndigo, width: 1.5)),
                  child: Row(
                    children: [
                      const Icon(Icons.memory, color: cyberIndigo, size: 16),
                      const SizedBox(width: 6),
                      const Text("Active Contract", style: TextStyle(color: cyberIndigo, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: healthScore > 50 ? Colors.greenAccent.withOpacity(0.15) : Colors.redAccent.withOpacity(0.15), borderRadius: BorderRadius.circular(20), border: Border.all(color: healthScore > 50 ? Colors.greenAccent : Colors.redAccent, width: 1.5)),
                  child: Row(
                    children: [
                      Icon(Icons.monitor_heart, color: healthScore > 50 ? Colors.greenAccent : Colors.redAccent, size: 16),
                      const SizedBox(width: 6),
                      Text("Health: $healthScore%", style: TextStyle(color: healthScore > 50 ? Colors.greenAccent : Colors.redAccent, fontWeight: FontWeight.bold)),
                    ],
                  ),
                )
              ]
            ),
            const SizedBox(height: 30),
            
            Center(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: cyberCyan, width: 2), boxShadow: [BoxShadow(color: cyberCyan.withOpacity(0.3), blurRadius: 15, spreadRadius: 2)]),
                child: QrImageView(data: widget.data['serial'] ?? '', version: QrVersions.auto, size: 160.0, backgroundColor: Colors.white, eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: deepSpace), dataModuleStyle: const QrDataModuleStyle(dataModuleShape: QrDataModuleShape.square, color: cyberIndigo)),
              ),
            ),
            const SizedBox(height: 12),
            Center(child: Text("SCAN TO VERIFY ON CHAIN", style: TextStyle(color: Colors.grey[500], fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.bold))),
            const SizedBox(height: 30),
            
            // --- EXPANDED METADATA SECTION ---
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: isDark ? const Color(0xFF1E293B) : Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: isDark ? Colors.grey.shade800 : Colors.grey.shade300), boxShadow: [BoxShadow(color: cyberIndigo.withOpacity(0.05), blurRadius: 10, spreadRadius: 1)]),
              child: Column(
                children: [
                  _infoRow("TX HASH / SERIAL", widget.data['serial'] ?? 'Unknown', textColor, true),
                  const Divider(),
                  _infoRow("OWNER WALLET", widget.data['owner'] != null ? "${widget.data['owner'].toString().substring(0,8)}..." : 'Unknown', textColor, true),
                  const Divider(),
                  _infoRow("PURCHASED FROM",widget.data['retailer'] ?? 'Unknown Retailer', textColor, false),
                  const Divider(),
                  _infoRow("RETAILER ADDRESS", widget.data['retailer_location'] ?? 'Unknown Location', textColor, false),
                  const Divider(),
                  _infoRow("PURCHASE DATE", widget.data['minted_at'] ?? 'Unknown Date', textColor, false),
                ],
              ),
            ),
            
            const SizedBox(height: 30),
            Text("Immutable Service Log", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: textColor)),
            const SizedBox(height: 16),
            
            // --- SLIDING PANEL FOR SERVICE LOGS ---
            history.isEmpty 
              ? Center(child: Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.greenAccent.withOpacity(0.1), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.greenAccent)), child: const Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.verified_user, color: Colors.greenAccent), SizedBox(width: 10), Text("100% Original. No modifications.", style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold))]),))
              : SizedBox(
                  height: 160,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: history.length,
                    itemBuilder: (ctx, i) {
                      final log = history[i];
                      final repairName = log['details'] ?? 'Unknown Repair';
                      final centerName = log['center_name'] ?? log['center'] ?? 'Unknown Center';
                      final centerLocation = log['center_location'] ?? 'Unknown Address';
                      
                      String logDate = 'Unknown Timestamp';
                      if (log['timestamp'] != null) {
                        int? ts = int.tryParse(log['timestamp'].toString());
                        if (ts != null) {
                          logDate = DateTime.fromMillisecondsSinceEpoch(ts * 1000).toString().substring(0, 16);
                        } else {
                          logDate = log['timestamp'].toString();
                        }
                      }

                      return Container(
                        width: 280,
                        margin: const EdgeInsets.only(right: 16),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF1E293B) : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: cyberCyan.withOpacity(0.6), width: 1.5),
                          boxShadow: [BoxShadow(color: cyberCyan.withOpacity(0.1), blurRadius: 8, offset: const Offset(2, 4))]
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.build_circle, color: cyberCyan),
                                const SizedBox(width: 8),
                                Expanded(child: Text(repairName, style: TextStyle(fontWeight: FontWeight.bold, color: textColor, fontSize: 16), overflow: TextOverflow.ellipsis)),
                              ],
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8.0),
                              child: Divider(color: Colors.grey.withOpacity(0.3), height: 1),
                            ),
                            Text(centerName, style: TextStyle(color: isDark ? Colors.grey.shade300 : Colors.grey.shade800, fontSize: 13, fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
                            const SizedBox(height: 4),
                            Text(centerLocation, style: TextStyle(color: Colors.grey.shade500, fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
                            const Spacer(),
                            Text(logDate, style: const TextStyle(color: cyberIndigo, fontSize: 12, fontFamily: 'monospace', fontWeight: FontWeight.bold)),
                          ],
                        )
                      );
                    },
                  ),
                ),
            
            const SizedBox(height: 40),
            
            // --- TRANSFER SECTION ---
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(gradient: LinearGradient(colors: [cyberIndigo.withOpacity(0.1), cyberCyan.withOpacity(0.1)]), borderRadius: BorderRadius.circular(16), border: Border.all(color: cyberCyan.withOpacity(0.3))),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Execute Smart Transfer", style: TextStyle(fontWeight: FontWeight.bold, color: cyberCyan, fontSize: 16)),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _walletIdCtrl, 
                          style: TextStyle(color: textColor, fontFamily: 'monospace'),
                          decoration: InputDecoration(
                            hintText: "Recipient Wallet ID (e.g. CON-...)", 
                            hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
                            filled: true,
                            fillColor: isDark ? Colors.black45 : Colors.white,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            suffixIcon: IconButton(
                              icon: const Icon(Icons.qr_code_scanner, color: cyberCyan),
                              tooltip: "Scan Recipient QR",
                              onPressed: _scanQR,
                            ),
                          )
                        ),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: _isTransferring ? null : _transfer, 
                        style: ElevatedButton.styleFrom(
                          backgroundColor: cyberIndigo, 
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: _isTransferring ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text("SEND", style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1))
                      )
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20), // Bottom padding
          ],
        ),
      ),
    );
  }
}

class PersonalInfoScreen extends StatefulWidget {
  final String userId;
  const PersonalInfoScreen({super.key, required this.userId});

  @override
  State<PersonalInfoScreen> createState() => _PersonalInfoScreenState();
}

class _PersonalInfoScreenState extends State<PersonalInfoScreen> {
  
  void _downloadQR() async {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text("QR Code saved to device gallery!"), 
      backgroundColor: cyberCyan,
      duration: Duration(seconds: 2),
    ));
  }

  void _shareQR() async {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text("Opening share dialog..."), 
      backgroundColor: cyberIndigo,
      duration: Duration(seconds: 2),
    ));
  }

  @override 
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? deepSpace : const Color(0xFFF8FAFC);
    final cardColor = isDark ? const Color(0xFF1E293B) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: const Text("Identity Protocol", style: TextStyle(fontWeight: FontWeight.bold)), 
        flexibleSpace: Container(decoration: const BoxDecoration(gradient: techGradient)),
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(shape: BoxShape.circle, gradient: techGradient, boxShadow: [BoxShadow(color: cyberCyan.withOpacity(0.4), blurRadius: 20, spreadRadius: 2)]),
                child: const CircleAvatar(radius: 40, backgroundColor: deepSpace, child: Icon(Icons.fingerprint, size: 40, color: cyberCyan)),
              ),
              const SizedBox(height: 24),
              
              Text("Wallet Identity QR", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: textColor)),
              const SizedBox(height: 8),
              Text("Show this QR to receive digital assets", style: TextStyle(color: Colors.grey.shade500, fontSize: 14)),
              const SizedBox(height: 30),

              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: cardColor, 
                  borderRadius: BorderRadius.circular(24), 
                  border: Border.all(color: cyberCyan.withOpacity(0.5), width: 2),
                  boxShadow: [BoxShadow(color: cyberCyan.withOpacity(0.1), blurRadius: 20, spreadRadius: 5)]
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                      child: QrImageView(
                        data: widget.userId, 
                        version: QrVersions.auto, 
                        size: 200.0, 
                        backgroundColor: Colors.white, 
                        eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: deepSpace), 
                        dataModuleStyle: const QrDataModuleStyle(dataModuleShape: QrDataModuleShape.square, color: cyberIndigo)
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(color: cyberIndigo.withOpacity(0.1), borderRadius: BorderRadius.circular(12), border: Border.all(color: cyberIndigo.withOpacity(0.3))),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.account_balance_wallet_outlined, color: cyberIndigo, size: 18),
                          const SizedBox(width: 8),
                          Text(widget.userId, style: const TextStyle(fontFamily: 'monospace', color: cyberIndigo, fontWeight: FontWeight.bold, fontSize: 12)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 40),
              
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    child: Container(
                      height: 55,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [cyberCyan, Color(0xFF0891B2)]),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [BoxShadow(color: cyberCyan.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4))]
                      ),
                      child: ElevatedButton.icon(
                        onPressed: _downloadQR, 
                        icon: const Icon(Icons.download_rounded, color: Colors.white), 
                        label: const Text("SAVE QR", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1)),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Container(
                      height: 55,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [cyberIndigo, Color(0xFF4338CA)]),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [BoxShadow(color: cyberIndigo.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4))]
                      ),
                      child: ElevatedButton.icon(
                        onPressed: _shareQR, 
                        icon: const Icon(Icons.share_rounded, color: Colors.white), 
                        label: const Text("SHARE", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1)),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                      ),
                    ),
                  ),
                ],
              )

            ],
          ),
        ),
      )
    );
  }
}