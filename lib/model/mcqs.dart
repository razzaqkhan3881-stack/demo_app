class MCQs{
  String question;
  String option1;
  String option2;
  String option3;
  String correctAnswer;
  String? selectedOption;
  MCQs({required this.question, required this.option1, required this.option2, required this.option3, required this.correctAnswer});
}
List<MCQs> mcqsList = [
  MCQs(
    question: "What is Programming Fundamentals?",
    option1: "A programming language",
    option2: "Basic concepts of programming",
    option3: "A database system",
    correctAnswer: "Basic concepts of programming",
  ),

  MCQs(
    question: "Which of the following is a valid data type in programming?",
    option1: "Integer",
    option2: "Paragraph",
    option3: "Sentence",
    correctAnswer: "Integer",
  ),

  MCQs(
    question: "What is the purpose of a variable?",
    option1: "To store data",
    option2: "To print output",
    option3: "To create loops",
    correctAnswer: "To store data",
  ),

  MCQs(
    question: "Which operator is used for addition?",
    option1: "+",
    option2: "-",
    option3: "*",
    correctAnswer: "+",
  ),

  MCQs(
    question: "What does an if statement do?",
    option1: "Repeats code",
    option2: "Makes decisions",
    option3: "Stores data",
    correctAnswer: "Makes decisions",
  ),

  MCQs(
    question: "Which loop is used when the number of iterations is known?",
    option1: "for loop",
    option2: "while loop",
    option3: "do-while loop",
    correctAnswer: "for loop",
  ),

  MCQs(
    question: "What is an algorithm?",
    option1: "A programming language",
    option2: "A step-by-step solution to a problem",
    option3: "A computer hardware device",
    correctAnswer: "A step-by-step solution to a problem",
  ),

  MCQs(
    question: "Which symbol is commonly used for assignment?",
    option1: "=",
    option2: "==",
    option3: "!=",
    correctAnswer: "=",
  ),

  MCQs(
    question: "What is the output statement used for?",
    option1: "To display information",
    option2: "To store data",
    option3: "To declare variables",
    correctAnswer: "To display information",
  ),

  MCQs(
    question: "What is debugging?",
    option1: "Finding and fixing errors in a program",
    option2: "Writing comments",
    option3: "Creating variables",
    correctAnswer: "Finding and fixing errors in a program",
  ),
];