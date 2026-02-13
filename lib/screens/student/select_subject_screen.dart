import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/colors.dart';
import '../../providers/cloudinary_provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/responsive_helper.dart';
import '../../widgets/custom_dropdown.dart';
import '../../widgets/custom_text_field.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

class SelectSubjectScreen extends StatefulWidget {
  const SelectSubjectScreen({super.key});

  @override
  State<SelectSubjectScreen> createState() => _SelectSubjectScreenState();
}

class _SelectSubjectScreenState extends State<SelectSubjectScreen> {
  String? selectedSubject;
  final List<Map<String, dynamic>> subjects = [
    {
      'name': 'Matematik',
      'icon': Icons.calculate_outlined,
      'isActive': true,
    },
    {
      'name': 'Fizik',
      'icon': Icons.science_outlined,
      'isActive': false,
    },
    {
      'name': 'Kimya',
      'icon': Icons.science_outlined,
      'isActive': false,
    },
    {
      'name': 'Biyoloji',
      'icon': Icons.biotech_outlined,
      'isActive': false,
    },
    {
      'name': 'Türkçe',
      'icon': Icons.menu_book_outlined,
      'isActive': false,
    },
    {
      'name': 'İngilizce',
      'icon': Icons.language_outlined,
      'isActive': false,
    },
    {
      'name': 'Tarih',
      'icon': Icons.history_edu_outlined,
      'isActive': false,
    },
    {
      'name': 'Coğrafya',
      'icon': Icons.public_outlined,
      'isActive': false,
    },
  ];
  final TextEditingController _soruController = TextEditingController();
  File? _image;
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;

  @override
  void dispose() {
    _soruController.dispose();
    super.dispose();
  }

  Future<void> _takePhoto() async {
    final XFile? photo = await _picker.pickImage(source: ImageSource.camera);
    if (photo != null) {
      setState(() {
        _image = File(photo.path);
      });
    }
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _image = File(image.path);
      });
    }
  }

  Future<void> _submitQuestion() async {
    if (selectedSubject == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen bir ders seçin')),
      );
      return;
    }

    if (_soruController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen sorunuzu yazın')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final authProvider = context.read<AuthProvider>();
      final cloudinaryProvider = context.read<CloudinaryProvider>();

      await cloudinaryProvider.uploadPhotoAndSaveToFirebase(
        studentId: authProvider.userId ?? '',
        teacherId: 'default_teacher_id',
        subject: selectedSubject!,
        question: _soruController.text,
        imagePath: _image?.path,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Soru başarıyla gönderildi')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        String errorMessage = 'Bir hata oluştu';

        if (e.toString().contains('permission-denied')) {
          errorMessage = 'Bu işlem için yetkiniz yok';
        } else if (e.toString().contains('not-found')) {
          errorMessage = 'İstenilen kaynak bulunamadı';
        } else if (e.toString().contains('already-exists')) {
          errorMessage = 'Bu kayıt zaten mevcut';
        } else if (e.toString().contains('invalid-argument')) {
          errorMessage = 'Geçersiz veri girişi';
        } else if (e.toString().contains('unavailable')) {
          errorMessage = 'Servis şu anda kullanılamıyor';
        } else if (e.toString().contains('unauthenticated')) {
          errorMessage = 'Oturum süreniz dolmuş, lütfen tekrar giriş yapın';
        } else if (e.toString().contains('network')) {
          errorMessage = 'İnternet bağlantınızı kontrol edin';
        } else if (e.toString().contains('storage')) {
          errorMessage = 'Fotoğraf yüklenirken bir hata oluştu';
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMessage)),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Ders Seçimi',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.grey),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.shade200,
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: selectedSubject,
                  isExpanded: true,
                  hint: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'Ders seçiniz',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                  icon: const Padding(
                    padding: EdgeInsets.only(right: 16),
                    child:
                        Icon(Icons.arrow_drop_down, color: AppColors.nightBlue),
                  ),
                  items: subjects.map((subject) {
                    return DropdownMenuItem<String>(
                      value: subject['name'],
                      enabled: subject['isActive'],
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          children: [
                            Icon(
                              subject['icon'],
                              color: subject['isActive']
                                  ? AppColors.nightBlue
                                  : Colors.grey.shade400,
                              size: 24,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              subject['name'],
                              style: TextStyle(
                                color: subject['isActive']
                                    ? Colors.black
                                    : Colors.grey.shade400,
                                fontSize: 16,
                              ),
                            ),
                            if (!subject['isActive'])
                              const Padding(
                                padding: EdgeInsets.only(left: 8),
                                child: Text(
                                  '(Yakında)',
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 12,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                  onChanged: (String? value) {
                    if (value != null) {
                      setState(() {
                        selectedSubject = value;
                      });
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 24),
            CustomTextField(
              controller: _soruController,
              maxLines: 5,
              hintText: 'Sorunuzu buraya yazın...',
            ),
            SizedBox(height: ResponsiveHelper.getAdaptiveHeight(context, 24)),
            if (_image != null)
              Container(
                width: 200,
                height: 200,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.file(
                    _image!,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: _takePhoto,
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Fotoğraf Çek'),
                ),
                ElevatedButton.icon(
                  onPressed: _pickImage,
                  icon: const Icon(Icons.photo_library),
                  label: const Text('Galeriden Seç'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            if (selectedSubject != null)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submitQuestion,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.nightBlue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          'Gönder',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
