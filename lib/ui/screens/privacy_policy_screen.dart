import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('privacy_policy'.tr()),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'privacy_policy'.tr(),
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text(
              'Terakhir diperbarui: 24 Mei 2024',
              style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            _buildSection(
              context,
              '1. Informasi yang Kami Kumpulkan',
              'Kami mengumpulkan informasi yang Anda berikan langsung kepada kami saat Anda membuat akun, seperti nama, alamat email, dan data akademik (NIM, Jurusan, dll). Kami juga menyimpan data jadwal, tugas, dan catatan yang Anda masukkan ke dalam aplikasi secara lokal.',
            ),
            _buildSection(
              context,
              '2. Penggunaan Informasi',
              'Kami menggunakan informasi yang dikumpulkan untuk menyediakan, memelihara, dan meningkatkan layanan kami, termasuk fitur sinkronisasi cloud dan pengiriman notifikasi pengingat belajar.',
            ),
            _buildSection(
              context,
              '3. Penyimpanan Data',
              'Data Anda disimpan secara aman di perangkat Anda menggunakan enkripsi lokal dan disinkronkan ke server kami jika fitur sinkronisasi diaktifkan. Kami tidak membagikan data pribadi Anda kepada pihak ketiga.',
            ),
            _buildSection(
              context,
              '4. Keamanan',
              'Kami mengambil langkah-langkah yang wajar untuk melindungi informasi Anda dari kehilangan, pencurian, penyalahgunaan, dan akses yang tidak sah.',
            ),
            _buildSection(
              context,
              '5. Kontak Kami',
              'Jika Anda memiliki pertanyaan tentang kebijakan privasi ini, silakan hubungi kami melalui menu Hubungi Developer di aplikasi.',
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
