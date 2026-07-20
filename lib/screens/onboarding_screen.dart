import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/local_storage_service.dart';
import '../models/user_profile.dart';
import 'home_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _storage = LocalStorageService();
  final _pageController = PageController();
  int _currentPage = 0;

  // Controllers
  final _nameCtrl = TextEditingController();
  final _fatherCtrl = TextEditingController();
  final _motherCtrl = TextEditingController();
  final _dobCtrl = TextEditingController();
  final _nidCtrl = TextEditingController();
  final _mobileCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();

  String _gender = 'পুরুষ';

  bool _isSaving = false;

  Future<void> _finish() async {
    if (_nameCtrl.text.trim().isEmpty || _mobileCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('নাম এবং মোবাইল নম্বর আবশ্যক')),
      );
      return;
    }
    setState(() => _isSaving = true);
    final profile = UserProfile(
      name: _nameCtrl.text.trim(),
      fathersName: _fatherCtrl.text.trim(),
      mothersName: _motherCtrl.text.trim(),
      dateOfBirth: _dobCtrl.text.trim(),
      gender: _gender,
      nid: _nidCtrl.text.trim(),
      mobile: _mobileCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      presentAddress: _addressCtrl.text.trim(),
    );
    await _storage.saveProfile(profile);
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (_) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F3D22),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.work_rounded,
                        color: Color(0xFF1B6B3A), size: 40),
                  ),
                  const SizedBox(height: 12),
                  Text('Alljobs Helper',
                      style: GoogleFonts.notoSansBengali(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('আপনার তথ্য একবার দিন, বারবার আবেদন করুন সহজে',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.notoSansBengali(
                          color: Colors.white70, fontSize: 13)),
                ],
              ),
            ),

            // Form
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('আপনার প্রোফাইল তৈরি করুন',
                          style: GoogleFonts.notoSansBengali(
                              fontSize: 18, fontWeight: FontWeight.bold,
                              color: const Color(0xFF1B6B3A))),
                      const SizedBox(height: 6),
                      Text('এই তথ্যগুলো সরকারি চাকরির ফর্মে auto-fill হবে',
                          style: GoogleFonts.notoSansBengali(
                              fontSize: 13, color: Colors.grey[600])),
                      const SizedBox(height: 24),

                      _buildField('নাম (বাংলায়)', _nameCtrl, required: true),
                      _buildField('পিতার নাম', _fatherCtrl),
                      _buildField('মাতার নাম', _motherCtrl),
                      _buildField('জন্মতারিখ (DD/MM/YYYY)', _dobCtrl,
                          hint: '01/01/1995'),
                      _buildField('NID নম্বর', _nidCtrl,
                          keyboardType: TextInputType.number),
                      _buildField('মোবাইল নম্বর (Teletalk)', _mobileCtrl,
                          required: true,
                          keyboardType: TextInputType.phone,
                          hint: '01500000000'),
                      _buildField('ইমেইল', _emailCtrl,
                          keyboardType: TextInputType.emailAddress),
                      _buildField('বর্তমান ঠিকানা', _addressCtrl, maxLines: 3),

                      // Gender
                      const SizedBox(height: 8),
                      Text('লিঙ্গ',
                          style: GoogleFonts.notoSansBengali(
                              fontWeight: FontWeight.w500)),
                      const SizedBox(height: 8),
                      Row(
                        children: ['পুরুষ', 'মহিলা', 'অন্যান্য'].map((g) {
                          return Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _gender = g),
                              child: Container(
                                margin: const EdgeInsets.only(right: 8),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10),
                                decoration: BoxDecoration(
                                  color: _gender == g
                                      ? const Color(0xFF1B6B3A)
                                      : Colors.grey[100],
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: _gender == g
                                        ? const Color(0xFF1B6B3A)
                                        : Colors.grey[300]!,
                                  ),
                                ),
                                child: Text(g,
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.notoSansBengali(
                                        color: _gender == g
                                            ? Colors.white
                                            : Colors.black87,
                                        fontWeight: FontWeight.w500)),
                              ),
                            ),
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: 32),

                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: _isSaving ? null : _finish,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1B6B3A),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14)),
                          ),
                          child: _isSaving
                              ? const CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2)
                              : Text('শুরু করুন →',
                                  style: GoogleFonts.notoSansBengali(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField(String label, TextEditingController ctrl,
      {bool required = false,
      String? hint,
      TextInputType? keyboardType,
      int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(label,
                  style: GoogleFonts.notoSansBengali(
                      fontWeight: FontWeight.w500, fontSize: 14)),
              if (required)
                const Text(' *',
                    style: TextStyle(color: Colors.red, fontSize: 14)),
            ],
          ),
          const SizedBox(height: 6),
          TextField(
            controller: ctrl,
            keyboardType: keyboardType,
            maxLines: maxLines,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: Colors.grey[400], fontSize: 13),
              filled: true,
              fillColor: Colors.grey[50],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide:
                    const BorderSide(color: Color(0xFF1B6B3A), width: 2),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }
}
