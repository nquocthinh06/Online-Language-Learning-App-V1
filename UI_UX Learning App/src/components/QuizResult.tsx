import { motion } from 'motion/react';
import { Trophy, Star, TrendingUp, RotateCcw, Home, Sparkles } from 'lucide-react';
import { useEffect, useState } from 'react';

interface QuizResultProps {
  score: number;
  totalQuestions: number;
  answers: boolean[];
  courseName: string;
  onRestart: () => void;
  onBack: () => void;
}

export function QuizResult({ score, totalQuestions, answers, courseName, onRestart, onBack }: QuizResultProps) {
  const [displayScore, setDisplayScore] = useState(0);
  const correctAnswers = answers.filter(a => a).length;
  const accuracy = Math.round((correctAnswers / totalQuestions) * 100);
  
  // Calculate course progress (mock calculation)
  const previousProgress = 65; // Example previous progress
  const progressGain = Math.round(correctAnswers / totalQuestions * 10);
  const newProgress = Math.min(100, previousProgress + progressGain);

  // Animate score counting
  useEffect(() => {
    let current = 0;
    const increment = score / 50;
    const timer = setInterval(() => {
      current += increment;
      if (current >= score) {
        setDisplayScore(score);
        clearInterval(timer);
      } else {
        setDisplayScore(Math.floor(current));
      }
    }, 20);
    return () => clearInterval(timer);
  }, [score]);

  const getPerformanceMessage = () => {
    if (score >= 90) return { text: 'Xuất sắc!', emoji: '🏆', color: 'from-yellow-400 to-orange-500' };
    if (score >= 70) return { text: 'Tốt lắm!', emoji: '🌟', color: 'from-green-400 to-emerald-500' };
    if (score >= 50) return { text: 'Khá tốt!', emoji: '👍', color: 'from-blue-400 to-cyan-500' };
    return { text: 'Cố gắng lên!', emoji: '💪', color: 'from-purple-400 to-pink-500' };
  };

  const performance = getPerformanceMessage();

  return (
    <div className="min-h-screen bg-gradient-to-br from-purple-50 via-blue-50 to-pink-50 flex items-center justify-center p-4">
      <motion.div
        initial={{ scale: 0.8, opacity: 0 }}
        animate={{ scale: 1, opacity: 1 }}
        transition={{ type: 'spring', stiffness: 100 }}
        className="w-full max-w-2xl"
      >
        <div className="bg-white rounded-3xl shadow-2xl p-8 relative overflow-hidden">
          {/* Decorative elements */}
          <div className="absolute top-0 right-0 w-40 h-40 bg-gradient-to-br from-yellow-200 to-orange-200 rounded-full blur-3xl opacity-50 -mr-20 -mt-20" />
          <div className="absolute bottom-0 left-0 w-40 h-40 bg-gradient-to-tr from-purple-200 to-pink-200 rounded-full blur-3xl opacity-50 -ml-20 -mb-20" />

          {/* Content */}
          <div className="relative z-10">
            {/* Trophy Animation */}
            <motion.div
              initial={{ scale: 0, rotate: -180 }}
              animate={{ scale: 1, rotate: 0 }}
              transition={{ delay: 0.2, type: 'spring', stiffness: 200 }}
              className="flex justify-center mb-6"
            >
              <div className={`w-32 h-32 bg-gradient-to-br ${performance.color} rounded-full flex items-center justify-center shadow-2xl`}>
                <Trophy className="w-16 h-16 text-white" />
              </div>
            </motion.div>

            {/* Title */}
            <motion.div
              initial={{ y: 20, opacity: 0 }}
              animate={{ y: 0, opacity: 1 }}
              transition={{ delay: 0.3 }}
              className="text-center mb-8"
            >
              <h1 className="text-4xl font-bold text-gray-800 mb-2">
                {performance.emoji} {performance.text}
              </h1>
              <p className="text-gray-600">{courseName}</p>
            </motion.div>

            {/* Score Display */}
            <motion.div
              initial={{ scale: 0 }}
              animate={{ scale: 1 }}
              transition={{ delay: 0.5, type: 'spring', stiffness: 150 }}
              className="text-center mb-8"
            >
              <div className={`inline-block bg-gradient-to-br ${performance.color} rounded-3xl px-12 py-8 shadow-xl`}>
                <div className="text-7xl font-bold text-white mb-2">
                  {displayScore}
                </div>
                <div className="text-white text-xl font-semibold">
                  / 100 điểm
                </div>
              </div>
            </motion.div>

            {/* Stats Grid */}
            <div className="grid grid-cols-3 gap-4 mb-8">
              <motion.div
                initial={{ y: 20, opacity: 0 }}
                animate={{ y: 0, opacity: 1 }}
                transition={{ delay: 0.6 }}
                className="bg-gradient-to-br from-green-50 to-emerald-50 rounded-2xl p-4 text-center"
              >
                <div className="w-12 h-12 bg-gradient-to-br from-green-400 to-emerald-500 rounded-xl flex items-center justify-center mx-auto mb-2">
                  <Star className="w-6 h-6 text-white" />
                </div>
                <div className="text-2xl font-bold text-gray-800">{correctAnswers}</div>
                <div className="text-sm text-gray-600">Câu đúng</div>
              </motion.div>

              <motion.div
                initial={{ y: 20, opacity: 0 }}
                animate={{ y: 0, opacity: 1 }}
                transition={{ delay: 0.7 }}
                className="bg-gradient-to-br from-blue-50 to-cyan-50 rounded-2xl p-4 text-center"
              >
                <div className="w-12 h-12 bg-gradient-to-br from-blue-400 to-cyan-500 rounded-xl flex items-center justify-center mx-auto mb-2">
                  <TrendingUp className="w-6 h-6 text-white" />
                </div>
                <div className="text-2xl font-bold text-gray-800">{accuracy}%</div>
                <div className="text-sm text-gray-600">Độ chính xác</div>
              </motion.div>

              <motion.div
                initial={{ y: 20, opacity: 0 }}
                animate={{ y: 0, opacity: 1 }}
                transition={{ delay: 0.8 }}
                className="bg-gradient-to-br from-purple-50 to-pink-50 rounded-2xl p-4 text-center"
              >
                <div className="w-12 h-12 bg-gradient-to-br from-purple-400 to-pink-500 rounded-xl flex items-center justify-center mx-auto mb-2">
                  <Sparkles className="w-6 h-6 text-white" />
                </div>
                <div className="text-2xl font-bold text-gray-800">+{progressGain}%</div>
                <div className="text-sm text-gray-600">Tiến độ</div>
              </motion.div>
            </div>

            {/* Progress Bar */}
            <motion.div
              initial={{ y: 20, opacity: 0 }}
              animate={{ y: 0, opacity: 1 }}
              transition={{ delay: 0.9 }}
              className="bg-gradient-to-br from-indigo-50 to-purple-50 rounded-2xl p-6 mb-8"
            >
              <div className="flex items-center justify-between mb-3">
                <span className="font-semibold text-gray-800">Tiến độ khóa học</span>
                <span className="text-2xl font-bold text-purple-600">{newProgress}%</span>
              </div>
              <div className="h-3 bg-white rounded-full overflow-hidden">
                <motion.div
                  initial={{ width: `${previousProgress}%` }}
                  animate={{ width: `${newProgress}%` }}
                  transition={{ delay: 1, duration: 1.5, ease: 'easeOut' }}
                  className="h-full bg-gradient-to-r from-purple-500 via-pink-500 to-orange-500 rounded-full relative"
                >
                  <div className="absolute inset-0 bg-gradient-to-r from-transparent via-white to-transparent opacity-30 animate-pulse" />
                </motion.div>
              </div>
              <div className="mt-2 text-sm text-gray-600">
                {newProgress >= 100 ? '🎉 Bạn đã hoàn thành khóa học!' : `Còn ${100 - newProgress}% để hoàn thành khóa học`}
              </div>
            </motion.div>

            {/* Action Buttons */}
            <motion.div
              initial={{ y: 20, opacity: 0 }}
              animate={{ y: 0, opacity: 1 }}
              transition={{ delay: 1 }}
              className="grid grid-cols-2 gap-4"
            >
              <motion.button
                whileHover={{ scale: 1.02 }}
                whileTap={{ scale: 0.98 }}
                onClick={onRestart}
                className="flex items-center justify-center gap-2 py-4 border-2 border-purple-300 rounded-2xl font-semibold text-purple-600 hover:bg-purple-50 transition-colors"
              >
                <RotateCcw className="w-5 h-5" />
                <span>Làm lại</span>
              </motion.button>

              <motion.button
                whileHover={{ scale: 1.02 }}
                whileTap={{ scale: 0.98 }}
                onClick={onBack}
                className="flex items-center justify-center gap-2 py-4 bg-gradient-to-r from-purple-600 to-pink-600 rounded-2xl font-semibold text-white shadow-lg hover:shadow-xl transition-shadow"
              >
                <Home className="w-5 h-5" />
                <span>Về trang chủ</span>
              </motion.button>
            </motion.div>
          </div>
        </div>
      </motion.div>
    </div>
  );
}
