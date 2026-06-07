import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddResepScreen extends StatefulWidget {
  const AddResepScreen({super.key});

  @override
  State<AddResepScreen> createState() => _AddResepScreenState();
}

class _AddResepScreenState extends State<AddResepScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _bahanController = TextEditingController();
  final _langkahController = TextEditingController();
  String _selectedKategori = 'Sarapan';
  bool _isLoading = false;

  final List<String> _kategoriList = [
    'Sarapan',
    'Makan Siang',
    'Makan Malam',
    'Cemilan',
    'Minuman',
    'Lainnya',
  ];

  @override
  void dispose() {
    _namaController.dispose();
    _bahanController.dispose();
    _langkahController.dispose();
    super.dispose();
  }

  Future<void> _simpanResep() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final user = FirebaseAuth.instance.currentUser!;
      await FirebaseFirestore.instance.collection('resep').add({
        'namaResep': _namaController.text.trim(),
        'kategori': _selectedKategori,
        'bahan': _bahanController.text.trim(),
        'langkah': _langkahController.text.trim(),
        'userId': user.uid,
        'email': user.email,
        'createdAt': Timestamp.now(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Resep berhasil disimpan!'),
            backgroundColor: Color(0xFF06D6A0),
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menyimpan: $e'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF6EC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFDF6EC),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF2D2D2D)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Tambah Resep',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: Color(0xFF2D2D2D),
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Nama Resep
            _buildLabel('Nama Resep'),
            const SizedBox(height: 8),
            _buildTextField(
              controller: _namaController,
              hint: 'Contoh: Nasi Goreng Spesial',
              icon: Icons.restaurant_menu_rounded,
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return 'Nama resep tidak boleh kosong';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),

            // Kategori
            _buildLabel('Kategori'),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedKategori,
                  isExpanded: true,
                  icon: const Icon(Icons.keyboard_arrow_down_rounded,
                      color: Color(0xFFE07A5F)),
                  items: _kategoriList
                      .map((k) => DropdownMenuItem(
                            value: k,
                            child: Text(k),
                          ))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() => _selectedKategori = val);
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Bahan-bahan
            _buildLabel('Bahan-bahan'),
            const SizedBox(height: 4),
            Text(
              'Tulis setiap bahan di baris baru',
              style: TextStyle(fontSize: 12, color: Colors.grey[500]),
            ),
            const SizedBox(height: 8),
            _buildTextField(
              controller: _bahanController,
              hint: '- 200 gram nasi putih\n- 2 butir telur\n- Kecap manis secukupnya',
              icon: Icons.list_alt_rounded,
              maxLines: 5,
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return 'Bahan tidak boleh kosong';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),

            // Langkah Memasak
            _buildLabel('Langkah Memasak'),
            const SizedBox(height: 4),
            Text(
              'Tulis setiap langkah secara berurutan',
              style: TextStyle(fontSize: 12, color: Colors.grey[500]),
            ),
            const SizedBox(height: 8),
            _buildTextField(
              controller: _langkahController,
              hint:
                  '1. Panaskan minyak di wajan\n2. Tumis bawang hingga harum\n3. Masukkan nasi dan aduk rata',
              icon: Icons.format_list_numbered_rounded,
              maxLines: 7,
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return 'Langkah memasak tidak boleh kosong';
                }
                return null;
              },
            ),
            const SizedBox(height: 32),

            // Tombol Simpan
            SizedBox(
              height: 54,
              child: ElevatedButton.icon(
                onPressed: _isLoading ? null : _simpanResep,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE07A5F),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 0,
                ),
                icon: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.save_rounded),
                label: Text(
                  _isLoading ? 'Menyimpan...' : 'Simpan Resep',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) => Text(
        text,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: Color(0xFF2D2D2D),
        ),
      );

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey[400], fontSize: 13),
        prefixIcon: maxLines == 1
            ? Icon(icon, color: const Color(0xFFE07A5F))
            : Padding(
                padding: const EdgeInsets.only(bottom: 60),
                child: Icon(icon, color: const Color(0xFFE07A5F)),
              ),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey[200]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:
              const BorderSide(color: Color(0xFFE07A5F), width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
      ),
      validator: validator,
    );
  }
}