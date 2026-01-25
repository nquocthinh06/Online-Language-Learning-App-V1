const express = require('express');
const { v4: uuidv4 } = require('uuid');
const { body, validationResult } = require('express-validator');
const { pool } = require('../config/database');
const { optionalAuth, authenticateToken, requireTeacher } = require('../middleware/auth');

const router = express.Router();

// ==================== GET LESSONS BY COURSE ====================
router.get('/course/:courseId', optionalAuth, async (req, res) => {
    try {
        const allowUnpublished =
            req.query.includeUnpublished === 'true' &&
            req.user &&
            ['admin', 'teacher'].includes(req.user.role);
        let query = `SELECT * FROM lessons 
       WHERE course_id = ?`;
        if (!allowUnpublished) {
            query += ' AND is_published = TRUE';
        }
        query += ' ORDER BY order_index';
        const [lessons] = await pool.query(
            query,
            [req.params.courseId]
        );

        const formattedLessons = lessons.map(l => ({
            id: l.id,
            courseId: l.course_id,
            title: l.title,
            description: l.description,
            type: l.type,
            orderIndex: l.order_index,
            durationMinutes: l.duration_minutes,
            videoUrl: l.video_url,
            audioUrl: l.audio_url,
            isPublished: l.is_published
        }));

        res.json({
            success: true,
            data: formattedLessons
        });

    } catch (error) {
        console.error('Get lessons error:', error);
        res.status(500).json({
            success: false,
            message: 'Failed to get lessons',
            error: error.message
        });
    }
});

// ==================== CREATE LESSON ====================
router.post('/', authenticateToken, requireTeacher, [
    body('courseId').notEmpty(),
    body('title').trim().isLength({ min: 3 }),
    body('description').trim().isLength({ min: 5 }),
    body('type').isIn(['vocabulary', 'grammar', 'listening', 'speaking', 'reading']),
    body('orderIndex').isInt({ min: 0 }),
    body('durationMinutes').optional().isInt({ min: 1 }),
    body('isPublished').optional().isBoolean()
], async (req, res) => {
    try {
        const errors = validationResult(req);
        if (!errors.isEmpty()) {
            return res.status(400).json({
                success: false,
                message: 'Validation failed',
                errors: errors.array()
            });
        }

        const {
            courseId,
            title,
            description,
            type,
            orderIndex,
            durationMinutes = 10,
            videoUrl,
            audioUrl,
            isPublished = true
        } = req.body;

        const [courses] = await pool.query(
            'SELECT id, teacher_id FROM courses WHERE id = ?',
            [courseId]
        );

        if (courses.length === 0) {
            return res.status(404).json({
                success: false,
                message: 'Course not found'
            });
        }

        const course = courses[0];
        if (req.user.role !== 'admin' && course.teacher_id !== req.user.id) {
            return res.status(403).json({
                success: false,
                message: 'Not allowed to add lessons to this course'
            });
        }

        const lessonId = uuidv4();
        await pool.query(
            `INSERT INTO lessons 
       (id, course_id, title, description, type, order_index, duration_minutes, video_url, audio_url, is_published)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
            [lessonId, courseId, title, description, type, orderIndex, durationMinutes, videoUrl, audioUrl, isPublished]
        );

        await pool.query(
            'UPDATE courses SET total_lessons = total_lessons + 1 WHERE id = ?',
            [courseId]
        );

        res.status(201).json({
            success: true,
            message: 'Lesson created',
            data: { id: lessonId }
        });
    } catch (error) {
        console.error('Create lesson error:', error);
        res.status(500).json({
            success: false,
            message: 'Failed to create lesson',
            error: error.message
        });
    }
});

// ==================== GET LESSON DETAIL WITH CONTENTS ====================
router.get('/:id', optionalAuth, async (req, res) => {
    try {
        const [lessons] = await pool.query(
            'SELECT * FROM lessons WHERE id = ?',
            [req.params.id]
        );

        if (lessons.length === 0) {
            return res.status(404).json({
                success: false,
                message: 'Lesson not found'
            });
        }

        const lesson = lessons[0];

        // Get lesson contents (vocabulary)
        const [contents] = await pool.query(
            'SELECT * FROM lesson_contents WHERE lesson_id = ? ORDER BY order_index',
            [req.params.id]
        );

        // Get exercises
        const [exercises] = await pool.query(
            'SELECT * FROM exercises WHERE lesson_id = ? ORDER BY order_index',
            [req.params.id]
        );

        res.json({
            success: true,
            data: {
                id: lesson.id,
                courseId: lesson.course_id,
                title: lesson.title,
                description: lesson.description,
                type: lesson.type,
                orderIndex: lesson.order_index,
                durationMinutes: lesson.duration_minutes,
                videoUrl: lesson.video_url,
                audioUrl: lesson.audio_url,
                isPublished: lesson.is_published,
                contents: contents.map(c => ({
                    id: c.id,
                    word: c.word,
                    translation: c.translation,
                    pronunciation: c.pronunciation,
                    example: c.example,
                    exampleTranslation: c.example_translation,
                    audioUrl: c.audio_url,
                    imageUrl: c.image_url
                })),
                exercises: exercises.map(e => ({
                    id: e.id,
                    type: e.type,
                    question: e.question,
                    options: JSON.parse(e.options || '[]'),
                    correctAnswer: e.correct_answer,
                    audioUrl: e.audio_url,
                    imageUrl: e.image_url,
                    explanation: e.explanation,
                    points: e.points
                }))
            }
        });

    } catch (error) {
        console.error('Get lesson detail error:', error);
        res.status(500).json({
            success: false,
            message: 'Failed to get lesson',
            error: error.message
        });
    }
});

// ==================== UPDATE LESSON ====================
router.put('/:id', authenticateToken, requireTeacher, [
    body('title').optional().trim().isLength({ min: 3 }),
    body('description').optional().trim().isLength({ min: 5 }),
    body('type').optional().isIn(['vocabulary', 'grammar', 'listening', 'speaking', 'reading']),
    body('orderIndex').optional().isInt({ min: 0 }),
    body('durationMinutes').optional().isInt({ min: 1 }),
    body('isPublished').optional().isBoolean()
], async (req, res) => {
    try {
        const errors = validationResult(req);
        if (!errors.isEmpty()) {
            return res.status(400).json({
                success: false,
                message: 'Validation failed',
                errors: errors.array()
            });
        }

        const lessonId = req.params.id;
        const [lessons] = await pool.query(
            'SELECT id, course_id FROM lessons WHERE id = ?',
            [lessonId]
        );

        if (lessons.length === 0) {
            return res.status(404).json({
                success: false,
                message: 'Lesson not found'
            });
        }

        const lesson = lessons[0];
        const [courses] = await pool.query(
            'SELECT teacher_id FROM courses WHERE id = ?',
            [lesson.course_id]
        );
        const teacherId = courses[0]?.teacher_id;

        if (req.user.role !== 'admin' && teacherId !== req.user.id) {
            return res.status(403).json({
                success: false,
                message: 'Not allowed to update this lesson'
            });
        }

        const {
            title,
            description,
            type,
            orderIndex,
            durationMinutes,
            videoUrl,
            audioUrl,
            isPublished
        } = req.body;

        await pool.query(
            `UPDATE lessons 
       SET title = COALESCE(?, title),
           description = COALESCE(?, description),
           type = COALESCE(?, type),
           order_index = COALESCE(?, order_index),
           duration_minutes = COALESCE(?, duration_minutes),
           video_url = COALESCE(?, video_url),
           audio_url = COALESCE(?, audio_url),
           is_published = COALESCE(?, is_published)
       WHERE id = ?`,
            [title, description, type, orderIndex, durationMinutes, videoUrl, audioUrl, isPublished, lessonId]
        );

        res.json({
            success: true,
            message: 'Lesson updated'
        });
    } catch (error) {
        console.error('Update lesson error:', error);
        res.status(500).json({
            success: false,
            message: 'Failed to update lesson',
            error: error.message
        });
    }
});

// ==================== DELETE LESSON ====================
router.delete('/:id', authenticateToken, requireTeacher, async (req, res) => {
    try {
        const lessonId = req.params.id;
        const [lessons] = await pool.query(
            'SELECT id, course_id FROM lessons WHERE id = ?',
            [lessonId]
        );

        if (lessons.length === 0) {
            return res.status(404).json({
                success: false,
                message: 'Lesson not found'
            });
        }

        const lesson = lessons[0];
        const [courses] = await pool.query(
            'SELECT teacher_id FROM courses WHERE id = ?',
            [lesson.course_id]
        );
        const teacherId = courses[0]?.teacher_id;

        if (req.user.role !== 'admin' && teacherId !== req.user.id) {
            return res.status(403).json({
                success: false,
                message: 'Not allowed to delete this lesson'
            });
        }

        await pool.query('DELETE FROM lessons WHERE id = ?', [lessonId]);
        await pool.query(
            'UPDATE courses SET total_lessons = GREATEST(total_lessons - 1, 0) WHERE id = ?',
            [lesson.course_id]
        );

        res.json({
            success: true,
            message: 'Lesson deleted'
        });
    } catch (error) {
        console.error('Delete lesson error:', error);
        res.status(500).json({
            success: false,
            message: 'Failed to delete lesson',
            error: error.message
        });
    }
});

// ==================== GET QUIZ QUESTIONS ====================
router.get('/quiz/:courseId', optionalAuth, async (req, res) => {
    try {
        const { limit = 10 } = req.query;

        const [questions] = await pool.query(
            `SELECT * FROM quiz_questions 
       WHERE course_id = ? AND is_published = TRUE
       ORDER BY RAND()
       LIMIT ?`,
            [req.params.courseId, parseInt(limit)]
        );

        const formattedQuestions = questions.map(q => ({
            id: q.id,
            question: q.question,
            options: JSON.parse(q.options || '[]'),
            correctIndex: q.correct_index,
            explanation: q.explanation,
            audioUrl: q.audio_url,
            type: q.type
        }));

        res.json({
            success: true,
            data: formattedQuestions
        });

    } catch (error) {
        console.error('Get quiz error:', error);
        res.status(500).json({
            success: false,
            message: 'Failed to get quiz',
            error: error.message
        });
    }
});

// ==================== LIST QUIZ QUESTIONS (TEACHER/ADMIN) ====================
router.get('/quiz-questions', authenticateToken, requireTeacher, async (req, res) => {
    try {
        const { courseId } = req.query;
        if (!courseId) {
            return res.status(400).json({
                success: false,
                message: 'courseId is required'
            });
        }

        const [courses] = await pool.query(
            'SELECT teacher_id FROM courses WHERE id = ?',
            [courseId]
        );
        const teacherId = courses[0]?.teacher_id;

        if (req.user.role !== 'admin' && teacherId !== req.user.id) {
            return res.status(403).json({
                success: false,
                message: 'Not allowed to view quiz questions for this course'
            });
        }

        const [questions] = await pool.query(
            `SELECT * FROM quiz_questions 
       WHERE course_id = ?
       ORDER BY created_at DESC`,
            [courseId]
        );

        res.json({
            success: true,
            data: questions.map(q => ({
                id: q.id,
                question: q.question,
                options: JSON.parse(q.options || '[]'),
                correctIndex: q.correct_index,
                explanation: q.explanation,
                audioUrl: q.audio_url,
                type: q.type,
                difficulty: q.difficulty,
                isPublished: !!q.is_published,
                lessonId: q.lesson_id,
                courseId: q.course_id
            }))
        });
    } catch (error) {
        console.error('List quiz questions error:', error);
        res.status(500).json({
            success: false,
            message: 'Failed to list quiz questions',
            error: error.message
        });
    }
});

// ==================== CREATE QUIZ QUESTION ====================
router.post('/quiz-questions', authenticateToken, requireTeacher, [
    body('courseId').optional().notEmpty(),
    body('lessonId').optional().notEmpty(),
    body('question').trim().isLength({ min: 5 }),
    body('options').isArray({ min: 1 }),
    body('correctIndex').isInt({ min: 0 }),
    body('type').optional().isIn(['multiple_choice', 'true_false', 'matching', 'fill_blank']),
    body('difficulty').optional().isIn(['easy', 'medium', 'hard']),
    body('isPublished').optional().isBoolean()
], async (req, res) => {
    try {
        const errors = validationResult(req);
        if (!errors.isEmpty()) {
            return res.status(400).json({
                success: false,
                message: 'Validation failed',
                errors: errors.array()
            });
        }

        const {
            courseId,
            lessonId,
            question,
            options,
            correctIndex,
            explanation,
            audioUrl,
            type = 'multiple_choice',
            difficulty = 'medium',
            isPublished
        } = req.body;

        if (type !== 'fill_blank' && options.length < 2) {
            return res.status(400).json({
                success: false,
                message: 'Quiz options must have at least 2 items'
            });
        }

        if (!courseId && !lessonId) {
            return res.status(400).json({
                success: false,
                message: 'courseId or lessonId is required'
            });
        }

        let resolvedCourseId = courseId;
        if (!resolvedCourseId && lessonId) {
            const [lessons] = await pool.query(
                'SELECT course_id FROM lessons WHERE id = ?',
                [lessonId]
            );
            if (lessons.length === 0) {
                return res.status(404).json({
                    success: false,
                    message: 'Lesson not found'
                });
            }
            resolvedCourseId = lessons[0].course_id;
        }

        if (!resolvedCourseId) {
            return res.status(400).json({
                success: false,
                message: 'courseId is required'
            });
        }

        // Check if course exists and get teacher_id
        const [courses] = await pool.query(
            'SELECT id, teacher_id, is_published FROM courses WHERE id = ?',
            [resolvedCourseId]
        );

        if (courses.length === 0) {
            return res.status(404).json({
                success: false,
                message: 'Course not found'
            });
        }

        const course = courses[0];
        const teacherId = course.teacher_id;

        // Check permission: admin can manage any course, teacher can only manage their own courses
        if (req.user.role !== 'admin' && teacherId !== req.user.id) {
            return res.status(403).json({
                success: false,
                message: 'Not allowed to manage quiz questions for this course'
            });
        }

        // Determine publish status:
        // - Admin creates: use provided isPublished (default true)
        // - Teacher creates: always false (needs admin approval)
        let finalPublishStatus;
        if (req.user.role === 'admin') {
            finalPublishStatus = isPublished !== undefined ? isPublished : true;
        } else {
            // Teacher always creates unpublished content that needs approval
            finalPublishStatus = false;
        }

        const questionId = uuidv4();
        
        await pool.query(
            `INSERT INTO quiz_questions 
       (id, lesson_id, course_id, question, options, correct_index, explanation, audio_url, type, difficulty, is_published)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
            [
                questionId,
                lessonId || null,
                resolvedCourseId,
                question,
                JSON.stringify(options),
                correctIndex,
                explanation || null,
                audioUrl || null,
                type,
                difficulty,
                finalPublishStatus
            ]
        );

        res.status(201).json({
            success: true,
            message: finalPublishStatus 
                ? 'Quiz question created and published' 
                : 'Quiz question created and pending approval',
            data: { 
                id: questionId,
                isPublished: finalPublishStatus
            }
        });
    } catch (error) {
        console.error('Create quiz question error:', error);
        res.status(500).json({
            success: false,
            message: 'Failed to create quiz question',
            error: error.message
        });
    }
});

// ==================== UPDATE QUIZ QUESTION ====================
router.put('/quiz-questions/:id', authenticateToken, requireTeacher, [
    body('question').optional().trim().isLength({ min: 5 }),
    body('options').optional().isArray({ min: 1 }),
    body('correctIndex').optional().isInt({ min: 0 }),
    body('type').optional().isIn(['multiple_choice', 'true_false', 'matching', 'fill_blank']),
    body('difficulty').optional().isIn(['easy', 'medium', 'hard']),
    body('isPublished').optional().isBoolean()
], async (req, res) => {
    try {
        const errors = validationResult(req);
        if (!errors.isEmpty()) {
            return res.status(400).json({
                success: false,
                message: 'Validation failed',
                errors: errors.array()
            });
        }

        const questionId = req.params.id;
        const [questions] = await pool.query(
            'SELECT id, course_id, lesson_id FROM quiz_questions WHERE id = ?',
            [questionId]
        );

        if (questions.length === 0) {
            return res.status(404).json({
                success: false,
                message: 'Quiz question not found'
            });
        }

        let courseId = questions[0].course_id;
        if (!courseId && questions[0].lesson_id) {
            const [lessons] = await pool.query(
                'SELECT course_id FROM lessons WHERE id = ?',
                [questions[0].lesson_id]
            );
            courseId = lessons[0]?.course_id;
        }

        const [courses] = await pool.query(
            'SELECT teacher_id FROM courses WHERE id = ?',
            [courseId]
        );
        const teacherId = courses[0]?.teacher_id;

        if (req.user.role !== 'admin' && teacherId !== req.user.id) {
            return res.status(403).json({
                success: false,
                message: 'Not allowed to update this quiz question'
            });
        }

        const { question, options, correctIndex, explanation, audioUrl, type, difficulty, isPublished } = req.body;

        if (options && type && type !== 'fill_blank' && options.length < 2) {
            return res.status(400).json({
                success: false,
                message: 'Quiz options must have at least 2 items'
            });
        }

        await pool.query(
            `UPDATE quiz_questions 
       SET question = COALESCE(?, question),
           options = COALESCE(?, options),
           correct_index = COALESCE(?, correct_index),
           explanation = COALESCE(?, explanation),
           audio_url = COALESCE(?, audio_url),
           type = COALESCE(?, type),
           difficulty = COALESCE(?, difficulty),
           is_published = COALESCE(?, is_published)
       WHERE id = ?`,
            [
                question,
                options ? JSON.stringify(options) : null,
                correctIndex,
                explanation,
                audioUrl,
                type,
                difficulty,
                isPublished,
                questionId
            ]
        );

        res.json({
            success: true,
            message: 'Quiz question updated'
        });
    } catch (error) {
        console.error('Update quiz question error:', error);
        res.status(500).json({
            success: false,
            message: 'Failed to update quiz question',
            error: error.message
        });
    }
});

// ==================== DELETE QUIZ QUESTION ====================
router.delete('/quiz-questions/:id', authenticateToken, requireTeacher, async (req, res) => {
    try {
        const questionId = req.params.id;
        const [questions] = await pool.query(
            'SELECT id, course_id, lesson_id FROM quiz_questions WHERE id = ?',
            [questionId]
        );

        if (questions.length === 0) {
            return res.status(404).json({
                success: false,
                message: 'Quiz question not found'
            });
        }

        let courseId = questions[0].course_id;
        if (!courseId && questions[0].lesson_id) {
            const [lessons] = await pool.query(
                'SELECT course_id FROM lessons WHERE id = ?',
                [questions[0].lesson_id]
            );
            courseId = lessons[0]?.course_id;
        }

        const [courses] = await pool.query(
            'SELECT teacher_id FROM courses WHERE id = ?',
            [courseId]
        );
        const teacherId = courses[0]?.teacher_id;

        if (req.user.role !== 'admin' && teacherId !== req.user.id) {
            return res.status(403).json({
                success: false,
                message: 'Not allowed to delete this quiz question'
            });
        }

        await pool.query('DELETE FROM quiz_questions WHERE id = ?', [questionId]);

        res.json({
            success: true,
            message: 'Quiz question deleted'
        });
    } catch (error) {
        console.error('Delete quiz question error:', error);
        res.status(500).json({
            success: false,
            message: 'Failed to delete quiz question',
            error: error.message
        });
    }
});

// ==================== START QUIZ ATTEMPT (Time Tracking) ====================
router.post('/quiz-start', authenticateToken, [
    body('courseId').optional().notEmpty(),
    body('lessonId').optional().notEmpty()
], async (req, res) => {
    try {
        const errors = validationResult(req);
        if (!errors.isEmpty()) {
            return res.status(400).json({
                success: false,
                message: 'Validation failed',
                errors: errors.array()
            });
        }

        const { courseId, lessonId } = req.body;
        if (!courseId && !lessonId) {
            return res.status(400).json({
                success: false,
                message: 'courseId or lessonId is required'
            });
        }

        const attemptId = uuidv4();
        await pool.query(
            `INSERT INTO quiz_attempts (id, user_id, course_id, lesson_id, started_at)
             VALUES (?, ?, ?, ?, NOW())`,
            [attemptId, req.user.id, courseId || null, lessonId || null]
        );

        res.status(201).json({
            success: true,
            message: 'Quiz attempt started',
            data: { attemptId, startedAt: new Date().toISOString() }
        });
    } catch (error) {
        console.error('Start quiz attempt error:', error);
        res.status(500).json({
            success: false,
            message: 'Failed to start quiz attempt',
            error: error.message
        });
    }
});

// ==================== SUBMIT QUIZ ATTEMPT ====================
router.post('/quiz-submit', authenticateToken, [
    body('attemptId').notEmpty(),
    body('answers').isArray(),
    body('totalQuestions').isInt({ min: 1 }),
    body('correctAnswers').isInt({ min: 0 })
], async (req, res) => {
    try {
        const errors = validationResult(req);
        if (!errors.isEmpty()) {
            return res.status(400).json({
                success: false,
                message: 'Validation failed',
                errors: errors.array()
            });
        }

        const { attemptId, answers, totalQuestions, correctAnswers } = req.body;

        // Verify attempt exists and belongs to user
        const [attempts] = await pool.query(
            'SELECT id, user_id, started_at, is_completed FROM quiz_attempts WHERE id = ?',
            [attemptId]
        );

        if (attempts.length === 0) {
            return res.status(404).json({
                success: false,
                message: 'Quiz attempt not found'
            });
        }

        const attempt = attempts[0];
        if (attempt.user_id !== req.user.id) {
            return res.status(403).json({
                success: false,
                message: 'Not allowed to submit this quiz attempt'
            });
        }

        if (attempt.is_completed) {
            return res.status(400).json({
                success: false,
                message: 'Quiz attempt already completed'
            });
        }

        // Calculate time spent
        const startedAt = new Date(attempt.started_at);
        const endedAt = new Date();
        const timeSpentSeconds = Math.round((endedAt - startedAt) / 1000);
        const score = (correctAnswers / totalQuestions) * 100;

        await pool.query(
            `UPDATE quiz_attempts 
             SET ended_at = NOW(),
                 time_spent_seconds = ?,
                 total_questions = ?,
                 correct_answers = ?,
                 score = ?,
                 answers = ?,
                 is_completed = TRUE
             WHERE id = ?`,
            [timeSpentSeconds, totalQuestions, correctAnswers, score, JSON.stringify(answers), attemptId]
        );

        // Get course_id from attempt for logging
        const [attemptDetails] = await pool.query(
            'SELECT course_id, lesson_id FROM quiz_attempts WHERE id = ?',
            [attemptId]
        );
        const courseId = attemptDetails[0]?.course_id;
        const lessonId = attemptDetails[0]?.lesson_id;

        // Update user progress
        await pool.query(
            `UPDATE user_progress 
             SET quizzes_taken = quizzes_taken + 1,
                 average_score = (average_score * quizzes_taken + ?) / (quizzes_taken + 1),
                 total_xp = total_xp + ?
             WHERE user_id = ?`,
            [score, Math.round(score / 10), req.user.id]
        );

        // Log learning activity for analytics
        await pool.query(
            `INSERT INTO learning_activities 
             (user_id, activity_type, course_id, lesson_id, score, time_spent_seconds)
             VALUES (?, 'quiz', ?, ?, ?, ?)`,
            [req.user.id, courseId, lessonId, Math.round(score), timeSpentSeconds]
        );

        // Update streak based on quiz activity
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

        res.json({
            success: true,
            message: 'Quiz submitted successfully',
            data: {
                attemptId,
                score,
                timeSpentSeconds,
                totalQuestions,
                correctAnswers,
                xpEarned: Math.round(score / 10)
            }
        });
    } catch (error) {
        console.error('Submit quiz attempt error:', error);
        res.status(500).json({
            success: false,
            message: 'Failed to submit quiz attempt',
            error: error.message
        });
    }
});

module.exports = router;
