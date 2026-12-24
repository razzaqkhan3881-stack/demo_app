import 'package:demo_app/model/mcqs.dart';
import 'package:flutter/material.dart';

class MCQSListViewBuilder extends StatefulWidget {
  const MCQSListViewBuilder({super.key});

  @override
  State<MCQSListViewBuilder> createState() => _MCQSListViewBuilderState();
}

class _MCQSListViewBuilderState extends State<MCQSListViewBuilder> {
  late List<String?> _selectedAnswers;
  bool _isSubmitted = false;

  @override
  void initState() {
    super.initState();
    _selectedAnswers = List<String?>.filled(mcqsList.length, null);
  }

  int get _correctAnswers => mcqsList
      .asMap()
      .entries
      .where(
        (entry) => _selectedAnswers[entry.key] == entry.value.correctAnswer,
      )
      .length;

  int get _wrongAnswers => mcqsList.length - _correctAnswers - _skippedAnswers;

  int get _skippedAnswers =>
      _selectedAnswers.where((answer) => answer == null).length;

  void _submitQuiz() {
    setState(() {
      _isSubmitted = true;
    });
  }

  void _restartQuiz() {
    setState(() {
      _selectedAnswers = List<String?>.filled(mcqsList.length, null);
      _isSubmitted = false;
    });
  }

  Widget _buildOption({required int questionIndex, required String option}) {
    final selected = _selectedAnswers[questionIndex] == option;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Material(
        color: selected ? Colors.green.shade50 : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            setState(() {
              _selectedAnswers[questionIndex] = option;
            });
          },
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selected ? Colors.green.shade600 : Colors.grey.shade200,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                  color: selected ? Colors.green.shade700 : Colors.grey,
                  size: 21,
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(option)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuestionCard(int index) {
    final question = mcqsList[index];
    final options = [question.option1, question.option2, question.option3];

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'QUESTION ${index + 1}',
              style: TextStyle(
                color: Colors.green.shade700,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              question.question,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            ...options.map(
              (option) => _buildOption(questionIndex: index, option: option),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScoreTile({
    required String label,
    required int count,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      elevation: 0,
      color: color.withValues(alpha: 0.08),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 12),
            Expanded(child: Text(label)),
            Text(
              '$count',
              style: TextStyle(
                color: color,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResults() {
    final percentage = mcqsList.isEmpty
        ? 0
        : (_correctAnswers / mcqsList.length * 100).round();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 24),
            CircleAvatar(
              radius: 42,
              backgroundColor: Colors.green.shade50,
              child: Icon(
                Icons.emoji_events_rounded,
                color: Colors.green.shade700,
                size: 44,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Quiz complete!',
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              'You answered $_correctAnswers out of ${mcqsList.length} correctly.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 18),
            Text(
              '$percentage%',
              style: TextStyle(
                color: Colors.green.shade700,
                fontSize: 44,
                fontWeight: FontWeight.bold,
              ),
            ),
            _buildScoreTile(
              label: 'Correct answers',
              count: _correctAnswers,
              icon: Icons.check_circle_outline,
              color: Colors.green,
            ),
            _buildScoreTile(
              label: 'Wrong answers',
              count: _wrongAnswers,
              icon: Icons.cancel_outlined,
              color: Colors.red,
            ),
            _buildScoreTile(
              label: 'Skipped questions',
              count: _skippedAnswers,
              icon: Icons.remove_circle_outline,
              color: Colors.orange.shade800,
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _restartQuiz,
                icon: const Icon(Icons.replay_rounded),
                label: const Text('Try again'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade700,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text(
          'MCQ Practice',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
      ),
      body: _isSubmitted
          ? _buildResults()
          : SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Your questions',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${_selectedAnswers.where((answer) => answer != null).length}'
                              ' / ${mcqsList.length} answered',
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: mcqsList.isEmpty
                                ? 0
                                : _selectedAnswers
                                          .where((answer) => answer != null)
                                          .length /
                                      mcqsList.length,
                            minHeight: 7,
                            backgroundColor: Colors.green.shade50,
                            color: Colors.green.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: mcqsList.isEmpty
                        ? const Center(child: Text('No questions available.'))
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                            itemCount: mcqsList.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) =>
                                _buildQuestionCard(index),
                          ),
                  ),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, -3),
                        ),
                      ],
                    ),
                    child: ElevatedButton.icon(
                      onPressed: mcqsList.isEmpty ? null : _submitQuiz,
                      icon: const Icon(Icons.check_rounded),
                      label: const Text('Submit answers'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green.shade700,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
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
