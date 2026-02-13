import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/colors.dart';
import '../../providers/auth_provider.dart';
import '../../utils/responsive_helper.dart';

class StudentProfileScreen extends StatelessWidget {
  const StudentProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final userName = authProvider.userData?['name'] ?? 'Öğrenci Adı';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: ResponsiveHelper.getAdaptiveHeight(context, 200),
            pinned: true,
            backgroundColor: AppColors.surface,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.nightBlue,
                      AppColors.nightBlue.withOpacity(0.8),
                    ],
                  ),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                          height:
                              ResponsiveHelper.getAdaptiveHeight(context, 40)),
                      Stack(
                        children: [
                          Container(
                            width:
                                ResponsiveHelper.getAdaptiveWidth(context, 100),
                            height:
                                ResponsiveHelper.getAdaptiveWidth(context, 100),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white,
                                width: 3,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.2),
                                  blurRadius: 10,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(50),
                              child: Image.network(
                                'https://via.placeholder.com/100',
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    color: Colors.grey[200],
                                    child: Icon(
                                      Icons.person,
                                      size: ResponsiveHelper.getAdaptiveWidth(
                                          context, 50),
                                      color: Colors.grey,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              padding: EdgeInsets.all(
                                  ResponsiveHelper.getAdaptiveWidth(
                                      context, 4)),
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.camera_alt,
                                color: AppColors.nightBlue,
                                size: ResponsiveHelper.getAdaptiveWidth(
                                    context, 20),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(
                          height:
                              ResponsiveHelper.getAdaptiveHeight(context, 10)),
                      Text(
                        userName,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize:
                              ResponsiveHelper.getAdaptiveFontSize(context, 20),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(
                  ResponsiveHelper.getAdaptiveWidth(context, 16)),
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                color: AppColors.surface,
                child: Padding(
                  padding: EdgeInsets.all(
                      ResponsiveHelper.getAdaptiveWidth(context, 16)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hesap Ayarları',
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium
                            ?.copyWith(
                              fontSize: ResponsiveHelper.getAdaptiveFontSize(
                                  context, 24),
                            ),
                      ),
                      SizedBox(
                          height:
                              ResponsiveHelper.getAdaptiveHeight(context, 16)),
                      _buildActionTile(
                        context,
                        icon: Icons.email,
                        title: 'E-posta',
                        subtitle: authProvider.userData?['email'] ??
                            'ogrenci@example.com',
                        onTap: () {
                          // E-posta düzenleme sayfasına yönlendirme
                        },
                      ),
                      _buildActionTile(
                        context,
                        icon: Icons.notifications,
                        title: 'Bildirim Ayarları',
                        onTap: () {
                          // Bildirim ayarları sayfasına yönlendirme
                        },
                      ),
                      _buildActionTile(
                        context,
                        icon: Icons.privacy_tip,
                        title: 'Gizlilik Ayarları',
                        onTap: () {
                          // Gizlilik ayarları sayfasına yönlendirme
                        },
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            await Provider.of<AuthProvider>(context,
                                    listen: false)
                                .signOut();
                            if (context.mounted) {
                              Navigator.of(context)
                                  .pushReplacementNamed('/login');
                            }
                          },
                          icon: const Icon(Icons.logout, color: Colors.white),
                          label: const Text('Çıkış Yap',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.nightBlue,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.only(
            bottom: ResponsiveHelper.getAdaptiveHeight(context, 16)),
        child: Row(
          children: [
            Container(
              padding:
                  EdgeInsets.all(ResponsiveHelper.getAdaptiveWidth(context, 8)),
              decoration: BoxDecoration(
                color: AppColors.nightBlue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: AppColors.nightBlue,
                size: ResponsiveHelper.getAdaptiveWidth(context, 24),
              ),
            ),
            SizedBox(width: ResponsiveHelper.getAdaptiveWidth(context, 16)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize:
                          ResponsiveHelper.getAdaptiveFontSize(context, 16),
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (subtitle != null) ...[
                    SizedBox(
                        height: ResponsiveHelper.getAdaptiveHeight(context, 4)),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize:
                            ResponsiveHelper.getAdaptiveFontSize(context, 14),
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: AppColors.textSecondary,
              size: ResponsiveHelper.getAdaptiveWidth(context, 24),
            ),
          ],
        ),
      ),
    );
  }
}
