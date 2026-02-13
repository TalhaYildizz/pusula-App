import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../providers/questions_provider.dart';
import '../../providers/auth_provider.dart';
import '../../constants/colors.dart';
import 'package:intl/intl.dart';
import 'answer_question_screen.dart';

class TeacherQuestionsScreen extends StatefulWidget {
  const TeacherQuestionsScreen({super.key});

  @override
  State<TeacherQuestionsScreen> createState() => _TeacherQuestionsScreenState();
}

class _TeacherQuestionsScreenState extends State<TeacherQuestionsScreen> {
  Set<String> selectedSegment = {'pending'};

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  @override
  void didUpdateWidget(covariant TeacherQuestionsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    final userId = context.read<AuthProvider>().userId;
    if (userId == null) return;

    if (selectedSegment.contains('pending')) {
      await context.read<QuestionsProvider>().fetchPendingQuestions();
    } else {
      await context
          .read<QuestionsProvider>()
          .fetchTeacherAnsweredQuestions(userId);
    }
  }

  List<Map<String, dynamic>> _getFilteredQuestions(
      List<Map<String, dynamic>> questions) {
    return questions;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: SegmentedButton<String>(
            segments: const [
              ButtonSegment<String>(
                value: 'pending',
                label: Text('Bekleyen'),
                icon: Icon(Icons.pending_actions),
              ),
              ButtonSegment<String>(
                value: 'answered',
                label: Text('Çözülen'),
                icon: Icon(Icons.check_circle),
              ),
            ],
            selected: selectedSegment,
            onSelectionChanged: (Set<String> newSelection) {
              setState(() {
                selectedSegment = newSelection;
              });
              _loadQuestions();
            },
            style: ButtonStyle(
              backgroundColor: MaterialStateProperty.resolveWith<Color>(
                (Set<MaterialState> states) {
                  if (states.contains(MaterialState.selected)) {
                    return AppColors.nightBlue;
                  }
                  return Colors.white;
                },
              ),
              foregroundColor: MaterialStateProperty.resolveWith<Color>(
                (Set<MaterialState> states) {
                  if (states.contains(MaterialState.selected)) {
                    return Colors.white;
                  }
                  return AppColors.nightBlue;
                },
              ),
            ),
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _loadQuestions,
            child: Consumer<QuestionsProvider>(
              builder: (context, questionsProvider, child) {
                if (questionsProvider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (questionsProvider.error != null) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(questionsProvider.error!),
                        ElevatedButton(
                          onPressed: _loadQuestions,
                          child: const Text('Tekrar Dene'),
                        ),
                      ],
                    ),
                  );
                }

                final filteredQuestions =
                    _getFilteredQuestions(questionsProvider.questions);

                if (filteredQuestions.isEmpty) {
                  return Center(
                    child: Text(
                      selectedSegment.contains('answered')
                          ? 'Henüz çözülmüş soru bulunmuyor.'
                          : 'Bekleyen soru bulunmuyor.',
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredQuestions.length,
                  itemBuilder: (context, index) {
                    final question = filteredQuestions[index];
                    final status =
                        questionsProvider.getQuestionStatus(question['status']);
                    final createdAt =
                        (question['createdAt'] as Timestamp).toDate();
                    final formattedDate =
                        DateFormat('dd.MM.yyyy HH:mm').format(createdAt);

                    return Card(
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        question['subject'],
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.nightBlue,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        question['studentName'] ??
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
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _getStatusColor(question['status']),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    status,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              question['question'],
                              style: const TextStyle(fontSize: 16),
                            ),
                            if (question['imageUrl'] != null) ...[
                              const SizedBox(height: 12),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  question['imageUrl'],
                                  height: 200,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ],
                            const SizedBox(height: 12),
                            Text(
                              formattedDate,
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 12,
                              ),
                            ),
                            if (question['answer'] != null &&
                                question['answer'].isNotEmpty) ...[
                              const Divider(height: 24),
                              const Text(
                                'Cevap:',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.nightBlue,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                question['answer'],
                                style: const TextStyle(fontSize: 16),
                              ),
                            ],
                            if (question['status'] == 'pending') ...[
                              const SizedBox(height: 16),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton.icon(
                                    onPressed: () async {
                                      final userId =
                                          context.read<AuthProvider>().userId;
                                      if (userId == null) return;
                                      final assigned = await context
                                          .read<QuestionsProvider>()
                                          .assignQuestionToTeacher(
                                              question['id'], userId);
                                      if (assigned) {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                AnswerQuestionScreen(
                                              question: question,
                                            ),
                                          ),
                                        ).then((_) => _loadQuestions());
                                      } else {
                                        showDialog(
                                          context: context,
                                          builder: (context) => AlertDialog(
                                            title: const Text('Soru Atanamadı'),
                                            content: const Text(
                                                'Bu soru başka bir öğretmen tarafından seçildi veya cevaplandı.'),
                                            actions: [
                                              TextButton(
                                                onPressed: () =>
                                                    Navigator.pop(context),
                                                child: const Text('Tamam'),
                                              ),
                                            ],
                                          ),
                                        );
                                      }
                                    },
                                    icon: const Icon(
                                      Icons.rate_review_rounded,
                                      color: AppColors.nightBlue,
                                    ),
                                    label: const Text(
                                      'Cevap Ver',
                                      style: TextStyle(
                                        color: AppColors.nightBlue,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'answered':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
