import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/scraper_service.dart';
import '../services/fuzzy_match_service.dart';
import '../services/local_storage_service.dart';
import '../models/applied_job.dart';
import 'package:url_launcher/url_launcher.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final ScraperService _scraper = ScraperService();
  final FuzzyMatchService _fuzzyMatcher = FuzzyMatchService();
  
  List<NoticeItem> _allNotices = [];
  List<NoticeItem> _matchedNotices = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    
    // 1. Fetch saved applied jobs
    List<AppliedJob> savedJobs = await LocalStorageService().loadAppliedJobs();
    
    // 2. Fetch notices and results
    final notices = await _scraper.fetchNotices();
    final results = await _scraper.fetchResults();
    
    final combined = [...notices, ...results];
    
    // 3. Match using Fuzzy Matching
    List<NoticeItem> matched = [];
    for (var notice in combined) {
      final matchingJobs = _fuzzyMatcher.findMatches(notice.title, savedJobs);
      if (matchingJobs.isNotEmpty) {
        matched.add(notice);
      }
    }

    setState(() {
      _allNotices = combined;
      _matchedNotices = matched;
      _isLoading = false;
    });
  }

  void _openLink(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1B6B3A),
        automaticallyImplyLeading: false,
        title: Text('🔔 স্মার্ট নোটিফিকেশন',
            style: GoogleFonts.notoSansBengali(
                color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadData,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF1B6B3A)))
          : DefaultTabController(
              length: 2,
              child: Column(
                children: [
                  TabBar(
                    labelColor: const Color(0xFF1B6B3A),
                    unselectedLabelColor: Colors.grey,
                    indicatorColor: const Color(0xFF1B6B3A),
                    labelStyle: GoogleFonts.notoSansBengali(fontWeight: FontWeight.bold),
                    tabs: const [
                      Tab(text: 'আমার জবস (Matched)'),
                      Tab(text: 'সকল নোটিশ'),
                    ],
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        _buildList(_matchedNotices, true),
                        _buildList(_allNotices, false),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildList(List<NoticeItem> items, bool isMatchedView) {
    if (items.isEmpty) {
      return Center(
        child: Text(
          isMatchedView 
            ? 'আপনার অ্যাপ্লাই করা কোনো জবের নোটিশ বা রেজাল্ট নেই!'
            : 'কোনো নোটিশ পাওয়া যায়নি।',
          style: GoogleFonts.notoSansBengali(color: Colors.grey[600]),
          textAlign: TextAlign.center,
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return Card(
          elevation: 0,
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: Colors.grey.withOpacity(0.2)),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: CircleAvatar(
              backgroundColor: isMatchedView ? const Color(0xFF1B6B3A) : Colors.grey[300],
              child: Icon(
                item.link.contains('result') ? Icons.assignment_turned_in : Icons.notifications_active,
                color: isMatchedView ? Colors.white : Colors.grey[700],
              ),
            ),
            title: Text(
              item.title,
              style: GoogleFonts.notoSansBengali(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            subtitle: Text(
              item.link.contains('result') ? 'ফলাফল (Result)' : 'সাধারণ নোটিশ',
              style: GoogleFonts.notoSansBengali(color: Colors.grey[600], fontSize: 12),
            ),
            trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
            onTap: () => _openLink(item.link),
          ),
        );
      },
    );
  }
}
