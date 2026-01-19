export interface QuizQuestion {
  id: number;
  type: 'multiple-choice' | 'fill-blank' | 'matching' | 'true-false' | 'listening';
  level: 'easy' | 'medium' | 'hard' | 'very-hard';
  question: string;
  options?: string[];
  correctAnswer: string | number;
  pairs?: { left: string; right: string }[];
  explanation?: string;
  audio?: string;
}

export interface CourseQuiz {
  courseId: number;
  courseName: string;
  questions: QuizQuestion[];
}

import { englishQuestions } from './englishQuestions';

// Tạo câu hỏi cho Tiếng Nhật (80 câu)
const japaneseQuestions: QuizQuestion[] = Array.from({ length: 80 }, (_, i) => {
  const id = i + 1;
  const levels = ['easy', 'medium', 'hard', 'very-hard'] as const;
  const level = levels[Math.floor(i / 20)];
  
  const easyQuestions = [
    { q: 'こんにちは có nghĩa là gì?', opts: ['Xin chào', 'Tạm biệt', 'Cảm ơn', 'Xin lỗi'], ans: 0 },
    { q: 'ありがとう nghĩa là gì?', opts: ['Xin chào', 'Cảm ơn', 'Tạm biệt', 'Xin lỗi'], ans: 1 },
    { q: 'Số 1 trong tiếng Nhật:', opts: ['いち', 'に', 'さん', 'し'], ans: 0 },
    { q: 'さようなら có nghĩa là:', opts: ['Xin chào', 'Tạm biệt', 'Cảm ơn', 'Xin lỗi'], ans: 1 },
    { q: 'すみません có nghĩa là:', opts: ['Cảm ơn', 'Xin lỗi', 'Xin chào', 'Tạm biệt'], ans: 1 },
  ];
  
  const mediumQuestions = [
    { q: 'Trợ từ chủ đề là:', opts: ['を', 'は', 'に', 'で'], ans: 1 },
    { q: 'Trợ từ tân ngữ là:', opts: ['を', 'は', 'に', 'で'], ans: 0 },
    { q: 'です là động từ:', opts: ['to be', 'to do', 'to have', 'to go'], ans: 0 },
    { q: 'Thì quá khứ của たべます:', opts: ['たべた', 'たべました', 'たべて', 'たべる'], ans: 1 },
    { q: 'がっこう có nghĩa là:', opts: ['nhà', 'trường', 'công ty', 'bệnh viện'], ans: 1 },
  ];
  
  const hardQuestions = [
    { q: 'て-form của かく:', opts: ['かいて', 'かって', 'かきて', 'かけて'], ans: 0 },
    { q: 'Potential form của よむ:', opts: ['よまる', 'よめる', 'よまれる', 'よまされる'], ans: 1 },
    { q: '～ようになる nghĩa là:', opts: ['Bắt đầu làm', 'Có thể làm', 'Thay đổi trạng thái', 'Kết thúc'], ans: 2 },
    { q: 'Causative của たべる:', opts: ['たべさせる', 'たべられる', 'たべさす', 'たべせる'], ans: 0 },
    { q: '～ばかり có nghĩa là:', opts: ['Vừa mới', 'Chỉ có', 'Luôn luôn', 'Không bao giờ'], ans: 1 },
  ];
  
  const veryHardQuestions = [
    { q: '敬語 của いく là:', opts: ['まいる', 'いらっしゃる', 'うかがう', 'A và C'], ans: 3 },
    { q: 'Causative-passive của かく:', opts: ['かかせる', 'かかれる', 'かかせられる', 'かかされる'], ans: 3 },
    { q: '～ざるを得ない nghĩa là:', opts: ['Không thể', 'Phải làm', 'Không nên', 'Có thể'], ans: 1 },
    { q: '～てやまない nghĩa là:', opts: ['Không ngừng', 'Đã ngừng', 'Sắp ngừng', 'Chưa ngừng'], ans: 0 },
    { q: '～ないではいられない nghĩa là:', opts: ['Không thể không', 'Có thể không', 'Nên không', 'Phải không'], ans: 0 },
  ];
  
  let questionData;
  if (level === 'easy') {
    questionData = easyQuestions[i % 5];
  } else if (level === 'medium') {
    questionData = mediumQuestions[(i - 20) % 5];
  } else if (level === 'hard') {
    questionData = hardQuestions[(i - 40) % 5];
  } else {
    questionData = veryHardQuestions[(i - 60) % 5];
  }
  
  return {
    id,
    type: i % 5 === 4 ? 'true-false' : i % 5 === 3 ? 'fill-blank' : 'multiple-choice',
    level,
    question: questionData.q,
    options: i % 5 === 4 ? ['Đúng', 'Sai'] : i % 5 === 3 ? undefined : questionData.opts,
    correctAnswer: i % 5 === 3 ? 'は' : i % 5 === 4 ? 0 : questionData.ans,
    explanation: `Giải thích cho câu ${id}`
  };
});

// Tạo câu hỏi cho Tiếng Hàn (80 câu)
const koreanQuestions: QuizQuestion[] = Array.from({ length: 80 }, (_, i) => {
  const id = i + 1;
  const levels = ['easy', 'medium', 'hard', 'very-hard'] as const;
  const level = levels[Math.floor(i / 20)];
  
  const easyQuestions = [
    { q: '안녕하세요 có nghĩa là gì?', opts: ['Xin chào', 'Tạm biệt', 'Cảm ơn', 'Xin lỗi'], ans: 0 },
    { q: '감사합니다 nghĩa là gì?', opts: ['Xin chào', 'Cảm ơn', 'Tạm biệt', 'Xin lỗi'], ans: 1 },
    { q: 'Số 1 trong tiếng Hàn:', opts: ['하나', '둘', '셋', '넷'], ans: 0 },
    { q: '안녕히 가세요 có nghĩa là:', opts: ['Xin chào', 'Tạm biệt', 'Cảm ơn', 'Xin lỗi'], ans: 1 },
    { q: '죄송합니다 có nghĩa là:', opts: ['Cảm ơn', 'Xin lỗi', 'Xin chào', 'Tạm biệt'], ans: 1 },
  ];
  
  const mediumQuestions = [
    { q: 'Trợ từ chủ ngữ là:', opts: ['을/를', '이/가', '에', '에서'], ans: 1 },
    { q: 'Trợ từ tân ngữ là:', opts: ['을/를', '이/가', '에', '에서'], ans: 0 },
    { q: '입니다 là động từ:', opts: ['to be', 'to do', 'to have', 'to go'], ans: 0 },
    { q: 'Thì quá khứ của 가다:', opts: ['갑니다', '갔어요', '가요', '갈게요'], ans: 1 },
    { q: '학교 có nghĩa là:', opts: ['nhà', 'trường', 'công ty', 'bệnh viện'], ans: 1 },
  ];
  
  const hardQuestions = [
    { q: '-고 dùng để:', opts: ['Nối câu', 'Phủ định', 'Nghi vấn', 'Nhấn mạnh'], ans: 0 },
    { q: '-을 수 있다 nghĩa là:', opts: ['Phải', 'Có thể', 'Nên', 'Muốn'], ans: 1 },
    { q: '-아/어야 하다 nghĩa là:', opts: ['Có thể', 'Muốn', 'Phải', 'Nên'], ans: 2 },
    { q: '-을 것 같다 nghĩa là:', opts: ['Chắc chắn', 'Có vẻ', 'Không thể', 'Đã xảy ra'], ans: 1 },
    { q: 'Causative của 먹다:', opts: ['먹이다', '먹히다', '먹리다', '먹기다'], ans: 0 },
  ];
  
  const veryHardQuestions = [
    { q: '존댓말 của 먹다 là:', opts: ['먹습니다', '드십니다', '잡수십니다', 'B và C'], ans: 3 },
    { q: '-는 바람에 nghĩa là:', opts: ['Vì', 'Mặc dù', 'Nếu', 'Khi'], ans: 0 },
    { q: '-을 수밖에 없다 nghĩa là:', opts: ['Không thể không', 'Có thể', 'Không thể', 'Phải'], ans: 0 },
    { q: '-고 하다 nghĩa là:', opts: ['Nghe nói', 'Làm', 'Nói', 'Nghĩ'], ans: 0 },
    { q: '-더라 là ending:', opts: ['Tường thuật', 'Nghi vấn', 'Mệnh lệnh', 'Yêu cầu'], ans: 0 },
  ];
  
  let questionData;
  if (level === 'easy') {
    questionData = easyQuestions[i % 5];
  } else if (level === 'medium') {
    questionData = mediumQuestions[(i - 20) % 5];
  } else if (level === 'hard') {
    questionData = hardQuestions[(i - 40) % 5];
  } else {
    questionData = veryHardQuestions[(i - 60) % 5];
  }
  
  return {
    id,
    type: i % 5 === 4 ? 'true-false' : i % 5 === 3 ? 'fill-blank' : 'multiple-choice',
    level,
    question: questionData.q,
    options: i % 5 === 4 ? ['Đúng', 'Sai'] : i % 5 === 3 ? undefined : questionData.opts,
    correctAnswer: i % 5 === 3 ? '이/가' : i % 5 === 4 ? 0 : questionData.ans,
    explanation: `Giải thích cho câu ${id}`
  };
});

export const quizData: CourseQuiz[] = [
  {
    courseId: 1,
    courseName: 'Tiếng Anh Giao Tiếp',
    questions: englishQuestions
  },
  {
    courseId: 2,
    courseName: 'Tiếng Nhật Cơ Bản',
    questions: japaneseQuestions
  },
  {
    courseId: 3,
    courseName: 'Tiếng Hàn Du Lịch',
    questions: koreanQuestions
  }
];
