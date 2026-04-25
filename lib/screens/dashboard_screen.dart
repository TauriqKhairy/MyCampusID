import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/schedule.dart';
import 'schedule_detail_screen.dart';
import 'login_screen.dart';
import 'profile_screen.dart';
import 'news_detail_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _nama = '';
  String _nim = '';

  final List<Map<String, String>> _schedule = [
    {
      'subject': 'Algoritma & Pemrograman',
      'jamMulai': '07:30',
      'jamSelesai': '09:00',
      'room': 'Lab A1',
      'day': 'Senin',
      'dosen': 'Pak Budi Santoso',
    },
    {
      'subject': 'Basis Data',
      'jamMulai': '09:15',
      'jamSelesai': '11:00',
      'room': 'Ruang B2',
      'day': 'Senin',
      'dosen': 'Bu Sari Wulandari',
    },
    {
      'subject': 'Pemrograman Mobile',
      'jamMulai': '11:00',
      'jamSelesai': '12:45',
      'room': 'Lab Mobile',
      'day': 'Selasa',
      'dosen': 'Pak Andi Pratama',
    },
    {
      'subject': 'Jaringan Komputer',
      'jamMulai': '13:00',
      'jamSelesai': '14:45',
      'room': 'Ruang C3',
      'day': 'Rabu',
      'dosen': 'Pak Denny Prasetyo',
    },
    {
      'subject': 'Kalkulus II',
      'jamMulai': '07:30',
      'jamSelesai': '09:00',
      'room': 'Aula 1',
      'day': 'Kamis',
      'dosen': 'Bu Rina Kartika',
    },
    {
      'subject': 'Sistem Operasi',
      'jamMulai': '15:30',
      'jamSelesai': '17:00',
      'room': 'Lab OS',
      'day': 'Jumat',
      'dosen': 'Pak Ahmad Yani',
    },
  ];

  final List<Map<String, String>> _news = [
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

  @override
  void initState() {
    super.initState();
    void checkNextClass(BuildContext context, List schedules) {
      final now = TimeOfDay.now();

      for (var s in schedules) {
        final start = s.jamMulai.split(":");

        final classTime = TimeOfDay(
          hour: int.parse(start[0]),
          minute: int.parse(start[1]),
        );

        if (classTime.hour > now.hour ||
            (classTime.hour == now.hour && classTime.minute > now.minute)) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Next class: ${s.matkul} at ${s.jamMulai}"),
            ),
          );
          break;
        }
      }
    }

    _loadSession();
  }

  Future<void> _loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _nama = prefs.getString('nama') ?? 'Mahasiswa';
        _nim = prefs.getString('nim') ?? '';
      });
    }
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  Map<String, String> _getUpcomingClass() {
    final now = TimeOfDay.now();
    final nowMinutes = now.hour * 60 + now.minute;

    Map<String, String>? upcoming;
    int minDiff = 99999;

    for (final s in _schedule) {
      for (final s in _schedule) {
        for (final s in _schedule) {
          final time = s['jamMulai'];
          final day = s['day'];
          final today = DateTime.now().weekday;
          final dayMap = {
            'Senin': 1,
            'Selasa': 2,
            'Rabu': 3,
            'Kamis': 4,
            'Jumat': 5,
            'Sabtu': 6,
            'Minggu': 7,
          };
          if (dayMap[day] != today) continue;

          if (time == null || time.isEmpty) continue;

          final parts = time.split(':');

          // 🔥 VALIDASI FORMAT JAM
          if (parts.length < 2) continue;

          final hour = int.tryParse(parts[0]);
          final minute = int.tryParse(parts[1]);

          if (hour == null || minute == null) continue;

          final classMinutes = hour * 60 + minute;
          final diff = classMinutes - nowMinutes;
          final dayDiff = dayMap[day]! - today;
          final totalDiff1 = dayDiff * 24 * 60 + diff;
          final diff1 = totalDiff1;

          if (diff > 0 && diff < minDiff) {
            minDiff = diff;
            upcoming = s;
            final classTime = TimeOfDay(hour: hour, minute: minute);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text("Next class: ${s['subject']} at ${s['time']}"),
              ),
            );
          }
        }
      }
    }

    return upcoming ?? _schedule.first;
  }

  Color _getCategoryColor(String cat) {
    switch (cat) {
      case 'Akademik':
        return const Color(0xFF1565C0);
      case 'Event':
        return const Color(0xFF7B1FA2);
      case 'Beasiswa':
        return const Color(0xFF2E7D32);
      case 'Fasilitas':
        return const Color(0xFFE65100);
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final upcoming = _getUpcomingClass();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FF),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Header
            SliverToBoxAdapter(
              child: Container(
                decoration: const BoxDecoration(
                  color: Color(0xFF1565C0),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(28),
                    bottomRight: Radius.circular(28),
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Selamat datang,',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.8),
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              _nama,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'NIM: $_nim',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.7),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            IconButton(
                              onPressed: () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const ProfileScreen(),
                                  ),
                                );
                                _loadSession();
                              },
                              icon: const CircleAvatar(
                                backgroundColor: Colors.white24,
                                child: Icon(Icons.person, color: Colors.white),
                              ),
                            ),
                            IconButton(
                              onPressed: _logout,
                              icon: const Icon(
                                Icons.logout,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    // Upcoming class card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.access_time_rounded,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Kelas Berikutnya',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Text(
                                  upcoming['subject']!,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  '${upcoming['day']} • ${upcoming['jamMulai']} - ${upcoming['jamSelesai']} • ${upcoming['room']}',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.8),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 24)),

            // Schedule section
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Jadwal Kuliah',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A1A2E),
                      ),
                    ),
                    Text(
                      '${_schedule.length} mata kuliah',
                      style: const TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 12)),

            SliverToBoxAdapter(
              child: SizedBox(
                height: 110,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  scrollDirection: Axis.horizontal,
                  itemCount: _schedule.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (ctx, i) {
                    final item = _schedule[i];
                    return InkWell(
                      onTap: () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ScheduleDetailScreen(
                                schedule: Schedule(
                                  matkul: item['subject']!,
                                  hari: item['day']!,
                                  jamMulai: item['jamMulai']!,
                                  jamSelesai: item['jamSelesai']!,
                                  dosen: item['dosen']!,
                                  ruangan: item['room']!,
                                ),
                              ),
                            ));
                      },
                      child: Container(
                        width: 160,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.06),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1565C0).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                item['day']!,
                                style: const TextStyle(
                                  color: Color(0xFF1565C0),
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Text(
                              item['subject']!,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                                color: Color(0xFF1A1A2E),
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Row(
                              children: [
                                const Icon(
                                  Icons.schedule,
                                  size: 12,
                                  color: Colors.grey,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${item['jamMulai']} - ${item['jamSelesai']}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 24)),

            // News section
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Berita Kampus',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A1A2E),
                      ),
                    ),
                    Text(
                      '${_news.length} artikel',
                      style: const TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 12)),

            SliverList(
              delegate: SliverChildBuilderDelegate((ctx, i) {
                final item = _news[i];
                final catColor = _getCategoryColor(item['category']!);
                return Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
                  child: GestureDetector(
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
                    child: Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: catColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                i == 0
                                    ? Icons.assignment
                                    : i == 1
                                        ? Icons.event
                                        : i == 2
                                            ? Icons.school
                                            : i == 3
                                                ? Icons.quiz
                                                : Icons.computer,
                                color: catColor,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 7,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: catColor.withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                        ),
                                        child: Text(
                                          item['category']!,
                                          style: TextStyle(
                                            color: catColor,
                                            fontSize: 10,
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
                                  const SizedBox(height: 6),
                                  Text(
                                    item['title']!,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                      color: Color(0xFF1A1A2E),
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    item['description']!.split('\n').first,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                      height: 1.5,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.chevron_right,
                              color: Colors.grey,
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }, childCount: _news.length),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }
}
