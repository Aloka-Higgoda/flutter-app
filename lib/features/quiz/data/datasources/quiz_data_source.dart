import '../../domain/entities/quiz_question.dart';

/// Mock quiz data source.
class QuizDataSource {
  static const List<Activity> mockActivities = [
    Activity(
      id: 'act_1',
      type: 'reading',
      title: 'Reading',
      titleDe: 'Lesen',
      description: 'Der Berliner Mauer',
      totalTasks: 5,
      completedTasks: 3,
      xpReward: 50,
    ),
    Activity(
      id: 'act_2',
      type: 'speaking',
      title: 'Speaking',
      titleDe: 'Sprechen',
      description: "Pronunciation: 'Umlauts'",
      totalTasks: 4,
      completedTasks: 1,
      xpReward: 60,
    ),
    Activity(
      id: 'act_3',
      type: 'writing',
      title: 'Writing',
      titleDe: 'Schreiben',
      description: 'Formal Email Practice',
      totalTasks: 3,
      completedTasks: 0,
      xpReward: 40,
    ),
    Activity(
      id: 'act_4',
      type: 'listening',
      title: 'Listening',
      titleDe: 'Hören',
      description: 'Podcast: Berlin Today',
      totalTasks: 6,
      completedTasks: 2,
      xpReward: 45,
    ),
  ];

  static const List<QuizQuestion> mockQuizQuestions = [
    QuizQuestion(
      id: 'q1',
      type: 'speaking',
      prompt: 'Guten Morgen, wie geht es Ihnen?',
      translation: 'Good morning, how are you?',
      tip: "Focus on the 'eh' sound in 'geht'. Keep it short and clear.",
      xpReward: 15,
    ),
    QuizQuestion(
      id: 'q2',
      type: 'speaking',
      prompt: 'Wo ist der nächste Bahnhof?',
      translation: 'Where is the nearest train station?',
      tip: "The 'ch' in 'nächste' is a soft palatal sound, like whispering 'h'.",
      xpReward: 15,
    ),
    QuizQuestion(
      id: 'q3',
      type: 'speaking',
      prompt: 'Ich hätte gerne einen Kaffee, bitte.',
      translation: 'I would like a coffee, please.',
      tip: "Practice the umlaut 'ä' in 'hätte' — it sounds like 'eh' in 'bed'.",
      xpReward: 20,
    ),
    QuizQuestion(
      id: 'q4',
      type: 'speaking',
      prompt: 'Ich möchte ein frisches Brot kaufen.',
      translation: 'I would like to buy a fresh loaf of bread.',
      tip:
          "The 'ch' sound in 'möchte' is soft, like a cat hissing. Place your tongue behind your lower teeth.",
      xpReward: 20,
    ),
    QuizQuestion(
      id: 'q5',
      type: 'reading',
      prompt: 'Die Berliner Mauer war ein Symbol der Teilung.',
      translation: 'The Berlin Wall was a symbol of division.',
      options: ['division', 'unity', 'freedom', 'peace'],
      correctAnswer: 'division',
      xpReward: 10,
    ),
    QuizQuestion(
      id: 'q6',
      type: 'reading',
      prompt: 'Das Brandenburger Tor ist das berühmteste Wahrzeichen Berlins.',
      translation:
          'The Brandenburg Gate is the most famous landmark of Berlin.',
      options: ['monument', 'landmark', 'building', 'bridge'],
      correctAnswer: 'landmark',
      xpReward: 10,
    ),
    QuizQuestion(
      id: 'q7',
      type: 'writing',
      prompt: 'Write a formal greeting for an email to a professor.',
      translation: 'Sehr geehrter Herr/Frau Professor...',
      xpReward: 25,
    ),
    QuizQuestion(
      id: 'q8',
      type: 'listening',
      prompt: 'Listen and identify: Was möchten Sie bestellen?',
      translation: 'What would you like to order?',
      options: ['I want to order', 'What would you like to order?', 'The menu please', 'Check please'],
      correctAnswer: 'What would you like to order?',
      xpReward: 15,
    ),
    QuizQuestion(
      id: 'q9',
      type: 'speaking',
      prompt: 'Entschuldigung, können Sie mir helfen?',
      translation: 'Excuse me, can you help me?',
      tip: "Emphasize the 'sch' sound in 'Entschuldigung'. It's like English 'sh'.",
      xpReward: 20,
    ),
    QuizQuestion(
      id: 'q10',
      type: 'speaking',
      prompt: 'Ich lerne Deutsch seit drei Monaten.',
      translation: 'I have been learning German for three months.',
      tip: "Notice 'seit' uses the present tense in German, unlike English past tense.",
      xpReward: 15,
    ),
  ];
}
