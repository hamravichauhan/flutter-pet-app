import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../utils/cloudinary_service.dart';
import 'pets_service.dart';

class AddEditPetPage extends StatefulWidget {
  final String? petId;
  final Map<String, dynamic>? initial;

  const AddEditPetPage({super.key, this.petId, this.initial});

  @override
  State<AddEditPetPage> createState() => _AddEditPetPageState();
}

class _AddEditPetPageState extends State<AddEditPetPage> {
  final _svc = PetsService();
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();

  late final TextEditingController nameC;
  late final TextEditingController breedC;
  late final TextEditingController ageMonthsC;
  late final TextEditingController cityC;
  late final TextEditingController descC;
  late final TextEditingController phoneC;

  String _category = 'Dog';
  String _gender = 'Male';
  File? _selectedImage;
  String _existingImageUrl = "";
  bool _loading = false;
  String? _error;

  // Colors
  static const bgColor = Color(0xFF121212);
  static const surfaceColor = Color(0xFF1E1E1E);
  static const accentColor = Color(0xFF6C63FF);

  @override
  void initState() {
    super.initState();
    final i = widget.initial ?? {};
    nameC = TextEditingController(text: (i['name'] ?? '').toString());
    breedC = TextEditingController(text: (i['breed'] ?? '').toString());
    ageMonthsC = TextEditingController(text: (i['ageMonths'] ?? '').toString());
    cityC = TextEditingController(text: (i['city'] ?? '').toString());
    descC = TextEditingController(text: (i['description'] ?? '').toString());
    phoneC = TextEditingController(
      text: (i['ownerPhoneNumber'] ?? '').toString(),
    );

    _category = (i['category'] ?? 'Dog').toString();
    _gender = (i['gender'] ?? 'Male').toString();
    _existingImageUrl = (i['imageUrl'] ?? '').toString();
  }

  @override
  void dispose() {
    nameC.dispose();
    breedC.dispose();
    ageMonthsC.dispose();
    cityC.dispose();
    descC.dispose();
    phoneC.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );
    if (picked != null) setState(() => _selectedImage = File(picked.path));
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedImage == null && _existingImageUrl.isEmpty) {
      setState(() => _error = "Please select an image");
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      String finalImageUrl = _existingImageUrl;
      if (_selectedImage != null) {
        finalImageUrl = await CloudinaryService.uploadImage(_selectedImage!);
      }

      if (widget.petId == null) {
        await _svc.addPet(
          name: nameC.text.trim(),
          category: _category,
          breed: breedC.text.trim(),
          gender: _gender,
          ageMonths: int.parse(ageMonthsC.text.trim()),
          city: cityC.text.trim(),
          description: descC.text.trim(),
          ownerPhoneNumber: phoneC.text.trim(),
          imageUrl: finalImageUrl,
        );
      } else {
        await _svc.updatePet(widget.petId!, {
          'name': nameC.text.trim(),
          'category': _category,
          'breed': breedC.text.trim(),
          'gender': _gender,
          'ageMonths': int.parse(ageMonthsC.text.trim()),
          'city': cityC.text.trim(),
          'description': descC.text.trim(),
          'ownerPhoneNumber': phoneC.text.trim(),
          'imageUrl': finalImageUrl,
        });
      }

      // Safe Navigation Fix
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      setState(() => _error = "Save failed: $e");
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        title: Text(widget.petId == null ? "Post a Pet" : "Edit Post"),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: accentColor))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Image Picker Area
                    GestureDetector(
                      onTap: _pickImage,
                      child: Container(
                        height: 200,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: surfaceColor,
                          borderRadius: BorderRadius.circular(25),
                          image: (_selectedImage != null)
                              ? DecorationImage(
                                  image: FileImage(_selectedImage!),
                                  fit: BoxFit.cover,
                                )
                              : (_existingImageUrl.isNotEmpty)
                              ? DecorationImage(
                                  image: NetworkImage(_existingImageUrl),
                                  fit: BoxFit.cover,
                                )
                              : null,
                        ),
                        child:
                            (_selectedImage == null &&
                                _existingImageUrl.isEmpty)
                            ? Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: const [
                                  Icon(
                                    Icons.add_a_photo,
                                    color: accentColor,
                                    size: 40,
                                  ),
                                  SizedBox(height: 10),
                                  Text(
                                    "Upload Photo",
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                ],
                              )
                            : const SizedBox.shrink(),
                      ),
                    ),
                    const SizedBox(height: 24),

                    _buildLabel("Pet Name"),
                    _buildField(nameC, "Enter name"),

                    _buildLabel("Category"),
                    _buildChoiceRow(
                      ['Dog', 'Cat', 'Bird', 'Other'],
                      _category,
                      (v) => setState(() => _category = v),
                    ),

                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel("Age (Mo)"),
                              _buildField(ageMonthsC, "0", isNumber: true),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel("Gender"),
                              _buildChoiceRow(
                                ['Male', 'Female'],
                                _gender,
                                (v) => setState(() => _gender = v),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    _buildLabel("Breed"),
                    _buildField(breedC, "e.g. Golden Retriever"),

                    _buildLabel("Location (City)"),
                    _buildField(cityC, "e.g. Mumbai"),

                    _buildLabel("Contact Phone"),
                    _buildField(phoneC, "WhatsApp Number", isNumber: true),

                    _buildLabel("About Pet"),
                    _buildField(
                      descC,
                      "Tell us about their personality...",
                      maxLines: 4,
                    ),

                    if (_error != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Text(
                          _error!,
                          style: const TextStyle(color: Colors.redAccent),
                        ),
                      ),

                    const SizedBox(height: 30),
                    SizedBox(
                      width: double.infinity,
                      height: 60,
                      child: ElevatedButton(
                        onPressed: _save,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: accentColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        child: Text(
                          widget.petId == null ? "CREATE POST" : "UPDATE POST",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
    );
  }

  // --- Helper Widgets ---

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 16),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white70,
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _buildField(
    TextEditingController c,
    String hint, {
    bool isNumber = false,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: c,
      maxLines: maxLines,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      style: const TextStyle(color: Colors.white),
      validator: (v) => (v == null || v.trim().isEmpty) ? "Required" : null,
      decoration: InputDecoration(
        filled: true,
        fillColor: surfaceColor,
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white24),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildChoiceRow(
    List<String> options,
    String current,
    Function(String) onSelect,
  ) {
    return Wrap(
      spacing: 8,
      children: options.map((opt) {
        bool isSel = opt == current;
        return ChoiceChip(
          label: Text(opt),
          selected: isSel,
          onSelected: (_) => onSelect(opt),
          selectedColor: accentColor,
          backgroundColor: surfaceColor,
          labelStyle: TextStyle(
            color: isSel ? Colors.white : Colors.grey,
            fontWeight: FontWeight.bold,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          showCheckmark: false,
          side: BorderSide.none,
        );
      }).toList(),
    );
  }
}
