import { motion } from 'motion/react';
import { Home, BookOpen, ClipboardCheck, MessageCircle, UserCircle } from 'lucide-react';

interface BottomNavProps {
  activeTab: string;
  onTabChange: (tab: string) => void;
}

export function BottomNav({ activeTab, onTabChange }: BottomNavProps) {
  const tabs = [
    { id: 'home', label: 'Trang chủ', icon: Home },
    { id: 'lessons', label: 'Bài học', icon: BookOpen },
    { id: 'test', label: 'Kiểm tra', icon: ClipboardCheck },
    { id: 'chat', label: 'Chat', icon: MessageCircle },
    { id: 'profile', label: 'Hồ sơ', icon: UserCircle }
  ];

  return (
    <motion.div
      initial={{ y: 100 }}
      animate={{ y: 0 }}
      transition={{ delay: 1.3, type: 'spring', stiffness: 100 }}
      className="fixed bottom-0 left-0 right-0 bg-white border-t border-gray-200 shadow-lg"
    >
      <div className="max-w-md mx-auto px-2 py-2">
        <div className="flex items-center justify-around">
          {tabs.map((tab, index) => {
            const isActive = activeTab === tab.id;
            return (
              <motion.button
                key={tab.id}
                onClick={() => onTabChange(tab.id)}
                className="relative flex flex-col items-center justify-center py-2 px-3 rounded-2xl transition-colors min-w-[60px]"
                whileTap={{ scale: 0.95 }}
              >
                {/* Active Background */}
                {isActive && (
                  <motion.div
                    layoutId="activeTab"
                    className="absolute inset-0 bg-gradient-to-r from-purple-100 to-pink-100 rounded-2xl"
                    transition={{ type: 'spring', stiffness: 300, damping: 30 }}
                  />
                )}

                {/* Icon */}
                <motion.div
                  animate={{
                    y: isActive ? -2 : 0,
                    scale: isActive ? 1.1 : 1
                  }}
                  transition={{ type: 'spring', stiffness: 300 }}
                  className="relative z-10"
                >
                  <tab.icon
                    className={`w-6 h-6 transition-colors ${
                      isActive
                        ? 'text-purple-600'
                        : 'text-gray-400'
                    }`}
                  />
                </motion.div>

                {/* Label */}
                <motion.span
                  animate={{
                    opacity: isActive ? 1 : 0.7,
                    scale: isActive ? 1 : 0.9
                  }}
                  className={`text-xs mt-1 relative z-10 transition-colors ${
                    isActive
                      ? 'text-purple-600 font-semibold'
                      : 'text-gray-600'
                  }`}
                >
                  {tab.label}
                </motion.span>

                {/* Active Indicator Dot */}
                {isActive && (
                  <motion.div
                    layoutId="activeDot"
                    className="absolute -top-1 w-1 h-1 bg-purple-600 rounded-full"
                    transition={{ type: 'spring', stiffness: 300, damping: 30 }}
                  />
                )}
              </motion.button>
            );
          })}
        </div>
      </div>
    </motion.div>
  );
}
