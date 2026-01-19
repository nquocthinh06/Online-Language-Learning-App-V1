import { motion } from 'motion/react';
import { 
  User, 
  Mail, 
  Phone, 
  MapPin, 
  Calendar,
  Award,
  Trophy,
  Target,
  Clock,
  Settings,
  Bell,
  Lock,
  HelpCircle,
  LogOut,
  ChevronRight,
  Edit2,
  Camera,
  Star,
  Flame,
  BookOpen
} from 'lucide-react';

interface ProfilePageProps {
  userName: string;
  onLogout: () => void;
}

export function ProfilePage({ userName, onLogout }: ProfilePageProps) {
  const userStats = {
    totalDays: 45,
    totalPoints: 2850,
    currentStreak: 12,
    coursesCompleted: 3,
    lessonsCompleted: 127,
    averageScore: 88
  };

  const achievements = [
    { id: 1, name: '7 ngày liên tiếp', icon: Flame, color: 'from-orange-400 to-red-500', unlocked: true },
    { id: 2, name: '100 bài học', icon: BookOpen, color: 'from-blue-400 to-cyan-500', unlocked: true },
    { id: 3, name: 'Điểm cao nhất', icon: Star, color: 'from-yellow-400 to-orange-500', unlocked: true },
    { id: 4, name: 'Hoàn thành khóa', icon: Trophy, color: 'from-purple-400 to-pink-500', unlocked: false }
  ];

  const settings = [
    { 
      id: 'account',
      label: 'Thông tin tài khoản',
      icon: User,
      color: 'bg-purple-100 text-purple-600'
    },
    { 
      id: 'notifications',
      label: 'Thông báo',
      icon: Bell,
      color: 'bg-blue-100 text-blue-600'
    },
    { 
      id: 'privacy',
      label: 'Bảo mật',
      icon: Lock,
      color: 'bg-green-100 text-green-600'
    },
    { 
      id: 'settings',
      label: 'Cài đặt',
      icon: Settings,
      color: 'bg-orange-100 text-orange-600'
    },
    { 
      id: 'help',
      label: 'Trợ giúp',
      icon: HelpCircle,
      color: 'bg-pink-100 text-pink-600'
    }
  ];

  return (
    <div className="min-h-screen bg-gradient-to-br from-purple-50 via-blue-50 to-pink-50 pb-24">
      {/* Header */}
      <motion.div
        initial={{ y: -20, opacity: 0 }}
        animate={{ y: 0, opacity: 1 }}
        className="bg-gradient-to-r from-purple-500 via-pink-500 to-blue-500 p-6 pb-20"
      >
        <div className="max-w-md mx-auto">
          <motion.h1
            initial={{ x: -20, opacity: 0 }}
            animate={{ x: 0, opacity: 1 }}
            transition={{ delay: 0.1 }}
            className="text-2xl font-bold text-white"
          >
            Hồ Sơ
          </motion.h1>
        </div>
      </motion.div>

      {/* Profile Card */}
      <div className="max-w-md mx-auto px-4 -mt-12">
        <motion.div
          initial={{ y: 20, opacity: 0 }}
          animate={{ y: 0, opacity: 1 }}
          transition={{ delay: 0.2 }}
          className="bg-white rounded-3xl shadow-xl p-6"
        >
          {/* Avatar Section */}
          <div className="flex items-center gap-4">
            <div className="relative">
              <div className="w-20 h-20 bg-gradient-to-br from-purple-400 to-blue-500 rounded-full flex items-center justify-center shadow-lg">
                <User className="w-10 h-10 text-white" />
              </div>
              <motion.button
                whileTap={{ scale: 0.9 }}
                className="absolute -bottom-1 -right-1 w-8 h-8 bg-white rounded-full flex items-center justify-center shadow-md border-2 border-purple-200"
              >
                <Camera className="w-4 h-4 text-purple-600" />
              </motion.button>
            </div>
            
            <div className="flex-1">
              <div className="flex items-center gap-2">
                <h2 className="text-xl font-bold text-gray-800">{userName}</h2>
                <motion.button
                  whileTap={{ scale: 0.9 }}
                  className="p-1 hover:bg-gray-100 rounded-lg transition-colors"
                >
                  <Edit2 className="w-4 h-4 text-gray-600" />
                </motion.button>
              </div>
              <p className="text-gray-600 text-sm mt-1">Học viên tích cực</p>
              <div className="flex items-center gap-2 mt-2">
                <div className="flex items-center gap-1 bg-yellow-100 px-2 py-1 rounded-full">
                  <Star className="w-3 h-3 text-yellow-600 fill-yellow-600" />
                  <span className="text-xs font-semibold text-yellow-700">Cấp 5</span>
                </div>
                <div className="flex items-center gap-1 bg-orange-100 px-2 py-1 rounded-full">
                  <Flame className="w-3 h-3 text-orange-600 fill-orange-600" />
                  <span className="text-xs font-semibold text-orange-700">{userStats.currentStreak} ngày</span>
                </div>
              </div>
            </div>
          </div>

          {/* User Info */}
          <div className="mt-6 space-y-3">
            <div className="flex items-center gap-3 text-gray-700">
              <Mail className="w-4 h-4 text-purple-600" />
              <span className="text-sm">{userName.toLowerCase()}@gmail.com</span>
            </div>
            <div className="flex items-center gap-3 text-gray-700">
              <Phone className="w-4 h-4 text-purple-600" />
              <span className="text-sm">+84 123 456 789</span>
            </div>
            <div className="flex items-center gap-3 text-gray-700">
              <MapPin className="w-4 h-4 text-purple-600" />
              <span className="text-sm">Hà Nội, Việt Nam</span>
            </div>
            <div className="flex items-center gap-3 text-gray-700">
              <Calendar className="w-4 h-4 text-purple-600" />
              <span className="text-sm">Tham gia: Tháng 1, 2025</span>
            </div>
          </div>
        </motion.div>

        {/* Stats Grid */}
        <motion.div
          initial={{ y: 20, opacity: 0 }}
          animate={{ y: 0, opacity: 1 }}
          transition={{ delay: 0.3 }}
          className="grid grid-cols-3 gap-3 mt-4"
        >
          <div className="bg-white rounded-2xl p-4 shadow-md text-center">
            <div className="w-10 h-10 bg-gradient-to-br from-purple-400 to-purple-600 rounded-xl flex items-center justify-center mx-auto mb-2">
              <Clock className="w-5 h-5 text-white" />
            </div>
            <p className="text-2xl font-bold text-gray-800">{userStats.totalDays}</p>
            <p className="text-xs text-gray-600 mt-1">Ngày học</p>
          </div>
          
          <div className="bg-white rounded-2xl p-4 shadow-md text-center">
            <div className="w-10 h-10 bg-gradient-to-br from-blue-400 to-blue-600 rounded-xl flex items-center justify-center mx-auto mb-2">
              <Trophy className="w-5 h-5 text-white" />
            </div>
            <p className="text-2xl font-bold text-gray-800">{userStats.totalPoints}</p>
            <p className="text-xs text-gray-600 mt-1">Điểm</p>
          </div>
          
          <div className="bg-white rounded-2xl p-4 shadow-md text-center">
            <div className="w-10 h-10 bg-gradient-to-br from-pink-400 to-pink-600 rounded-xl flex items-center justify-center mx-auto mb-2">
              <Target className="w-5 h-5 text-white" />
            </div>
            <p className="text-2xl font-bold text-gray-800">{userStats.averageScore}%</p>
            <p className="text-xs text-gray-600 mt-1">Trung bình</p>
          </div>
        </motion.div>

        {/* Achievements */}
        <motion.div
          initial={{ y: 20, opacity: 0 }}
          animate={{ y: 0, opacity: 1 }}
          transition={{ delay: 0.4 }}
          className="bg-white rounded-3xl shadow-md p-6 mt-4"
        >
          <div className="flex items-center justify-between mb-4">
            <div className="flex items-center gap-2">
              <Award className="w-5 h-5 text-purple-600" />
              <h3 className="font-bold text-gray-800">Thành tích</h3>
            </div>
            <span className="text-sm text-purple-600 font-semibold">3/4</span>
          </div>
          
          <div className="grid grid-cols-4 gap-3">
            {achievements.map((achievement, index) => (
              <motion.div
                key={achievement.id}
                initial={{ scale: 0 }}
                animate={{ scale: 1 }}
                transition={{ delay: 0.5 + index * 0.1, type: 'spring', stiffness: 200 }}
                className="text-center"
              >
                <div className={`w-16 h-16 rounded-2xl flex items-center justify-center mx-auto ${
                  achievement.unlocked 
                    ? `bg-gradient-to-br ${achievement.color}` 
                    : 'bg-gray-200'
                }`}>
                  <achievement.icon className={`w-7 h-7 ${
                    achievement.unlocked ? 'text-white' : 'text-gray-400'
                  }`} />
                </div>
                <p className="text-[10px] text-gray-600 mt-2 leading-tight">
                  {achievement.name}
                </p>
              </motion.div>
            ))}
          </div>
        </motion.div>

        {/* Settings Menu */}
        <motion.div
          initial={{ y: 20, opacity: 0 }}
          animate={{ y: 0, opacity: 1 }}
          transition={{ delay: 0.5 }}
          className="bg-white rounded-3xl shadow-md p-4 mt-4"
        >
          <div className="space-y-2">
            {settings.map((setting, index) => (
              <motion.button
                key={setting.id}
                initial={{ x: -20, opacity: 0 }}
                animate={{ x: 0, opacity: 1 }}
                transition={{ delay: 0.6 + index * 0.05 }}
                whileTap={{ scale: 0.98 }}
                className="w-full flex items-center gap-4 p-3 hover:bg-gray-50 rounded-2xl transition-colors"
              >
                <div className={`w-10 h-10 ${setting.color} rounded-xl flex items-center justify-center`}>
                  <setting.icon className="w-5 h-5" />
                </div>
                <span className="flex-1 text-left font-medium text-gray-700">
                  {setting.label}
                </span>
                <ChevronRight className="w-5 h-5 text-gray-400" />
              </motion.button>
            ))}
          </div>
        </motion.div>

        {/* Logout Button */}
        <motion.button
          initial={{ y: 20, opacity: 0 }}
          animate={{ y: 0, opacity: 1 }}
          transition={{ delay: 0.7 }}
          whileTap={{ scale: 0.98 }}
          onClick={onLogout}
          className="w-full mt-4 bg-gradient-to-r from-red-500 to-pink-500 text-white font-semibold py-4 rounded-2xl shadow-lg flex items-center justify-center gap-2 hover:shadow-xl transition-shadow"
        >
          <LogOut className="w-5 h-5" />
          Đăng xuất
        </motion.button>
      </div>
    </div>
  );
}
