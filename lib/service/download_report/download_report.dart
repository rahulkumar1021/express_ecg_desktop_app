import 'dart:io';

import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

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

      if (Platform.isAndroid) {
        if (await _requestStoragePermission()) {
          downloadsDirectory = Directory('/storage/emulated/0/Download');
          if (!await downloadsDirectory.exists()) {
            downloadsDirectory = Directory('/storage/emulated/0/Downloads');
          }
          if (!await downloadsDirectory.exists()) {
            final externalDir = await getExternalStorageDirectory();
            downloadsDirectory = Directory('${externalDir?.path}/Download');
          }
        } else {
          downloadsDirectory = await getApplicationDocumentsDirectory();
        }
      } else if (Platform.isIOS) {
        downloadsDirectory = await getApplicationDocumentsDirectory();
      } else if (Platform.isWindows) {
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

      if (Platform.isWindows) {
        await _saveToDDrive(fileBytes, uniqueFileName);
      }

      return destinationFile;
    } catch (e) {
      return null;
    }
  }

  Future<void> _saveToDDrive(List<int> fileBytes, String fileName) async {
    try {
      final dDrive = Directory('D:\\');
      if (!await dDrive.exists()) return;

      final expressECGFolder = Directory('D:\\ExpressECG');
      if (!await expressECGFolder.exists()) {
        await expressECGFolder.create(recursive: true);
      }

      final destinationFile = File(path.join(expressECGFolder.path, fileName));
      await destinationFile.writeAsBytes(fileBytes);
    } catch (e) {}
  }

  Future<bool> _requestStoragePermission() async {
    if (Platform.isAndroid) {
      final androidInfo = await _getAndroidVersion();

      if (androidInfo >= 33) {
        return true;
      } else if (androidInfo >= 30) {
        var status = await Permission.manageExternalStorage.status;
        if (!status.isGranted) {
          status = await Permission.manageExternalStorage.request();
        }
        return status.isGranted;
      } else {
        var status = await Permission.storage.status;
        if (!status.isGranted) {
          status = await Permission.storage.request();
        }
        return status.isGranted;
      }
    }
    return true;
  }

  Future<int> _getAndroidVersion() async {
    return 30;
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
