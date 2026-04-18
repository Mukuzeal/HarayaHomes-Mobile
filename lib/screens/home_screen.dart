import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import '../theme.dart';
import '../widgets/haraya_widgets.dart';
import 'login_screen.dart';
import 'seller_apply_screen.dart';
import 'rider_apply_screen.dart';

class HomeScreen extends StatelessWidget {
  final Map<String, dynamic> user;
  const HomeScreen({super.key, required this.user});

  String get _role => user['role'] ?? 'buyer';
  String get _fname => user['fname'] ?? 'User';

  Future<void> _logout(BuildContext context) async {
    await ApiService.logout();
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(
        context, MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const HarayaLogo(fontSize: 20),
        centerTitle: false,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton.icon(
              onPressed: () => _logout(context),
              icon: const Icon(Icons.logout_rounded, size: 18, color: HarayaColors.textDark),
              label: Text('Logout',
                  style: GoogleFonts.poppins(fontSize: 13, color: HarayaColors.textDark, fontWeight: FontWeight.w500)),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ── Hero Banner ─────────────────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 28),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [HarayaColors.primary, HarayaColors.primaryLight],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hello, $_fname! 👋',
                    style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.w700, color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _roleDescription(),
                    style: GoogleFonts.poppins(fontSize: 14, color: Colors.white70, height: 1.5),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white38),
                    ),
                    child: Text(
                      _role.toUpperCase(),
                      style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  // ── Role-specific quick links ───────────────────────
                  if (_role == 'buyer') ...[
                    _SectionTitle('Grow with Haraya'),
                    const SizedBox(height: 16),
                    Row(children: [
                      Expanded(
                        child: _ActionCard(
                          icon: Icons.storefront_rounded,
                          title: 'Become a Seller',
                          subtitle: 'List your products and reach more customers.',
                          color: HarayaColors.primary,
                          onTap: () => Navigator.push(
                              context, MaterialPageRoute(builder: (_) => SellerApplyScreen(userEmail: user['email'] ?? ''))),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _ActionCard(
                          icon: Icons.delivery_dining_rounded,
                          title: 'Become a Rider',
                          subtitle: 'Deliver orders and earn on your schedule.',
                          color: const Color(0xFF4A90A4),
                          onTap: () => Navigator.push(
                              context, MaterialPageRoute(builder: (_) => RiderApplyScreen(userEmail: user['email'] ?? ''))),
                        ),
                      ),
                    ]),
                  ],

                  if (_role == 'seller') ...[
                    _SectionTitle("Seller Dashboard"),
                    const SizedBox(height: 16),
                    _DashboardCard(
                      icon: Icons.storefront_rounded,
                      title: 'Your Shop',
                      subtitle: 'Manage products and orders from your seller panel.',
                      color: HarayaColors.primary,
                    ),
                  ],

                  if (_role == 'rider') ...[
                    _SectionTitle("Rider Dashboard"),
                    const SizedBox(height: 16),
                    _DashboardCard(
                      icon: Icons.delivery_dining_rounded,
                      title: 'Deliveries',
                      subtitle: 'View and manage your active deliveries.',
                      color: const Color(0xFF4A90A4),
                    ),
                  ],

                  if (_role == 'admin') ...[
                    _SectionTitle("Admin Panel"),
                    const SizedBox(height: 16),
                    _DashboardCard(
                      icon: Icons.admin_panel_settings_rounded,
                      title: 'Admin Dashboard',
                      subtitle: 'Manage users, sellers, and rider applications.',
                      color: const Color(0xFF7B4A9E),
                    ),
                  ],

                  const SizedBox(height: 32),

                  // ── About ──────────────────────────────────────────
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          const HarayaLogo(fontSize: 22),
                          const SizedBox(height: 16),
                          Text(
                            'Haraya is a community-driven marketplace connecting local buyers, sellers, and riders across the Philippines.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(fontSize: 13, height: 1.7, color: const Color(0xFF555555)),
                          ),
                        ],
                      ),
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

  String _roleDescription() {
    switch (_role) {
      case 'seller': return 'Manage your shop and products.';
      case 'rider': return 'Ready to take on deliveries today?';
      case 'admin': return 'Oversee the Haraya platform.';
      default: return 'Discover and shop from local sellers near you.';
    }
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(text,
          style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w700, color: HarayaColors.textDark)),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 26),
              ),
              const SizedBox(height: 14),
              Text(title,
                  style: GoogleFonts.poppins(
                      fontSize: 14, fontWeight: FontWeight.w700, color: HarayaColors.textDark)),
              const SizedBox(height: 6),
              Text(subtitle,
                  style: GoogleFonts.poppins(fontSize: 11.5, color: const Color(0xFF777777), height: 1.5)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text('Apply now',
                      style: GoogleFonts.poppins(
                          fontSize: 12, fontWeight: FontWeight.w600, color: color)),
                  const SizedBox(width: 4),
                  Icon(Icons.arrow_forward_rounded, size: 14, color: color),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashboardCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;

  const _DashboardCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 30),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: GoogleFonts.poppins(
                          fontSize: 15, fontWeight: FontWeight.w700, color: HarayaColors.textDark)),
                  const SizedBox(height: 4),
                  Text(subtitle,
                      style: GoogleFonts.poppins(fontSize: 12.5, color: const Color(0xFF777777), height: 1.5)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}
