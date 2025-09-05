import 'dart:io';

import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

class DownloadFileService {
  Future<File?> downloadFile({
    required File sourceFile,
    required String fileName,
  }) async {
    final appStorage = await getApplicationDocumentsDirectory();
    final destinationFile = File('${appStorage.path}/$fileName');

    try {
      final fileBytes = await sourceFile.readAsBytes();
      await destinationFile.writeAsBytes(fileBytes);
      return destinationFile;
    } catch (e) {
      return null;
    }
  }

  Future<File?> downloadFileToDownloads({
    required File sourceFile,
    required String fileName,
  }) async {
    try {
      Directory? downloadsDirectory;

      if (Platform.isWindows) {
        final userProfile = Platform.environment['USERPROFILE'];
        if (userProfile != null) {
          downloadsDirectory = Directory(path.join(userProfile, 'Downloads'));
        }
      } else if (Platform.isLinux || Platform.isMacOS) {
        final home = Platform.environment['HOME'];
        if (home != null) {
          downloadsDirectory = Directory(path.join(home, 'Downloads'));
        }
      }
      downloadsDirectory ??= await getApplicationDocumentsDirectory();
      final uniqueFileName = _generateUniqueFileName(fileName);
      final destinationFile =
          File(path.join(downloadsDirectory.path, uniqueFileName));
      await downloadsDirectory.create(recursive: true);

      final fileBytes = await sourceFile.readAsBytes();
      await destinationFile.writeAsBytes(fileBytes);

      return destinationFile;
    } catch (e) {
      return null;
    }
  }

  String _generateUniqueFileName(String originalFileName) {
    final now = DateTime.now();
    final timestamp = now.millisecondsSinceEpoch;
    final nameWithoutExtension =
        path.basenameWithoutExtension(originalFileName);
    final extension = path.extension(originalFileName);
    final fileExtension = extension.isEmpty ? '.pdf' : extension;
    return '${nameWithoutExtension}_$timestamp$fileExtension';
  }
}
