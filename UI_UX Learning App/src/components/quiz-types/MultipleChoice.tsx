import { motion } from 'motion/react';
import { useState } from 'react';

interface MultipleChoiceProps {
  options: string[];
  onSelect: (index: number) => void;
}

export function MultipleChoice({ options, onSelect }: MultipleChoiceProps) {
  const [selectedIndex, setSelectedIndex] = useState<number | null>(null);

  const handleSelect = (index: number) => {
    if (selectedIndex !== null) return; // Already answered
    setSelectedIndex(index);
    onSelect(index);
  };

  const letters = ['A', 'B', 'C', 'D'];

  return (
    <div className="space-y-3">
      {options.map((option, index) => (
        <motion.button
          key={index}
          initial={{ opacity: 0, x: -20 }}
          animate={{ opacity: 1, x: 0 }}
          transition={{ delay: index * 0.1 }}
          whileHover={selectedIndex === null ? { scale: 1.02, x: 4 } : {}}
          whileTap={selectedIndex === null ? { scale: 0.98 } : {}}
          onClick={() => handleSelect(index)}
          disabled={selectedIndex !== null}
          className={`w-full p-4 rounded-2xl text-left transition-all flex items-center gap-4 ${
            selectedIndex === index
              ? 'bg-gradient-to-r from-purple-500 to-pink-500 text-white shadow-lg'
              : 'bg-gray-50 hover:bg-gray-100 border-2 border-gray-200 hover:border-purple-300'
          } ${selectedIndex !== null && selectedIndex !== index ? 'opacity-50' : ''}`}
        >
          <div className={`w-10 h-10 rounded-xl flex items-center justify-center font-bold flex-shrink-0 ${
            selectedIndex === index
              ? 'bg-white/20 text-white'
              : 'bg-purple-100 text-purple-600'
          }`}>
            {letters[index]}
          </div>
          <span className="font-medium flex-1">{option}</span>
        </motion.button>
      ))}
    </div>
  );
}
