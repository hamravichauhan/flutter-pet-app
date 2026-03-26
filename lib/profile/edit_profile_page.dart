import 'package:flutter/material.dart';
import '../features/auth/auth_service.dart';

class EditProfilePage extends StatefulWidget {
  final String initialName;
  final String initialPhone;

  const EditProfilePage({
    super.key,
    required this.initialName,
    required this.initialPhone,
  });

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _auth = AuthService();
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController nameC;
  late final TextEditingController phoneC;

  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    nameC = TextEditingController(text: widget.initialName);
    phoneC = TextEditingController(text: widget.initialPhone);
  }

  @override
  void dispose() {
    nameC.dispose();
    phoneC.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await _auth.updateProfile(name: nameC.text, phoneNumber: phoneC.text);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Profile")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: nameC,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? "Required" : null,
                decoration: const InputDecoration(
                  labelText: "Name",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: phoneC,
                keyboardType: TextInputType.phone,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return "Required";
                  final digits = v.replaceAll(RegExp(r'[^0-9]'), '');
                  if (digits.length < 8) return "Enter valid phone";
                  return null;
                },
                decoration: const InputDecoration(
                  labelText: "Phone (WhatsApp)",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              if (_error != null)
                Text(_error!, style: const TextStyle(color: Colors.red)),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _save,
                  child: _loading
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text("Save"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
