import 'package:demo_app/model/mcqs.dart';
import 'package:flutter/material.dart';

class MCQsQuestion extends StatefulWidget {
  const MCQsQuestion({super.key});


  @override
  State<MCQsQuestion> createState() => _MCQsQuestionState();
}

class _MCQsQuestionState extends State<MCQsQuestion> {
  String? selectedOption;
  int currentQuestionIndex = 0;
  int correctAnswersCount = 0;
  int incorrectAnswersCount = 0;
  int skippedQuestionsCount = 0;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('MCQs Questions'),
      ),
      body: SafeArea(child: SingleChildScrollView(
        child:currentQuestionIndex==10 ? Column(
          children: [
            Text('Quiz Completed!'),
            SizedBox(height: 20,),
            Text('Correct Answers: $correctAnswersCount'),
            SizedBox(height: 10,),
            Text('Incorrect Answers: $incorrectAnswersCount'),
             SizedBox(height: 20,),
             GestureDetector(
              onTap: () {
                // Restart the quiz
                setState(() {
                  currentQuestionIndex = 0;
                  correctAnswersCount = 0;
                  incorrectAnswersCount = 0;
                  selectedOption = null;
                });
              },
              child: Container(
                height: 50,
                width:330,
                decoration: BoxDecoration(
                  color: Colors.blue, 
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(child: Text('Restart Quiz')),
              ),
            )
          ],
        ) :Column(
          children: [
           Text('Question ${currentQuestionIndex + 1}: ${mcqsList[currentQuestionIndex].question}'),
           Row(
            children: [
              Radio(
                value: mcqsList[currentQuestionIndex].option1,
                // ignore: deprecated_member_use
                groupValue: selectedOption,
                // ignore: deprecated_member_use
                onChanged: (value) {
                  setState(() {
                    selectedOption = value!;
                  });
                },
              ),
              Text(mcqsList[currentQuestionIndex].option1),
            ],
           ),
            Row(
            children: [
              Radio(
                value: mcqsList[currentQuestionIndex].option2,
                // ignore: deprecated_member_use
                groupValue: selectedOption,
                // ignore: deprecated_member_use
                onChanged: (value) {
                  setState(() {
                    selectedOption = value!;
                  });
                },
              ),
              Text(mcqsList[currentQuestionIndex].option2),
            ],
           ),
            Row(
            children: [
              Radio(
                value: mcqsList[currentQuestionIndex].option3,
                // ignore: deprecated_member_use
                groupValue: selectedOption,
                // ignore: deprecated_member_use
                onChanged: (value) {
                  setState(() {
                    selectedOption = value!;
                  });
                },
              ),
              Text(mcqsList[currentQuestionIndex].option3),
            ],
           ),
             SizedBox(height: 20,),
             GestureDetector(
              onTap: () {
                if (selectedOption == mcqsList[currentQuestionIndex].correctAnswer) {
                  correctAnswersCount++;
                } else {
                  incorrectAnswersCount++;
                }
                 if (selectedOption == null) {
                  skippedQuestionsCount++;
                }
                setState(() {
                    currentQuestionIndex++;
                    selectedOption = null; // Reset selected option for the next question
                
                });
              },
              child: Container(
                height: 50,
                width:330,
                decoration: BoxDecoration(
                  color: Colors.blue, 
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(child: Text('Next Question')),
              ),
            )// Add your MCQs questions and options here
          ],
        ),
      )),
    );
  }
}