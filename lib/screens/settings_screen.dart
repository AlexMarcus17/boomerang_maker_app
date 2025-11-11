import 'package:flutter/cupertino.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  Widget _buildTile(IconData icon, String title) {
    return Container(
      color: const Color(0xFF1C1C1E),
      child: CupertinoButton(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        onPressed: null,
        child: Row(
          children: [
            Icon(icon, color: CupertinoColors.white),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: CupertinoColors.white,
                  fontSize: 16,
                ),
              ),
            ),
            const Icon(CupertinoIcons.forward,
                color: CupertinoColors.systemGrey, size: 20),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: Color.fromARGB(255, 23, 23, 40),
      navigationBar: CupertinoNavigationBar(
        backgroundColor: CupertinoColors.black,
        border: null,
        middle: const Text(
          'Settings',
          style: TextStyle(color: CupertinoColors.white),
        ),
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => Navigator.of(context).pop(),
          child: const Icon(
            CupertinoIcons.xmark,
            color: CupertinoColors.white,
            size: 24,
          ),
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            SizedBox(height: 24),
            Expanded(
              child: ListView(
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                children: [
                  _buildTile(CupertinoIcons.mail_solid, 'Support'),
                  _buildTile(CupertinoIcons.star_fill, 'Rate the app'),
                  _buildTile(
                      CupertinoIcons.arrow_clockwise, 'Restore purchase'),
                  _buildTile(CupertinoIcons.question_circle, 'Help center'),
                  _buildTile(CupertinoIcons.doc_text, 'Terms of use'),
                  _buildTile(CupertinoIcons.doc_on_doc, 'Privacy Policy'),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(bottom: 24, top: 12),
              child: Column(
                children: [
                  Text(
                    'Loopiq v1.0.0',
                    style: TextStyle(
                      color: CupertinoColors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 16),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
