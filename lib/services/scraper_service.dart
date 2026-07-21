import 'package:http/http.dart' as http;
import 'package:html/parser.dart' as parser;

class NoticeItem {
  final String title;
  final String link;
  final String date;

  NoticeItem({required this.title, required this.link, required this.date});
}

class ScraperService {
  static const String noticesUrl = 'https://alljobs.teletalk.com.bd/general-notices';
  static const String resultsUrl = 'https://alljobs.teletalk.com.bd/results';

  Future<List<NoticeItem>> fetchNotices() async {
    return _scrapeList(noticesUrl);
  }

  Future<List<NoticeItem>> fetchResults() async {
    return _scrapeList(resultsUrl);
  }

  Future<List<NoticeItem>> _scrapeList(String url) async {
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode != 200) {
        return [];
      }

      final document = parser.parse(response.body);
      List<NoticeItem> items = [];

      // This is a generic selector, need to adjust based on actual Teletalk DOM
      // usually they use tables or lists for job items
      // Example generic selector assuming list items with links
      final elements = document.querySelectorAll('tr, .job-item, li');

      for (var element in elements) {
        final aTag = element.querySelector('a');
        if (aTag != null) {
          final title = aTag.text.trim();
          var link = aTag.attributes['href'] ?? '';
          if (link.startsWith('/')) {
            link = 'https://alljobs.teletalk.com.bd$link';
          }
          if (title.isNotEmpty && title.length > 5) {
             items.add(NoticeItem(title: title, link: link, date: 'Recent'));
          }
        }
      }
      return items;
    } catch (e) {
      print('Scraping error: $e');
      return [];
    }
  }
}
