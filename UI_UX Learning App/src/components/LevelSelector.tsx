import { motion } from 'motion/react';
import { Zap, TrendingUp, Flame, Sparkles } from 'lucide-react';

interface LevelSelectorProps {
  onSelectLevel: (level: string) => void;
}

export function LevelSelector({ onSelectLevel }: LevelSelectorProps) {
  const levels = [
    {
      id: 'easy',
      name: 'Dễ',
      description: 'Phù hợp cho người mới bắt đầu',
      icon: Zap,
      color: 'from-green-400 to-emerald-500',
      bgColor: 'bg-green-50',
      delay: 0.1
    },
    {
      id: 'medium',
      name: 'Trung bình',
      description: 'Thử thách vừa phải',
      icon: TrendingUp,
      color: 'from-blue-400 to-cyan-500',
      bgColor: 'bg-blue-50',
      delay: 0.2
    },
    {
      id: 'hard',
      name: 'Khó',
      description: 'Dành cho người có kinh nghiệm',
      icon: Flame,
      color: 'from-orange-400 to-red-500',
      bgColor: 'bg-orange-50',
      delay: 0.3
    },
    {
      id: 'very-hard',
      name: 'Rất khó',
      description: 'Thử thách cho chuyên gia',
      icon: Sparkles,
      color: 'from-purple-400 to-pink-500',
      bgColor: 'bg-purple-50',
      delay: 0.4
    }
  ];

  return (
    <motion.div
      initial={{ opacity: 0, y: 20 }}
      animate={{ opacity: 1, y: 0 }}
      className="space-y-6"
    >
      <div className="text-center mb-8">
        <motion.h2
          initial={{ y: -10, opacity: 0 }}
          animate={{ y: 0, opacity: 1 }}
          transition={{ delay: 0.1 }}
          className="text-3xl font-bold bg-gradient-to-r from-purple-600 to-pink-600 bg-clip-text text-transparent mb-2"
        >
          Chọn cấp độ
        </motion.h2>
        <motion.p
          initial={{ y: -10, opacity: 0 }}
          animate={{ y: 0, opacity: 1 }}
          transition={{ delay: 0.2 }}
          className="text-gray-600"
        >
          Chọn mức độ phù hợp với trình độ của bạn
        </motion.p>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
        {levels.map((level) => (
          <motion.button
            key={level.id}
            initial={{ opacity: 0, y: 20 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ delay: level.delay }}
            whileHover={{ scale: 1.02, y: -4 }}
            whileTap={{ scale: 0.98 }}
            onClick={() => onSelectLevel(level.id)}
            className={`${level.bgColor} rounded-3xl p-6 text-left hover:shadow-xl transition-all`}
          >
            <div className="flex items-start gap-4">
              <div className={`w-16 h-16 bg-gradient-to-br ${level.color} rounded-2xl flex items-center justify-center flex-shrink-0 shadow-lg`}>
                <level.icon className="w-8 h-8 text-white" />
              </div>
              <div className="flex-1">
                <h3 className="text-xl font-bold text-gray-800 mb-1">
                  {level.name}
                </h3>
                <p className="text-sm text-gray-600">
                  {level.description}
                </p>
                <div className="mt-4 flex items-center gap-2">
                  <div className="flex-1 h-1 bg-white rounded-full overflow-hidden">
                    <div
                      className={`h-full bg-gradient-to-r ${level.color}`}
                      style={{
                        width: level.id === 'easy' ? '25%' : 
                               level.id === 'medium' ? '50%' :
                               level.id === 'hard' ? '75%' : '100%'
                      }}
                    />
                  </div>
                  <span className="text-xs text-gray-600">
                    20 câu
                  </span>
                </div>
              </div>
            </div>
          </motion.button>
        ))}
      </div>
    </motion.div>
  );
}