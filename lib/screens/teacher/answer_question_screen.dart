import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../constants/colors.dart';
import 'package:provider/provider.dart';
import '../../providers/cloudinary_provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../providers/question_timer_provider.dart';
import '../../providers/questions_provider.dart';
import '../../providers/auth_provider.dart';

class AnswerQuestionScreen extends StatefulWidget {
  final Map<String, dynamic> question;

  const AnswerQuestionScreen({
    super.key,
    required this.question,
  });

  @override
  State<AnswerQuestionScreen> createState() => _AnswerQuestionScreenState();
}

class _AnswerQuestionScreenState extends State<AnswerQuestionScreen> {
  final _cevapController = TextEditingController();
  File? _image;
  final _picker = ImagePicker();
  bool _isLoading = false;
  String? selectedSubject;
  late QuestionTimerProvider _timerProvider;

  final List<Map<String, dynamic>> _subjects = [
    {
      'name': 'Matematik',
      'icon': Icons.calculate,
      'isActive': true,
    },
    {
      'name': 'Fizik',
      'icon': Icons.science,
      'isActive': false,
    },
    {
      'name': 'Kimya',
      'icon': Icons.science_outlined,
      'isActive': false,
    },
    {
      'name': 'Biyoloji',
      'icon': Icons.biotech,
      'isActive': false,
    },
    {
      'name': 'Türkçe',
      'icon': Icons.menu_book,
      'isActive': false,
    },
    {
      'name': 'İngilizce',
      'icon': Icons.language,
      'isActive': false,
    },
    {
      'name': 'Tarih',
      'icon': Icons.history_edu,
      'isActive': false,
    },
    {
      'name': 'Coğrafya',
      'icon': Icons.public,
      'isActive': false,
    },
  ];

  @override
  void initState() {
    super.initState();
    _timerProvider = QuestionTimerProvider();
    final assignedAtTimestamp = widget.question['assignedAt'] as Timestamp?;
    if (assignedAtTimestamp != null) {
      _timerProvider.start(assignedAtTimestamp.toDate());
    }
    _timerProvider.addListener(_timerListener);
  }

  void _timerListener() {
    if (_timerProvider.isExpired) {
      _showExpiredDialog();
    }
  }

  Future<void> _releaseQuestion() async {
    setState(() {
      _isLoading = true;
    });
    try {
      await FirebaseFirestore.instance
          .collection('questions')
          .doc(widget.question['id'])
          .update({
        'status': 'pending',
        'assignedTeacherId': null,
        'assignedAt': null,
      });
      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Serbest bırakılırken hata oluştu: $e')),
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

  void _showExpiredDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Süre Doldu'),
        content: const Text(
            '20 dakika içinde cevap verilmediği için soru tekrar havuza döndü.'),
        actions: [
          TextButton(
            onPressed: () async {
              await _releaseQuestion();
              if (mounted) Navigator.pop(context);
            },
            child: const Text('Tamam'),
          ),
        ],
      ),
    );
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

  Future<void> _submitAnswer() async {
    if (selectedSubject == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen bir ders seçin')),
      );
      return;
    }

    if (_cevapController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen cevabınızı yazın')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final cloudinaryProvider = context.read<CloudinaryProvider>();
      String? imageUrl;

      if (_image != null) {
        imageUrl = await cloudinaryProvider.uploadImage(_image!.path);
      }

      // Firestore'da soruyu güncelle
      await FirebaseFirestore.instance
          .collection('questions')
          .doc(widget.question['id'])
          .update({
        'answer': _cevapController.text,
        'answerImageUrl': imageUrl,
        'status': 'answered',
        'answeredAt': FieldValue.serverTimestamp(),
        'assignedTeacherId': context.read<AuthProvider>().userId,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cevap başarıyla gönderildi')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Bir hata oluştu: $e')),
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
  void dispose() {
    _timerProvider.removeListener(_timerListener);
    _timerProvider.dispose();
    _cevapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<QuestionTimerProvider>.value(
      value: _timerProvider,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text(
            'Cevap Ver',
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
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Soru özet kartı
              Card(
                margin: const EdgeInsets.only(bottom: 16),
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.question['subject'] ?? '',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.nightBlue,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  widget.question['studentName'] ??
                                      'Bilinmeyen Öğrenci',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey[600],
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        widget.question['question'] ?? '',
                        style: const TextStyle(fontSize: 16),
                      ),
                      if (widget.question['imageUrl'] != null) ...[
                        const SizedBox(height: 12),
                        GestureDetector(
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (context) => Dialog(
                                backgroundColor: Colors.transparent,
                                child: InteractiveViewer(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Image.network(
                                      widget.question['imageUrl'],
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              widget.question['imageUrl'],
                              height: 200,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              Consumer<QuestionTimerProvider>(
                builder: (context, timer, child) {
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.timer, color: AppColors.nightBlue),
                          const SizedBox(width: 8),
                          Text(
                            timer.formattedTime,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.nightBlue,
                            ),
                          ),
                        ],
                      ),
                      ElevatedButton.icon(
                        onPressed: _isLoading ? null : _releaseQuestion,
                        icon:
                            const Icon(Icons.undo, color: AppColors.nightBlue),
                        label: const Text(
                          'Serbest Bırak',
                          style: TextStyle(
                            color: AppColors.nightBlue,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.nightBlue,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(
                              vertical: 8, horizontal: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                            side: BorderSide(color: Colors.grey.shade300),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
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
                      child: Text('Ders Seçin'),
                    ),
                    items: _subjects.map((subject) {
                      final bool isActive = subject['isActive'] as bool;
                      return DropdownMenuItem<String>(
                        value: isActive ? subject['name'] : null,
                        enabled: isActive,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Row(
                            children: [
                              Icon(
                                subject['icon'],
                                color: isActive
                                    ? AppColors.nightBlue
                                    : Colors.grey.shade400,
                                size: 24,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                subject['name'],
                                style: TextStyle(
                                  color: isActive
                                      ? Colors.black
                                      : Colors.grey.shade400,
                                  fontSize: 16,
                                ),
                              ),
                              if (!isActive)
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
                child: TextField(
                  controller: _cevapController,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    hintText: 'Cevabınızı yazın...',
                    contentPadding: EdgeInsets.all(16),
                    border: InputBorder.none,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _takePhoto,
                      icon: const Icon(Icons.camera_alt),
                      label: const Text('Fotoğraf Çek'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.nightBlue,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: BorderSide(color: Colors.grey.shade300),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _pickImage,
                      icon: const Icon(Icons.photo_library),
                      label: const Text('Galeriden Seç'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.nightBlue,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: BorderSide(color: Colors.grey.shade300),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (_image != null) ...[
                const SizedBox(height: 16),
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        _image!,
                        height: 200,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.5),
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.close, color: Colors.white),
                          onPressed: () {
                            setState(() {
                              _image = null;
                            });
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 24),
              if (selectedSubject != null)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _submitAnswer,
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
                            'Cevabı Gönder',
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
      ),
    );
  }
}
