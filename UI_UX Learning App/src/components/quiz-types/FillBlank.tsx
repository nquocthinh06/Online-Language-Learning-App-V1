import { motion } from 'motion/react';
import { useState } from 'react';
import { Send } from 'lucide-react';

interface FillBlankProps {
  onSubmit: (answer: string) => void;
}

export function FillBlank({ onSubmit }: FillBlankProps) {
  const [answer, setAnswer] = useState('');
  const [submitted, setSubmitted] = useState(false);

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (answer.trim() && !submitted) {
      setSubmitted(true);
      onSubmit(answer.trim());
    }
  };

  return (
    <motion.form
      initial={{ opacity: 0, y: 20 }}
      animate={{ opacity: 1, y: 0 }}
      onSubmit={handleSubmit}
      className="space-y-4"
    >
      <div className="relative">
        <input
          type="text"
          value={answer}
          onChange={(e) => setAnswer(e.target.value)}
          disabled={submitted}
          placeholder="Nhập câu trả lời của bạn..."
          className="w-full px-6 py-4 border-2 border-gray-300 rounded-2xl focus:border-purple-500 focus:outline-none text-lg disabled:bg-gray-100 disabled:cursor-not-allowed transition-colors"
          autoFocus
        />
      </div>
      
      <motion.button
        type="submit"
        disabled={!answer.trim() || submitted}
        whileHover={!submitted && answer.trim() ? { scale: 1.02 } : {}}
        whileTap={!submitted && answer.trim() ? { scale: 0.98 } : {}}
        className={`w-full py-4 rounded-2xl font-semibold transition-all flex items-center justify-center gap-2 ${
          submitted || !answer.trim()
            ? 'bg-gray-300 text-gray-500 cursor-not-allowed'
            : 'bg-gradient-to-r from-purple-500 to-pink-500 text-white shadow-lg hover:shadow-xl'
        }`}
      >
        <Send className="w-5 h-5" />
        <span>Gửi câu trả lời</span>
      </motion.button>
    </motion.form>
  );
}
