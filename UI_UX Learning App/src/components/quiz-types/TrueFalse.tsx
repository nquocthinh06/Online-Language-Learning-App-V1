import { motion } from 'motion/react';
import { useState } from 'react';
import { Check, X } from 'lucide-react';

interface TrueFalseProps {
  options: string[];
  onSelect: (index: number) => void;
}

export function TrueFalse({ options, onSelect }: TrueFalseProps) {
  const [selectedIndex, setSelectedIndex] = useState<number | null>(null);

  const handleSelect = (index: number) => {
    if (selectedIndex !== null) return;
    setSelectedIndex(index);
    onSelect(index);
  };

  return (
    <div className="flex gap-4">
      {options.map((option, index) => (
        <motion.button
          key={index}
          initial={{ opacity: 0, scale: 0.8 }}
          animate={{ opacity: 1, scale: 1 }}
          transition={{ delay: index * 0.1 }}
          whileHover={selectedIndex === null ? { scale: 1.05 } : {}}
          whileTap={selectedIndex === null ? { scale: 0.95 } : {}}
          onClick={() => handleSelect(index)}
          disabled={selectedIndex !== null}
          className={`flex-1 p-6 rounded-2xl transition-all ${
            selectedIndex === index
              ? index === 0
                ? 'bg-gradient-to-br from-green-500 to-emerald-500 text-white shadow-xl'
                : 'bg-gradient-to-br from-red-500 to-pink-500 text-white shadow-xl'
              : 'bg-gray-50 hover:bg-gray-100 border-2 border-gray-200'
          } ${selectedIndex !== null && selectedIndex !== index ? 'opacity-50' : ''}`}
        >
          <div className="flex flex-col items-center gap-3">
            <div className={`w-16 h-16 rounded-full flex items-center justify-center ${
              selectedIndex === index
                ? 'bg-white/20'
                : index === 0
                ? 'bg-green-100'
                : 'bg-red-100'
            }`}>
              {index === 0 ? (
                <Check className={`w-8 h-8 ${selectedIndex === index ? 'text-white' : 'text-green-600'}`} />
              ) : (
                <X className={`w-8 h-8 ${selectedIndex === index ? 'text-white' : 'text-red-600'}`} />
              )}
            </div>
            <span className={`font-bold text-lg ${
              selectedIndex === index ? 'text-white' : 'text-gray-800'
            }`}>
              {option}
            </span>
          </div>
        </motion.button>
      ))}
    </div>
  );
}
