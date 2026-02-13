import 'package:flutter/material.dart';
import 'package:curved_labeled_navigation_bar/curved_navigation_bar.dart';
import 'package:curved_labeled_navigation_bar/curved_navigation_bar_item.dart';
import 'package:provider/provider.dart';
import '../../constants/colors.dart';
import '../../providers/navigation_provider.dart';
import '../../providers/auth_provider.dart';
import 'teacher_profile_screen.dart';
import 'teacher_questions_screen.dart';

class TeacherHomeScreen extends StatefulWidget {
  const TeacherHomeScreen({super.key});

  @override
  State<TeacherHomeScreen> createState() => _TeacherHomeScreenState();
}

class _TeacherHomeScreenState extends State<TeacherHomeScreen> {
  final _navigationKey = GlobalKey<CurvedNavigationBarState>();

  final List<Widget> _screens = [
    const Center(child: Text('Ana Sayfa')),
    const TeacherQuestionsScreen(),
    TeacherProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final currentIndex = context.watch<NavigationProvider>().currentIndex;
    final user = context.watch<AuthProvider>().user;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Öğretmen Paneli',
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
