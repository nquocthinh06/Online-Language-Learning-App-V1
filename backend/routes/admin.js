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

        await pool.query(query, [id]);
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
            message: 'Content approved'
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

module.exports = router;
