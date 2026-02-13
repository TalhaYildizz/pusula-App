import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/questions_provider.dart';
import '../../providers/rating_provider.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ViewAnswerScreen extends StatefulWidget {
  final Map<String, dynamic> question;

  const ViewAnswerScreen({
    Key? key,
    required this.question,
  }) : super(key: key);

  @override
  State<ViewAnswerScreen> createState() => _ViewAnswerScreenState();
}

class _ViewAnswerScreenState extends State<ViewAnswerScreen> {
  bool _isRating = false;

  @override
  Widget build(BuildContext context) {
    final questionsProvider = context.watch<QuestionsProvider>();
    final ratingProvider = context.watch<RatingProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cevap Detayı'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Soru Detayları
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Soru',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(widget.question['question'] ?? ''),
                    if (widget.question['questionImageUrl'] != null) ...[
                      const SizedBox(height: 16),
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
                                    widget.question['questionImageUrl'],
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
                            widget.question['questionImageUrl'],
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
            const SizedBox(height: 16),

            // Cevap Detayları
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Öğretmenin Cevabı',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(widget.question['answer'] ?? ''),
                    if (widget.question['answerImageUrl'] != null) ...[
                      const SizedBox(height: 16),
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
                                    widget.question['answerImageUrl'],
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
                            widget.question['answerImageUrl'],
                            height: 200,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    Text(
                      'Cevaplanma Tarihi: ${DateFormat('dd.MM.yyyy HH:mm').format((widget.question['answeredAt'] as Timestamp).toDate())}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Değerlendirme Bölümü
            if (widget.question['status'] == 'answered' &&
                widget.question['rating'] == null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Cevabı Değerlendir',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(5, (index) {
                          final rating = index + 1;
                          return GestureDetector(
                            onTap: () {
                              // Tam yıldıza tıklandığında
                              ratingProvider.setRating(rating.toDouble());
                            },
                            onTapDown: (details) {
                              // Yarım yıldız için tıklama pozisyonunu kontrol et
                              final box =
                                  context.findRenderObject() as RenderBox;
                              final localPosition = details.localPosition;
                              final starWidth = box.size.width / 5;
                              final starIndex =
                                  (localPosition.dx / starWidth).floor();
                              final isHalfStar =
                                  localPosition.dx % starWidth < starWidth / 2;

                              if (isHalfStar) {
                                ratingProvider.setRating(starIndex + 0.5);
                              } else {
                                ratingProvider.setRating(starIndex + 1.0);
                              }
                            },
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 4),
                              child: Icon(
                                rating <= ratingProvider.rating
                                    ? Icons.star
                                    : rating - 0.5 <= ratingProvider.rating
                                        ? Icons.star_half
                                        : Icons.star_border,
                                color: Colors.amber,
                                size: 32,
                              ),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 16),
                      Center(
                        child: Text(
                          ratingProvider.ratingAsString,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isRating
                              ? null
                              : () async {
                                  setState(() => _isRating = true);
                                  try {
                                    await questionsProvider.rateAnswer(
                                      widget.question['id'],
                                      ratingProvider.rating,
                                    );
                                    if (mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                              'Değerlendirmeniz kaydedildi'),
                                        ),
                                      );
                                      Navigator.pop(context);
                                    }
                                  } catch (e) {
                                    if (mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text('Hata: $e'),
                                          backgroundColor: Colors.red,
                                        ),
                                      );
                                    }
                                  } finally {
                                    if (mounted) {
                                      setState(() => _isRating = false);
                                    }
                                  }
                                },
                          child: _isRating
                              ? const CircularProgressIndicator()
                              : const Text('Değerlendirmeyi Gönder'),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else if (widget.question['rating'] != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Değerlendirmeniz',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(5, (index) {
                          final rating = index + 1;
                          return Icon(
                            rating <= widget.question['rating']
                                ? Icons.star
                                : rating - 0.5 <= widget.question['rating']
                                    ? Icons.star_half
                                    : Icons.star_border,
                            color: Colors.amber,
                            size: 32,
                          );
                        }),
                      ),
                      const SizedBox(height: 8),
                      Center(
                        child: Text(
                          widget.question['rating'].toString(),
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
