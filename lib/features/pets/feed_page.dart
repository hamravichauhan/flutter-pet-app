import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../auth/auth_service.dart';
import '../../profile/profile_page.dart';
import 'add_edit_pet_page.dart';
import 'my_posts_page.dart';
import 'pet_detail_page.dart';

class FeedPage extends StatefulWidget {
  const FeedPage({super.key});

  @override
  State<FeedPage> createState() => _FeedPageState();
}

class _FeedPageState extends State<FeedPage> {
  final _searchC = TextEditingController();
  final _cityC = TextEditingController();

  String _selectedCategory = 'All';
  bool _availableOnly = false;

  // Modern Dark Theme Colors
  static const bgColor = Color(0xFF121212);
  static const surfaceColor = Color(0xFF1E1E1E);
  static const accentColor = Color(0xFF6C63FF);

  @override
  void dispose() {
    _searchC.dispose();
    _cityC.dispose();
    super.dispose();
  }

  bool _matches(Map<String, dynamic> data) {
    final name = (data['name'] ?? '').toString().toLowerCase();
    final breed = (data['breed'] ?? '').toString().toLowerCase();
    final category = (data['category'] ?? '').toString().toLowerCase();
    final city = (data['city'] ?? '').toString().toLowerCase();
    final isAdopted = (data['isAdopted'] ?? false) == true;

    if (_availableOnly && isAdopted) return false;
    if (_selectedCategory != 'All' &&
        category != _selectedCategory.toLowerCase())
      return false;

    final cityQ = _cityC.text.trim().toLowerCase();
    if (cityQ.isNotEmpty && !city.contains(cityQ)) return false;

    final q = _searchC.text.trim().toLowerCase();
    if (q.isEmpty) return true;

    return name.contains(q) ||
        breed.contains(q) ||
        city.contains(q) ||
        category.contains(q);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        centerTitle: false,
        title: const Text(
          'Find a Friend',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        actions: [
          _buildAppBarAction(
            Icons.list_alt,
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MyPostsPage()),
            ),
          ),
          _buildAppBarAction(
            Icons.person_outline,
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfilePage()),
            ),
          ),
          _buildAppBarAction(Icons.logout, () => AuthService().logout()),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: accentColor,
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddEditPetPage()),
        ),
        label: const Text(
          "Post Pet",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        icon: const Icon(Icons.add, color: Colors.white),
      ),
      body: Column(
        children: [
          // 1. Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: TextField(
              controller: _searchC,
              onChanged: (_) => setState(() {}),
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                filled: true,
                fillColor: surfaceColor,
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                hintText: "Search breeds, names...",
                hintStyle: const TextStyle(color: Colors.grey),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.tune, color: accentColor),
                  onPressed: () => _showFilterSheet(),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // 2. Category Selector
          _buildCategoryBar(),

          // 3. Main Feed
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('pets')
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: accentColor),
                  );
                }
                final docs = snap.data?.docs ?? [];
                final filtered = docs
                    .where((d) => _matches(d.data() as Map<String, dynamic>))
                    .toList();

                if (filtered.isEmpty) {
                  return _buildEmptyState();
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: filtered.length,
                  itemBuilder: (context, i) {
                    final data = filtered[i].data() as Map<String, dynamic>;
                    return _buildPetCard(filtered[i].id, data);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // --- UI Components ---

  Widget _buildAppBarAction(IconData icon, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: IconButton(
        icon: Icon(icon, color: Colors.white),
        onPressed: onTap,
      ),
    );
  }

  Widget _buildCategoryBar() {
    final categories = ['All', 'Dog', 'Cat', 'Bird', 'Rabbit'];
    return SizedBox(
      height: 60,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 15),
        itemCount: categories.length,
        itemBuilder: (context, i) {
          bool isSelected = _selectedCategory == categories[i];
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 10),
            child: ChoiceChip(
              label: Text(categories[i]),
              selected: isSelected,
              onSelected: (val) =>
                  setState(() => _selectedCategory = categories[i]),
              selectedColor: accentColor,
              backgroundColor: surfaceColor,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : Colors.grey,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              side: BorderSide.none,
              showCheckmark: false,
            ),
          );
        },
      ),
    );
  }

  Widget _buildPetCard(String id, Map<String, dynamic> data) {
    final isAdopted = (data['isAdopted'] ?? false) == true;
    final imageUrl = (data['imageUrl'] ?? '')
        .toString()
        .replaceAll('"', '')
        .trim();

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PetDetailPage(petId: id, data: data),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Column(
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(30),
                  ),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: imageUrl.startsWith('http')
                        ? Image.network(imageUrl, fit: BoxFit.cover)
                        : Container(
                            color: Colors.grey.shade900,
                            child: const Icon(
                              Icons.pets,
                              color: Colors.white24,
                              size: 50,
                            ),
                          ),
                  ),
                ),
                Positioned(
                  top: 15,
                  right: 15,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isAdopted
                          ? Colors.black54
                          : Colors.greenAccent.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      isAdopted ? "Adopted" : "Available",
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          data['name'] ?? 'Unknown',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on,
                              size: 14,
                              color: Colors.orangeAccent,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              data['city'] ?? 'Nearby',
                              style: TextStyle(color: Colors.grey.shade400),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        data['breed'] ?? '',
                        style: const TextStyle(
                          color: accentColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        "${data['ageMonths'] ?? '?'} Months",
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: surfaceColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(25),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Filters",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _cityC,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      labelText: "City",
                      labelStyle: const TextStyle(color: Colors.grey),
                      enabledBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.grey.shade800),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SwitchListTile(
                    title: const Text(
                      "Show available only",
                      style: TextStyle(color: Colors.white),
                    ),
                    value: _availableOnly,
                    activeColor: accentColor,
                    onChanged: (v) {
                      setModalState(() => _availableOnly = v);
                      setState(() => _availableOnly = v);
                    },
                  ),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: accentColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        "Apply Filters",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 80, color: Colors.grey.shade800),
          const SizedBox(height: 16),
          const Text(
            "No pets found matching your criteria",
            style: TextStyle(color: Colors.grey),
          ),
          TextButton(
            onPressed: () => setState(() {
              _searchC.clear();
              _cityC.clear();
              _selectedCategory = 'All';
            }),
            child: const Text("Reset Filters"),
          ),
        ],
      ),
    );
  }
}
