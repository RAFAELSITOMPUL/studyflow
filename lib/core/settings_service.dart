import 'dart:io';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:excel/excel.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:local_auth/local_auth.dart';
import 'package:uuid/uuid.dart';
import '../data/sources/local_database.dart';
import '../data/models/schedule_model.dart';
import '../data/models/task_model.dart';
import '../data/models/note_model.dart';

class SettingsService {
  static final SettingsService instance = SettingsService._init();
  SettingsService._init();

  final LocalAuthentication _auth = LocalAuthentication();

  // --- DATABASE BACKUP & RESTORE ---

  Future<bool> backupDatabase() async {
    try {
      final dbPath = await getDatabasesPath();
      final path = p.join(dbPath, 'studyflow.db');
      final file = File(path);

      if (await file.exists()) {
        String? outputFile = await FilePicker.platform.saveFile(
          dialogTitle: 'Simpan Backup Database',
          fileName: 'studyflow_backup_${DateTime.now().millisecondsSinceEpoch}.db',
        );

        if (outputFile != null) {
          await file.copy(outputFile);
          return true;
        }
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<bool> restoreDatabase() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.any,
      );

      if (result != null) {
        File backupFile = File(result.files.single.path!);
        final dbPath = await getDatabasesPath();
        final path = p.join(dbPath, 'studyflow.db');
        
        // Close existing database connection if possible (though sqflite handles it mostly)
        await backupFile.copy(path);
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // --- EXPORT PDF ---

  Future<void> exportToPdf({
    required List<ScheduleModel> schedules,
    required List<TaskModel> tasks,
    required List<NoteModel> notes,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        build: (context) => [
          pw.Header(level: 0, child: pw.Text('StudyFlow - Laporan Belajar')),
          pw.SizedBox(height: 20),
          pw.Text('Jadwal Kuliah', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 18)),
          pw.Divider(),
          ...schedules.map((s) => pw.Bullet(text: '${s.day}: ${s.subject} (${s.startTime} - ${s.endTime})')),
          pw.SizedBox(height: 20),
          pw.Text('Daftar Tugas', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 18)),
          pw.Divider(),
          ...tasks.map((t) => pw.Bullet(text: '${t.title} - Deadline: ${t.deadline} [${t.status}]')),
          pw.SizedBox(height: 20),
          pw.Text('Catatan', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 18)),
          pw.Divider(),
          ...notes.map((n) => pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(n.title, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.Text(n.content),
              pw.SizedBox(height: 10),
            ],
          )),
        ],
      ),
    );

    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
  }

  // --- EXPORT EXCEL ---

  Future<bool> exportToExcel({
    required List<ScheduleModel> schedules,
    required List<TaskModel> tasks,
    required List<NoteModel> notes,
  }) async {
    try {
      var excel = Excel.createExcel();
      
      // Schedules
      Sheet sheetSchedules = excel['Jadwal'];
      sheetSchedules.appendRow([TextCellValue('Hari'), TextCellValue('Mata Kuliah'), TextCellValue('Waktu'), TextCellValue('Ruangan')]);
      for (var s in schedules) {
        sheetSchedules.appendRow([TextCellValue(s.day), TextCellValue(s.subject), TextCellValue('${s.startTime}-${s.endTime}'), TextCellValue(s.room)]);
      }

      // Tasks
      Sheet sheetTasks = excel['Tugas'];
      sheetTasks.appendRow([TextCellValue('Judul'), TextCellValue('Deadline'), TextCellValue('Prioritas'), TextCellValue('Status')]);
      for (var t in tasks) {
        sheetTasks.appendRow([TextCellValue(t.title), TextCellValue(t.deadline), TextCellValue(t.priority), TextCellValue(t.status)]);
      }

      String? outputFile = await FilePicker.platform.saveFile(
        dialogTitle: 'Simpan Export Excel',
        fileName: 'studyflow_export_${DateTime.now().millisecondsSinceEpoch}.xlsx',
      );

      if (outputFile != null) {
        var bytes = excel.save();
        if (bytes != null) {
          File(outputFile)
            ..createSync(recursive: true)
            ..writeAsBytesSync(bytes);
          return true;
        }
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // --- IMPORT EXCEL ---

  Future<bool> importFromExcel() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx'],
      );

      if (result != null) {
        var bytes = File(result.files.single.path!).readAsBytesSync();
        var excel = Excel.decodeBytes(bytes);
        final db = await LocalDatabase.instance.database;

        for (var table in excel.tables.keys) {
          var sheet = excel.tables[table]!;
          if (table == 'Jadwal') {
            for (int i = 1; i < sheet.maxRows; i++) {
              var row = sheet.rows[i];
              if (row.length >= 4) {
                await db.insert('schedules', {
                  'id': Uuid().v4(),
                  'day': row[0]?.value.toString() ?? '',
                  'subject': row[1]?.value.toString() ?? '',
                  'startTime': row[2]?.value.toString() ?? '',
                  'endTime': row[2]?.value.toString() ?? '', // Simplified
                  'room': row[3]?.value.toString() ?? '',
                  'lecturer': 'Imported',
                  'color': 0xFF2563EB,
                  'reminderEnabled': 0,
                  'syncStatus': 0,
                });
              }
            }
          }
        }
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // --- BIOMETRIC ---

  Future<bool> isBiometricAvailable() async {
    final bool canAuthenticateWithBiometrics = await _auth.canCheckBiometrics;
    final bool canAuthenticate = canAuthenticateWithBiometrics || await _auth.isDeviceSupported();
    return canAuthenticate;
  }

  Future<bool> authenticate() async {
    try {
      return await _auth.authenticate(
        localizedReason: 'Gunakan biometrik untuk masuk ke StudyFlow',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: false,
        ),
      );
    } catch (e) {
      return false;
    }
  }

  // --- CACHE ---

  Future<double> getCacheSize() async {
    try {
      final tempDir = await getTemporaryDirectory();
      double totalSize = 0;
      if (tempDir.existsSync()) {
        totalSize += _getSize(tempDir);
      }
      return totalSize / (1024 * 1024); // MB
    } catch (e) {
      return 0;
    }
  }

  double _getSize(Directory directory) {
    double totalSize = 0;
    try {
      if (directory.existsSync()) {
        directory.listSync(recursive: true, followLinks: false).forEach((FileSystemEntity entity) {
          if (entity is File) {
            totalSize += entity.lengthSync();
          }
        });
      }
    } catch (e) {}
    return totalSize;
  }

  Future<void> clearCache() async {
    try {
      final tempDir = await getTemporaryDirectory();
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    } catch (e) {}
  }

  // --- UTILS ---

  Future<bool> checkForUpdates() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersion = packageInfo.version;

      // Real implementation would fetch from API
      // final response = await http.get(Uri.parse('https://api.studyflow.com/version'));
      // if (response.statusCode == 200) {
      //   final latestVersion = json.decode(response.body)['version'];
      //   return _isVersionGreater(latestVersion, currentVersion);
      // }
      
      // For now, return false to indicate it's up to date
      await Future.delayed(const Duration(seconds: 1)); // Network latency simulation
      return false; 
    } catch (e) {
      return false;
    }
  }

  Future<void> launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
    }
  }

  Future<void> shareApp() async {
    final packageInfo = await PackageInfo.fromPlatform();
    final String text = 'StudyFlow - Aplikasi Manajemen Belajar Terbaik\nDownload sekarang di Play Store: https://play.google.com/store/apps/details?id=${packageInfo.packageName}';
    await Share.share(text);
  }

  Future<void> rateApp() async {
    final InAppReview inAppReview = InAppReview.instance;
    if (await inAppReview.isAvailable()) {
      inAppReview.requestReview();
    } else {
      final packageInfo = await PackageInfo.fromPlatform();
      inAppReview.openStoreListing(appStoreId: '...', microsoftStoreId: '...');
    }
  }
}
