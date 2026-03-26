import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'favorites_service.dart';
import 'pet_detail_page.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  bool _hasValidUrl(String url) =>
      url.startsWith('http://') || url.startsWith('https://');

  @override
  Widget build(BuildContext context) {
    final favSvc = FavoritesService();

    return Scaffold(
      appBar: AppBar(title: const Text("Favorites")),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: favSvc.favoritesStream(),
        builder: (context, favSnap) {
          if (favSnap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (favSnap.hasError) {
            return Center(child: Text("Error: ${favSnap.error}"));
          }

          final favDocs = favSnap.data?.docs ?? [];
          if (favDocs.isEmpty) {
            return const Center(child: Text("No favorites yet ❤️"));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: favDocs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final fav = favDocs[i].data();
              final petRef = fav['petRef'] as DocumentReference?;

              if (petRef == null) {
                return const Card(
                  child: ListTile(title: Text("Missing pet reference")),
                );
              }

              return StreamBuilder<DocumentSnapshot>(
                stream: petRef.snapshots(),
                builder: (context, petSnap) {
                  if (!petSnap.hasData) {
                    return const Card(
                      child: ListTile(title: Text("Loading...")),
                    );
                  }
                  if (!petSnap.data!.exists) {
                    return Card(
                      child: ListTile(
                        title: const Text("Pet removed"),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => favDocs[i].reference.delete(),
                        ),
                      ),
                    );
                  }

                  final petId = petSnap.data!.id;
                  final data = petSnap.data!.data() as Map<String, dynamic>;

                  final name = (data['name'] ?? 'Unknown').toString();
                  final city = (data['city'] ?? '').toString();
                  final isAdopted = (data['isAdopted'] ?? false) == true;

                  final rawImg = (data['imageUrl'] ?? '').toString().trim();
                  final imageUrl = rawImg.replaceAll('"', '').trim();
                  final hasImg = imageUrl.isNotEmpty && _hasValidUrl(imageUrl);

                  return Card(
                    child: ListTile(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                PetDetailPage(petId: petId, data: data),
                          ),
                        );
                      },
                      leading: CircleAvatar(
                        radius: 24,
                        backgroundColor: Colors.grey.shade200,
                        backgroundImage: hasImg ? NetworkImage(imageUrl) : null,
                        child: !hasImg ? const Icon(Icons.pets) : null,
                      ),
                      title: Text(
                        name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        city.isNotEmpty ? city : "—",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: isAdopted
                                  ? Colors.grey.shade300
                                  : Colors.green.shade100,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(isAdopted ? "Adopted" : "Available"),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: const Icon(Icons.favorite, color: Colors.red),
                            onPressed: () => favSvc.toggleFavorite(petId),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
