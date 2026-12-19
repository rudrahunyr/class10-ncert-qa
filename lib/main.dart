// Complete Flutter code tailored to your Royal Blue theme and PDF viewer specifications
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:photo_view/photo_view.dart';
import 'package:flutter_cached_pdfview/flutter_cached_pdfview.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
   Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Class 10 Solutions Hindi Medium',
      theme: ThemeData(
        useMaterial3: true,
        primaryColor: const Color(0xFF1E88E5),
        colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF1E88E5),
            primary: const Color(0xFF1E88E5),
            secondary: const Color(0xFF4CAF50),
          ),
      ),
      darkTheme: ThemeData.dark().copyWith(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1E88E5),
          primary: const Color(0xFF1E88E5),
          secondary: const Color(0xFF4CAF50),
          brightness: Brightness.dark,
        ),
      ),
      themeMode: ThemeMode.system,
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<dynamic> subjects = [];
  bool isLoading = true;
  bool isError = false;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedData = prefs.getString('chapters_cache');

      if (cachedData != null) {
        setState(() {
          subjects = json.decode(cachedData)['subjects'];
          isLoading = false;
        });
      }

      final response = await http.get(Uri.parse(
          'https://raw.githubusercontent.com/rudrahunyr/class10-ncert/main/chapters.json'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        prefs.setString('chapters_cache', response.body);
        setState(() {
          subjects = data['subjects'];
          isLoading = false;
        });
      } else {
        setState(() {
          isError = true;
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        isLoading = false;
        if (subjects.isEmpty) isError = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Class 10 Solutions'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Theme.of(context).brightness == Brightness.dark
                ? Icons.light_mode
                : Icons.dark_mode),
            onPressed: () {}, // Handled dynamically via App theme switch
          )
        ],
      ),
      body: isLoading
          ? ListView.builder(
              itemCount: 6,
              itemBuilder: (context, index) => Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Container(
                  height: 80,
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        color: Colors.grey[300],
                      ),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 120,
                            height: 16,
                            color: Colors.grey[300],
                          ),
                          const SizedBox(height: 8),
                          Container(
                            width: 80,
                            height: 12,
                            color: Colors.grey[300],
                          ),
                        ],
                      )
                    ],
                  ),
                ),
              ),
            )
          : isError
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('Failed to load data'),
                      ElevatedButton(
                          onPressed: loadData, child: const Text('Retry'))
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: subjects.length,
                  itemBuilder: (context, index) {
                    final subject = subjects[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                          vertical: 6, horizontal: 8),
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor:
                              Color(int.parse(subject['color'].replaceFirst('#', '0xFF'))),
                          child: Icon(
                            getIcon(subject['icon']),
                            color: Colors.white,
                          ),
                        ),
                        title: Text(
                          subject['name'],
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        subtitle: Text(
                          '${subject['chaptersCount']} अध्याय',
                          style: const TextStyle(color: Colors.grey),
                        ),
                        trailing: const Icon(Icons.arrow_forward_ios,
                            size: 16, color: Colors.grey),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ChapterListScreen(
                                title: subject['name'],
                                chapters: subject['chapters'] ?? [],
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
    );
  }

  IconData getIcon(String iconName) {
    switch (iconName) {
      case 'calculate':
        return Icons.calculate;
      case 'science':
        return Icons.science;
      case 'public':
        return Icons.public;
      case 'menu_book':
        return Icons.menu_book;
      case 'language':
        return Icons.language;
      default:
        return Icons.auto_stories;
    }
  }
}

class ChapterListScreen extends StatelessWidget {
  final String title;
  final List<dynamic> chapters;

  const ChapterListScreen(
      {super.key, required this.title, required this.chapters});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: chapters.isEmpty
          ? const Center(
              child: Text('अध्याय जल्द ही उपलब्ध होंगे',
                  style: TextStyle(fontSize: 18)))
          : ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: chapters.length,
              itemBuilder: (context, index) {
                final chapter = chapters[index];
                return Card(
                  margin:
                      const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Theme.of(context).primaryColor,
                      child: Text(
                        '${chapter['number']}',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    title: Text(
                      chapter['title'],
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    trailing: FutureBuilder<bool>(
                      future: isDownloaded(chapter['pdfUrl']),
                      builder: (context, snapshot) {
                        return IconButton(
                          icon: Icon(
                            snapshot.data == true
                                ? Icons.check_circle
                                : Icons.download_for_offline,
                            color: snapshot.data == true
                                ? Colors.green
                                : Theme.of(context).primaryColor,
                          ),
                          onPressed: () {
                            if (snapshot.data != true) {
                              downloadPdf(chapter['pdfUrl'], chapter['title']);
                            }
                          },
                        );
                      },
                    ),
                    onTap: () async {
                      final url = await getPdfPath(chapter['pdfUrl']);
                      if (context.mounted) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PdfViewerScreen(
                              path: url,
                              title: chapter['title'],
                            ),
                          ),
                        );
                      }
                    },
                  ),
                );
              },
            ),
    );
  }

  Future<bool> isDownloaded(String url) async {
    final file = await getFile(url);
    return file.exists();
  }

  Future<File> getFile(String url) async {
    final appDir = await getApplicationDocumentsDirectory();
    final fileName = url.split('/').last;
    return File('${appDir.path}/$fileName');
  }

  Future<String> getPdfPath(String url) async {
    final file = await getFile(url);
    if (await file.exists()) {
      return file.path;
    }
    return url;
  }

  Future<void> downloadPdf(String url, String title) async {
    final res = await http.get(Uri.parse(url));
    if (res.statusCode == 200) {
      final file = await getFile(url);
      await file.writeAsBytes(res.bodyBytes);
    }
  }
}

class PdfViewerScreen extends StatelessWidget {
  final String path;
  final String title;

  const PdfViewerScreen({super.key, required this.path, required this.title});

  @override
  Widget build(BuildContext context) {
    if (path.startsWith('http')) {
      return Scaffold(
        appBar: AppBar(
          title: Text(title),
          backgroundColor: Theme.of(context).primaryColor,
          foregroundColor: Colors.white,
        ),
        body: PDF().fromUrl(
          path,
          placeholder: (progress) =>
              Center(child: Text('$progress %')),
          errorWidget: (error) =>
              Center(child: Text('PDF लोड करने में त्रुटि: $error')),
        ),
      );
    } else {
      return Scaffold(
        appBar: AppBar(
          title: Text(title),
          backgroundColor: Theme.of(context).primaryColor,
          foregroundColor: Colors.white,
        ),
        body: PhotoView(
          imageProvider: FileImage(File(path)),
          minScale: PhotoViewComputedScale.contained,
          maxScale: PhotoViewComputedScale.covered * 3.0,
          backgroundDecoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
          ),
        ),
      );
    }
  }
}
