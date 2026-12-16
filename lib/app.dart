import 'package:flutter/material.dart';

import 'features/chapters/presentation/pages/chapters_page.dart';
import 'features/home/presentation/pages/home_page.dart';
import 'features/research_data/presentation/pages/research_data_page.dart';
import 'features/research_images/presentation/pages/gallery_page.dart';

class SkripsiApp extends StatelessWidget {
  const SkripsiApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Catatan Skripsi',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
        home: const MainShell(),
      );
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  static const _pages = <Widget>[
    HomePage(),
    ChaptersPage(),
    ResearchDataPage(),
    GalleryPage(),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
        body: IndexedStack(index: _index, children: _pages),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _index,
          type: BottomNavigationBarType.fixed,
          onTap: (i) => setState(() => _index = i),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.dashboard_outlined), activeIcon: Icon(Icons.dashboard), label: 'Beranda'),
            BottomNavigationBarItem(icon: Icon(Icons.menu_book_outlined), activeIcon: Icon(Icons.menu_book), label: 'Sub-Bab'),
            BottomNavigationBarItem(icon: Icon(Icons.science_outlined), activeIcon: Icon(Icons.science), label: 'Data Riset'),
            BottomNavigationBarItem(icon: Icon(Icons.photo_library_outlined), activeIcon: Icon(Icons.photo_library), label: 'Galeri'),
          ],
        ),
      );
}
