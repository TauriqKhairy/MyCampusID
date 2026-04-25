import 'package:flutter/material.dart';
import 'news_detail_screen.dart';

class NewsScreen extends StatelessWidget {
  const NewsScreen({super.key});

  final List<Map<String, String>> _news = const [
    {
      'title': 'Pendaftaran KRS Semester Genap 2024/2025',
      'description':
          'Pendaftaran Kartu Rencana Studi (KRS) untuk semester genap tahun akademik 2024/2025 telah dibuka. Mahasiswa diwajibkan mengisi KRS secara online melalui portal akademik kampus paling lambat tanggal 31 Januari 2025. Pastikan Anda telah melunasi biaya kuliah sebelum melakukan pengisian KRS. Hubungi dosen wali Anda jika memerlukan persetujuan mata kuliah.\n\nPanduan pengisian KRS dapat diunduh di portal mahasiswa. Mahasiswa yang tidak mengisi KRS tepat waktu tidak dapat mengikuti perkuliahan semester genap.',
      'date': '15 Jan 2025',
      'category': 'Akademik',
    },
    {
      'title': 'Seminar Nasional Teknologi Informasi 2025',
      'description':
          'Fakultas Teknik Informatika mengadakan Seminar Nasional Teknologi Informasi 2025 dengan tema "Artificial Intelligence dan Masa Depan Digital Indonesia". Seminar akan dihadiri oleh pakar-pakar IT terkemuka dari berbagai perusahaan teknologi besar.\n\nAcara akan dilaksanakan pada 20 Februari 2025 di Auditorium Utama. Mahasiswa dapat mendaftar secara gratis melalui portal kampus. Tersedia sertifikat untuk semua peserta yang hadir.',
      'date': '12 Jan 2025',
      'category': 'Event',
    },
    {
      'title': 'Beasiswa Prestasi Akademik Semester Genap',
      'description':
          'Kampus membuka pendaftaran beasiswa prestasi akademik untuk mahasiswa aktif dengan IPK minimal 3.50. Beasiswa mencakup pembebasan UKT selama satu semester dan tunjangan bulanan sebesar Rp 750.000.\n\nPersyaratan lengkap dapat dilihat di website resmi kampus. Batas pendaftaran adalah 25 Januari 2025. Seleksi dilakukan melalui verifikasi dokumen dan wawancara.',
      'date': '10 Jan 2025',
      'category': 'Beasiswa',
    },
    {
      'title': 'Jadwal Ujian Akhir Semester Ganjil 2024',
      'description':
          'Ujian Akhir Semester (UAS) Ganjil 2024 akan dilaksanakan pada 3-14 Februari 2025. Jadwal lengkap UAS telah diterbitkan dan dapat diakses melalui portal akademik masing-masing fakultas.\n\nMahasiswa wajib membawa Kartu Ujian yang telah divalidasi. Tidak ada susulan UAS kecuali dengan alasan yang sangat mendesak dan mendapat persetujuan Dekan.',
      'date': '8 Jan 2025',
      'category': 'Akademik',
    },
    {
      'title': 'Pembukaan Lab Komputer Baru Gedung F',
      'description':
          'Kampus secara resmi membuka laboratorium komputer baru di Gedung F Lantai 3. Lab ini dilengkapi dengan 60 unit komputer berspesifikasi tinggi dan koneksi internet 1 Gbps.\n\nLaboratorium dapat digunakan oleh seluruh mahasiswa untuk keperluan praktikum dan tugas akademik. Jadwal penggunaan dapat dipesan melalui sistem booking online.',
      'date': '5 Jan 2025',
      'category': 'Fasilitas',
    },
  ];

  Color _getCategoryColor(String cat) {
    switch (cat) {
      case 'Akademik':
        return const Color(0xFF1565C0);
      case 'Event':
        return const Color(0xFF7B1FA2);
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FF),
      appBar: AppBar(
        title: const Text("Berita Kampus"),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _news.length,
        itemBuilder: (context, i) {
          final item = _news[i];
          final color = _getCategoryColor(item['category']!);

          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => NewsDetailScreen(
                    title: item['title']!,
                    description: item['description']!,
                    date: item['date']!,
                    category: item['category']!,
                  ),
                ),
              );
            },
            child: Container(
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 🔥 IMAGE HEADER (dummy)
                  Container(
                    height: 140,
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(18),
                      ),
                      gradient: LinearGradient(
                        colors: [
                          color.withOpacity(0.8),
                          color,
                        ],
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        Icons.article,
                        size: 50,
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                  ),

                  // 🔥 CONTENT
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Category + Date
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: color.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                item['category']!,
                                style: TextStyle(
                                  color: color,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const Spacer(),
                            Text(
                              item['date']!,
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        // Title
                        Text(
                          item['title']!,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1A1A2E),
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),

                        const SizedBox(height: 8),

                        // Description preview
                        Text(
                          item['description']!,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.grey,
                            height: 1.5,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),

                        const SizedBox(height: 12),

                        // Read more
                        Row(
                          children: [
                            Text(
                              "Baca selengkapnya",
                              style: TextStyle(
                                color: color,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Icon(Icons.arrow_forward, size: 14, color: color),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
