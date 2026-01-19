import { QuizQuestion } from './quizData';

export const englishQuestions: QuizQuestion[] = [
  // EASY LEVEL (1-20)
  {
    id: 1,
    type: 'multiple-choice',
    level: 'easy',
    question: 'How do you say "Xin chào" in English?',
    options: ['Hello', 'Goodbye', 'Thank you', 'Sorry'],
    correctAnswer: 0,
    explanation: '"Hello" là cách nói "Xin chào" trong tiếng Anh.'
  },
  {
    id: 2,
    type: 'true-false',
    level: 'easy',
    question: '"Good morning" means "Chào buổi sáng"',
    options: ['True', 'False'],
    correctAnswer: 0,
    explanation: '"Good morning" đúng là có nghĩa "Chào buổi sáng".'
  },
  {
    id: 3,
    type: 'multiple-choice',
    level: 'easy',
    question: 'What is the correct response to "How are you?"',
    options: ['I am fine, thank you', 'I am 25 years old', 'I am a teacher', 'I am John'],
    correctAnswer: 0,
    explanation: '"I am fine, thank you" là câu trả lời phù hợp cho "How are you?"'
  },
  {
    id: 4,
    type: 'fill-blank',
    level: 'easy',
    question: 'My name ___ John.',
    correctAnswer: 'is',
    explanation: 'Sử dụng "is" với chủ ngữ số ít "My name".'
  },
  {
    id: 5,
    type: 'multiple-choice',
    level: 'easy',
    question: 'Choose the correct greeting for evening:',
    options: ['Good morning', 'Good afternoon', 'Good evening', 'Good night'],
    correctAnswer: 2,
    explanation: '"Good evening" dùng để chào buổi tối.'
  },
  {
    id: 6,
    type: 'true-false',
    level: 'easy',
    question: '"Thank you" is used to express gratitude.',
    options: ['True', 'False'],
    correctAnswer: 0,
    explanation: '"Thank you" được dùng để bày tỏ lòng biết ơn.'
  },
  {
    id: 7,
    type: 'multiple-choice',
    level: 'easy',
    question: 'What does "Goodbye" mean?',
    options: ['Xin chào', 'Tạm biệt', 'Cảm ơn', 'Xin lỗi'],
    correctAnswer: 1,
    explanation: '"Goodbye" có nghĩa là "Tạm biệt".'
  },
  {
    id: 8,
    type: 'fill-blank',
    level: 'easy',
    question: 'Nice to ___ you!',
    correctAnswer: 'meet',
    explanation: '"Nice to meet you" là cụm từ chào hỏi khi gặp lần đầu.'
  },
  {
    id: 9,
    type: 'multiple-choice',
    level: 'easy',
    question: 'How do you say "Cảm ơn" in English?',
    options: ['Sorry', 'Please', 'Thank you', 'Excuse me'],
    correctAnswer: 2,
    explanation: '"Thank you" có nghĩa là "Cảm ơn".'
  },
  {
    id: 10,
    type: 'matching',
    level: 'easy',
    question: 'Match greetings with meanings:',
    pairs: [
      { left: 'Hello', right: 'Xin chào' },
      { left: 'Goodbye', right: 'Tạm biệt' },
      { left: 'Thank you', right: 'Cảm ơn' },
      { left: 'Sorry', right: 'Xin lỗi' }
    ],
    correctAnswer: 'Hello-Xin chào,Goodbye-Tạm biệt,Thank you-Cảm ơn,Sorry-Xin lỗi'
  },
  {
    id: 11,
    type: 'multiple-choice',
    level: 'easy',
    question: 'I ___ a student.',
    options: ['am', 'is', 'are', 'be'],
    correctAnswer: 0,
    explanation: 'Dùng "am" với chủ ngữ "I".'
  },
  {
    id: 12,
    type: 'true-false',
    level: 'easy',
    question: '"Please" is a polite word.',
    options: ['True', 'False'],
    correctAnswer: 0,
    explanation: '"Please" là từ lịch sự khi yêu cầu.'
  },
  {
    id: 13,
    type: 'fill-blank',
    level: 'easy',
    question: 'See you ___! (Hẹn gặp lại)',
    correctAnswer: 'later',
    explanation: '"See you later" nghĩa là "Hẹn gặp lại".'
  },
  {
    id: 14,
    type: 'multiple-choice',
    level: 'easy',
    question: 'What is the plural of "book"?',
    options: ['book', 'books', 'bookes', 'bookies'],
    correctAnswer: 1,
    explanation: 'Thêm "s" để tạo số nhiều: books.'
  },
  {
    id: 15,
    type: 'true-false',
    level: 'easy',
    question: '"Yes" means đồng ý.',
    options: ['True', 'False'],
    correctAnswer: 0,
    explanation: '"Yes" có nghĩa là đồng ý, phải.'
  },
  {
    id: 16,
    type: 'multiple-choice',
    level: 'easy',
    question: 'She ___ a teacher.',
    options: ['am', 'is', 'are', 'be'],
    correctAnswer: 1,
    explanation: 'Dùng "is" với chủ ngữ số ít "She".'
  },
  {
    id: 17,
    type: 'fill-blank',
    level: 'easy',
    question: 'How ___ you?',
    correctAnswer: 'are',
    explanation: '"How are you?" là câu hỏi thăm hỏi.'
  },
  {
    id: 18,
    type: 'multiple-choice',
    level: 'easy',
    question: 'What color is the sky?',
    options: ['Red', 'Blue', 'Green', 'Yellow'],
    correctAnswer: 1,
    explanation: 'Bầu trời có màu xanh dương (blue).'
  },
  {
    id: 19,
    type: 'true-false',
    level: 'easy',
    question: '"Apple" is a fruit.',
    options: ['True', 'False'],
    correctAnswer: 0,
    explanation: 'Apple (táo) là một loại trái cây.'
  },
  {
    id: 20,
    type: 'multiple-choice',
    level: 'easy',
    question: 'We ___ students.',
    options: ['am', 'is', 'are', 'be'],
    correctAnswer: 2,
    explanation: 'Dùng "are" với chủ ngữ số nhiều "We".'
  },

  // MEDIUM LEVEL (21-40)
  {
    id: 21,
    type: 'multiple-choice',
    level: 'medium',
    question: 'I ___ to the market yesterday.',
    options: ['go', 'goes', 'went', 'going'],
    correctAnswer: 2,
    explanation: 'Dùng "went" (quá khứ của go) vì có "yesterday".'
  },
  {
    id: 22,
    type: 'fill-blank',
    level: 'medium',
    question: 'She has been studying English ___ three years.',
    correctAnswer: 'for',
    explanation: 'Dùng "for" với khoảng thời gian.'
  },
  {
    id: 23,
    type: 'multiple-choice',
    level: 'medium',
    question: 'Which sentence is correct?',
    options: [
      'He don\'t like coffee',
      'He doesn\'t likes coffee',
      'He doesn\'t like coffee',
      'He not like coffee'
    ],
    correctAnswer: 2,
    explanation: '"He doesn\'t like coffee" là câu đúng.'
  },
  {
    id: 24,
    type: 'matching',
    level: 'medium',
    question: 'Match emotions:',
    pairs: [
      { left: 'Happy', right: 'Vui' },
      { left: 'Sad', right: 'Buồn' },
      { left: 'Angry', right: 'Giận' },
      { left: 'Tired', right: 'Mệt' }
    ],
    correctAnswer: 'Happy-Vui,Sad-Buồn,Angry-Giận,Tired-Mệt'
  },
  {
    id: 25,
    type: 'true-false',
    level: 'medium',
    question: '"I have been working" is present perfect continuous.',
    options: ['True', 'False'],
    correctAnswer: 0,
    explanation: '"Have been working" là thì hiện tại hoàn thành tiếp diễn.'
  },
  {
    id: 26,
    type: 'multiple-choice',
    level: 'medium',
    question: 'They ___ playing football now.',
    options: ['is', 'am', 'are', 'be'],
    correctAnswer: 2,
    explanation: 'Dùng "are" với "They".'
  },
  {
    id: 27,
    type: 'fill-blank',
    level: 'medium',
    question: 'I will call you ___ I arrive.',
    correctAnswer: 'when',
    explanation: '"When" chỉ thời điểm.'
  },
  {
    id: 28,
    type: 'true-false',
    level: 'medium',
    question: '"Could" is past tense of "can".',
    options: ['True', 'False'],
    correctAnswer: 0,
    explanation: '"Could" là quá khứ của "can".'
  },
  {
    id: 29,
    type: 'multiple-choice',
    level: 'medium',
    question: 'She is ___ than her sister.',
    options: ['tall', 'taller', 'tallest', 'more tall'],
    correctAnswer: 1,
    explanation: 'Dùng "taller" khi so sánh hai người.'
  },
  {
    id: 30,
    type: 'fill-blank',
    level: 'medium',
    question: 'I have ___ finished my homework.',
    correctAnswer: 'just',
    explanation: '"Just" dùng với present perfect.'
  },
  {
    id: 31,
    type: 'multiple-choice',
    level: 'medium',
    question: 'I am good ___ English.',
    options: ['in', 'at', 'on', 'for'],
    correctAnswer: 1,
    explanation: '"Good at" là cụm từ đúng.'
  },
  {
    id: 32,
    type: 'true-false',
    level: 'medium',
    question: '"Much" is used with uncountable nouns.',
    options: ['True', 'False'],
    correctAnswer: 0,
    explanation: '"Much" dùng với danh từ không đếm được.'
  },
  {
    id: 33,
    type: 'fill-blank',
    level: 'medium',
    question: 'They have lived here ___ 2015.',
    correctAnswer: 'since',
    explanation: 'Dùng "since" với mốc thời gian.'
  },
  {
    id: 34,
    type: 'multiple-choice',
    level: 'medium',
    question: 'Superlative of "good" is:',
    options: ['gooder', 'goodest', 'better', 'best'],
    correctAnswer: 3,
    explanation: '"Best" là dạng so sánh nhất.'
  },
  {
    id: 35,
    type: 'matching',
    level: 'medium',
    question: 'Match verbs with past forms:',
    pairs: [
      { left: 'go', right: 'went' },
      { left: 'eat', right: 'ate' },
      { left: 'come', right: 'came' },
      { left: 'see', right: 'saw' }
    ],
    correctAnswer: 'go-went,eat-ate,come-came,see-saw'
  },
  {
    id: 36,
    type: 'true-false',
    level: 'medium',
    question: '"May" can ask for permission.',
    options: ['True', 'False'],
    correctAnswer: 0,
    explanation: '"May" dùng để xin phép.'
  },
  {
    id: 37,
    type: 'multiple-choice',
    level: 'medium',
    question: 'I ___ my keys yesterday.',
    options: ['lose', 'losed', 'lost', 'losted'],
    correctAnswer: 2,
    explanation: '"Lost" là quá khứ của "lose".'
  },
  {
    id: 38,
    type: 'fill-blank',
    level: 'medium',
    question: 'She speaks ___ fluently than me.',
    correctAnswer: 'more',
    explanation: 'Dùng "more" với trạng từ dài.'
  },
  {
    id: 39,
    type: 'multiple-choice',
    level: 'medium',
    question: 'Which expresses obligation?',
    options: ['can', 'may', 'must', 'might'],
    correctAnswer: 2,
    explanation: '"Must" diễn tả bắt buộc.'
  },
  {
    id: 40,
    type: 'true-false',
    level: 'medium',
    question: '"Few" means very little.',
    options: ['True', 'False'],
    correctAnswer: 0,
    explanation: '"Few" nghĩa là rất ít.'
  },

  // HARD LEVEL (41-60)
  {
    id: 41,
    type: 'multiple-choice',
    level: 'hard',
    question: 'If I ___ you, I would accept.',
    options: ['am', 'was', 'were', 'be'],
    correctAnswer: 2,
    explanation: 'Câu điều kiện loại 2 dùng "were".'
  },
  {
    id: 42,
    type: 'fill-blank',
    level: 'hard',
    question: 'The book ___ by millions.',
    correctAnswer: 'was read',
    explanation: 'Câu bị động: was + past participle.'
  },
  {
    id: 43,
    type: 'multiple-choice',
    level: 'hard',
    question: 'Correct reported speech:',
    options: [
      'He said he will come',
      'He said he would come the next day',
      'He said he comes',
      'He said coming'
    ],
    correctAnswer: 1,
    explanation: '"Will" → "would", "tomorrow" → "the next day".'
  },
  {
    id: 44,
    type: 'true-false',
    level: 'hard',
    question: '"I wish I had" expresses unreal present.',
    options: ['True', 'False'],
    correctAnswer: 0,
    explanation: '"I wish + past" cho điều không có thật hiện tại.'
  },
  {
    id: 45,
    type: 'multiple-choice',
    level: 'hard',
    question: 'She suggested he ___ a doctor.',
    options: ['sees', 'see', 'saw', 'seeing'],
    correctAnswer: 1,
    explanation: 'Sau "suggest" dùng subjunctive.'
  },
  {
    id: 46,
    type: 'fill-blank',
    level: 'hard',
    question: 'By tomorrow, I ___ left.',
    correctAnswer: 'will have',
    explanation: 'Future perfect: will have + past participle.'
  },
  {
    id: 47,
    type: 'matching',
    level: 'hard',
    question: 'Match conditionals:',
    pairs: [
      { left: 'Zero', right: 'present + present' },
      { left: 'First', right: 'present + will' },
      { left: 'Second', right: 'past + would' },
      { left: 'Third', right: 'past perfect + would have' }
    ],
    correctAnswer: 'Zero-present + present,First-present + will,Second-past + would,Third-past perfect + would have'
  },
  {
    id: 48,
    type: 'true-false',
    level: 'hard',
    question: '"Should have done" expresses regret.',
    options: ['True', 'False'],
    correctAnswer: 0,
    explanation: '"Should have" diễn tả hối tiếc.'
  },
  {
    id: 49,
    type: 'multiple-choice',
    level: 'hard',
    question: 'The house ___ we lived was old.',
    options: ['which', 'where', 'who', 'when'],
    correctAnswer: 1,
    explanation: 'Dùng "where" cho địa điểm.'
  },
  {
    id: 50,
    type: 'fill-blank',
    level: 'hard',
    question: 'No sooner had he arrived ___ it rained.',
    correctAnswer: 'than',
    explanation: '"No sooner... than" là cấu trúc cố định.'
  },
  {
    id: 51,
    type: 'multiple-choice',
    level: 'hard',
    question: 'Correct passive:',
    options: [
      'was wrote',
      'was written',
      'is wrote',
      'written'
    ],
    correctAnswer: 1,
    explanation: 'was + past participle (written).'
  },
  {
    id: 52,
    type: 'true-false',
    level: 'hard',
    question: '"Used to" refers to past habits.',
    options: ['True', 'False'],
    correctAnswer: 0,
    explanation: '"Used to" cho thói quen quá khứ.'
  },
  {
    id: 53,
    type: 'fill-blank',
    level: 'hard',
    question: 'He is said ___ rich.',
    correctAnswer: 'to be',
    explanation: 'is said + to infinitive.'
  },
  {
    id: 54,
    type: 'multiple-choice',
    level: 'hard',
    question: 'I would rather you ___ here.',
    options: ['stay', 'stayed', 'staying', 'to stay'],
    correctAnswer: 1,
    explanation: 'would rather + past simple.'
  },
  {
    id: 55,
    type: 'true-false',
    level: 'hard',
    question: 'Gerunds can be subjects.',
    options: ['True', 'False'],
    correctAnswer: 0,
    explanation: 'V-ing có thể làm chủ ngữ.'
  },
  {
    id: 56,
    type: 'multiple-choice',
    level: 'hard',
    question: 'Neither John nor his friends ___ here.',
    options: ['is', 'am', 'are', 'be'],
    correctAnswer: 2,
    explanation: 'Động từ theo danh từ gần nhất.'
  },
  {
    id: 57,
    type: 'fill-blank',
    level: 'hard',
    question: 'It\'s high time you ___ studying.',
    correctAnswer: 'started',
    explanation: 'high time + past simple.'
  },
  {
    id: 58,
    type: 'multiple-choice',
    level: 'hard',
    question: 'The number of students ___ increasing.',
    options: ['is', 'are', 'be', 'been'],
    correctAnswer: 0,
    explanation: '"The number of" + singular verb.'
  },
  {
    id: 59,
    type: 'true-false',
    level: 'hard',
    question: '"Despite" is followed by noun/gerund.',
    options: ['True', 'False'],
    correctAnswer: 0,
    explanation: 'despite + noun/V-ing.'
  },
  {
    id: 60,
    type: 'multiple-choice',
    level: 'hard',
    question: 'Having ___ the report, he left.',
    options: ['finish', 'finished', 'finishing', 'finishes'],
    correctAnswer: 1,
    explanation: 'Having + past participle.'
  },

  // VERY HARD LEVEL (61-80)
  {
    id: 61,
    type: 'multiple-choice',
    level: 'very-hard',
    question: 'Scarcely ___ arrived when meeting started.',
    options: ['had he', 'he had', 'has he', 'he has'],
    correctAnswer: 0,
    explanation: 'Đảo ngữ: Scarcely + had + S.'
  },
  {
    id: 62,
    type: 'fill-blank',
    level: 'very-hard',
    question: 'Not only ___ late, but also forgot.',
    correctAnswer: 'was he',
    explanation: 'Đảo ngữ: Not only + auxiliary + S.'
  },
  {
    id: 63,
    type: 'multiple-choice',
    level: 'very-hard',
    question: 'Correct subjunctive:',
    options: [
      'he goes',
      'he go',
      'he will go',
      'he going'
    ],
    correctAnswer: 1,
    explanation: 'Subjunctive: bare infinitive.'
  },
  {
    id: 64,
    type: 'true-false',
    level: 'very-hard',
    question: '"Whose" shows possession in relative clause.',
    options: ['True', 'False'],
    correctAnswer: 0,
    explanation: '"Whose" chỉ sở hữu.'
  },
  {
    id: 65,
    type: 'multiple-choice',
    level: 'very-hard',
    question: 'Had I known, I ___ earlier.',
    options: [
      'left',
      'would leave',
      'would have left',
      'will leave'
    ],
    correctAnswer: 2,
    explanation: 'Điều kiện loại 3 đảo ngữ.'
  },
  {
    id: 66,
    type: 'fill-blank',
    level: 'very-hard',
    question: 'Seldom ___ such beauty.',
    correctAnswer: 'have I seen',
    explanation: 'Đảo ngữ: Seldom + have + S.'
  },
  {
    id: 67,
    type: 'matching',
    level: 'very-hard',
    question: 'Match advanced structures:',
    pairs: [
      { left: 'Inversion', right: 'Never have I' },
      { left: 'Cleft', right: 'It was John who' },
      { left: 'Fronting', right: 'Beautiful was' },
      { left: 'Ellipsis', right: 'She can, I can too' }
    ],
    correctAnswer: 'Inversion-Never have I,Cleft-It was John who,Fronting-Beautiful was,Ellipsis-She can, I can too'
  },
  {
    id: 68,
    type: 'true-false',
    level: 'very-hard',
    question: '"Were it not for" = "if it were not for".',
    options: ['True', 'False'],
    correctAnswer: 0,
    explanation: 'Đảo ngữ điều kiện.'
  },
  {
    id: 69,
    type: 'multiple-choice',
    level: 'very-hard',
    question: 'Under no circumstances ___ enter.',
    options: [
      'you should',
      'should you',
      'you should be',
      'be you should'
    ],
    correctAnswer: 1,
    explanation: 'Đảo ngữ: should + S.'
  },
  {
    id: 70,
    type: 'fill-blank',
    level: 'very-hard',
    question: 'Little ___ his life would change.',
    correctAnswer: 'did he know',
    explanation: 'Đảo ngữ: Little + did + S.'
  },
  {
    id: 71,
    type: 'multiple-choice',
    level: 'very-hard',
    question: 'Committee insists proposal ___ revised.',
    options: ['is', 'be', 'was', 'been'],
    correctAnswer: 1,
    explanation: 'insist + subjunctive (be).'
  },
  {
    id: 72,
    type: 'true-false',
    level: 'very-hard',
    question: '"So + adj + be + S" is inversion.',
    options: ['True', 'False'],
    correctAnswer: 0,
    explanation: 'Đảo ngữ nhấn mạnh.'
  },
  {
    id: 73,
    type: 'fill-blank',
    level: 'very-hard',
    question: 'Not until yesterday ___ the truth.',
    correctAnswer: 'did I know',
    explanation: 'Đảo ngữ: Not until + did.'
  },
  {
    id: 74,
    type: 'multiple-choice',
    level: 'very-hard',
    question: 'Essential that he ___ meeting.',
    options: ['attends', 'attend', 'attended', 'attending'],
    correctAnswer: 1,
    explanation: 'essential + subjunctive.'
  },
  {
    id: 75,
    type: 'true-false',
    level: 'very-hard',
    question: '"Only after" requires inversion.',
    options: ['True', 'False'],
    correctAnswer: 0,
    explanation: 'Only after + đảo ngữ.'
  },
  {
    id: 76,
    type: 'multiple-choice',
    level: 'very-hard',
    question: 'Rarely ___ such dedication.',
    options: [
      'I have seen',
      'have I seen',
      'I seen',
      'seen I'
    ],
    correctAnswer: 1,
    explanation: 'Đảo ngữ: Rarely + have + S.'
  },
  {
    id: 77,
    type: 'fill-blank',
    level: 'very-hard',
    question: 'So quickly ___ nobody noticed.',
    correctAnswer: 'did he leave',
    explanation: 'Đảo ngữ: So + adv + did.'
  },
  {
    id: 78,
    type: 'multiple-choice',
    level: 'very-hard',
    question: 'Crucial that document ___ signed.',
    options: ['is', 'be', 'was', 'were'],
    correctAnswer: 1,
    explanation: 'crucial + be (subjunctive).'
  },
  {
    id: 79,
    type: 'true-false',
    level: 'very-hard',
    question: '"Should you need" is inverted conditional.',
    options: ['True', 'False'],
    correctAnswer: 0,
    explanation: 'Đảo ngữ điều kiện.'
  },
  {
    id: 80,
    type: 'fill-blank',
    level: 'very-hard',
    question: 'Hardly ___ when she called.',
    correctAnswer: 'had I arrived',
    explanation: 'Đảo ngữ: Hardly + had + S.'
  }
];
