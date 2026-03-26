import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class PetDetailPage extends StatelessWidget {
  final String petId;
  final Map<String, dynamic> data;

  const PetDetailPage({super.key, required this.petId, required this.data});

  // --- LOGIC METHODS ---

  String _normalizePhone(String raw) {
    var digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length == 10) digits = '91$digits';
    if (digits.length == 11 && digits.startsWith('0')) {
      digits = '91${digits.substring(1)}';
    }
    return digits;
  }

  Future<void> _openWhatsApp(BuildContext context) async {
    final rawPhone = (data['ownerPhoneNumber'] ?? '').toString().trim();
    if (rawPhone.isEmpty) {
      _showSnackBar(context, "Owner phone number not available");
      return;
    }

    final phone = _normalizePhone(rawPhone);
    final petName = (data['name'] ?? 'a pet').toString();
    final city = (data['city'] ?? '').toString();
    final msg = Uri.encodeComponent(
      "Hi! I'm interested in adopting $petName${city.isNotEmpty ? " from $city" : ""}. Is it still available?",
    );

    final url = Uri.parse("https://wa.me/$phone?text=$msg");
    final ok = await launchUrl(url, mode: LaunchMode.externalApplication);

    if (!ok && context.mounted) {
      _showSnackBar(context, "Could not open WhatsApp");
    }
  }

  Future<void> _callOwner(BuildContext context) async {
    final rawPhone = (data['ownerPhoneNumber'] ?? '').toString().trim();
    if (rawPhone.isEmpty) {
      _showSnackBar(context, "Owner phone number not available");
      return;
    }

    final cleaned = rawPhone.replaceAll(RegExp(r'[^0-9+]'), '');
    final uri = Uri.parse("tel:$cleaned");

    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      _showSnackBar(context, "Could not open dialer");
    }
  }

  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        backgroundColor: Colors.grey.shade900,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // --- UI BUILDER ---

  @override
  Widget build(BuildContext context) {
    final name = (data['name'] ?? 'Unknown').toString();
    final breed = (data['breed'] ?? 'Unknown Breed').toString();
    final isAdopted = (data['isAdopted'] ?? false) == true;
    final rawImg = (data['imageUrl'] ?? '').toString().trim();
    final imageUrl = rawImg.replaceAll('"', '').trim();
    final hasValidUrl =
        imageUrl.startsWith('http://') || imageUrl.startsWith('https://');

    // Theme Colors
    const bgColor = Color(0xFF121212); // Deep Charcoal
    const surfaceColor = Color(0xFF1E1E1E); // Lighter Grey for cards
    const accentColor = Color(0xFF6C63FF); // Modern Indigo

    return Scaffold(
      backgroundColor: bgColor,
      body: Stack(
        children: [
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // Expanding Image Header
              SliverAppBar(
                expandedHeight: 400,
                pinned: true,
                stretch: true,
                backgroundColor: bgColor,
                leading: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: CircleAvatar(
                    backgroundColor: Colors.black.withOpacity(0.4),
                    child: IconButton(
                      icon: const Icon(
                        Icons.arrow_back_ios_new,
                        size: 18,
                        color: Colors.white,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      hasValidUrl
                          ? Image.network(imageUrl, fit: BoxFit.cover)
                          : Container(
                              color: Colors.grey.shade900,
                              child: const Icon(
                                Icons.pets,
                                size: 80,
                                color: Colors.white24,
                              ),
                            ),
                      // Dark gradient at bottom of image for smooth transition
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.transparent,
                              bgColor,
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Name & Status
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  style: const TextStyle(
                                    fontSize: 34,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    letterSpacing: -1,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.location_on,
                                      size: 18,
                                      color: Colors.orangeAccent,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      data['city'] ?? "Unknown Location",
                                      style: TextStyle(
                                        color: Colors.grey.shade400,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          _buildStatusBadge(isAdopted),
                        ],
                      ),

                      const SizedBox(height: 28),

                      // Info Grid
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildInfoCard(
                            "Age",
                            "${data['ageMonths'] ?? '?'} Mo",
                            Colors.blue.withOpacity(0.15),
                            Colors.blueAccent,
                          ),
                          _buildInfoCard(
                            "Gender",
                            data['gender'] ?? "N/A",
                            Colors.orange.withOpacity(0.15),
                            Colors.orangeAccent,
                          ),
                          _buildInfoCard(
                            "Breed",
                            breed.split(' ').first,
                            Colors.purple.withOpacity(0.15),
                            Colors.purpleAccent,
                          ),
                        ],
                      ),

                      const SizedBox(height: 32),

                      // Description
                      const Text(
                        "About Me",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        data['description'] ??
                            "I am a loving pet looking for a forever home!",
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey.shade400,
                          height: 1.6,
                        ),
                      ),

                      const SizedBox(height: 32),

                      // Owner Section
                      const Text(
                        "Pet Parent",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: surfaceColor,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 24,
                              backgroundColor: accentColor.withOpacity(0.2),
                              child: const Icon(
                                Icons.person,
                                color: accentColor,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  data['ownerName'] ?? 'Owner',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                Text(
                                  "Verified Owner",
                                  style: TextStyle(
                                    color: Colors.grey.shade500,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 130), // Space for floating dock
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Floating Action Dock
          Positioned(
            bottom: 30,
            left: 20,
            right: 20,
            child: Container(
              height: 80,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: surfaceColor,
                borderRadius: BorderRadius.circular(40),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.4),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Row(
                children: [
                  _buildCircleButton(
                    Icons.call,
                    Colors.grey.shade800,
                    Colors.white,
                    () => _callOwner(context),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: isAdopted
                          ? null
                          : () => _openWhatsApp(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: accentColor,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: Colors.grey.shade800,
                        minimumSize: const Size(double.infinity, 56),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        isAdopted ? "ALREADY ADOPTED" : "ADOPT NOW",
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- Helper Widgets ---

  Widget _buildInfoCard(String label, String value, Color bg, Color textColor) {
    return Container(
      width: 100,
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(color: Colors.grey.shade400, fontSize: 12),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(bool isAdopted) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: isAdopted ? Colors.white10 : Colors.greenAccent.withOpacity(0.1),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        isAdopted ? "ADOPTED" : "AVAILABLE",
        style: TextStyle(
          color: isAdopted ? Colors.white38 : Colors.greenAccent,
          fontWeight: FontWeight.bold,
          fontSize: 11,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildCircleButton(
    IconData icon,
    Color bg,
    Color iconColor,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30),
      child: Container(
        height: 56,
        width: 56,
        decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
        child: Icon(icon, color: iconColor, size: 22),
      ),
    );
  }
}
