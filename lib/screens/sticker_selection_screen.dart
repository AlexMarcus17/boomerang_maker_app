import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:videolooper/models/project.dart';

class StickerPath {
  final String path;
  final bool isCustom;

  StickerPath({required this.path, required this.isCustom});
}

class StickerSelectionScreen extends StatelessWidget {
  const StickerSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: const Color.fromARGB(255, 8, 13, 39),
      navigationBar: CupertinoNavigationBar(
        backgroundColor: const Color.fromARGB(255, 8, 13, 39),
        border: null,
        middle: const Text(
          'Stickers',
          style: TextStyle(
            color: CupertinoColors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          child: const Icon(
            CupertinoIcons.xmark,
            color: CupertinoColors.white,
            size: 24,
          ),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        trailing: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: () async {
              final picker = ImagePicker();
              final pickedFile =
                  await picker.pickImage(source: ImageSource.gallery);

              if (pickedFile != null) {
                // Get app directory
                final appDir = await getApplicationDocumentsDirectory();

                // Unique filename
                final fileName =
                    "${DateTime.now().millisecondsSinceEpoch}_${pickedFile.name}";

                final permanentPath = '${appDir.path}/$fileName';

                // Copy file into app directory
                await File(pickedFile.path).copy(permanentPath);

                // Return the path to previous screen
                Navigator.of(context)
                    .pop(StickerPath(path: permanentPath, isCustom: true));
              } else {
                Navigator.of(context).pop();
              }
            },
            child: Container(
              width: 80,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFF9500), Color(0xFFFF3B30)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Center(
                child: FittedBox(
                  child: Text(
                    'Import',
                    style: TextStyle(
                      color: CupertinoColors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.0,
            ),
            itemCount: stickerPaths.length,
            itemBuilder: (context, index) {
              final stickerPath = stickerPaths[index];
              return GestureDetector(
                onTap: () {
                  Navigator.of(context)
                      .pop(StickerPath(path: stickerPath, isCustom: false));
                },
                child: Container(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(11),
                    child: Image.asset(
                      stickerPath,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: const Color.fromARGB(100, 255, 255, 255),
                          child: const Icon(
                            CupertinoIcons.photo,
                            color: CupertinoColors.white,
                            size: 40,
                          ),
                        );
                      },
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
