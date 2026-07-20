import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:signature/signature.dart';
import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import '../services/local_storage_service.dart';
import '../models/user_profile.dart';

class ProfileScreen extends StatefulWidget {
  final VoidCallback? onSaved;
  const ProfileScreen({super.key, this.onSaved});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  final _storage = LocalStorageService();
  bool _isLoading = true;
  bool _isSaving = false;
  late TabController _tabController;

  // Photo & Signature
  String _photoPath = '';
  String _signaturePath = '';
  final _signatureController = SignatureController(
    penStrokeWidth: 2,
    penColor: Colors.black,
    exportBackgroundColor: Colors.white,
  );

  // Personal Info
  final _nameCtrl = TextEditingController();
  final _fatherCtrl = TextEditingController();
  final _motherCtrl = TextEditingController();
  final _dobCtrl = TextEditingController();
  final _nidCtrl = TextEditingController();
  final _mobileCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _presentAddrCtrl = TextEditingController();
  final _permanentAddrCtrl = TextEditingController();
  final _districtCtrl = TextEditingController();
  String _gender = 'পুরুষ';
  String _religion = '';
  String _quota = 'সাধারণ';

  // Education
  final _sscBoardCtrl = TextEditingController();
  final _sscYearCtrl = TextEditingController();
  final _sscGpaCtrl = TextEditingController();
  final _hscBoardCtrl = TextEditingController();
  final _hscYearCtrl = TextEditingController();
  final _hscGpaCtrl = TextEditingController();
  final _degreeNameCtrl = TextEditingController();
  final _degreeInstituteCtrl = TextEditingController();
  final _degreeYearCtrl = TextEditingController();
  final _degreeResultCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final p = await _storage.loadProfile();
    setState(() {
      _nameCtrl.text = p.name;
      _fatherCtrl.text = p.fathersName;
      _motherCtrl.text = p.mothersName;
      _dobCtrl.text = p.dateOfBirth;
      _nidCtrl.text = p.nid;
      _mobileCtrl.text = p.mobile;
      _emailCtrl.text = p.email;
      _presentAddrCtrl.text = p.presentAddress;
      _permanentAddrCtrl.text = p.permanentAddress;
      _districtCtrl.text = p.district;
      _gender = p.gender.isNotEmpty ? p.gender : 'পুরুষ';
      _religion = p.religion;
      _quota = p.quota.isNotEmpty ? p.quota : 'সাধারণ';
      _photoPath = p.photoPath;
      _signaturePath = p.signaturePath;
      _sscBoardCtrl.text = p.sscBoard;
      _sscYearCtrl.text = p.sscYear;
      _sscGpaCtrl.text = p.sscGpa;
      _hscBoardCtrl.text = p.hscBoard;
      _hscYearCtrl.text = p.hscYear;
      _hscGpaCtrl.text = p.hscGpa;
      _degreeNameCtrl.text = p.degreeName;
      _degreeInstituteCtrl.text = p.degreeInstitute;
      _degreeYearCtrl.text = p.degreeYear;
      _degreeResultCtrl.text = p.degreeResult;
      _isLoading = false;
    });
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
        source: ImageSource.gallery, maxWidth: 300, maxHeight: 400);
    if (file != null) setState(() => _photoPath = file.path);
  }

  Future<void> _saveSignature() async {
    final data = await _signatureController.toPngBytes();
    if (data != null) {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/signature.png');
      await file.writeAsBytes(data);
      setState(() => _signaturePath = file.path);
      if (mounted) Navigator.pop(context);
    }
  }

  void _showSignatureDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Container(
        height: MediaQuery.of(context).size.height * 0.6,
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Text('সিগনেচার আঁকুন',
                    style: GoogleFonts.notoSansBengali(
                        fontWeight: FontWeight.bold, fontSize: 16)),
                const Spacer(),
                TextButton(
                    onPressed: () => _signatureController.clear(),
                    child: const Text('মুছুন')),
                ElevatedButton(
                  onPressed: _saveSignature,
                  style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1B6B3A),
                      foregroundColor: Colors.white),
                  child: const Text('সেভ'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(12),
                  color: Colors.white,
                ),
                child: Signature(
                  controller: _signatureController,
                  backgroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    setState(() => _isSaving = true);
    await _storage.saveProfile(UserProfile(
      name: _nameCtrl.text.trim(),
      fathersName: _fatherCtrl.text.trim(),
      mothersName: _motherCtrl.text.trim(),
      dateOfBirth: _dobCtrl.text.trim(),
      gender: _gender,
      nid: _nidCtrl.text.trim(),
      mobile: _mobileCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      presentAddress: _presentAddrCtrl.text.trim(),
      permanentAddress: _permanentAddrCtrl.text.trim(),
      district: _districtCtrl.text.trim(),
      photoPath: _photoPath,
      signaturePath: _signaturePath,
      sscBoard: _sscBoardCtrl.text.trim(),
      sscYear: _sscYearCtrl.text.trim(),
      sscGpa: _sscGpaCtrl.text.trim(),
      hscBoard: _hscBoardCtrl.text.trim(),
      hscYear: _hscYearCtrl.text.trim(),
      hscGpa: _hscGpaCtrl.text.trim(),
      degreeName: _degreeNameCtrl.text.trim(),
      degreeInstitute: _degreeInstituteCtrl.text.trim(),
      degreeYear: _degreeYearCtrl.text.trim(),
      degreeResult: _degreeResultCtrl.text.trim(),
      quota: _quota,
      religion: _religion,
    ));
    setState(() => _isSaving = false);
    widget.onSaved?.call();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('প্রোফাইল সেভ হয়েছে ✅',
              style: GoogleFonts.notoSansBengali()),
          backgroundColor: const Color(0xFF1B6B3A),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
          body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1B6B3A),
        automaticallyImplyLeading: false,
        title: Text('👤 প্রোফাইল',
            style: GoogleFonts.notoSansBengali(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.bold)),
        actions: [
          TextButton.icon(
            onPressed: _isSaving ? null : _save,
            icon: _isSaving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.save_rounded, color: Colors.white, size: 18),
            label: Text('সেভ',
                style: GoogleFonts.notoSansBengali(color: Colors.white)),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          labelStyle: GoogleFonts.notoSansBengali(fontSize: 12),
          tabs: const [
            Tab(text: 'ব্যক্তিগত'),
            Tab(text: 'শিক্ষাগত'),
            Tab(text: 'ছবি/সিগনেচার'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildPersonalTab(),
          _buildEducationTab(),
          _buildPhotoTab(),
        ],
      ),
    );
  }

  Widget _buildPersonalTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _card(children: [
            _field('নাম (বাংলায়)', _nameCtrl, required: true),
            _field('পিতার নাম', _fatherCtrl),
            _field('মাতার নাম', _motherCtrl),
            _field('জন্মতারিখ (DD/MM/YYYY)', _dobCtrl, hint: '01/01/1995'),
            _field('NID নম্বর', _nidCtrl, type: TextInputType.number),
            _field('মোবাইল (Teletalk)', _mobileCtrl,
                required: true, type: TextInputType.phone),
            _field('ইমেইল', _emailCtrl, type: TextInputType.emailAddress),
          ]),
          const SizedBox(height: 12),
          _card(children: [
            _field('বর্তমান ঠিকানা', _presentAddrCtrl, maxLines: 2),
            _field('স্থায়ী ঠিকানা', _permanentAddrCtrl, maxLines: 2),
            _field('জেলা', _districtCtrl),
          ]),
          const SizedBox(height: 12),
          _card(children: [
            _dropdownField('লিঙ্গ', _gender, ['পুরুষ', 'মহিলা', 'অন্যান্য'],
                (v) => setState(() => _gender = v!)),
            _dropdownField(
                'ধর্ম',
                _religion,
                ['ইসলাম', 'হিন্দু', 'বৌদ্ধ', 'খ্রিস্টান', 'অন্যান্য'],
                (v) => setState(() => _religion = v!)),
            _dropdownField(
                'কোটা',
                _quota,
                ['সাধারণ', 'মুক্তিযোদ্ধা', 'নারী', 'প্রতিবন্ধী', 'ক্ষুদ্র নৃগোষ্ঠী'],
                (v) => setState(() => _quota = v!)),
          ]),
        ],
      ),
    );
  }

  Widget _buildEducationTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('SSC / সমমান'),
          _card(children: [
            _field('বোর্ড', _sscBoardCtrl, hint: 'ঢাকা'),
            Row(children: [
              Expanded(child: _field('পাসের বছর', _sscYearCtrl, hint: '2015')),
              const SizedBox(width: 12),
              Expanded(child: _field('GPA', _sscGpaCtrl, hint: '5.00')),
            ]),
          ]),
          const SizedBox(height: 12),
          _sectionTitle('HSC / সমমান'),
          _card(children: [
            _field('বোর্ড', _hscBoardCtrl, hint: 'ঢাকা'),
            Row(children: [
              Expanded(child: _field('পাসের বছর', _hscYearCtrl, hint: '2017')),
              const SizedBox(width: 12),
              Expanded(child: _field('GPA', _hscGpaCtrl, hint: '5.00')),
            ]),
          ]),
          const SizedBox(height: 12),
          _sectionTitle('স্নাতক / সমমান'),
          _card(children: [
            _field('ডিগ্রি', _degreeNameCtrl, hint: 'BSc in CSE'),
            _field('প্রতিষ্ঠান', _degreeInstituteCtrl),
            Row(children: [
              Expanded(
                  child: _field('পাসের বছর', _degreeYearCtrl, hint: '2021')),
              const SizedBox(width: 12),
              Expanded(
                  child: _field('ফলাফল', _degreeResultCtrl, hint: '3.80')),
            ]),
          ]),
        ],
      ),
    );
  }

  Widget _buildPhotoTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Photo
          _card(children: [
            Text('প্রোফাইল ছবি',
                style: GoogleFonts.notoSansBengali(
                    fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 12),
            Center(
              child: GestureDetector(
                onTap: _pickPhoto,
                child: Container(
                  width: 120,
                  height: 150,
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: _photoPath.isNotEmpty
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(File(_photoPath),
                              fit: BoxFit.cover))
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_a_photo_outlined,
                                color: Colors.grey[400], size: 32),
                            const SizedBox(height: 8),
                            Text('ছবি যোগ করুন',
                                style: GoogleFonts.notoSansBengali(
                                    color: Colors.grey[500], fontSize: 12)),
                          ],
                        ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text('সর্বোচ্চ 300×400 পিক্সেল, JPG/PNG',
                textAlign: TextAlign.center,
                style: GoogleFonts.notoSansBengali(
                    fontSize: 11, color: Colors.grey[500])),
          ]),
          const SizedBox(height: 12),

          // Signature
          _card(children: [
            Text('সিগনেচার',
                style: GoogleFonts.notoSansBengali(
                    fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 12),
            Center(
              child: GestureDetector(
                onTap: _showSignatureDialog,
                child: Container(
                  width: double.infinity,
                  height: 100,
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: _signaturePath.isNotEmpty
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(File(_signaturePath),
                              fit: BoxFit.contain))
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.draw_outlined,
                                color: Colors.grey[400], size: 28),
                            const SizedBox(height: 8),
                            Text('সিগনেচার আঁকুন',
                                style: GoogleFonts.notoSansBengali(
                                    color: Colors.grey[500], fontSize: 12)),
                          ],
                        ),
                ),
              ),
            ),
            if (_signaturePath.isNotEmpty)
              TextButton.icon(
                onPressed: _showSignatureDialog,
                icon: const Icon(Icons.edit, size: 16),
                label: Text('পুনরায় আঁকুন',
                    style: GoogleFonts.notoSansBengali(fontSize: 12)),
              ),
          ]),
        ],
      ),
    );
  }

  Widget _card({required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 3)),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(title,
          style: GoogleFonts.notoSansBengali(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: const Color(0xFF1B6B3A))),
    );
  }

  Widget _field(String label, TextEditingController ctrl,
      {bool required = false,
      String? hint,
      TextInputType? type,
      int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Text(label,
                style: GoogleFonts.notoSansBengali(
                    fontWeight: FontWeight.w500, fontSize: 13)),
            if (required)
              const Text(' *', style: TextStyle(color: Colors.red)),
          ]),
          const SizedBox(height: 5),
          TextField(
            controller: ctrl,
            keyboardType: type,
            maxLines: maxLines,
            style: GoogleFonts.notoSansBengali(fontSize: 14),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: Colors.grey[400], fontSize: 13),
              filled: true,
              fillColor: Colors.grey[50],
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: Colors.grey[300]!)),
              focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide:
                      const BorderSide(color: Color(0xFF1B6B3A), width: 2)),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dropdownField(String label, String value, List<String> options,
      ValueChanged<String?> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: GoogleFonts.notoSansBengali(
                  fontWeight: FontWeight.w500, fontSize: 13)),
          const SizedBox(height: 5),
          DropdownButtonFormField<String>(
            value: options.contains(value) ? value : options.first,
            onChanged: onChanged,
            items: options
                .map((o) => DropdownMenuItem(
                    value: o,
                    child: Text(o,
                        style: GoogleFonts.notoSansBengali(fontSize: 14))))
                .toList(),
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.grey[50],
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: Colors.grey[300]!)),
              focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide:
                      const BorderSide(color: Color(0xFF1B6B3A), width: 2)),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
          ),
        ],
      ),
    );
  }
}
