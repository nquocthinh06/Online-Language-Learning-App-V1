import { motion } from 'motion/react';
import { useState } from 'react';
import { Check, ArrowRight } from 'lucide-react';

interface MatchingProps {
  pairs: { left: string; right: string }[];
  onSubmit: (answer: string) => void;
}

export function Matching({ pairs, onSubmit }: MatchingProps) {
  const [matches, setMatches] = useState<Map<string, string>>(new Map());
  const [selectedLeft, setSelectedLeft] = useState<string | null>(null);
  const [submitted, setSubmitted] = useState(false);

  // Shuffle right items
  const [rightItems] = useState(() => {
    const items = [...pairs.map(p => p.right)];
    return items.sort(() => Math.random() - 0.5);
  });

  const handleLeftClick = (left: string) => {
    if (submitted) return;
    setSelectedLeft(left);
  };

  const handleRightClick = (right: string) => {
    if (submitted || !selectedLeft) return;
    
    const newMatches = new Map(matches);
    // Remove any existing match for this left item
    newMatches.delete(selectedLeft);
    // Add new match
    newMatches.set(selectedLeft, right);
    setMatches(newMatches);
    setSelectedLeft(null);
  };

  const handleSubmit = () => {
    if (matches.size !== pairs.length || submitted) return;
    
    setSubmitted(true);
    const answer = Array.from(matches.entries())
      .map(([left, right]) => `${left}-${right}`)
      .join(',');
    onSubmit(answer);
  };

  return (
    <div className="space-y-6">
      <div className="grid grid-cols-2 gap-4">
        {/* Left Column */}
        <div className="space-y-3">
          {pairs.map((pair, index) => {
            const isSelected = selectedLeft === pair.left;
            const hasMatch = matches.has(pair.left);
            
            return (
              <motion.button
                key={index}
                initial={{ opacity: 0, x: -20 }}
                animate={{ opacity: 1, x: 0 }}
                transition={{ delay: index * 0.1 }}
                whileHover={!submitted ? { scale: 1.05 } : {}}
                whileTap={!submitted ? { scale: 0.95 } : {}}
                onClick={() => handleLeftClick(pair.left)}
                disabled={submitted}
                className={`w-full p-4 rounded-xl text-left font-medium transition-all ${
                  isSelected
                    ? 'bg-gradient-to-r from-purple-500 to-pink-500 text-white shadow-lg'
                    : hasMatch
                    ? 'bg-blue-100 text-blue-800 border-2 border-blue-300'
                    : 'bg-gray-100 text-gray-800 hover:bg-gray-200'
                }`}
              >
                {pair.left}
              </motion.button>
            );
          })}
        </div>

        {/* Right Column */}
        <div className="space-y-3">
          {rightItems.map((right, index) => {
            const isMatched = Array.from(matches.values()).includes(right);
            
            return (
              <motion.button
                key={index}
                initial={{ opacity: 0, x: 20 }}
                animate={{ opacity: 1, x: 0 }}
                transition={{ delay: index * 0.1 }}
                whileHover={!submitted && selectedLeft ? { scale: 1.05 } : {}}
                whileTap={!submitted && selectedLeft ? { scale: 0.95 } : {}}
                onClick={() => handleRightClick(right)}
                disabled={submitted || !selectedLeft}
                className={`w-full p-4 rounded-xl text-left font-medium transition-all ${
                  isMatched
                    ? 'bg-blue-100 text-blue-800 border-2 border-blue-300'
                    : selectedLeft
                    ? 'bg-gray-100 text-gray-800 hover:bg-purple-100 hover:border-2 hover:border-purple-300'
                    : 'bg-gray-50 text-gray-500'
                }`}
              >
                {right}
              </motion.button>
            );
          })}
        </div>
      </div>

      {/* Matched Pairs Display */}
      {matches.size > 0 && (
        <motion.div
          initial={{ opacity: 0, y: 10 }}
          animate={{ opacity: 1, y: 0 }}
          className="bg-blue-50 rounded-2xl p-4 space-y-2"
        >
          <p className="text-sm font-semibold text-blue-800 mb-3">
            Các cặp đã ghép ({matches.size}/{pairs.length})
          </p>
          {Array.from(matches.entries()).map(([left, right], index) => (
            <div key={index} className="flex items-center gap-2 text-sm text-blue-700">
              <span className="font-medium">{left}</span>
              <ArrowRight className="w-4 h-4" />
              <span className="font-medium">{right}</span>
            </div>
          ))}
        </motion.div>
      )}

      {/* Submit Button */}
      <motion.button
        whileHover={matches.size === pairs.length && !submitted ? { scale: 1.02 } : {}}
        whileTap={matches.size === pairs.length && !submitted ? { scale: 0.98 } : {}}
        onClick={handleSubmit}
        disabled={matches.size !== pairs.length || submitted}
        className={`w-full py-4 rounded-2xl font-semibold transition-all flex items-center justify-center gap-2 ${
          matches.size !== pairs.length || submitted
            ? 'bg-gray-300 text-gray-500 cursor-not-allowed'
            : 'bg-gradient-to-r from-purple-500 to-pink-500 text-white shadow-lg hover:shadow-xl'
        }`}
      >
        <Check className="w-5 h-5" />
        <span>Xác nhận</span>
      </motion.button>
    </div>
  );
}
