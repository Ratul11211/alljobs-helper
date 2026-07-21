import 'package:string_similarity/string_similarity.dart';
import '../models/applied_job.dart';

class FuzzyMatchService {
  // A lookup table mapping common Bengali initials or short names to English codes
  static const Map<String, String> _orgDictionary = {
    'বিপিডিবি': 'BPDB',
    'বিদ্যুৎ উন্নয়ন বোর্ড': 'BPDB',
    'বাপবিবো': 'BREB',
    'পল্লী বিদ্যুতায়ন বোর্ড': 'BREB',
    'কাস্টমস': 'CUSTOMS',
    'পিএসসি': 'BPSC',
    'সরকারি কর্ম কমিশন': 'BPSC',
    'এনবিআর': 'NBR',
    'জাতীয় রাজস্ব বোর্ড': 'NBR',
    'ডিপিডিসি': 'DPDC',
    'ডেসকো': 'DESCO',
    'পেট্রোবাংলা': 'PETROBANGLA',
    'ওয়াসা': 'WASA',
  };

  /// Check if an incoming notification title matches any of the user's applied jobs
  List<AppliedJob> findMatches(String notificationTitle, List<AppliedJob> savedJobs) {
    List<AppliedJob> matches = [];
    final normalizedTitle = _normalizeString(notificationTitle);

    for (var job in savedJobs) {
      // 1. Check exact or alias matching
      if (_hasAliasMatch(normalizedTitle, job.orgCode, job.orgName)) {
        matches.add(job);
        continue;
      }

      // 2. Fallback to Fuzzy Matching
      // Using Sorensen-Dice coefficient for string similarity
      final similarity = StringSimilarity.compareTwoStrings(normalizedTitle, _normalizeString(job.orgName));
      final postSimilarity = StringSimilarity.compareTwoStrings(normalizedTitle, _normalizeString(job.postName));
      
      // If the org name is very similar or the post name is very similar
      if (similarity > 0.6 || postSimilarity > 0.7) {
        matches.add(job);
      }
    }

    return matches;
  }

  bool _hasAliasMatch(String title, String orgCode, String orgName) {
    if (title.contains(orgCode.toLowerCase())) return true;
    
    for (var entry in _orgDictionary.entries) {
      if (entry.value.toLowerCase() == orgCode.toLowerCase()) {
        if (title.contains(entry.key.toLowerCase())) {
          return true;
        }
      }
    }
    
    return false;
  }

  String _normalizeString(String input) {
    return input
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\s\u0980-\u09FF]'), '') // Keep alphanumeric and Bengali chars
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}
