import 'package:flutter/material.dart';
import '../main.dart';
import '../utils/format.dart';

// Halaman Dasbor untuk Pemilik Kos
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  int totalRooms() => appData.kosList.fold(
    0,
    (p, k) => p + k.rooms.where((r) => r.id.isNotEmpty).length,
  );
  int occupiedRooms() => appData.kosList.fold(
    0,
    (p, k) => p + k.rooms.where((r) => r.occupied).length,
  );
  int totalTenants() => appData.tenants.length;
  double incomeThisMonth() {
    final now = DateTime.now();
    return appData.payments
        .where((p) => p.date.year == now.year && p.date.month == now.month)
        .fold(0.0, (s, p) => s + p.amount);
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color gradientStart,
    required Color gradientEnd,
    required Color iconColor,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [gradientStart, gradientEnd],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: gradientStart.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.white70,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Dasbor Pemilik Kos
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final crossAxisCount = isMobile ? 2 : 4;

    return RefreshIndicator(
      onRefresh: () async {
        // nothing to load (in-memory) but refresh UI
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header card (avatar + greeting)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color.fromARGB(255, 10, 44, 110),
                    Color.fromARGB(255, 28, 78, 170),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: brandPrimaryDark.withValues(alpha: 0.14),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.12),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(28),
                      child: Image.asset(
                        'assets/images/icon_juragankost.webp',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Selamat Datang, ${appData.currentUser?.name ?? 'Pemilik Kos'}!',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Kelola kos dan penghuni secara mudah',
                          // stronger contrast for subtitle
                          style: const TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // Stats Grid
            GridView.count(
              crossAxisCount: crossAxisCount,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 25,
              crossAxisSpacing: 25,
              childAspectRatio: isMobile ? 1.1 : 1.1,
              children: [
                _buildStatCard(
                  title: 'Total Kamar',
                  value: '${totalRooms()}',
                  icon: Icons.meeting_room_outlined,
                  gradientStart: const Color.fromARGB(255, 38, 83, 161),
                  gradientEnd: const Color.fromARGB(255, 18, 46, 90),
                  iconColor: Colors.white,
                ),
                _buildStatCard(
                  title: 'Kamar Terisi',
                  value: '${occupiedRooms()}',
                  icon: Icons.bed_outlined,
                  gradientStart: const Color.fromARGB(255, 26, 134, 216),
                  gradientEnd: const Color.fromARGB(255, 31, 121, 182),
                  iconColor: Colors.white,
                ),
                _buildStatCard(
                  title: 'Total Penghuni',
                  value: '${totalTenants()}',
                  icon: Icons.people_outline,
                  gradientStart: const Color.fromARGB(255, 208, 146, 31),
                  gradientEnd: const Color.fromARGB(255, 210, 156, 10),
                  iconColor: Colors.white,
                ),
                _buildStatCard(
                  title: 'Pemasukan',
                  value: formatRupiah(incomeThisMonth()),
                  icon: Icons.attach_money_outlined,
                  gradientStart: const Color.fromARGB(255, 14, 160, 73),
                  gradientEnd: const Color.fromARGB(255, 6, 171, 61),
                  iconColor: Colors.white,
                ),
              ],
            ),
            const SizedBox(height: 28),

            // Quick Summary Section
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color.fromARGB(
                  255,
                  0,
                  0,
                  0,
                ).withValues(alpha: 0.28),
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: const Color.fromARGB(
                      255,
                      0,
                      0,
                      0,
                    ).withValues(alpha: 0.10),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color.fromARGB(
                            255,
                            0,
                            0,
                            0,
                          ).withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.dashboard_customize_outlined,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Ringkasan Hari Ini',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: const Color.fromARGB(255, 255, 255, 255),
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildQuickStat(
                        'Kamar Kosong',
                        '${totalRooms() - occupiedRooms()}',
                        const Color.fromARGB(255, 255, 255, 255),
                      ),
                      _buildQuickStat(
                        'Tingkat Okupansi',
                        totalRooms() == 0
                            ? '0%'
                            : '${((occupiedRooms() / totalRooms()) * 100).toStringAsFixed(0)}%',
                        const Color.fromARGB(255, 255, 255, 255),
                      ),
                      _buildQuickStat(
                        'Status',
                        appData.kosList.isEmpty ? 'Belum Ada' : 'Aktif',
                        appData.kosList.isEmpty
                            ? Colors.red
                            : const Color.fromARGB(255, 0, 255, 8),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // Recent Activity or Tips
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color.fromARGB(255, 0, 0, 0).withValues(alpha: 0.12),
                    const Color.fromARGB(255, 0, 0, 0).withValues(alpha: 0.12),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.transparent),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.lightbulb_outline,
                        color: const Color.fromARGB(
                          255,
                          255,
                          255,
                          255,
                        ), // darker icon for contrast
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Tips Manajemen',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: const Color.fromARGB(
                                255,
                                255,
                                255,
                                255,
                              ), // darker title for contrast
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    appData.kosList.isEmpty
                        ? 'Mulai dengan menambahkan kos Anda di menu Kos untuk mengelola kamar dan penghuni dengan lebih efisien.'
                        : 'Pastikan data penghuni dan pembayaran selalu diperbarui untuk manajemen kos yang lebih baik.',
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color.fromARGB(
                        222,
                        255,
                        255,
                        255,
                      ), // darker body text for readability
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.white70),
        ),
      ],
    );
  }
}
