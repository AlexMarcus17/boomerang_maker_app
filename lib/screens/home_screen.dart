import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lottie/lottie.dart';
import 'package:overlay_support/overlay_support.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:videolooper/screens/trim_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _createProject(BuildContext context) async {
    try {
      //permission
      final status = await Permission.storage.request();
      if (status.isGranted) {
        final XFile? video = await ImagePicker().pickVideo(
          source: ImageSource.gallery,
          maxDuration: const Duration(minutes: 5),
        );

        if (video != null) {
          await _createProjectFromVideo(video.path, context);
        }
      } else {
        toast('Permission denied');
      }
    } catch (e) {
      toast('Failed to select video from gallery');
    }
  }

  Future<void> _createProjectFromVideo(
      String videoPath, BuildContext context) async {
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

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      child: SafeArea(
        bottom: false,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 20, right: 20),
                child: Image.asset(
                  'assets/card.png',
                  width: double.infinity,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Create new\nboomerang video',
                style: TextStyle(
                  fontSize: 24,
                  color: CupertinoColors.white,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Lottie.asset(
                'assets/arrow.json',
                width: 100,
                height: 100,
              ),
              const SizedBox(height: 16),
              Container(
                width: 250,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color.fromARGB(255, 255, 47, 116),
                      Color.fromARGB(255, 253, 116, 0),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: CupertinoButton(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 0, vertical: 10),
                  onPressed: () => _createProject(context),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(
                        'assets/button.png',
                        width: 28,
                        height: 28,
                        color: CupertinoColors.white,
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Create Project',
                        style: TextStyle(
                          color: CupertinoColors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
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
    );
  }
}
