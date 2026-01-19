import { motion } from 'motion/react';
import { BookOpen, Clock, Award } from 'lucide-react';

export function StatsCards() {
  const stats = [
    {
      icon: BookOpen,
      value: '11',
      label: 'Từ đã học',
      color: 'from-blue-400 to-cyan-400',
      bgColor: 'bg-blue-50',
      delay: 0.5
    },
    {
      icon: Clock,
      value: '6m',
      label: 'Thời gian học',
      color: 'from-green-400 to-emerald-400',
      bgColor: 'bg-green-50',
      delay: 0.6
    },
    {
      icon: Award,
      value: '65',
      label: 'Điểm XP',
      color: 'from-yellow-400 to-orange-400',
      bgColor: 'bg-orange-50',
      delay: 0.7
    }
  ];

  return (
    <div className="grid grid-cols-3 gap-3">
      {stats.map((stat, index) => (
        <motion.div
          key={index}
          initial={{ y: 20, opacity: 0 }}
          animate={{ y: 0, opacity: 1 }}
          transition={{ delay: stat.delay }}
          whileHover={{ y: -4 }}
          className={`${stat.bgColor} rounded-2xl p-4 shadow-sm hover:shadow-md transition-shadow`}
        >
          <motion.div
            initial={{ scale: 0 }}
            animate={{ scale: 1 }}
            transition={{ delay: stat.delay + 0.2, type: 'spring', stiffness: 200 }}
            className="mb-3"
          >
            <div className={`w-12 h-12 bg-gradient-to-br ${stat.color} rounded-xl flex items-center justify-center shadow-md`}>
              <stat.icon className="w-6 h-6 text-white" />
            </div>
          </motion.div>
          <motion.div
            initial={{ opacity: 0 }}
            animate={{ opacity: 1 }}
            transition={{ delay: stat.delay + 0.3 }}
            className="text-2xl font-bold text-gray-800 mb-1"
          >
            {stat.value}
          </motion.div>
          <motion.div
            initial={{ opacity: 0 }}
            animate={{ opacity: 1 }}
            transition={{ delay: stat.delay + 0.4 }}
            className="text-xs text-gray-600"
          >
            {stat.label}
          </motion.div>
        </motion.div>
      ))}
    </div>
  );
}
