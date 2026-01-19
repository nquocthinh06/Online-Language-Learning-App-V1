import { motion } from 'motion/react';
import { Search, SlidersHorizontal } from 'lucide-react';
import { CourseCard } from './CourseCard';

interface CourseSectionProps {
  onStartQuiz: (courseId: number) => void;
}

export function CourseSection({ onStartQuiz }: CourseSectionProps) {
  const courses = [
    {
      id: 1,
      title: 'Tiếng Anh Giao Tiếp',
      level: 'Trung cấp',
      progress: 65,
      lessons: 24,
      color: 'from-purple-500 to-pink-500',
      image: 'english'
    },
    {
      id: 2,
      title: 'Tiếng Nhật Cơ Bản',
      level: 'Sơ cấp',
      progress: 30,
      lessons: 15,
      color: 'from-red-500 to-orange-500',
      image: 'japanese'
    },
    {
      id: 3,
      title: 'Tiếng Hàn Du Lịch',
      level: 'Sơ cấp',
      progress: 45,
      lessons: 18,
      color: 'from-blue-500 to-cyan-500',
      image: 'korean'
    }
  ];

  return (
    <div className="space-y-4">
      {/* Section Header */}
      <motion.div
        initial={{ y: 20, opacity: 0 }}
        animate={{ y: 0, opacity: 1 }}
        transition={{ delay: 0.8 }}
        className="flex items-center justify-between"
      >
        <h3 className="text-xl font-bold text-gray-800">Khóa học của bạn</h3>
        <button className="flex items-center gap-2 text-purple-600 font-medium hover:text-purple-700 transition-colors">
          <SlidersHorizontal className="w-5 h-5" />
          <span>Mới nhất</span>
        </button>
      </motion.div>

      {/* Search Bar */}
      <motion.div
        initial={{ y: 20, opacity: 0 }}
        animate={{ y: 0, opacity: 1 }}
        transition={{ delay: 0.9 }}
        className="relative"
      >
        <Search className="absolute left-4 top-1/2 -translate-y-1/2 w-5 h-5 text-gray-400" />
        <input
          type="text"
          placeholder="Tìm kiếm khóa học"
          className="w-full pl-12 pr-4 py-4 border-2 border-gray-200 rounded-2xl focus:border-purple-500 focus:outline-none transition-colors bg-white"
        />
      </motion.div>

      {/* Course List */}
      <div className="space-y-4 mt-6">
        {courses.map((course, index) => (
          <CourseCard 
            key={course.id} 
            course={course} 
            delay={1 + index * 0.1}
            onStartQuiz={onStartQuiz}
          />
        ))}
      </div>
    </div>
  );
}