import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../constants/colors.dart';
import 'package:intl/intl.dart';

class UserDetailScreen extends StatelessWidget {
  final String userId;
  final String userType; // 'students' veya 'teachers'
  final String name;
  final String email;

  const UserDetailScreen({
    super.key,
    required this.userId,
    required this.userType,
    required this.name,
    required this.email,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          userType == 'students' ? 'Öğrenci Detayı' : 'Öğretmen Detayı',
          style:
              const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 1,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.nightBlue,
                  radius: 28,
                  child: Icon(
                    userType == 'students'
                        ? Icons.person
                        : Icons.person_outline,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name,
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(email,
                        style:
                            const TextStyle(fontSize: 16, color: Colors.grey)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),
            FutureBuilder<QuerySnapshot>(
              future: _getQuestions(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Text('Bir hata oluştu: \\${snapshot.error}');
                }
                final docs = snapshot.data?.docs ?? [];
                final isStudent = userType == 'students';
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isStudent
                          ? 'Sorduğu Soru Sayısı: \\${docs.length}'
                          : 'Çözdüğü Soru Sayısı: \\${docs.length}',
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    if (docs.isEmpty)
                      Text(isStudent
                          ? 'Bu öğrenci henüz soru sormamış.'
                          : 'Bu öğretmen henüz soru çözmemiş.'),
                    if (docs.isNotEmpty)
                      const Text('Soruların Tarihi ve İçeriği:',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    if (docs.isNotEmpty)
                      SizedBox(
                        height: 200,
                        child: ListView.builder(
                          itemCount: docs.length,
                          itemBuilder: (context, index) {
                            final data =
                                docs[index].data() as Map<String, dynamic>;
                            final createdAt =
                                (data['createdAt'] as Timestamp?)?.toDate();
                            final formattedDate = createdAt != null
                                ? DateFormat('dd.MM.yyyy HH:mm')
                                    .format(createdAt)
                                : '-';
                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(data['question'] ?? '-',
                                  maxLines: 2, overflow: TextOverflow.ellipsis),
                              subtitle: Text(formattedDate),
                            );
                          },
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<QuerySnapshot> _getQuestions() {
    if (userType == 'students') {
      return FirebaseFirestore.instance
          .collection('questions')
          .where('studentId', isEqualTo: userId)
          .get();
    } else {
      return FirebaseFirestore.instance
          .collection('questions')
          .where('teacherId', isEqualTo: userId)
          .where('status', isEqualTo: 'answered')
          .get();
    }
  }
}
