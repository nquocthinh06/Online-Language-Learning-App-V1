import { useState, useEffect } from 'react';
import { motion, AnimatePresence } from 'motion/react';
import { ArrowLeft, X } from 'lucide-react';
import { QuizQuestion as QuizQuestionType, quizData } from '../data/quizData';
import { LevelSelector } from './LevelSelector';
import { QuizQuestion } from './QuizQuestion';
import { QuizResult } from './QuizResult';

interface QuizPageProps {
  courseId: number;
  onBack: () => void;
}

export function QuizPage({ courseId, onBack }: QuizPageProps) {
  const [selectedLevel, setSelectedLevel] = useState<string | null>(null);
  const [currentQuestionIndex, setCurrentQuestionIndex] = useState(0);
  const [score, setScore] = useState(0);
  const [answers, setAnswers] = useState<boolean[]>([]);
  const [showResult, setShowResult] = useState(false);
  const [filteredQuestions, setFilteredQuestions] = useState<QuizQuestionType[]>([]);

  const courseQuiz = quizData.find(q => q.courseId === courseId);

  useEffect(() => {
    if (selectedLevel && courseQuiz) {
      const filtered = courseQuiz.questions.filter(q => {
        if (selectedLevel === 'easy') return q.level === 'easy';
        if (selectedLevel === 'medium') return q.level === 'medium';
        if (selectedLevel === 'hard') return q.level === 'hard';
        if (selectedLevel === 'very-hard') return q.level === 'very-hard';
        return true;
      });
      setFilteredQuestions(filtered);
    }
  }, [selectedLevel, courseQuiz]);

  const handleLevelSelect = (level: string) => {
    setSelectedLevel(level);
    setCurrentQuestionIndex(0);
    setScore(0);
    setAnswers([]);
    setShowResult(false);
  };

  const handleAnswer = (isCorrect: boolean) => {
    const newAnswers = [...answers, isCorrect];
    setAnswers(newAnswers);

    if (isCorrect) {
      const pointsPerQuestion = 100 / filteredQuestions.length;
      setScore(prev => Math.round(prev + pointsPerQuestion));
    }

    // Delay before moving to next question
    setTimeout(() => {
      if (currentQuestionIndex < filteredQuestions.length - 1) {
        setCurrentQuestionIndex(prev => prev + 1);
      } else {
        setShowResult(true);
      }
    }, 1500);
  };

  const handleRestart = () => {
    setSelectedLevel(null);
    setCurrentQuestionIndex(0);
    setScore(0);
    setAnswers([]);
    setShowResult(false);
  };

  if (!courseQuiz) {
    return (
      <div className="min-h-screen bg-gradient-to-br from-purple-50 via-blue-50 to-pink-50 flex items-center justify-center">
        <p>Không tìm thấy bài quiz</p>
      </div>
    );
  }

  if (showResult) {
    return (
      <QuizResult
        score={score}
        totalQuestions={filteredQuestions.length}
        answers={answers}
        courseName={courseQuiz.courseName}
        onRestart={handleRestart}
        onBack={onBack}
      />
    );
  }

  return (
    <div className="min-h-screen bg-gradient-to-br from-purple-50 via-blue-50 to-pink-50">
      {/* Header */}
      <motion.div
        initial={{ y: -20, opacity: 0 }}
        animate={{ y: 0, opacity: 1 }}
        className="bg-white shadow-sm p-4"
      >
        <div className="max-w-2xl mx-auto flex items-center justify-between">
          <button
            onClick={onBack}
            className="flex items-center gap-2 text-gray-600 hover:text-gray-800 transition-colors"
          >
            <ArrowLeft className="w-5 h-5" />
            <span>Quay lại</span>
          </button>
          <h2 className="font-bold text-gray-800">{courseQuiz.courseName}</h2>
          <button
            onClick={onBack}
            className="w-8 h-8 flex items-center justify-center rounded-full hover:bg-gray-100 transition-colors"
          >
            <X className="w-5 h-5 text-gray-600" />
          </button>
        </div>
      </motion.div>

      {/* Content */}
      <div className="max-w-2xl mx-auto p-4 py-8">
        <AnimatePresence mode="wait">
          {!selectedLevel ? (
            <LevelSelector onSelectLevel={handleLevelSelect} />
          ) : (
            <motion.div
              key="quiz"
              initial={{ opacity: 0, scale: 0.95 }}
              animate={{ opacity: 1, scale: 1 }}
              exit={{ opacity: 0, scale: 0.95 }}
            >
              {/* Progress Bar */}
              <motion.div
                initial={{ y: -10, opacity: 0 }}
                animate={{ y: 0, opacity: 1 }}
                className="mb-6"
              >
                <div className="flex items-center justify-between mb-2">
                  <span className="text-sm text-gray-600">
                    Câu {currentQuestionIndex + 1}/{filteredQuestions.length}
                  </span>
                  <span className="text-sm font-bold text-purple-600">
                    {score} điểm
                  </span>
                </div>
                <div className="h-2 bg-gray-200 rounded-full overflow-hidden">
                  <motion.div
                    initial={{ width: 0 }}
                    animate={{ 
                      width: `${((currentQuestionIndex + 1) / filteredQuestions.length) * 100}%` 
                    }}
                    transition={{ duration: 0.5 }}
                    className="h-full bg-gradient-to-r from-purple-500 to-pink-500"
                  />
                </div>
              </motion.div>

              {/* Question */}
              {filteredQuestions[currentQuestionIndex] && (
                <QuizQuestion
                  question={filteredQuestions[currentQuestionIndex]}
                  onAnswer={handleAnswer}
                  questionNumber={currentQuestionIndex + 1}
                />
              )}
            </motion.div>
          )}
        </AnimatePresence>
      </div>
    </div>
  );
}
