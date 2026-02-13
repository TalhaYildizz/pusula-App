import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AuthProvider extends ChangeNotifier {
  // Pub.dev örneğinde olduğu gibi main.dart'taki auth nesnesini kullanabilir
  // Ancak şu an için basit tutuyoruz
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  User? _user;
  Map<String, dynamic>? _userData;
  bool _isLoading = false;
  String? _error;

  User? get user => _user;
  Map<String, dynamic>? get userData => _userData;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get userId => _user?.uid;

  // userData içindeki userType değerini döndüren yardımcı fonksiyon
  String? getUserType() => _userData?['userType'];

  // Dışarıdan verilen auth ve firestore nesnelerini kabul eden constructor
  AuthProvider({FirebaseAuth? auth, FirebaseFirestore? firestore})
      : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance {
    // Kullanıcı oturum durumunu dinle
    _setUserChangesListener();
  }

  // Firebase Auth 5.x sürümüyle uyumlu çalışması için ayrı bir listener metodu
  void _setUserChangesListener() {
    try {
      _auth.authStateChanges().listen((User? user) {
        _onUserChanged(user);
      }, onError: (error) {
        print('Auth state değişikliği hatası: $error');
      });
    } catch (e) {
      print('Listener kurulumu hatası: $e');
    }
  }

  // Kullanıcı değiştiğinde çağrılacak metod
  void _onUserChanged(User? user) {
    // Veri temizle, böylece eski hata olursa yeni oturum açmada sorun çıkmaz
    _userData = null;

    if (user != null) {
      try {
        // Doğrudan User nesnesini atamak yerine güvenli bir yapı kullan
        _user = user;

        // Kullanıcı bilgilerini yükle
        _loadUserData();
      } catch (e) {
        print('Kullanıcı bilgisi işleme hatası: $e');
      }
    } else {
      _user = null;
    }

    notifyListeners();
  }

  Future<void> _loadUserData() async {
    if (_user == null) return;

    try {
      // User nesnesinden sadece uid bilgisini al
      final uid = _user!.uid;
      if (uid.isEmpty) {
        print('Kullanıcı ID boş');
        return;
      }

      // Önce öğrenci koleksiyonunda ara
      var doc = await _firestore.collection('students').doc(uid).get();

      // Eğer öğrenci değilse öğretmen koleksiyonunda ara
      if (!doc.exists) {
        doc = await _firestore.collection('teachers').doc(uid).get();
      }

      if (doc.exists) {
        _userData = doc.data();
        notifyListeners();
      }
    } catch (e) {
      print('Kullanıcı verileri yüklenemedi: $e');
    }
  }

  Future<void> signUp({
    required String email,
    required String password,
    required String name,
    required bool isStudent,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      // PigeonUserDetails hatasını özel yaklaşımla önle
      UserCredential? userCredential;
      String? uid;

      try {
        // 1. Adım: Kullanıcı oluştur
        userCredential = await _auth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );

        // 2. Adım: Güvenli bir şekilde UID bilgisini al
        uid = userCredential.user?.uid;
      } catch (e) {
        // PigeonUserDetails hatasını kontrol et
        if (e.toString().contains('PigeonUserDetails')) {
          print(
              'Kayıt sırasında PigeonUserDetails hatası yakalandı, alternatif yöntem deneniyor');

          // Kullanıcı oluşturulduysa, bir süre bekle ve current user'ı almayı dene
          await Future.delayed(const Duration(milliseconds: 500));

          // Güncel kullanıcıyı al (kayıt başarılı olmuş olabilir)
          final currentUser = _auth.currentUser;
          if (currentUser != null) {
            uid = currentUser.uid;
            print('Alternatif yöntemle UID alındı: $uid');
          } else {
            throw Exception('Kullanıcı oluşturuldu ama UID alınamadı');
          }
        } else {
          // Diğer hataları yeniden fırlat
          rethrow;
        }
      }

      // UID alınamadıysa hata fırlat
      if (uid == null || uid.isEmpty) {
        throw Exception('Kullanıcı kimliği alınamadı');
      }

      // 3. Adım: Firestore için kullanıcı verilerini hazırla
      final userData = {
        'uid': uid,
        'email': email,
        'name': name,
        'userType': isStudent ? 'student' : 'teacher',
        'createdAt': DateTime.now().millisecondsSinceEpoch,
      };

      // 4. Adım: Kullanıcı tipine göre ilgili koleksiyona kaydet
      final collection = isStudent ? 'students' : 'teachers';
      await _firestore.collection(collection).doc(uid).set(userData);

      // 5. Adım: Kullanıcı verilerini manuel olarak yükle (authStateChanges'i beklemeden)
      try {
        _user = _auth.currentUser;
        _userData = userData;
        notifyListeners();
      } catch (e) {
        print('Manuel veri yükleme hatası: $e');
        // Kritik değil, devam et
      }
    } on FirebaseAuthException catch (e) {
      _error = _getErrorMessage(e.code);
    } catch (e) {
      _error = 'Kayıt işlemi sırasında bir hata oluştu: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      // Giriş yaparken olası PigeonUserDetails hatasını önlemek için özel yaklaşım
      try {
        // 1. Adım: Normal giriş
        await _auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
      } catch (e) {
        if (e.toString().contains('PigeonUserDetails')) {
          print('Giriş sırasında PigeonUserDetails hatası yakalandı');

          // 2. Adım: Giriş başarılı oldu mu kontrol et
          await Future.delayed(const Duration(milliseconds: 500));
          final currentUser = _auth.currentUser;

          // Eğer currentUser null değilse, giriş başarılıdır
          if (currentUser != null) {
            // Kullanıcı verilerini manuel olarak yükle
            try {
              final uid = currentUser.uid;

              // Öğrenci mi kontrol et
              var doc = await _firestore.collection('students').doc(uid).get();

              // Eğer öğrenci değilse öğretmen mi kontrol et
              if (!doc.exists) {
                doc = await _firestore.collection('teachers').doc(uid).get();
              }

              if (doc.exists) {
                _user = currentUser;
                _userData = doc.data();
                notifyListeners();
                return; // Başarılı, metodu sonlandır
              }
            } catch (loadError) {
              print('Giriş sonrası veri yükleme hatası: $loadError');
            }
          } else {
            // Giriş tamamen başarısız
            _error = 'Giriş yapılamadı';
          }
        } else {
          // Diğer hataları yeniden fırlat
          rethrow;
        }
      }
    } on FirebaseAuthException catch (e) {
      _error = _getErrorMessage(e.code);
    } catch (e) {
      _error = 'Giriş yapılırken bir hata oluştu: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    try {
      // Önce verileri temizle, sonra çıkış yap
      _user = null;
      _userData = null;
      notifyListeners();

      await _auth.signOut();
    } catch (e) {
      _error = 'Çıkış yapılırken bir hata oluştu: $e';
      notifyListeners();
    }
  }

  String _getErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'Bu e-posta adresi ile kayıtlı kullanıcı bulunamadı';
      case 'wrong-password':
        return 'Hatalı şifre';
      case 'email-already-in-use':
        return 'Bu e-posta adresi zaten kullanımda';
      case 'weak-password':
        return 'Şifre çok zayıf';
      case 'invalid-email':
        return 'Geçersiz e-posta adresi';
      case 'operation-not-allowed':
        return 'Bu işlem şu anda kullanılamıyor';
      case 'account-exists-with-different-credential':
        return 'Bu e-posta adresi farklı bir giriş yöntemi ile kullanımda';
      case 'network-request-failed':
        return 'İnternet bağlantınızı kontrol edin';
      case 'too-many-requests':
        return 'Çok fazla deneme yaptınız, lütfen daha sonra tekrar deneyin';
      case 'user-disabled':
        return 'Bu hesap devre dışı bırakılmış';
      case 'requires-recent-login':
        return 'Bu işlem için tekrar giriş yapmanız gerekiyor';
      default:
        return 'Bir hata oluştu: $code';
    }
  }
}
