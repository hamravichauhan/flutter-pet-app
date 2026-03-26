import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'pets_service.dart';
import 'add_edit_pet_page.dart';

class MyPostsPage extends StatelessWidget {
  const MyPostsPage({super.key});

  // Theme Colors
  static const bgColor = Color(0xFF121212);
  static const surfaceColor = Color(0xFF1E1E1E);
  static const accentColor = Color(0xFF6C63FF);

  @override
  Widget build(BuildContext context) {
    final svc = PetsService();

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        title: const Text(
          "My Listings",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('pets')
            .where('ownerId', isEqualTo: svc.uid)
            .snapshots(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: accentColor),
            );
          }
          if (snap.hasError) {
            return Center(
              child: Text(
                "Error: ${snap.error}",
                style: const TextStyle(color: Colors.white),
              ),
            );
          }

          final docs = snap.data?.docs ?? [];
          if (docs.isEmpty) return _buildEmptyState(context);

          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: docs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 16),
            itemBuilder: (context, i) {
              final doc = docs[i];
              final data = doc.data() as Map<String, dynamic>;

              final name = (data['name'] ?? 'Unknown').toString();
              final city = (data['city'] ?? 'Unknown Location').toString();
              final isAdopted = (data['isAdopted'] ?? false) == true;

              final raw = (data['imageUrl'] ?? '').toString().trim();
              final imageUrl = raw.replaceAll('"', '').trim();
              final hasValidUrl = imageUrl.startsWith('http');

              return Container(
                decoration: BoxDecoration(
                  color: surfaceColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      width: 60,
                      height: 60,
                      child: hasValidUrl
                          ? Image.network(imageUrl, fit: BoxFit.cover)
                          : Container(
                              color: Colors.grey.shade900,
                              child: const Icon(
                                Icons.pets,
                                color: Colors.white24,
                              ),
                            ),
                    ),
                  ),
                  title: Text(
                    name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(
                      children: [
                        Icon(
                          Icons.circle,
                          size: 8,
                          color: isAdopted ? Colors.grey : Colors.greenAccent,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          isAdopted ? "Adopted" : "Available",
                          style: TextStyle(
                            color: isAdopted ? Colors.grey : Colors.greenAccent,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  trailing: PopupMenuButton<String>(
                    color: surfaceColor,
                    icon: const Icon(Icons.more_vert, color: Colors.white),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    onSelected: (v) => _handleMenuAction(
                      context,
                      v,
                      doc.id,
                      data,
                      isAdopted,
                      svc,
                    ),
                    itemBuilder: (_) => [
                      _buildMenuItem(
                        'edit',
                        Icons.edit_outlined,
                        "Edit Details",
                      ),
                      _buildMenuItem(
                        'toggle',
                        isAdopted
                            ? Icons.check_circle_outline
                            : Icons.check_circle,
                        isAdopted ? "Mark Available" : "Mark Adopted",
                      ),
                      const PopupMenuDivider(),
                      _buildMenuItem(
                        'delete',
                        Icons.delete_outline,
                        "Delete Post",
                        isDestructive: true,
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  // --- Helpers ---

  PopupMenuItem<String> _buildMenuItem(
    String value,
    IconData icon,
    String text, {
    bool isDestructive = false,
  }) {
    return PopupMenuItem(
      value: value,
      child: Row(
        children: [
          Icon(
            icon,
            size: 20,
            color: isDestructive ? Colors.redAccent : Colors.white70,
          ),
          const SizedBox(width: 12),
          Text(
            text,
            style: TextStyle(
              color: isDestructive ? Colors.redAccent : Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleMenuAction(
    BuildContext context,
    String action,
    String id,
    Map<String, dynamic> data,
    bool isAdopted,
    PetsService svc,
  ) async {
    if (action == 'edit') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AddEditPetPage(petId: id, initial: data),
        ),
      );
    } else if (action == 'toggle') {
      await svc.updatePet(id, {'isAdopted': !isAdopted});
    } else if (action == 'delete') {
      _showDeleteConfirm(context, id, svc);
    }
  }

  void _showDeleteConfirm(BuildContext context, String id, PetsService svc) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: surfaceColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          "Delete Post?",
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          "This listing will be permanently removed.",
          style: TextStyle(color: Colors.grey),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              await svc.deletePet(id);
              if (context.mounted) Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text("Delete", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.post_add, size: 80, color: Colors.grey.shade800),
          const SizedBox(height: 16),
          const Text(
            "You haven't posted any pets yet.",
            style: TextStyle(color: Colors.grey, fontSize: 16),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddEditPetPage()),
            ),
            style: ElevatedButton.styleFrom(backgroundColor: accentColor),
            child: const Text(
              "Create First Post",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
