const express = require('express');
const bcrypt = require('bcryptjs');
const { v4: uuidv4 } = require('uuid');
const { body, validationResult } = require('express-validator');

const { pool } = require('../config/database');
const { authenticateToken, requireAdmin } = require('../middleware/auth');

const router = express.Router();

// ==================== LIST USERS ====================
router.get('/users', authenticateToken, requireAdmin, async (req, res) => {
    try {
        const [users] = await pool.query(
            `SELECT id, email, display_name, role, is_locked, created_at
       FROM users
       ORDER BY created_at DESC`
        );

        res.json({
            success: true,
            data: users.map((u) => ({
                id: u.id,
                email: u.email,
                displayName: u.display_name,
                role: u.role,
                isLocked: !!u.is_locked,
                createdAt: u.created_at
            }))
        });
    } catch (error) {
        console.error('List users error:', error);
        res.status(500).json({
            success: false,
            message: 'Failed to list users',
            error: error.message
        });
    }
});

// ==================== CREATE USER ====================
router.post('/users', authenticateToken, requireAdmin, [
    body('email').isEmail().normalizeEmail(),
    body('password').isLength({ min: 6 }),
    body('displayName').trim().isLength({ min: 2 }),
    body('role').isIn(['student', 'teacher', 'admin']),
    body('dateOfBirth').optional().isISO8601(),
    body('gender').optional().isIn(['male', 'female', 'other']),
    body('primaryLanguage').optional().trim().notEmpty()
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
            email,
            password,
            displayName,
            role,
            dateOfBirth,
            gender,
            primaryLanguage
        } = req.body;

        const [existingUsers] = await pool.query(
            'SELECT id FROM users WHERE email = ?',
            [email]
        );

        if (existingUsers.length > 0) {
            return res.status(400).json({
                success: false,
                message: 'Email already registered'
            });
        }

        const salt = await bcrypt.genSalt(10);
        const passwordHash = await bcrypt.hash(password, salt);
        const userId = uuidv4();

        await pool.query(
            `INSERT INTO users 
       (id, email, password_hash, display_name, role, date_of_birth, gender, primary_language)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
            [userId, email, passwordHash, displayName, role, dateOfBirth, gender, primaryLanguage]
        );

        await pool.query(
            'INSERT INTO user_settings (user_id) VALUES (?)',
            [userId]
        );

        await pool.query(
            'INSERT INTO user_progress (user_id) VALUES (?)',
            [userId]
        );

        res.status(201).json({
            success: true,
            message: 'User created',
            data: { id: userId }
        });
    } catch (error) {
        console.error('Create user error:', error);
        res.status(500).json({
            success: false,
            message: 'Failed to create user',
            error: error.message
        });
    }
});

// ==================== UPDATE USER ====================
router.put('/users/:id', authenticateToken, requireAdmin, [
    body('displayName').optional().trim().isLength({ min: 2 }),
    body('role').optional().isIn(['student', 'teacher', 'admin']),
    body('isLocked').optional().isBoolean(),
    body('dateOfBirth').optional().isISO8601(),
    body('gender').optional().isIn(['male', 'female', 'other']),
    body('primaryLanguage').optional().trim().notEmpty()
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

        const { displayName, role, isLocked, dateOfBirth, gender, primaryLanguage } = req.body;

        await pool.query(
            `UPDATE users 
       SET display_name = COALESCE(?, display_name),
           role = COALESCE(?, role),
           is_locked = COALESCE(?, is_locked),
           date_of_birth = COALESCE(?, date_of_birth),
           gender = COALESCE(?, gender),
           primary_language = COALESCE(?, primary_language)
       WHERE id = ?`,
            [
                displayName,
                role,
                typeof isLocked === 'boolean' ? isLocked : null,
                dateOfBirth,
                gender,
                primaryLanguage,
                req.params.id
            ]
        );

        res.json({
            success: true,
            message: 'User updated'
        });
    } catch (error) {
        console.error('Update user error:', error);
        res.status(500).json({
            success: false,
            message: 'Failed to update user',
            error: error.message
        });
    }
});

// ==================== DELETE USER ====================
router.delete('/users/:id', authenticateToken, requireAdmin, async (req, res) => {
    try {
        await pool.query('DELETE FROM users WHERE id = ?', [req.params.id]);
        res.json({
            success: true,
            message: 'User deleted'
        });
    } catch (error) {
        console.error('Delete user error:', error);
        res.status(500).json({
            success: false,
            message: 'Failed to delete user',
            error: error.message
        });
    }
});

// ==================== LIST PENDING CONTENT ====================
router.get('/content/pending', authenticateToken, requireAdmin, async (req, res) => {
    try {
        const [courses] = await pool.query(
            `SELECT car.id as request_id,
                    c.id,
                    c.title,
                    c.teacher_name,
                    c.teacher_id,
                    car.note,
                    car.requested_at
       FROM course_approval_requests car
       JOIN courses c ON car.course_id = c.id
       WHERE car.status = 'pending'
       ORDER BY car.requested_at DESC`
        );
        const [lessons] = await pool.query(
            `SELECT l.id, l.title, l.course_id, c.title as course_title, l.created_at
       FROM lessons l
       JOIN courses c ON l.course_id = c.id
       WHERE l.is_published = FALSE`
        );
        const [questions] = await pool.query(
            `SELECT q.id, q.question, q.course_id, c.title as course_title, q.created_at
       FROM quiz_questions q
       JOIN courses c ON q.course_id = c.id
       WHERE q.is_published = FALSE`
        );

        res.json({
            success: true,
            data: {
                courses,
                lessons,
                questions
            }
        });
    } catch (error) {
        console.error('Pending content error:', error);
        res.status(500).json({
            success: false,
            message: 'Failed to load pending content',
            error: error.message
        });
    }
});

// ==================== APPROVE CONTENT ====================
router.post('/content/approve', authenticateToken, requireAdmin, [
    body('type').isIn(['course', 'lesson', 'question']),
    body('id').notEmpty()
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

        const { type, id } = req.body;
        let query = '';
        if (type === 'course') {
            query = 'UPDATE courses SET is_published = TRUE WHERE id = ?';
        } else if (type === 'lesson') {
            query = 'UPDATE lessons SET is_published = TRUE WHERE id = ?';
        } else {
            query = 'UPDATE quiz_questions SET is_published = TRUE WHERE id = ?';
        }

        const [result] = await pool.query(query, [id]);
        
        if (result.affectedRows === 0) {
            return res.status(404).json({
                success: false,
                message: `${type} not found`
            });
        }
        
        if (type === 'course') {
            await pool.query(
                `UPDATE course_approval_requests
         SET status = 'approved',
             reviewed_by = ?,
             reviewed_at = CURRENT_TIMESTAMP
         WHERE course_id = ? AND status = 'pending'`,
                [req.user.id, id]
            );
        }
        res.json({
            success: true,
            message: 'Content approved successfully'
        });
    } catch (error) {
        console.error('Approve content error:', error);
        res.status(500).json({
            success: false,
            message: 'Failed to approve content',
            error: error.message
        });
    }
});

// ==================== REJECT CONTENT ====================
router.post('/content/reject', authenticateToken, requireAdmin, [
    body('type').isIn(['course', 'lesson', 'question']),
    body('id').notEmpty(),
    body('reason').optional().isString().trim()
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

        const { type, id, reason } = req.body;
        
        // For now, we delete rejected content (or we could mark it as rejected)
        let query = '';
        if (type === 'course') {
            // Update approval request to rejected
            await pool.query(
                `UPDATE course_approval_requests
                 SET status = 'rejected',
                     reviewed_by = ?,
                     reviewed_at = CURRENT_TIMESTAMP,
                     note = CONCAT(COALESCE(note, ''), '\nRejected: ', COALESCE(?, 'No reason provided'))
                 WHERE course_id = ? AND status = 'pending'`,
                [req.user.id, reason, id]
            );
            // Keep the course but mark as unpublished
            query = 'UPDATE courses SET is_published = FALSE WHERE id = ?';
        } else if (type === 'lesson') {
            query = 'UPDATE lessons SET is_published = FALSE WHERE id = ?';
        } else {
            query = 'UPDATE quiz_questions SET is_published = FALSE WHERE id = ?';
        }

        await pool.query(query, [id]);
        
        res.json({
            success: true,
            message: 'Content rejected'
        });
    } catch (error) {
        console.error('Reject content error:', error);
        res.status(500).json({
            success: false,
            message: 'Failed to reject content',
            error: error.message
        });
    }
});

// ==================== STUDENT ANALYTICS STATS ====================
router.get('/analytics/stats', authenticateToken, requireAdmin, async (req, res) => {
    try {
        const { period = 'today' } = req.query;
        
        // Calculate date range based on period
        // For users table, use created_at; for learning_activities, use completed_at
        let userDateCondition = '';
        let prevUserDateCondition = '';
        let activityDateCondition = '';
        let prevActivityDateCondition = '';
        
        switch (period) {
            case 'today':
                userDateCondition = 'DATE(created_at) = CURDATE()';
                prevUserDateCondition = 'DATE(created_at) = DATE_SUB(CURDATE(), INTERVAL 1 DAY)';
                activityDateCondition = 'DATE(completed_at) = CURDATE()';
                prevActivityDateCondition = 'DATE(completed_at) = DATE_SUB(CURDATE(), INTERVAL 1 DAY)';
                break;
            case '7days':
                userDateCondition = 'created_at >= DATE_SUB(CURDATE(), INTERVAL 7 DAY)';
                prevUserDateCondition = 'created_at >= DATE_SUB(CURDATE(), INTERVAL 14 DAY) AND created_at < DATE_SUB(CURDATE(), INTERVAL 7 DAY)';
                activityDateCondition = 'completed_at >= DATE_SUB(CURDATE(), INTERVAL 7 DAY)';
                prevActivityDateCondition = 'completed_at >= DATE_SUB(CURDATE(), INTERVAL 14 DAY) AND completed_at < DATE_SUB(CURDATE(), INTERVAL 7 DAY)';
                break;
            case '30days':
                userDateCondition = 'created_at >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)';
                prevUserDateCondition = 'created_at >= DATE_SUB(CURDATE(), INTERVAL 60 DAY) AND created_at < DATE_SUB(CURDATE(), INTERVAL 30 DAY)';
                activityDateCondition = 'completed_at >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)';
                prevActivityDateCondition = 'completed_at >= DATE_SUB(CURDATE(), INTERVAL 60 DAY) AND completed_at < DATE_SUB(CURDATE(), INTERVAL 30 DAY)';
                break;
            case 'all':
            default:
                userDateCondition = '1=1';
                prevUserDateCondition = '1=0'; // No comparison for all time
                activityDateCondition = '1=1';
                prevActivityDateCondition = '1=0';
                break;
        }
        
        // New students in period
        const [[newStudentsResult]] = await pool.query(
            `SELECT COUNT(*) as count FROM users WHERE role = 'student' AND ${userDateCondition}`
        );
        const [[prevNewStudentsResult]] = await pool.query(
            `SELECT COUNT(*) as count FROM users WHERE role = 'student' AND ${prevUserDateCondition}`
        );
        
        // Active users (users with learning activities in period)
        const [[activeUsersResult]] = await pool.query(
            `SELECT COUNT(DISTINCT user_id) as count 
             FROM learning_activities 
             WHERE ${activityDateCondition}`
        );
        const [[prevActiveUsersResult]] = await pool.query(
            `SELECT COUNT(DISTINCT user_id) as count 
             FROM learning_activities 
             WHERE ${prevActivityDateCondition}`
        );
        
        // Lessons completed in period
        const [[lessonsCompletedResult]] = await pool.query(
            `SELECT COUNT(*) as count 
             FROM learning_activities 
             WHERE activity_type = 'lesson' AND ${activityDateCondition}`
        );
        const [[prevLessonsCompletedResult]] = await pool.query(
            `SELECT COUNT(*) as count 
             FROM learning_activities 
             WHERE activity_type = 'lesson' AND ${prevActivityDateCondition}`
        );
        
        // Average study time in period (in minutes)
        const [[avgTimeResult]] = await pool.query(
            `SELECT COALESCE(AVG(time_spent_seconds / 60), 0) as avg_minutes 
             FROM learning_activities 
             WHERE ${activityDateCondition}`
        );
        const [[prevAvgTimeResult]] = await pool.query(
            `SELECT COALESCE(AVG(time_spent_seconds / 60), 0) as avg_minutes 
             FROM learning_activities 
             WHERE ${prevActivityDateCondition}`
        );
        
        // Calculate percentage changes
        const calcChange = (current, previous) => {
            if (previous === 0) return current > 0 ? 100 : 0;
            return Math.round(((current - previous) / previous) * 100);
        };
        
        res.json({
            success: true,
            data: {
                newStudents: {
                    value: newStudentsResult.count,
                    change: calcChange(newStudentsResult.count, prevNewStudentsResult.count)
                },
                activeUsers: {
                    value: activeUsersResult.count,
                    change: calcChange(activeUsersResult.count, prevActiveUsersResult.count)
                },
                lessonsCompleted: {
                    value: lessonsCompletedResult.count,
                    change: calcChange(lessonsCompletedResult.count, prevLessonsCompletedResult.count)
                },
                avgStudyTime: {
                    value: Math.round(avgTimeResult.avg_minutes),
                    change: calcChange(avgTimeResult.avg_minutes, prevAvgTimeResult.avg_minutes)
                }
            }
        });
    } catch (error) {
        console.error('Analytics stats error:', error);
        res.status(500).json({
            success: false,
            message: 'Failed to get analytics stats',
            error: error.message
        });
    }
});

// ==================== ACTIVITY CHART DATA ====================
router.get('/analytics/chart', authenticateToken, requireAdmin, async (req, res) => {
    try {
        const { period = '7days' } = req.query;
        
        let days = 7;
        switch (period) {
            case 'today': days = 1; break;
            case '7days': days = 7; break;
            case '30days': days = 30; break;
            case 'all': days = 90; break; // Show last 90 days for "all"
        }
        
        const [chartData] = await pool.query(
            `SELECT 
                DATE(completed_at) as date,
                COUNT(*) as activities,
                COUNT(DISTINCT user_id) as users
             FROM learning_activities
             WHERE completed_at >= DATE_SUB(CURDATE(), INTERVAL ? DAY)
             GROUP BY DATE(completed_at)
             ORDER BY date ASC`,
            [days]
        );
        
        res.json({
            success: true,
            data: chartData.map(row => ({
                date: row.date,
                activities: row.activities,
                users: row.users
            }))
        });
    } catch (error) {
        console.error('Analytics chart error:', error);
        res.status(500).json({
            success: false,
            message: 'Failed to get chart data',
            error: error.message
        });
    }
});

// ==================== POPULAR COURSES ====================
router.get('/analytics/popular-courses', authenticateToken, requireAdmin, async (req, res) => {
    try {
        const { limit = 5 } = req.query;
        
        const [courses] = await pool.query(
            `SELECT 
                c.id,
                c.title,
                c.enrolled_count as students,
                c.total_lessons,
                COALESCE(
                    (SELECT AVG(ucp.progress_percent) 
                     FROM user_course_progress ucp 
                     WHERE ucp.course_id = c.id), 0
                ) as avg_completion
             FROM courses c
             WHERE c.is_published = TRUE
             ORDER BY c.enrolled_count DESC
             LIMIT ?`,
            [parseInt(limit)]
        );
        
        res.json({
            success: true,
            data: courses.map(course => ({
                id: course.id,
                title: course.title,
                students: course.students || 0,
                totalLessons: course.total_lessons,
                completionRate: Math.round(course.avg_completion || 0)
            }))
        });
    } catch (error) {
        console.error('Popular courses error:', error);
        res.status(500).json({
            success: false,
            message: 'Failed to get popular courses',
            error: error.message
        });
    }
});

// ==================== RECENT ACTIVITIES ====================
router.get('/analytics/recent-activities', authenticateToken, requireAdmin, async (req, res) => {
    try {
        const { limit = 10 } = req.query;
        
        const [activities] = await pool.query(
            `SELECT 
                la.id,
                la.activity_type,
                la.score,
                la.completed_at,
                la.time_spent_seconds,
                la.words_learned,
                u.display_name as user_name,
                u.photo_url as user_photo,
                c.title as course_title,
                l.title as lesson_title
             FROM learning_activities la
             JOIN users u ON la.user_id = u.id
             LEFT JOIN courses c ON la.course_id = c.id
             LEFT JOIN lessons l ON la.lesson_id = l.id
             ORDER BY la.completed_at DESC
             LIMIT ?`,
            [parseInt(limit)]
        );
        
        res.json({
            success: true,
            data: activities.map(a => ({
                id: a.id,
                type: a.activity_type,
                userName: a.user_name,
                userPhoto: a.user_photo,
                courseTitle: a.course_title,
                lessonTitle: a.lesson_title,
                score: a.score,
                timeSpentSeconds: a.time_spent_seconds,
                wordsLearned: a.words_learned,
                createdAt: a.completed_at
            }))
        });
    } catch (error) {
        console.error('Recent activities error:', error);
        res.status(500).json({
            success: false,
            message: 'Failed to get recent activities',
            error: error.message
        });
    }
});

// ==================== DASHBOARD STATS ====================
router.get('/stats', authenticateToken, requireAdmin, async (req, res) => {
    try {
        const [[studentsCount]] = await pool.query(
            "SELECT COUNT(*) as count FROM users WHERE role = 'student'"
        );
        const [[teachersCount]] = await pool.query(
            "SELECT COUNT(*) as count FROM users WHERE role = 'teacher'"
        );
        const [[coursesCount]] = await pool.query(
            'SELECT COUNT(*) as count FROM courses'
        );
        const [[lessonsCount]] = await pool.query(
            'SELECT COUNT(*) as count FROM lessons'
        );
        const [[quizQuestionsCount]] = await pool.query(
            'SELECT COUNT(*) as count FROM quiz_questions'
        );
        
        // Count pending approvals
        const [[pendingCoursesCount]] = await pool.query(
            "SELECT COUNT(*) as count FROM course_approval_requests WHERE status = 'pending'"
        );
        const [[pendingLessonsCount]] = await pool.query(
            'SELECT COUNT(*) as count FROM lessons WHERE is_published = FALSE'
        );
        const [[pendingQuestionsCount]] = await pool.query(
            'SELECT COUNT(*) as count FROM quiz_questions WHERE is_published = FALSE'
        );
        const pendingApprovals = pendingCoursesCount.count + pendingLessonsCount.count + pendingQuestionsCount.count;
        
        // Calculate average completion rate across all enrolled courses
        const [[avgCompletionResult]] = await pool.query(
            'SELECT COALESCE(AVG(progress_percent), 0) as avg_completion FROM user_course_progress'
        );
        
        res.json({
            success: true,
            data: {
                totalStudents: studentsCount.count,
                totalTeachers: teachersCount.count,
                totalCourses: coursesCount.count,
                totalLessons: lessonsCount.count,
                totalQuizQuestions: quizQuestionsCount.count,
                pendingApprovals: pendingApprovals,
                averageCompletionRate: Math.round(avgCompletionResult.avg_completion || 0)
            }
        });
    } catch (error) {
        console.error('Dashboard stats error:', error);
        res.status(500).json({
            success: false,
            message: 'Failed to get stats',
            error: error.message
        });
    }
});

module.exports = router;
