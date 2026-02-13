import 'dart:io';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:http_parser/http_parser.dart';
import 'package:path/path.dart' as path;

class CloudinaryProvider extends ChangeNotifier {
  static const String cloudName = 'dj1vwgxav';
  static const String uploadPreset = 'flutter_upload';
  static const String cloudinaryUrl =
      'https://api.cloudinary.com/v1_1/$cloudName/image/upload';

  final Dio _dio = Dio();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  bool _isLoading = false;
  String? _error;
  String? _uploadedImageUrl;

  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get uploadedImageUrl => _uploadedImageUrl;

  Future<void> uploadPhotoAndSaveToFirebase({
    required String studentId,
    required String teacherId,
    required String subject,
    required String question,
    String? imagePath,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      if (imagePath != null) {
        // Dosya uzantısını al
        final extension = path.extension(imagePath).toLowerCase();

        // FormData oluştur
        final formData = FormData.fromMap({
          'file': await MultipartFile.fromFile(
            imagePath,
            contentType: MediaType('image', extension.replaceAll('.', '')),
          ),
          'upload_preset': uploadPreset,
          'folder': 'questions',
          'context': jsonEncode({
            'studentId': studentId,
            'teacherId': teacherId,
            'subject': subject,
          }),
        });

        // Cloudinary'ye yükle
        final response = await _dio.post(
          cloudinaryUrl,
          data: formData,
          onSendProgress: (count, total) {
            // İlerleme durumunu takip etmek için kullanılabilir
            print(
                'Upload Progress: ${(count / total * 100).toStringAsFixed(2)}%');
          },
        );

        if (response.statusCode == 200) {
          _uploadedImageUrl = response.data['secure_url'];

          // Firestore'a soru kaydı oluşturma
          final questionData = {
            'studentId': studentId,
            'teacherId': teacherId,
            'imageUrl': _uploadedImageUrl,
            'subject': subject,
            'question': question,
            'createdAt': FieldValue.serverTimestamp(),
            'status': 'pending',
            'answer': '',
            'answeredAt': null,
          };

          // Yeni soru dökümanı ekle ve ID'sini al
          final questionRef =
              await _firestore.collection('questions').add(questionData);
          final questionId = questionRef.id;

          // Öğrencinin sorular listesini güncelle
          final studentDocRef = _firestore.collection('users').doc(studentId);

          // Öğrenci dokümanını kontrol et
          final studentDoc = await studentDocRef.get();
          if (studentDoc.exists) {
            try {
              // Kullanıcı dokümanında questions dizisi var mı kontrol et
              await studentDocRef.update({
                'questions': FieldValue.arrayUnion([
                  {
                    'questionId': questionId,
                    'status': 'pending',
                    'createdAt': FieldValue.serverTimestamp(),
                  }
                ])
              });
            } catch (e) {
              // Dizi yoksa oluştur
              await studentDocRef.set({
                'questions': [
                  {
                    'questionId': questionId,
                    'status': 'pending',
                    'createdAt': FieldValue.serverTimestamp(),
                  }
                ]
              }, SetOptions(merge: true));
            }
          } else {
            print('Öğrenci belgesi bulunamadı: $studentId');
          }

          // Öğretmenin sorular listesini güncelle
          final teacherDocRef = _firestore.collection('users').doc(teacherId);

          // Öğretmen dokümanını kontrol et
          final teacherDoc = await teacherDocRef.get();
          if (teacherDoc.exists) {
            try {
              // Kullanıcı dokümanında questions dizisi var mı kontrol et
              await teacherDocRef.update({
                'questions': FieldValue.arrayUnion([
                  {
                    'questionId': questionId,
                    'status': 'pending',
                    'createdAt': FieldValue.serverTimestamp(),
                  }
                ])
              });
            } catch (e) {
              // Dizi yoksa oluştur
              await teacherDocRef.set({
                'questions': [
                  {
                    'questionId': questionId,
                    'status': 'pending',
                    'createdAt': FieldValue.serverTimestamp(),
                  }
                ]
              }, SetOptions(merge: true));
            }
          } else {
            print('Öğretmen belgesi bulunamadı: $teacherId');
          }

          print('Soru başarıyla kaydedildi: $questionId');
        } else {
          _error =
              'Fotoğraf yüklenirken bir hata oluştu: ${response.statusMessage}';
        }
      }
    } on DioException catch (e) {
      print('Dio Error: ${e.message}');
      print('Dio Error Response: ${e.response?.data}');
      _error = 'Fotoğraf yüklenirken bir hata oluştu: ${e.message}';
    } on FirebaseException catch (e) {
      print('Firebase Error: ${e.message}');
      _error = 'Firestore\'a kaydetme hatası: ${e.message}';
    } catch (e) {
      print('General Error: $e');
      _error = 'Fotoğraf yüklenirken bir hata oluştu: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String> uploadImage(String imagePath) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          imagePath,
          filename: 'upload.jpg',
          contentType: MediaType('image', 'jpeg'),
        ),
        'upload_preset': uploadPreset,
      });

      final response = await _dio.post(
        cloudinaryUrl,
        data: formData,
        onSendProgress: (sent, total) {
          print(
              'Yükleme ilerlemesi: ${(sent / total * 100).toStringAsFixed(2)}%');
        },
      );

      if (response.statusCode == 200) {
        final imageUrl = response.data['secure_url'] as String;
        return imageUrl;
      } else {
        throw 'Resim yükleme başarısız: ${response.statusCode}';
      }
    } catch (e) {
      print('Resim yükleme hatası: $e');
      rethrow;
    }
  }

  void reset() {
    _isLoading = false;
    _error = null;
    _uploadedImageUrl = null;
    notifyListeners();
  }
}
