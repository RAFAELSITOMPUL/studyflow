import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

class TermsConditionsScreen extends StatelessWidget {
  const TermsConditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('terms_conditions'.tr()),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'terms_conditions'.tr(),
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text(
              'Terakhir diperbarui: 24 Mei 2026',
              style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            _buildSection(
              context,
              '1. Penerimaan Ketentuan',
              'Dengan menggunakan aplikasi StudyFlow, Anda setuju untuk terikat oleh Syarat dan Ketentuan ini. Jika Anda tidak setuju, mohon untuk tidak menggunakan aplikasi ini.',
            ),
            _buildSection(
              context,
              '2. Penggunaan Layanan',
              'Aplikasi ini ditujukan untuk membantu mahasiswa mengelola jadwal dan tugas belajar. Anda bertanggung jawab penuh atas keakuratan data yang Anda masukkan.',
            ),
            _buildSection(
              context,
              '3. Akun Pengguna',
              'Anda bertanggung jawab untuk menjaga kerahasiaan akun dan kata sandi Anda. Anda setuju untuk menerima tanggung jawab atas semua aktivitas yang terjadi di bawah akun Anda.',
            ),
            _buildSection(
              context,
              '4. Batasan Tanggung Jawab',
              'Kami tidak bertanggung jawab atas kegagalan akademik atau kehilangan data yang disebabkan oleh penggunaan aplikasi ini. Fitur backup dan sinkronisasi disediakan "sebagaimana adanya".',
            ),
            _buildSection(
              context,
              '5. Perubahan Ketentuan',
              'Kami dapat memperbarui Syarat dan Ketentuan ini sewaktu-waktu. Kami akan memberitahu Anda tentang perubahan apa pun dengan memperbarui tanggal di bagian atas halaman ini.',
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(BuildContext context, String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: const TextStyle(height: 1.5, color: Colors.black87),
          ),
        ],
      ),
    );
  }
}
