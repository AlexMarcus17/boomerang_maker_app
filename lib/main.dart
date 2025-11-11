import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:image_picker/image_picker.dart';
import 'package:overlay_support/overlay_support.dart';
import 'package:provider/provider.dart';

import 'package:videolooper/data/database_helper.dart';
import 'package:videolooper/providers/project_provider.dart';
import 'package:videolooper/screens/settings_screen.dart';
import 'package:videolooper/screens/trim_screen.dart';
import 'package:videolooper/screens/home_screen.dart';
import 'package:videolooper/screens/projects_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize database
  await DatabaseHelper.initialize();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ProjectProvider(),
      child: const OverlaySupport(
        child: CupertinoApp(
          title: 'Boomerang',
          theme: CupertinoThemeData(
            brightness: Brightness.dark,
            primaryColor: CupertinoColors.systemPink,
          ),
          home: MenuScreen(),
          debugShowCheckedModeBanner: false,
        ),
      ),
    );
  }
}

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  Future<void> _openCamera() async {
    final XFile? video = await ImagePicker().pickVideo(
      source: ImageSource.camera,
      maxDuration: const Duration(minutes: 5),
    );

    if (video != null) {
      await _createProjectFromVideo(video.path);
    }
  }

  Future<void> _createProjectFromVideo(String videoPath) async {
    try {
      // Navigate to editor screen
      Navigator.of(context).push(
        CupertinoPageRoute(
          builder: (context) => TrimScreen(file: File(videoPath)),
        ),
      );
    } catch (e) {
      toast('Failed to create project');
    }
  }

  void _onTabTapped(int index) {
    if (index == 1) {
      // Middle button (Add) - open camera
      _openCamera();
      return;
    }

    // Convert tab index to page index (skip middle button)
    int pageIndex = index > 1 ? index - 1 : index;

    setState(() {
      _currentIndex = index;
    });

    _pageController.animateToPage(
      pageIndex,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        backgroundColor: const Color(0xFF1A1A2E),
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () {
            Navigator.of(context).push(
              CupertinoPageRoute(
                builder: (context) => const SettingsPage(),
              ),
            );
          },
          child: const Icon(
            CupertinoIcons.settings,
            color: CupertinoColors.white,
            size: 27,
          ),
        ),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () {},
          child: const ImageIcon(
            AssetImage('assets/share.png'),
            color: CupertinoColors.white,
            size: 28,
          ),
        ),
        middle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Image.asset(
            'assets/logo.png',
            width: 63,
          ),
        ),
        border: const Border(
          bottom: BorderSide(
            color: Color(0xFF2A2A3E),
            width: 0.5,
          ),
        ),
      ),
      backgroundColor: const Color(0xFF1A1A2E),
      child: Column(
        children: [
          Expanded(
            child: PageView(
              controller: _pageController,
              onPageChanged: (index) {
                setState(() {
                  // Convert page index back to tab index (account for middle button)
                  _currentIndex = index == 0 ? 0 : 2;
                });
              },
              children: const [
                HomeScreen(),
                ProjectsScreen(),
              ],
            ),
          ),
          Container(
            height: 110,
            decoration: const BoxDecoration(
              color: Color.fromARGB(255, 23, 23, 40),
              border: Border(
                top: BorderSide(
                  color: Color.fromARGB(201, 68, 68, 98),
                  width: 0.5,
                ),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: CupertinoButton(
                      padding: EdgeInsets.zero,
                      onPressed: () => _onTabTapped(0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset(
                            'assets/home.png',
                            width: 24,
                            height: 24,
                            color: _currentIndex == 0
                                ? CupertinoColors.systemPink
                                : CupertinoColors.systemGrey,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Home',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                              color: _currentIndex == 0
                                  ? CupertinoColors.systemPink
                                  : CupertinoColors.systemGrey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Gradient Add Button
                  Container(
                    width: 50,
                    height: 50,
                    margin:
                        const EdgeInsets.only(left: 20, right: 20, bottom: 10),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Color.fromARGB(255, 255, 47, 116),
                          Color.fromARGB(255, 253, 116, 0),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: CupertinoButton(
                      padding: EdgeInsets.zero,
                      onPressed: () => _onTabTapped(1),
                      child: Container(
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                        ),
                        child: const ImageIcon(
                          AssetImage('assets/video.png'),
                          color: CupertinoColors.white,
                          size: 25,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: CupertinoButton(
                      padding: EdgeInsets.zero,
                      onPressed: () => _onTabTapped(2),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset(
                            'assets/download.png',
                            width: 24,
                            height: 24,
                            color: _currentIndex == 2
                                ? CupertinoColors.systemPink
                                : CupertinoColors.systemGrey,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Projects',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                              color: _currentIndex == 2
                                  ? CupertinoColors.systemPink
                                  : CupertinoColors.systemGrey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
