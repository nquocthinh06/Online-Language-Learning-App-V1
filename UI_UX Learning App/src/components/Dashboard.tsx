import { useState } from 'react';
import { motion } from 'motion/react';
import { DailyGoal } from './DailyGoal';
import { StatsCards } from './StatsCards';
import { CourseSection } from './CourseSection';
import { BottomNav } from './BottomNav';
import { QuizPage } from './QuizPage';
import { ProfilePage } from './ProfilePage';
import { User } from 'lucide-react';

interface DashboardProps {
  userName: string;
  onLogout: () => void;
}

export function Dashboard({ userName, onLogout }: DashboardProps) {
  const [activeTab, setActiveTab] = useState('home');
  const [selectedCourseId, setSelectedCourseId] = useState<number | null>(null);

  const handleStartQuiz = (courseId: number) => {
    setSelectedCourseId(courseId);
  };

  const handleBackFromQuiz = () => {
    setSelectedCourseId(null);
  };

  if (selectedCourseId) {
    return <QuizPage courseId={selectedCourseId} onBack={handleBackFromQuiz} />;
  }

  // Show Profile Page when profile tab is active
  if (activeTab === 'profile') {
    return (
      <>
        <ProfilePage userName={userName} onLogout={onLogout} />
        <BottomNav activeTab={activeTab} onTabChange={setActiveTab} />
      </>
    );
  }

  return (
    <div className="min-h-screen bg-gradient-to-br from-purple-50 via-blue-50 to-pink-50 pb-24">
      {/* Header */}
      <motion.div
        initial={{ y: -20, opacity: 0 }}
        animate={{ y: 0, opacity: 1 }}
        className="bg-white shadow-sm p-6"
      >
        <div className="max-w-md mx-auto flex items-center justify-between">
          <div className="flex-1">
            <motion.h1
              initial={{ x: -20, opacity: 0 }}
              animate={{ x: 0, opacity: 1 }}
              transition={{ delay: 0.1 }}
              className="text-2xl font-bold text-gray-800"
            >
              Xin chào, {userName}!
            </motion.h1>
            <motion.p
              initial={{ x: -20, opacity: 0 }}
              animate={{ x: 0, opacity: 1 }}
              transition={{ delay: 0.2 }}
              className="text-gray-600 mt-1"
            >
              Hôm nay bạn muốn học gì?
            </motion.p>
          </div>
          <motion.button
            initial={{ scale: 0 }}
            animate={{ scale: 1 }}
            transition={{ delay: 0.3, type: 'spring', stiffness: 200 }}
            onClick={onLogout}
            className="relative"
          >
            <div className="w-12 h-12 bg-gradient-to-br from-purple-400 to-blue-500 rounded-full flex items-center justify-center shadow-lg">
              <User className="w-6 h-6 text-white" />
            </div>
            <div className="absolute -top-1 -right-1 w-4 h-4 bg-red-500 rounded-full border-2 border-white"></div>
          </motion.button>
        </div>
      </motion.div>

      {/* Main Content */}
      <div className="max-w-md mx-auto px-4 py-6 space-y-6">
        <DailyGoal />
        <StatsCards />
        <CourseSection onStartQuiz={handleStartQuiz} />
      </div>

      {/* Bottom Navigation */}
      <BottomNav activeTab={activeTab} onTabChange={setActiveTab} />
    </div>
  );
}