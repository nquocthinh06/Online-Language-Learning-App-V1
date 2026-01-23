const express = require('express');
const { pool } = require('../config/database');
const { authenticateToken } = require('../middleware/auth');

const router = express.Router();

// ==================== GET USER PROGRESS ====================
router.get('/', authenticateToken, async (req, res) => {
    try {
        const [progress] = await pool.query(
            'SELECT * FROM user_progress WHERE user_id = ?',
            [req.user.id]
        );

        if (progress.length === 0) {
            return res.json({
                success: true,
                data: {
                    totalXp: 0,
                    currentStreak: 0,
                    longestStreak: 0,
                    wordsLearned: 0,
                    lessonsCompleted: 0,
                    quizzesTaken: 0,
                    averageScore: 0,
                    totalTimeMinutes: 0
                }
            });
        }

        const p = progress[0];
        res.json({
            success: true,
            data: {
                totalXp: p.total_xp,
                currentStreak: p.current_streak,
                longestStreak: p.longest_streak,
                wordsLearned: p.words_learned,
                lessonsCompleted: p.lessons_completed,
                quizzesTaken: p.quizzes_taken,
                averageScore: parseFloat(p.average_score) || 0,
                totalTimeMinutes: p.total_time_minutes
            }
        });

    } catch (error) {
        console.error('Get progress error:', error);
        res.status(500).json({
            success: false,
            message: 'Failed to get progress',
            error: error.message
        });
    }
});

// ==================== GET COURSE PROGRESS ====================
router.get('/courses', authenticateToken, async (req, res) => {
    try {
        const [courseProgress] = await pool.query(
            `SELECT ucp.*, c.title, c.language, c.level, c.image_url
       FROM user_course_progress ucp
       JOIN courses c ON ucp.course_id = c.id
       WHERE ucp.user_id = ?
       ORDER BY ucp.last_accessed_at DESC`,
            [req.user.id]
        );

        const formatted = courseProgress.map(cp => ({
            courseId: cp.course_id,
            courseTitle: cp.title,
            language: cp.language,
            level: cp.level,
            imageUrl: cp.image_url,
            completedLessons: cp.completed_lessons,
            totalLessons: cp.total_lessons,
            progressPercent: parseFloat(cp.progress_percent) || 0,
            enrolledAt: cp.enrolled_at,
            lastAccessedAt: cp.last_accessed_at
        }));

        res.json({
            success: true,
            data: formatted
        });

    } catch (error) {
        console.error('Get course progress error:', error);
        res.status(500).json({
            success: false,
            message: 'Failed to get course progress',
            error: error.message
        });
    }
});

// ==================== ADD XP ====================
router.post('/xp', authenticateToken, async (req, res) => {
    try {
        const { amount } = req.body;

        if (!amount || amount < 0) {
            return res.status(400).json({
                success: false,
                message: 'Invalid XP amount'
            });
        }

        await pool.query(
            'UPDATE user_progress SET total_xp = total_xp + ? WHERE user_id = ?',
            [amount, req.user.id]
        );

        res.json({
            success: true,
            message: `Added ${amount} XP`
        });

    } catch (error) {
        console.error('Add XP error:', error);
        res.status(500).json({
            success: false,
            message: 'Failed to add XP',
            error: error.message
        });
    }
});

// ==================== LOG LEARNING ACTIVITY ====================
router.post('/activity', authenticateToken, async (req, res) => {
    try {
        let {
            activityType,
            courseId,
            lessonId,
            score = 0,
            timeSpentSeconds = 0,
            wordsLearned = 0
        } = req.body;

        const allowedActivityTypes = new Set(['lesson', 'quiz', 'exercise', 'flashcard', 'app']);
        const normalizedActivityType = activityType || 'lesson';
        if (!allowedActivityTypes.has(normalizedActivityType)) {
            return res.status(400).json({
                success: false,
                message: 'Invalid activity type'
            });
        }

        if (!courseId) courseId = null;
        if (!lessonId) lessonId = null;

        // Log activity
        await pool.query(
            `INSERT INTO learning_activities 
       (user_id, activity_type, course_id, lesson_id, score, time_spent_seconds, words_learned)
       VALUES (?, ?, ?, ?, ?, ?, ?)`,
            [req.user.id, normalizedActivityType, courseId, lessonId, score, timeSpentSeconds, wordsLearned]
        );

        // Update streak based on learning activity
        await pool.query(
            `UPDATE user_progress
       SET last_active_date = CURDATE(),
           current_streak = CASE
             WHEN last_active_date = CURDATE() THEN current_streak
             WHEN last_active_date = DATE_SUB(CURDATE(), INTERVAL 1 DAY) THEN current_streak + 1
             ELSE 1
           END,
           longest_streak = GREATEST(longest_streak,
             CASE
               WHEN last_active_date = CURDATE() THEN current_streak
               WHEN last_active_date = DATE_SUB(CURDATE(), INTERVAL 1 DAY) THEN current_streak + 1
               ELSE 1
             END)
       WHERE user_id = ?`,
            [req.user.id]
        );

        // Update user progress
        const updates = [];
        const params = [];

        if (normalizedActivityType === 'lesson') {
            updates.push('lessons_completed = lessons_completed + 1');
        } else if (normalizedActivityType === 'quiz') {
            updates.push('quizzes_taken = quizzes_taken + 1');
        }

        if (wordsLearned > 0) {
            updates.push('words_learned = words_learned + ?');
            params.push(wordsLearned);
        }

        if (timeSpentSeconds > 0) {
            const minutes = Math.max(1, Math.round(timeSpentSeconds / 60));
            updates.push('total_time_minutes = total_time_minutes + ?');
            params.push(minutes);
        }

        if (score > 0) {
            updates.push('total_xp = total_xp + ?');
            params.push(score);
        }

        if (updates.length > 0) {
            params.push(req.user.id);
            await pool.query(
                `UPDATE user_progress SET ${updates.join(', ')} WHERE user_id = ?`,
                params
            );
        }

        // Update course progress if applicable
        if (courseId && normalizedActivityType === 'lesson') {
            await pool.query(
                `UPDATE user_course_progress 
         SET completed_lessons = completed_lessons + 1,
             progress_percent = (completed_lessons + 1) / total_lessons * 100,
             last_accessed_at = NOW()
         WHERE user_id = ? AND course_id = ?`,
                [req.user.id, courseId]
            );
        }

        res.json({
            success: true,
            message: 'Activity logged'
        });

    } catch (error) {
        console.error('Log activity error:', error);
        res.status(500).json({
            success: false,
            message: 'Failed to log activity',
            error: error.message
        });
    }
});

module.exports = router;
