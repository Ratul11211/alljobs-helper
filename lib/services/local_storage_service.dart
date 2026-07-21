import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_profile.dart';
import '../models/applied_job.dart';
import '../models/note_item.dart';
import 'dart:convert';

class LocalStorageService {
  static final LocalStorageService _instance = LocalStorageService._internal();
  static const String _appliedJobsKey = 'applied_jobs';
  factory LocalStorageService() => _instance;
  LocalStorageService._internal();

  Future<void> saveProfile(UserProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    final map = profile.toMap();
    for (final entry in map.entries) {
      await prefs.setString(entry.key, entry.value);
    }
    await prefs.setBool('is_onboarded', true);

    // Sync to Firestore
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .set(map, SetOptions(merge: true));
    }
  }

  Future<UserProfile> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = UserProfile().toMap().keys;
    final map = <String, String?>{};
    for (final key in keys) {
      map[key] = prefs.getString(key);
    }
    return UserProfile.fromMap(map);
  }

  Future<void> syncFromFirestore() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    if (doc.exists && doc.data() != null) {
      final data = doc.data()!;
      final map = data.map((key, value) => MapEntry(key, value?.toString()));
      final profile = UserProfile.fromMap(map);
      await saveProfile(profile);
    }
  }

  Future<bool> isOnboarded() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('is_onboarded') ?? false;
  }

  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    await FirebaseAuth.instance.signOut();
  }
  
  // --- Applied Jobs Methods ---
  
  Future<void> saveAppliedJobs(List<AppliedJob> jobs) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = jobs.map((job) => job.toJson()).toList();
    await prefs.setString(_appliedJobsKey, jsonEncode(jsonList));
  }

  Future<List<AppliedJob>> loadAppliedJobs() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_appliedJobsKey);
    if (data == null) return [];
    try {
      final List<dynamic> jsonList = jsonDecode(data);
      return jsonList.map((json) => AppliedJob.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  // --- End Applied Jobs ---

  // --- Notes Methods ---
  static const String _notesKey = 'saved_notes';

  Future<void> saveNotes(List<NoteItem> notes) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = notes.map((note) => note.toJson()).toList();
    await prefs.setString(_notesKey, jsonEncode(jsonList));
  }

  Future<List<NoteItem>> loadNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_notesKey);
    if (data == null) return [];
    try {
      final List<dynamic> jsonList = jsonDecode(data);
      return jsonList.map((json) => NoteItem.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }
}
