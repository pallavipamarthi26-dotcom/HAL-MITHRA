import 'package:flutter/material.dart';

/// Backup copy of the colorful Farmer Dashboard prototype found in lib/main.dart.
/// Saved here so nothing is lost while lib/main.dart launches the full HALA-MITRA app.
class FarmerWelcomePreviewScreen extends StatefulWidget {
  const FarmerWelcomePreviewScreen({super.key});

  @override
  State<FarmerWelcomePreviewScreen> createState() =>
      _FarmerWelcomePreviewScreenState();
}

class _FarmerWelcomePreviewScreenState
    extends State<FarmerWelcomePreviewScreen> {
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFDF2),
      body: selectedIndex == 0
          ? const FarmerHomePage()
          : selectedIndex == 1
              ? const SimplePage(
                  title: 'My Bookings',
                  emoji: '📅',
                )
              : const SimplePage(
                  title: 'My Profile',
                  emoji: '👨‍🌾',
                ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFC8E6C9),
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() => selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            label: 'Bookings',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class FarmerHomePage extends StatelessWidget {
  const FarmerHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Colorful Welcome Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF087F23),
                    Color(0xFF66BB6A),
                    Color(0xFFB2DFDB),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(35),
                  bottomRight: Radius.circular(35),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.eco, color: Colors.white, size: 35),
                      SizedBox(width: 10),
                      Text(
                        'HALA-MITRA',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Spacer(),
                      Icon(Icons.notifications_active,
                          color: Colors.white, size: 27),
                    ],
                  ),
                  const SizedBox(height: 25),
                  const Text(
                    'Welcome, Farmer! 👋',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 27,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text(
                    'Make your farming easier and smarter!',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Center(
                    child: Text(
                      '👨‍🌾   🚜   🌾   🌳',
                      style: TextStyle(fontSize: 55),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const TextField(
                      decoration: InputDecoration(
                        icon: Icon(Icons.search, color: Colors.green),
                        hintText: 'Search machinery...',
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 18),
              child: Text(
                '🌱 Explore Machinery',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1B5E20),
                ),
              ),
            ),
            const SizedBox(height: 15),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 1.15,
                children: const [
                  PreviewMachineryCard(
                    emoji: '🚜',
                    title: 'Tractors',
                    color: Color(0xFFFFE0B2),
                  ),
                  PreviewMachineryCard(
                    emoji: '🌾',
                    title: 'Harvesters',
                    color: Color(0xFFFFF3B0),
                  ),
                  PreviewMachineryCard(
                    emoji: '🚜',
                    title: 'Rotavators',
                    color: Color(0xFFFFCDD2),
                  ),
                  PreviewMachineryCard(
                    emoji: '🌱',
                    title: 'Seed Drills',
                    color: Color(0xFFC8E6C9),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 18),
              child: Text(
                '✨ Quick Actions',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1B5E20),
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 15),
              child: Column(
                children: [
                  ActionCard(
                    emoji: '📅',
                    title: 'My Bookings',
                    subtitle: 'Check your machinery bookings',
                    color: Color(0xFFBBDEFB),
                  ),
                  SizedBox(height: 12),
                  ActionCard(
                    emoji: '🧑‍💻',
                    title: 'Help Center',
                    subtitle: 'We are here to help you',
                    color: Color(0xFFFFE082),
                  ),
                  SizedBox(height: 12),
                  ActionCard(
                    emoji: '📍',
                    title: 'Track Machinery',
                    subtitle: 'Check your rented machine',
                    color: Color(0xFFC8E6C9),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),
            const Center(
              child: Text(
                '🌳 Happy Farming with HALA-MITRA 🌳',
                style: TextStyle(
                  color: Color(0xFF2E7D32),
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class PreviewMachineryCard extends StatelessWidget {
  final String emoji;
  final String title;
  final Color color;

  const PreviewMachineryCard({
    super.key,
    required this.emoji,
    required this.title,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(23),
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 7,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 55)),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: Color(0xFF24552A),
            ),
          ),
          const Icon(Icons.arrow_forward_rounded, color: Color(0xFF2E7D32)),
        ],
      ),
    );
  }
}

class ActionCard extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final Color color;

  const ActionCard({
    super.key,
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 35)),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios, size: 17),
        ],
      ),
    );
  }
}

class SimplePage extends StatelessWidget {
  final String title;
  final String emoji;

  const SimplePage({
    super.key,
    required this.title,
    required this.emoji,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFDF2),
      appBar: AppBar(
        title: Text(title),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Text(
          emoji,
          style: const TextStyle(fontSize: 90),
        ),
      ),
    );
  }
}
