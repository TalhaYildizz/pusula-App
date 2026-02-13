import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../providers/questions_provider.dart';
import '../../providers/auth_provider.dart';
import '../../constants/colors.dart';
import 'package:intl/intl.dart';
import '../../screens/student/view_answer_screen.dart';

class MyQuestionsScreen extends StatefulWidget {
  const MyQuestionsScreen({super.key});

  @override
  State<MyQuestionsScreen> createState() => _MyQuestionsScreenState();
}

class _MyQuestionsScreenState extends State<MyQuestionsScreen> {
  Set<String> selectedSegment = {'questions'};

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    final userId = context.read<AuthProvider>().userId;
    if (userId != null) {
      await context.read<QuestionsProvider>().fetchStudentQuestions(userId);
    }
  }

  List<Map<String, dynamic>> _getFilteredQuestions(
      List<Map<String, dynamic>> questions) {
    if (selectedSegment.contains('solutions')) {
      return questions.where((q) => q['status'] == 'answered').toList();
    }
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
                value: 'questions',
                label: Text('Sorularım'),
                icon: Icon(Icons.question_answer),
              ),
              ButtonSegment<String>(
                value: 'solutions',
                label: Text('Çözümler'),
                icon: Icon(Icons.check_circle),
              ),
            ],
            selected: selectedSegment,
            onSelectionChanged: (Set<String> newSelection) {
              setState(() {
                selectedSegment = newSelection;
              });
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
                      selectedSegment.contains('solutions')
                          ? 'Henüz çözülmüş soru bulunmuyor.'
                          : 'Henüz soru sormadınız.',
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
                                Text(
                                  question['subject'],
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.nightBlue,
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
                              if (question['answerImageUrl'] != null &&
                                  question['answerImageUrl'].isNotEmpty) ...[
                                const SizedBox(height: 12),
                                GestureDetector(
                                  onTap: () {
                                    showDialog(
                                      context: context,
                                      builder: (context) => Dialog(
                                        backgroundColor: Colors.transparent,
                                        child: InteractiveViewer(
                                          child: ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            child: Image.network(
                                              question['answerImageUrl'],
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
                                      question['answerImageUrl'],
                                      height: 200,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                            const SizedBox(height: 12),
                            TextButton(
                              onPressed: () {
                                if (question['status'] == 'answered') {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => ViewAnswerScreen(
                                        question: question,
                                      ),
                                    ),
                                  );
                                }
                              },
                              child: Text(
                                question['status'] == 'answered'
                                    ? 'Cevabı Gör'
                                    : 'Henüz cevaplanmadı',
                                style: const TextStyle(
                                  color: AppColors.nightBlue,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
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
