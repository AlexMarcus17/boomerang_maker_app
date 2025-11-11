import 'dart:io';

import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:flutter/services.dart';
import 'package:overlay_support/overlay_support.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:path/path.dart' as p;
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:path_provider/path_provider.dart';
import 'package:videolooper/models/project.dart';

const String iosAd = 'ca-app-pub-5871392806321346/9570777763';
const String androidAd = 'ca-app-pub-5871392806321346/1744807376';

class Utils {
  static Future<String> removeAudioFromVideo(String inputPath) async {
    final appDocDir = await getApplicationDocumentsDirectory();
    final outputPath = p.join(
      appDocDir.path,
      'no_audio_${DateTime.now().millisecondsSinceEpoch}.mp4',
    );

    final ffmpegCommand = '-i "$inputPath" -c copy -an "$outputPath"';

    final session = await FFmpegKit.execute(ffmpegCommand);
    final returnCode = await session.getReturnCode();

    if (returnCode != null && returnCode.isValueSuccess()) {
      return outputPath;
    } else {
      final logs = await session.getAllLogsAsString();
      throw Exception('FFmpeg remove audio failed: $logs');
    }
  }

  static Future<String> generateReversedVideo(String inputPath) async {
    final appDocDir = await getApplicationDocumentsDirectory();
    final outputPath = p.join(
      appDocDir.path,
      'reversed_${DateTime.now().millisecondsSinceEpoch}.mp4',
    );

    final ffmpegCommand =
        '-i "$inputPath" -vf reverse -af areverse "$outputPath"';

    final session = await FFmpegKit.execute(ffmpegCommand);
    final returnCode = await session.getReturnCode();

    if (returnCode != null && returnCode.isValueSuccess()) {
      return outputPath;
    } else {
      final logs = await session.getAllLogsAsString();
      throw Exception('FFmpeg reverse failed: $logs');
    }
  }

  static Future<String> generateBoomerangVideo(
    String forwardPath,
    String backwardPath,
  ) async {
    final appDocDir = await getApplicationDocumentsDirectory();
    final outputPath = p.join(
      appDocDir.path,
      'boomerang_${DateTime.now().millisecondsSinceEpoch}.mp4',
    );

    final ffmpegCommand =
        '-i "$forwardPath" -i "$backwardPath" -filter_complex "[0:v][1:v]concat=n=2:v=1:a=0" -an "$outputPath"';

    final session = await FFmpegKit.execute(ffmpegCommand);
    final returnCode = await session.getReturnCode();

    if (returnCode != null && returnCode.isValueSuccess()) {
      return outputPath;
    } else {
      final logs = await session.getAllLogsAsString();
      print(logs);
      throw Exception('FFmpeg failed: $logs');
    }
  }

  static Future<String> generatePingpongVideo(
      String forwardPath, String backwardPath) async {
    final appDocDir = await getApplicationDocumentsDirectory();
    final outputPath = p.join(
      appDocDir.path,
      'pingpong_${DateTime.now().millisecondsSinceEpoch}.mp4',
    );

    // Complex filter to create the pingpong effect:
    // 1. Full forward video
    // 2. First 0.3 seconds of backward video
    // 3. Last 0.3 seconds of forward video
    // 4. Full backward video
    final ffmpegCommand = '-i "$forwardPath" -i "$backwardPath" '
        '-filter_complex "'
        '[0:v]copy[forward_full];' // Full forward video
        '[1:v]trim=start=0:duration=0.3[backward_start];' // First 0.3s of backward
        '[0:v]reverse,trim=start=0:duration=0.3,reverse[forward_end];' // Last 0.3s of forward
        '[1:v]copy[backward_full];' // Full backward video
        '[forward_full][backward_start][forward_end][backward_full]concat=n=4:v=1:a=0'
        '" -an "$outputPath"';

    final session = await FFmpegKit.execute(ffmpegCommand);
    final returnCode = await session.getReturnCode();

    if (returnCode != null && returnCode.isValueSuccess()) {
      return outputPath;
    } else {
      final logs = await session.getAllLogsAsString();
      throw Exception('FFmpeg failed: $logs');
    }
  }

  static void shareApp() {
    const String iosLink = 'https://apps.apple.com/app/id6747741638';
    const String androidLink =
        'https://play.google.com/store/apps/details?id=com.alphasoftlabs.imageresizer';

    final String appLink = Platform.isIOS ? iosLink : androidLink;

    Share.share(appLink);
  }

  static void contactUs() async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: 'alphasoftgames@gmail.com',
    );

    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri, mode: LaunchMode.externalApplication);
    } else {
      toast("Failed to open email");
    }
  }

  static void showPrivacyPolicy() async {
    try {
      launchUrl(
        Uri.parse(
            'https://www.termsfeed.com/live/6112eb03-5845-460c-a38f-e4e3f2cdf2c0'),
        mode: LaunchMode.externalApplication,
      );
    } catch (e) {
      toast("Failed to open privacy policy");
    }
  }

  static void showOtherApps() async {
    const String iosUrl = 'https://apps.apple.com/developer/id1748638642';
    const String androidUrl =
        'https://play.google.com/store/apps/developer?id=AlphaSoftGames';

    final Uri rateUri = Uri.parse(
      Platform.isIOS ? iosUrl : androidUrl,
    );

    if (await canLaunchUrl(rateUri)) {
      await launchUrl(rateUri);
    } else {
      toast("Failed to open other apps");
    }
  }

  static void helpCenter() async {
    try {
      await launchUrl(
        Uri.parse('https://gamesupport.netlify.app/'),
        mode: LaunchMode.externalApplication,
      );
    } catch (e) {
      toast("Failed to open help center");
    }
  }

  /// Share a video file
  static Future<void> shareVideo(String videoPath) async {
    try {
      await Share.shareXFiles([XFile(videoPath)]);
    } catch (e) {
      toast("Failed to share video");
    }
  }

  /// Generates the final video with all project elements
  static Future<String> generateFinalVideo(
    Project project, {
    String? capturedOverlayPath,
    Function(double)? onProgress,
  }) async {
    final appDocDir = await getApplicationDocumentsDirectory();
    final exportsDir = Directory(p.join(appDocDir.path, 'exports'));
    if (!await exportsDir.exists()) {
      await exportsDir.create(recursive: true);
    }

    final outputPath = p.join(
      exportsDir.path,
      'export_${DateTime.now().millisecondsSinceEpoch}.mp4',
    );

    // Step 1: Create base video with speed and loop count (preserving original dimensions)
    onProgress?.call(0.1);
    final baseVideoPath =
        await _createBaseVideoWithOriginalAspectRatio(project);

    // Step 2: Apply overlay if exists
    onProgress?.call(0.3);
    final overlayVideoPath = await _applyOverlay(baseVideoPath, project);

    // Step 3: Apply text and sticker overlays
    onProgress?.call(0.5);
    final textStickerVideoPath = await _addTextAndStickerOverlay(
      overlayVideoPath,
      project,
      capturedOverlayPath: capturedOverlayPath,
    );

    // Step 4: Add music if exists
    onProgress?.call(0.9);
    await _addMusicToVideo(textStickerVideoPath, project, outputPath);

    // Clean up temporary files
    await _cleanupTempFiles(
        [baseVideoPath, overlayVideoPath, textStickerVideoPath]);

    onProgress?.call(1.0);
    return outputPath;
  }

  /// Create base video with speed and loop count (preserving original dimensions)
  static Future<String> _createBaseVideoWithOriginalAspectRatio(
      Project project) async {
    final appDocDir = await getApplicationDocumentsDirectory();
    final tempPath = p.join(
      appDocDir.path,
      'temp_base_${DateTime.now().millisecondsSinceEpoch}.mp4',
    );

    // Get the correct video path based on loop type
    String inputVideoPath;
    switch (project.loopType) {
      case LoopType.forward:
        inputVideoPath = project.videoPath;
        break;
      case LoopType.backward:
        inputVideoPath = project.reversedVideoPath;
        break;
      case LoopType.pingpong:
        inputVideoPath = project.pingpongVideoPath;
        break;
      case LoopType.boomerang:
        inputVideoPath = project.boomerangVideoPath;
        break;
    }

    // Create filters - no aspect ratio cropping, use original video dimensions
    List<String> filters = [];

    // Skip aspect ratio cropping since we want to preserve original video dimensions
    // Only apply speed and loop modifications

    // Apply speed if different from 1.0
    if (project.loopSpeed != 1.0) {
      filters.add('setpts=${1.0 / project.loopSpeed}*PTS');
    }

    // Apply loop count - repeat the video multiple times
    if (project.loopTimes > 1) {
      // Create multiple inputs of the same video and concatenate them
      String concatInputs = '';
      for (int i = 0; i < project.loopTimes; i++) {
        concatInputs += '-i "$inputVideoPath" ';
      }

      // Create the concat filter with proper output labeling
      String concatFilter = '';
      for (int i = 0; i < project.loopTimes; i++) {
        concatFilter += '[$i:v]';
      }
      concatFilter += 'concat=n=${project.loopTimes}:v=1:a=0[outv]';

      // Only apply additional filters if they exist
      if (filters.isNotEmpty) {
        final cropFilters = filters.join(',');
        final ffmpegCommand =
            '$concatInputs-filter_complex "$concatFilter;[outv]$cropFilters" -c:v libx264 -preset fast -crf 23 "$tempPath"';

        final session = await FFmpegKit.execute(ffmpegCommand);
        final returnCode = await session.getReturnCode();

        if (returnCode != null && ReturnCode.isSuccess(returnCode)) {
          return tempPath;
        } else {
          final logs = await session.getAllLogsAsString();
          throw Exception('Failed to create looped base video: $logs');
        }
      } else {
        // No additional filters, but concat still requires re-encoding
        final ffmpegCommand =
            '$concatInputs-filter_complex "$concatFilter" -map "[outv]" -c:v libx264 -preset fast -crf 23 "$tempPath"';

        final session = await FFmpegKit.execute(ffmpegCommand);
        final returnCode = await session.getReturnCode();

        if (returnCode != null && ReturnCode.isSuccess(returnCode)) {
          return tempPath;
        } else {
          final logs = await session.getAllLogsAsString();
          throw Exception('Failed to create looped base video: $logs');
        }
      }
    } else {
      // Single loop, apply filters normally
      if (filters.isNotEmpty) {
        // Has filters, use filter_complex
        final filterComplex = filters.join(',');
        final ffmpegCommand =
            '-i "$inputVideoPath" -filter_complex "$filterComplex" -c:v libx264 -preset fast -crf 23 "$tempPath"';

        final session = await FFmpegKit.execute(ffmpegCommand);
        final returnCode = await session.getReturnCode();

        if (returnCode != null && ReturnCode.isSuccess(returnCode)) {
          return tempPath;
        } else {
          final logs = await session.getAllLogsAsString();
          throw Exception('Failed to create base video: $logs');
        }
      } else {
        // No filters, just copy the video without re-encoding
        final ffmpegCommand = '-i "$inputVideoPath" -c copy "$tempPath"';

        final session = await FFmpegKit.execute(ffmpegCommand);
        final returnCode = await session.getReturnCode();

        if (returnCode != null && ReturnCode.isSuccess(returnCode)) {
          return tempPath;
        } else {
          final logs = await session.getAllLogsAsString();
          throw Exception('Failed to create base video: $logs');
        }
      }
    }
  }

  /// Extract asset to temporary file for FFmpeg processing
  static Future<Uint8List?> _extractAssetToTempFile(
      String assetPath, String tempPath) async {
    try {
      final ByteData data = await rootBundle.load(assetPath);
      final Uint8List bytes = data.buffer.asUint8List();
      final file = File(tempPath);
      await file.writeAsBytes(bytes);
      return bytes;
    } catch (e) {
      print('Failed to extract asset $assetPath: $e');
      return null;
    }
  }

  static Future<String> _applyOverlay(String inputPath, Project project) async {
    if (project.overlay == OverlayType.none) {
      return inputPath;
    }
    final appDocDir = await getApplicationDocumentsDirectory();
    final tempPath = p.join(
      appDocDir.path,
      'tempoverlay${DateTime.now().millisecondsSinceEpoch}.mp4',
    );
    final overlayAssetPath = project.overlayPath;
    final overlayFileName = p.basename(overlayAssetPath);
    final tempOverlayPath = p.join(
      appDocDir.path,
      'tempoverlay${DateTime.now().millisecondsSinceEpoch}_$overlayFileName',
    );
    try {
      final overlayBytes =
          await _extractAssetToTempFile(overlayAssetPath, tempOverlayPath);
      if (overlayBytes == null) {
        print('Failed to extract overlay asset: $overlayAssetPath');
        return inputPath;
      }
      // final ffmpegCommand = '-i "$inputPath" -i "$tempOverlayPath" '
      //     '-filter_complex "[1:v]scale=iw:ih:force_original_aspect_ratio=0[ovrl];[0:v][ovrl]overlay=0:0:format=auto" '
      //     '-c:v libx264 -preset ultrafast -crf 23 -pix_fmt yuv420p "$tempPath"';

      final ffmpegCommand = '-i "$inputPath" -i "$tempOverlayPath" '
          '-filter_complex "[1:v][0:v]scale=w=rw:h=rh[ovrl];[0:v][ovrl]overlay=0:0:format=auto" '
          '-c:v libx264 -preset ultrafast -crf 23 -pix_fmt yuv420p "$tempPath"';
      final session = await FFmpegKit.execute(ffmpegCommand);
      final returnCode = await session.getReturnCode();
      try {
        final tempOverlayFile = File(tempOverlayPath);
        if (await tempOverlayFile.exists()) {
          await tempOverlayFile.delete();
        }
      } catch (e) {
        print('Failed to clean up temp overlay file: $e');
      }
      if (returnCode != null && returnCode.isValueSuccess()) {
        return tempPath;
      } else {
        final logs = await session.getAllLogsAsString();
        throw Exception('Failed to apply overlay: $logs');
      }
    } catch (e) {
      print('Error applying overlay: $e');
      return inputPath;
    }
  }

  /// Add text and sticker overlays by capturing the UI as a single PNG
  static Future<String> _addTextAndStickerOverlay(
      String inputPath, Project project,
      {String? capturedOverlayPath}) async {
    if (project.texts.isEmpty && project.stickers.isEmpty) {
      return inputPath; // No text or stickers to add
    }

    if (capturedOverlayPath == null ||
        !await File(capturedOverlayPath).exists()) {
      return inputPath; // No captured overlay to apply
    }

    final appDocDir = await getApplicationDocumentsDirectory();
    final tempPath = p.join(
      appDocDir.path,
      'temp_text_sticker_${DateTime.now().millisecondsSinceEpoch}.mp4',
    );

    try {
      // final ffmpegCommand = '-i "$inputPath" -i "$capturedOverlayPath" '
      //     '-filter_complex "[1:v]scale=iw:ih:force_original_aspect_ratio=0[ovrl];[0:v][ovrl]overlay=0:0:format=auto" '
      //     '-c:v libx264 -preset ultrafast -crf 23 -pix_fmt yuv420p "$tempPath"';

      final ffmpegCommand = '-i "$inputPath" -i "$capturedOverlayPath" '
          '-filter_complex "[1:v][0:v]scale=w=rw:h=rh[ovrl];[0:v][ovrl]overlay=0:0:format=auto" '
          '-c:v libx264 -preset ultrafast -crf 23 -pix_fmt yuv420p "$tempPath"';

      final session = await FFmpegKit.execute(ffmpegCommand);
      final returnCode = await session.getReturnCode();

      if (returnCode != null && returnCode.isValueSuccess()) {
        return tempPath;
      } else {
        final logs = await session.getAllLogsAsString();
        throw Exception('Failed to apply text/sticker overlay: $logs');
      }
    } catch (e) {
      print('Error applying text/sticker overlay: $e');
      return inputPath;
    }
  }

  /// Add music to video
  static Future<void> _addMusicToVideo(
      String videoPath, Project project, String outputPath) async {
    if (project.music == null) {
      await File(videoPath).copy(outputPath);
      return;
    }

    final music = project.music!;
    final startTimeSeconds = music.startTimeMilliseconds / 1000.0;

    final ffmpegCommand = '-i "$videoPath" -i "${music.filePath}" '
        '-filter_complex "[1:a]atrim=start=$startTimeSeconds,asetpts=PTS-STARTPTS[a]" '
        '-map 0:v -map "[a]" -c:v copy -c:a aac -shortest "$outputPath"';

    final session = await FFmpegKit.execute(ffmpegCommand);
    final returnCode = await session.getReturnCode();

    if (returnCode != null && !returnCode.isValueSuccess()) {
      final logs = await session.getAllLogsAsString();
      throw Exception('Failed to add music: $logs');
    }
  }

  /// Clean up temporary files
  static Future<void> _cleanupTempFiles(List<String> filePaths) async {
    for (final path in filePaths) {
      try {
        final file = File(path);
        if (await file.exists()) {
          await file.delete();
        }
      } catch (e) {
        print('Failed to delete temp file $path: $e');
      }
    }
  }
}
