import { motion } from 'motion/react';
import { Flame } from 'lucide-react';

export function DailyGoal() {
  const goalMinutes = 15;
  const completedMinutes = 6;
  const progress = (completedMinutes / goalMinutes) * 100;
  const streakDays = 0;

  return (
    <motion.div
      initial={{ y: 20, opacity: 0 }}
      animate={{ y: 0, opacity: 1 }}
      transition={{ delay: 0.4 }}
      className="relative overflow-hidden"
    >
      <div className="bg-gradient-to-br from-indigo-600 via-purple-600 to-indigo-700 rounded-3xl p-6 shadow-xl">
        <div className="flex items-start justify-between">
          <div className="flex-1">
            <motion.p
              initial={{ x: -10, opacity: 0 }}
              animate={{ x: 0, opacity: 1 }}
              transition={{ delay: 0.5 }}
              className="text-indigo-200 text-sm mb-2"
            >
              Mục tiêu hôm nay
            </motion.p>
            <motion.h2
              initial={{ x: -10, opacity: 0 }}
              animate={{ x: 0, opacity: 1 }}
              transition={{ delay: 0.6 }}
              className="text-white text-3xl font-bold mb-4"
            >
              {goalMinutes} phút học
            </motion.h2>
            
            {/* Progress Bar */}
            <div className="relative">
              <div className="h-2 bg-indigo-800/50 rounded-full overflow-hidden">
                <motion.div
                  initial={{ width: 0 }}
                  animate={{ width: `${progress}%` }}
                  transition={{ delay: 0.8, duration: 1, ease: 'easeOut' }}
                  className="h-full bg-gradient-to-r from-pink-400 to-yellow-300 rounded-full"
                />
              </div>
              <motion.p
                initial={{ opacity: 0 }}
                animate={{ opacity: 1 }}
                transition={{ delay: 1 }}
                className="text-indigo-200 text-sm mt-2"
              >
                {completedMinutes}/{goalMinutes} phút hoàn thành
              </motion.p>
            </div>
          </div>

          {/* Streak Counter */}
          <motion.div
            initial={{ scale: 0, rotate: -180 }}
            animate={{ scale: 1, rotate: 0 }}
            transition={{ delay: 0.7, type: 'spring', stiffness: 200 }}
            className="flex-shrink-0 ml-4"
          >
            <div className="bg-indigo-800/50 backdrop-blur-sm rounded-2xl px-4 py-3 text-center min-w-[80px]">
              <motion.div
                animate={{ 
                  scale: [1, 1.2, 1],
                  rotate: [0, 10, -10, 0]
                }}
                transition={{ 
                  delay: 1.2,
                  duration: 0.5,
                  ease: 'easeInOut'
                }}
              >
                <Flame className="w-8 h-8 text-orange-400 mx-auto mb-1" />
              </motion.div>
              <div className="text-white text-2xl font-bold">{streakDays}</div>
              <div className="text-indigo-200 text-xs">ngày</div>
            </div>
          </motion.div>
        </div>

        {/* Decorative circles */}
        <div className="absolute -top-8 -left-8 w-24 h-24 bg-purple-500/30 rounded-full blur-2xl" />
        <div className="absolute -bottom-8 -right-8 w-32 h-32 bg-pink-500/20 rounded-full blur-2xl" />
      </div>
    </motion.div>
  );
}
