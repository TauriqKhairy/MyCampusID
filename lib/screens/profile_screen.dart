import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../database/db_helper.dart';
import '../models/user.dart';
import 'login_screen.dart';
import 'package:image_picker/image_picker.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _prodiController = TextEditingController();
  final _kelasController = TextEditingController();
  final _tahunMasukController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();

  User? _currentUser;
  bool _isLoading = true;
  bool _isEditing = false;
  bool _isSaving = false;
  String _nim = '';

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  void loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _namaController.text = prefs.getString('nama') ?? '';
      _prodiController.text = prefs.getString('prodi') ?? '';
      _kelasController.text = prefs.getString('kelas') ?? '';
      _tahunMasukController.text = prefs.getString('tahun_masuk') ?? '';
      _imagePicker; // Initialize image picker if needed for profile picture handling
    });
  }

  @override
  void dispose() {
    _namaController.dispose();
    _prodiController.dispose();
    _kelasController.dispose();
    _tahunMasukController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    setState(() => _isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final nim = prefs.getString('nim') ?? '';
      final user = await DBHelper.getUser(nim);
      final imagePath = user?.imagePath ?? '';
      if (mounted) {
        setState(() {
          _currentUser = user;
          if (user != null) {
            _namaController.text = user.nama;
            _prodiController.text = user.prodi;
            _kelasController.text = user.kelas;
            _tahunMasukController.text = user.tahunMasuk;
            _currentUser = user.copyWith(imagePath: imagePath);
          }
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;
    if (_currentUser == null) return;

    setState(() => _isSaving = true);

    try {
      final updatedUser = _currentUser!.copyWith(
        nama: _namaController.text.trim(),
        prodi: _prodiController.text.trim(),
        kelas: _kelasController.text.trim(),
        tahunMasuk: _tahunMasukController.text.trim(),
        imagePath: _currentUser!.imagePath != null &&
                _currentUser!.imagePath!.isNotEmpty
            ? _currentUser!.imagePath
            : null,
      );

      // UPDATE users SET nama=?, prodi=?, kelas=?, tahun_masuk=? WHERE nim=?
      await DBHelper.updateUser(updatedUser);

      // Update shared_preferences (nama)
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('nama', updatedUser.nama);
      await prefs.setString('image', updatedUser.imagePath ?? '');

      if (!mounted) return;

      setState(() {
        _currentUser = updatedUser;
        _isEditing = false;
        _isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error updating: $e')));
      }
    }
  }

  Future<void> _deleteAccount() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.red, size: 28),
            SizedBox(width: 10),
            Text('Delete Account'),
          ],
        ),
        content: const Text(
          'This action cannot be undone.\nYour account will be permanently deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && _currentUser != null) {
      await DBHelper.deleteUser(_currentUser!.nim);

      // Clear session → Logout
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  void _toggleEdit() {
    if (_isEditing) {
      // Cancel: restore original values
      if (_currentUser != null) {
        _namaController.text = _currentUser!.nama;
        _prodiController.text = _currentUser!.prodi;
        _kelasController.text = _currentUser!.kelas;
        _tahunMasukController.text = _currentUser!.tahunMasuk;
        _currentUser =
            _currentUser!.copyWith(imagePath: _currentUser!.imagePath);
      }
    }
    setState(() => _isEditing = !_isEditing);
  }

  Future<void> _pickImage() async {
    final picked = await _imagePicker.pickImage(source: ImageSource.gallery);

    if (picked != null) {
      setState(() {
        _currentUser = _currentUser?.copyWith(imagePath: picked.path);
      });
    }
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    bool readOnly = false,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      readOnly: readOnly || !_isEditing,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: readOnly,
        fillColor: readOnly ? Colors.grey.shade100 : null,
        suffixIcon: readOnly
            ? const Tooltip(
                message: 'NIM cannot be changed',
                child: Icon(Icons.lock_outline, size: 18, color: Colors.grey),
              )
            : null,
      ),
      style: TextStyle(color: readOnly ? Colors.grey : const Color(0xFF1A1A2E)),
      validator: validator,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_currentUser == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Profile')),
        body: const Center(child: Text('User not found')),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FF),
      appBar: AppBar(
        title: const Text('My Profile'),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: _toggleEdit,
            child: Text(
              _isEditing ? 'Cancel' : 'Edit',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Avatar header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF1565C0),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundImage: _currentUser!.imagePath != true &&
                            _currentUser!.imagePath!.isNotEmpty
                        ? FileImage(File(_currentUser!.imagePath!))
                        : null,
                    backgroundColor: Colors.white.withOpacity(0.2),
                    child: _currentUser!.imagePath == true ||
                            _currentUser!.imagePath!.isEmpty
                        ? Text(
                            _currentUser!.nama.isNotEmpty
                                ? _currentUser!.nama[0].toUpperCase()
                                : '?',
                            style: const TextStyle(
                              fontSize: 36,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(height: 8),
                  // Tombol ubah foto profil
                  if (_isEditing)
                    ElevatedButton(
                      onPressed: _pickImage,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF1565C0),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: const Text("Change Profile Picture"),
                    ),
                  const SizedBox(height: 12),
                  Text(
                    _currentUser!.nama,
                    style: const TextStyle(
                      fontSize: 20,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'NIM: ${_currentUser!.nim}',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_currentUser!.prodi} • ${_currentUser!.kelas}',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Form card
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            _isEditing ? Icons.edit : Icons.person_outline,
                            color: const Color(0xFF1565C0),
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _isEditing ? 'Edit Profile' : 'Profile Information',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A1A2E),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      // NIM - readonly
                      _buildField(
                        label: 'NIM (readonly)',
                        controller: TextEditingController(
                          text: _currentUser!.nim,
                        ),
                        icon: Icons.badge_outlined,
                        readOnly: true,
                      ),
                      const SizedBox(height: 14),
                      _buildField(
                        label: 'Full Name',
                        controller: _namaController,
                        icon: Icons.person_outline,
                        validator: (val) => (val == null || val.trim().isEmpty)
                            ? 'Name cannot be empty'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      _buildField(
                        label: 'Program Studi',
                        controller: _prodiController,
                        icon: Icons.menu_book_outlined,
                        validator: (val) => (val == null || val.trim().isEmpty)
                            ? 'Prodi cannot be empty'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      _buildField(
                        label: 'Kelas',
                        controller: _kelasController,
                        icon: Icons.class_outlined,
                        validator: (val) => (val == null || val.trim().isEmpty)
                            ? 'Kelas cannot be empty'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      _buildField(
                        label: 'Tahun Masuk',
                        controller: _tahunMasukController,
                        icon: Icons.calendar_today_outlined,
                        keyboardType: TextInputType.number,
                        validator: (val) => (val == null || val.trim().isEmpty)
                            ? 'Tahun masuk cannot be empty'
                            : null,
                      ),
                      if (_isEditing) ...[
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          onPressed: _isSaving ? null : _saveChanges,
                          icon: _isSaving
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.save_outlined),
                          label: Text(_isSaving ? 'Saving...' : 'Save Changes'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1565C0),
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Danger zone
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: Color(0xFFFFEEEE)),
              ),
              color: const Color(0xFFFFF5F5),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.warning_amber_rounded,
                          color: Colors.red,
                          size: 20,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Danger Zone',
                          style: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Deleting your account is permanent and cannot be reversed.',
                      style: TextStyle(
                        color: Color(0xFF7A2A2A),
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _deleteAccount,
                        icon: const Icon(Icons.delete_forever_outlined),
                        label: const Text('Delete My Account'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.red),
                          minimumSize: const Size.fromHeight(46),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
