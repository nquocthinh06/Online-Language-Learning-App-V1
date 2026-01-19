import { useState, useEffect } from 'react';
import { motion, AnimatePresence } from 'motion/react';
import { Check, X, HelpCircle } from 'lucide-react';
import { QuizQuestion as QuizQuestionType } from '../data/quizData';
import { MultipleChoice } from './quiz-types/MultipleChoice';
import { FillBlank } from './quiz-types/FillBlank';
import { Matching } from './quiz-types/Matching';
import { TrueFalse } from './quiz-types/TrueFalse';

interface QuizQuestionProps {
  question: QuizQuestionType;
  onAnswer: (isCorrect: boolean) => void;
  questionNumber: number;
}

export function QuizQuestion({ question, onAnswer, questionNumber }: QuizQuestionProps) {
  const [selectedAnswer, setSelectedAnswer] = useState<any>(null);
  const [showFeedback, setShowFeedback] = useState(false);
  const [isCorrect, setIsCorrect] = useState(false);

  // Reset state when question changes
  useEffect(() => {
    setSelectedAnswer(null);
    setShowFeedback(false);
    setIsCorrect(false);
  }, [question.id]);

  const handleSubmit = (answer: any) => {
    setSelectedAnswer(answer);
    
    let correct = false;
    
    if (question.type === 'multiple-choice' || question.type === 'true-false') {
      correct = answer === question.correctAnswer;
    } else if (question.type === 'fill-blank') {
      const userAnswer = answer.toLowerCase().trim();
      const correctAnswer = String(question.correctAnswer).toLowerCase().trim();
      correct = userAnswer === correctAnswer;
    } else if (question.type === 'matching') {
      correct = answer === question.correctAnswer;
    }
    
    setIsCorrect(correct);
    setShowFeedback(true);
    onAnswer(correct);
  };

  const getLevelBadge = () => {
    const badges = {
      'easy': { text: 'Dễ', color: 'bg-green-100 text-green-700' },
      'medium': { text: 'Trung bình', color: 'bg-blue-100 text-blue-700' },
      'hard': { text: 'Khó', color: 'bg-orange-100 text-orange-700' },
      'very-hard': { text: 'Rất khó', color: 'bg-purple-100 text-purple-700' }
    };
    const badge = badges[question.level];
    return (
      <span className={`px-3 py-1 rounded-full text-xs font-semibold ${badge.color}`}>
        {badge.text}
      </span>
    );
  };

  return (
    <motion.div
      initial={{ opacity: 0, y: 20 }}
      animate={{ opacity: 1, y: 0 }}
      exit={{ opacity: 0, y: -20 }}
      className="bg-white rounded-3xl shadow-xl p-8 relative overflow-hidden"
    >
      {/* Decorative elements */}
      <div className="absolute top-0 right-0 w-32 h-32 bg-gradient-to-br from-purple-200 to-pink-200 rounded-full blur-3xl opacity-30 -mr-16 -mt-16" />
      <div className="absolute bottom-0 left-0 w-32 h-32 bg-gradient-to-tr from-blue-200 to-cyan-200 rounded-full blur-3xl opacity-30 -ml-16 -mb-16" />

      {/* Content */}
      <div className="relative z-10">
        {/* Question Header */}
        <div className="flex items-start justify-between mb-6">
          <div className="flex items-center gap-3">
            <div className="w-10 h-10 bg-gradient-to-br from-purple-500 to-pink-500 rounded-xl flex items-center justify-center text-white font-bold shadow-lg">
              {questionNumber}
            </div>
            {getLevelBadge()}
          </div>
          <HelpCircle className="w-6 h-6 text-gray-400" />
        </div>

        {/* Question Text */}
        <motion.h3
          initial={{ opacity: 0 }}
          animate={{ opacity: 1 }}
          transition={{ delay: 0.2 }}
          className="text-xl font-bold text-gray-800 mb-8"
        >
          {question.question}
        </motion.h3>

        {/* Question Type Component */}
        <AnimatePresence mode="wait">
          {!showFeedback && (
            <>
              {question.type === 'multiple-choice' && question.options && (
                <MultipleChoice
                  options={question.options}
                  onSelect={handleSubmit}
                />
              )}
              {question.type === 'true-false' && question.options && (
                <TrueFalse
                  options={question.options}
                  onSelect={handleSubmit}
                />
              )}
              {question.type === 'fill-blank' && (
                <FillBlank onSubmit={handleSubmit} />
              )}
              {question.type === 'matching' && question.pairs && (
                <Matching
                  pairs={question.pairs}
                  onSubmit={handleSubmit}
                />
              )}
            </>
          )}
        </AnimatePresence>

        {/* Feedback */}
        <AnimatePresence>
          {showFeedback && (
            <motion.div
              initial={{ opacity: 0, y: 20 }}
              animate={{ opacity: 1, y: 0 }}
              exit={{ opacity: 0, y: -20 }}
              className={`mt-6 p-6 rounded-2xl ${
                isCorrect
                  ? 'bg-gradient-to-r from-green-50 to-emerald-50 border-2 border-green-200'
                  : 'bg-gradient-to-r from-red-50 to-pink-50 border-2 border-red-200'
              }`}
            >
              <div className="flex items-start gap-4">
                <div className={`w-12 h-12 rounded-full flex items-center justify-center flex-shrink-0 ${
                  isCorrect ? 'bg-green-500' : 'bg-red-500'
                }`}>
                  {isCorrect ? (
                    <Check className="w-7 h-7 text-white" />
                  ) : (
                    <X className="w-7 h-7 text-white" />
                  )}
                </div>
                <div className="flex-1">
                  <h4 className={`text-lg font-bold mb-2 ${
                    isCorrect ? 'text-green-800' : 'text-red-800'
                  }`}>
                    {isCorrect ? '🎉 Chính xác!' : '😞 Chưa đúng!'}
                  </h4>
                  {question.explanation && (
                    <p className={`text-sm ${
                      isCorrect ? 'text-green-700' : 'text-red-700'
                    }`}>
                      {question.explanation}
                    </p>
                  )}
                  {!isCorrect && (
                    <div className="mt-2 text-sm text-gray-700">
                      <span className="font-semibold">Đáp án đúng: </span>
                      {question.type === 'multiple-choice' && question.options && (
                        <span>{question.options[Number(question.correctAnswer)]}</span>
                      )}
                      {question.type === 'fill-blank' && (
                        <span>{String(question.correctAnswer)}</span>
                      )}
                      {question.type === 'true-false' && question.options && (
                        <span>{question.options[Number(question.correctAnswer)]}</span>
                      )}
                    </div>
                  )}
                </div>
              </div>
            </motion.div>
          )}
        </AnimatePresence>
      </div>
    </motion.div>
  );
}