import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class QuestionsProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<Map<String, dynamic>> _questions = [];
  bool _isLoading = false;
  String? _error;

  List<Map<String, dynamic>> get questions => _questions;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchStudentQuestions(String studentId) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final querySnapshot = await _firestore
          .collection('questions')
          .where('studentId', isEqualTo: studentId)
          .get();

      _questions = await Future.wait(querySnapshot.docs.map((doc) async {
        final data = doc.data();
        data['id'] = doc.id;

        // Öğrenci bilgilerini students koleksiyonundan getir
        final studentDoc = await _firestore
            .collection('students')
            .doc(data['studentId'])
            .get();

        if (studentDoc.exists) {
          data['studentName'] =
              studentDoc.data()?['name'] ?? 'Bilinmeyen Öğrenci';
        } else {
          // Eğer students koleksiyonunda bulunamazsa users koleksiyonunda ara
          final userDoc =
              await _firestore.collection('users').doc(data['studentId']).get();
          if (userDoc.exists) {
            data['studentName'] =
                userDoc.data()?['name'] ?? 'Bilinmeyen Öğrenci';
          }
        }

        return data;
      }));

      _questions.sort((a, b) {
        final aDate = (a['createdAt'] as Timestamp).toDate();
        final bDate = (b['createdAt'] as Timestamp).toDate();
        return bDate.compareTo(aDate);
      });
    } catch (e) {
      _error = 'Sorular yüklenirken bir hata oluştu: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchTeacherQuestions(String teacherId) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final querySnapshot = await _firestore
          .collection('questions')
          .where('teacherId', isEqualTo: teacherId)
          .get();

      _questions = await Future.wait(querySnapshot.docs.map((doc) async {
        final data = doc.data();
        data['id'] = doc.id;

        // Öğrenci bilgilerini students koleksiyonundan getir
        final studentDoc = await _firestore
            .collection('students')
            .doc(data['studentId'])
            .get();

        if (studentDoc.exists) {
          data['studentName'] =
              studentDoc.data()?['name'] ?? 'Bilinmeyen Öğrenci';
        } else {
          // Eğer students koleksiyonunda bulunamazsa users koleksiyonunda ara
          final userDoc =
              await _firestore.collection('users').doc(data['studentId']).get();
          if (userDoc.exists) {
            data['studentName'] =
                userDoc.data()?['name'] ?? 'Bilinmeyen Öğrenci';
          }
        }

        return data;
      }));

      _questions.sort((a, b) {
        final aDate = (a['createdAt'] as Timestamp).toDate();
        final bDate = (b['createdAt'] as Timestamp).toDate();
        return bDate.compareTo(aDate);
      });
    } catch (e) {
      _error = 'Sorular yüklenirken bir hata oluştu: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchPendingQuestions() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final querySnapshot = await _firestore
          .collection('questions')
          .where('status', isEqualTo: 'pending')
          .get();

      _questions = await Future.wait(querySnapshot.docs.map((doc) async {
        final data = doc.data();
        data['id'] = doc.id;

        // Öğrenci bilgilerini students koleksiyonundan getir
        final studentDoc = await _firestore
            .collection('students')
            .doc(data['studentId'])
            .get();

        if (studentDoc.exists) {
          data['studentName'] =
              studentDoc.data()?['name'] ?? 'Bilinmeyen Öğrenci';
        } else {
          // Eğer students koleksiyonunda bulunamazsa users koleksiyonunda ara
          final userDoc =
              await _firestore.collection('users').doc(data['studentId']).get();
          if (userDoc.exists) {
            data['studentName'] =
                userDoc.data()?['name'] ?? 'Bilinmeyen Öğrenci';
          }
        }

        return data;
      }));

      _questions.sort((a, b) {
        final aDate = (a['createdAt'] as Timestamp).toDate();
        final bDate = (b['createdAt'] as Timestamp).toDate();
        return bDate.compareTo(aDate);
      });
    } catch (e) {
      _error = 'Sorular yüklenirken bir hata oluştu: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchTeacherAnsweredQuestions(String teacherId) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final querySnapshot = await _firestore
          .collection('questions')
          .where('assignedTeacherId', isEqualTo: teacherId)
          .where('status', isEqualTo: 'answered')
          .orderBy('answeredAt', descending: true)
          .get();

      _questions = await Future.wait(querySnapshot.docs.map((doc) async {
        final data = doc.data();
        data['id'] = doc.id;

        // Öğrenci bilgilerini students koleksiyonundan getir
        final studentDoc = await _firestore
            .collection('students')
            .doc(data['studentId'])
            .get();

        if (studentDoc.exists) {
          data['studentName'] =
              studentDoc.data()?['name'] ?? 'Bilinmeyen Öğrenci';
        } else {
          // Eğer students koleksiyonunda bulunamazsa users koleksiyonunda ara
          final userDoc =
              await _firestore.collection('users').doc(data['studentId']).get();
          if (userDoc.exists) {
            data['studentName'] =
                userDoc.data()?['name'] ?? 'Bilinmeyen Öğrenci';
          }
        }

        return data;
      }));

      _questions.sort((a, b) {
        final aDate = (a['answeredAt'] as Timestamp).toDate();
        final bDate = (b['answeredAt'] as Timestamp).toDate();
        return bDate.compareTo(aDate);
      });
    } catch (e) {
      _error = 'Sorular yüklenirken bir hata oluştu: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  String getQuestionStatus(String status) {
    switch (status) {
      case 'pending':
        return 'Beklemede';
      case 'answered':
        return 'Cevaplandı';
      case 'rejected':
        return 'Reddedildi';
      default:
        return 'Bilinmiyor';
    }
  }

  void reset() {
    _questions = [];
    _isLoading = false;
    _error = null;
    notifyListeners();
  }

  Future<bool> assignQuestionToTeacher(
      String questionId, String teacherId) async {
    try {
      final questionRef = _firestore.collection('questions').doc(questionId);
      final questionSnap = await questionRef.get();
      final data = questionSnap.data();
      // Eğer soru zaten atanmışsa veya cevaplanmışsa atama yapma
      if (data == null || data['status'] != 'pending') {
        return false;
      }
      await questionRef.update({
        'status': 'assigned',
        'assignedTeacherId': teacherId,
        'assignedAt': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> rateAnswer(String questionId, double rating) async {
    try {
      await _firestore.collection('questions').doc(questionId).update({
        'rating': rating,
        'ratedAt': FieldValue.serverTimestamp(),
      });

      // Soruyu güncelle
      final doc =
          await _firestore.collection('questions').doc(questionId).get();
      if (doc.exists) {
        final data = doc.data()!;
        data['id'] = doc.id;

        // Mevcut soruları güncelle
        final index = _questions.indexWhere((q) => q['id'] == questionId);
        if (index != -1) {
          _questions[index] = data;
          notifyListeners();
        }
      }
    } catch (e) {
      _error = 'Değerlendirme yapılırken bir hata oluştu: $e';
      notifyListeners();
    }
  }

  // Öğretmenin ortalama rating'ini hesapla
  Future<double> getTeacherAverageRating(String teacherId) async {
    try {
      final querySnapshot = await _firestore
          .collection('questions')
          .where('assignedTeacherId', isEqualTo: teacherId)
          .where('status', isEqualTo: 'answered')
          .where('rating', isNotEqualTo: null)
          .get();

      if (querySnapshot.docs.isEmpty) return 0.0;

      double totalRating = 0;
      int ratedCount = 0;

      for (var doc in querySnapshot.docs) {
        final data = doc.data();
        if (data['rating'] != null) {
          totalRating += (data['rating'] as num).toDouble();
          ratedCount++;
        }
      }

      return ratedCount > 0 ? totalRating / ratedCount : 0.0;
    } catch (e) {
      _error = 'Öğretmen değerlendirmesi alınırken bir hata oluştu: $e';
      notifyListeners();
      return 0.0;
    }
  }
}
