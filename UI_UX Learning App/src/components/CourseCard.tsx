import { motion } from 'motion/react';
import { BookMarked, Play } from 'lucide-react';
import { ImageWithFallback } from './figma/ImageWithFallback';

interface Course {
  id: number;
  title: string;
  level: string;
  progress: number;
  lessons: number;
  color: string;
  image: string;
}

interface CourseCardProps {
  course: Course;
  delay: number;
  onStartQuiz: (courseId: number) => void;
}

export function CourseCard({ course, delay, onStartQuiz }: CourseCardProps) {
  const imageMap: Record<string, string> = {
    english: 'https://images.unsplash.com/photo-1543109740-4bdb38fda756?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixid=M3w3Nzg4Nzd8MHwxfHNlYXJjaHwxfHxlbmdsaXNoJTIwbGFuZ3VhZ2UlMjBib29rfGVufDF8fHx8MTc2ODc3MjY3Mnww&ixlib=rb-4.1.0&q=80&w=1080',
    japanese: 'https://images.unsplash.com/photo-1493976040374-85c8e12f0c0e?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixid=M3w3Nzg4Nzd8MHwxfHNlYXJjaHwxfHxqYXBhbmVzZSUyMGN1bHR1cmV8ZW58MXx8fHwxNzY4ODE4NDQxfDA&ixlib=rb-4.1.0&q=80&w=1080',
    korean: 'https://images.unsplash.com/photo-1624375308497-2e3bde9879f2?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixid=M3w3Nzg4Nzd8MHwxfHNlYXJjaHwxfHxrb3JlYW4lMjB0cmFkaXRpb25hbHxlbnwxfHx8fDE3Njg4MDM2ODl8MA&ixlib=rb-4.1.0&q=80&w=1080'
  };

  return (
    <motion.div
      initial={{ y: 20, opacity: 0 }}
      animate={{ y: 0, opacity: 1 }}
      transition={{ delay }}
      whileHover={{ y: -4 }}
      onClick={() => onStartQuiz(course.id)}
      className="bg-white rounded-3xl shadow-md hover:shadow-xl transition-all overflow-hidden cursor-pointer"
    >
      <div className="flex">
        {/* Image Section */}
        <div className="relative w-28 h-28 flex-shrink-0">
          <div className={`absolute inset-0 bg-gradient-to-br ${course.color} opacity-90`} />
          <ImageWithFallback
            src={imageMap[course.image]}
            alt={course.title}
            className="w-full h-full object-cover mix-blend-overlay"
          />
          <motion.div
            whileHover={{ scale: 1.1 }}
            className="absolute inset-0 flex items-center justify-center"
          >
            <div className="w-12 h-12 bg-white/90 rounded-full flex items-center justify-center shadow-lg">
              <Play className="w-6 h-6 text-purple-600 ml-1" fill="currentColor" />
            </div>
          </motion.div>
        </div>

        {/* Content Section */}
        <div className="flex-1 p-4">
          <div className="flex items-start justify-between mb-2">
            <div>
              <h4 className="font-bold text-gray-800 mb-1">{course.title}</h4>
              <div className="flex items-center gap-2 text-sm text-gray-600">
                <BookMarked className="w-4 h-4" />
                <span>{course.lessons} bài học</span>
                <span className="text-purple-600">• {course.level}</span>
              </div>
            </div>
          </div>

          {/* Progress Bar */}
          <div className="mt-3">
            <div className="flex items-center justify-between mb-1">
              <span className="text-xs text-gray-600">Tiến độ</span>
              <span className="text-xs font-semibold text-purple-600">{course.progress}%</span>
            </div>
            <div className="h-2 bg-gray-200 rounded-full overflow-hidden">
              <motion.div
                initial={{ width: 0 }}
                animate={{ width: `${course.progress}%` }}
                transition={{ delay: delay + 0.2, duration: 1, ease: 'easeOut' }}
                className={`h-full bg-gradient-to-r ${course.color} rounded-full`}
              />
            </div>
          </div>
        </div>
      </div>
    </motion.div>
  );
}