import 'package:flutter/material.dart';
import 'package:curved_labeled_navigation_bar/curved_navigation_bar.dart';
import 'package:curved_labeled_navigation_bar/curved_navigation_bar_item.dart';
import 'package:provider/provider.dart';
import '../../constants/colors.dart';
import '../../providers/navigation_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/student_timer_provider.dart';
import 'student_profile_screen.dart';
import 'select_subject_screen.dart';
import 'my_questions_screen.dart';

class StudentHomeScreen extends StatefulWidget {
  const StudentHomeScreen({super.key});

  @override
  State<StudentHomeScreen> createState() => _StudentHomeScreenState();
}

class _StudentHomeScreenState extends State<StudentHomeScreen> {
  final _navigationKey = GlobalKey<CurvedNavigationBarState>();
  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                const SizedBox(height: 20),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A237E),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Sınava Kalan Süre',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Consumer<StudentTimerProvider>(
                        builder: (context, timerProvider, child) {
                          return Column(
                            children: [
                              Text(
                                timerProvider.formattedTargetDate,
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: Colors.white70,
                                ),
                              ),
                              const SizedBox(height: 20),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  _buildTimeBox(
                                      timerProvider.days.toString(), 'Gün'),
                                  _buildTimeBox(
                                      timerProvider.hours
                                          .toString()
                                          .padLeft(2, '0'),
                                      'Saat'),
                                  _buildTimeBox(
                                      timerProvider.minutes
                                          .toString()
                                          .padLeft(2, '0'),
                                      'Dakika'),
                                  _buildTimeBox(
                                      timerProvider.seconds
                                          .toString()
                                          .padLeft(2, '0'),
                                      'Saniye'),
                                ],
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      const MyQuestionsScreen(),
      const StudentProfileScreen(),
    ];
  }

  Widget _buildTimeBox(String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = context.watch<NavigationProvider>().currentIndex;
    final user = context.watch<AuthProvider>().user;
    final timerProvider = context.watch<StudentTimerProvider>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Öğrenci Paneli',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 1,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined, color: Colors.grey),
            onPressed: () {
              // TODO: Bildirimler sayfasına yönlendirme
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout_outlined, color: Colors.grey),
            onPressed: () {
              context.read<AuthProvider>().signOut();
              Navigator.of(context).pushReplacementNamed('/login');
            },
          ),
        ],
      ),
      floatingActionButton: (currentIndex == 0 || currentIndex == 1)
          ? FloatingActionButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SelectSubjectScreen(),
                  ),
                );
              },
              elevation: 0,
              backgroundColor: Colors.transparent,
              child: Container(
                width: 60,
                height: 60,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF1A237E), // Koyu mavi
                      Color(0xFF3949AB), // Biraz daha açık mavi
                    ],
                  ),
                ),
                child: const Icon(
                  Icons.add_circle_outline,
                  color: Colors.white,
                  size: 32,
                ),
              ),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: CurvedNavigationBar(
        key: _navigationKey,
        index: currentIndex,
        onTap: (index) {
          context.read<NavigationProvider>().setIndex(index);
        },
        color: Colors.white,
        buttonBackgroundColor: AppColors.nightBlue,
        backgroundColor: AppColors.nightBlue.withOpacity(0.1),
        items: [
          CurvedNavigationBarItem(
            child: Icon(
              Icons.home,
              color: currentIndex == 0 ? Colors.white : AppColors.nightBlue,
            ),
            label: 'Ana Sayfa',
          ),
          CurvedNavigationBarItem(
            child: Icon(
              Icons.book_outlined,
              color: currentIndex == 1 ? Colors.white : AppColors.nightBlue,
            ),
            label: 'Sorular',
          ),
          CurvedNavigationBarItem(
            child: Icon(
              Icons.person,
              color: currentIndex == 2 ? Colors.white : AppColors.nightBlue,
            ),
            label: 'Profil',
          ),
        ],
      ),
      body: _screens[currentIndex],
    );
  }
}
