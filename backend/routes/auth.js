const express = require('express');
const bcrypt = require('bcryptjs');
const { v4: uuidv4 } = require('uuid');
const { body, validationResult } = require('express-validator');

const { pool } = require('../config/database');
const { authenticateToken, generateToken } = require('../middleware/auth');

const router = express.Router();

// ==================== REGISTER ====================
router.post('/register', [
    body('email').isEmail().normalizeEmail(),
    body('password').isLength({ min: 6 }),
    body('displayName').trim().isLength({ min: 2 }),
    body('dateOfBirth').isISO8601(),
    body('gender').isIn(['male', 'female', 'other']),
    body('primaryLanguage').trim().notEmpty()
], async (req, res) => {
    try {
        // Validate input
        const errors = validationResult(req);
        if (!errors.isEmpty()) {
            return res.status(400).json({
                success: false,
                message: 'Validation failed',
                errors: errors.array()
            });
        }

        const { email, password, displayName, dateOfBirth, gender, primaryLanguage } = req.body;

        // Check if user exists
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

        // Hash password
        const salt = await bcrypt.genSalt(10);
        const passwordHash = await bcrypt.hash(password, salt);

        // Create user
        const userId = uuidv4();
        await pool.query(
            `INSERT INTO users 
       (id, email, password_hash, display_name, date_of_birth, gender, primary_language)
       VALUES (?, ?, ?, ?, ?, ?, ?)`,
            [userId, email, passwordHash, displayName, dateOfBirth, gender, primaryLanguage]
        );

        // Create default user_settings
        await pool.query(
            'INSERT INTO user_settings (user_id) VALUES (?)',
            [userId]
        );

        // Create default user_progress
        await pool.query(
            'INSERT INTO user_progress (user_id) VALUES (?)',
            [userId]
        );

        // Generate token
        const token = generateToken({ id: userId, email, role: 'student' });

        res.status(201).json({
            success: true,
            message: 'Registration successful',
            data: {
                token,
                user: {
                    id: userId,
                    email,
                    displayName,
                    role: 'student',
                    dateOfBirth,
                    gender,
                    primaryLanguage
                }
            }
        });

    } catch (error) {
        console.error('Register error:', error);
        res.status(500).json({
            success: false,
            message: 'Registration failed',
            error: error.message
        });
    }
});

// ==================== LOGIN ====================
router.post('/login', [
    body('email').isEmail().normalizeEmail(),
    body('password').exists()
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

        const { email, password } = req.body;

        // Find user
        const [users] = await pool.query(
            'SELECT id, email, password_hash, display_name, photo_url, role, is_locked FROM users WHERE email = ?',
            [email]
        );

        if (users.length === 0) {
            return res.status(401).json({
                success: false,
                message: 'Invalid email or password'
            });
        }

        const user = users[0];
        if (user.is_locked) {
            return res.status(403).json({
                success: false,
                message: 'Tài khoản đã bị khóa'
            });
        }

        // Verify password
        const isMatch = await bcrypt.compare(password, user.password_hash);
        if (!isMatch) {
            return res.status(401).json({
                success: false,
                message: 'Invalid email or password'
            });
        }

        // Generate token
        const token = generateToken({
            id: user.id,
            email: user.email,
            role: user.role
        });

        // Update streak
        await pool.query(
            `UPDATE user_progress 
       SET last_active_date = CURDATE(),
           current_streak = CASE 
             WHEN last_active_date = DATE_SUB(CURDATE(), INTERVAL 1 DAY) THEN current_streak + 1
             WHEN last_active_date = CURDATE() THEN current_streak
             ELSE 1
           END,
           longest_streak = GREATEST(longest_streak, 
             CASE 
               WHEN last_active_date = DATE_SUB(CURDATE(), INTERVAL 1 DAY) THEN current_streak + 1
               WHEN last_active_date = CURDATE() THEN current_streak
               ELSE 1
             END)
       WHERE user_id = ?`,
            [user.id]
        );

        res.json({
            success: true,
            message: 'Login successful',
            data: {
                token,
                user: {
                    id: user.id,
                    email: user.email,
                    displayName: user.display_name,
                    photoUrl: user.photo_url,
                    role: user.role
                }
            }
        });

    } catch (error) {
        console.error('Login error:', error);
        res.status(500).json({
            success: false,
            message: 'Login failed',
            error: error.message
        });
    }
});

// ==================== GET PROFILE ====================
router.get('/profile', authenticateToken, async (req, res) => {
    try {
        const [users] = await pool.query(
            `SELECT u.id, u.email, u.display_name, u.photo_url, u.role, u.created_at,
              u.date_of_birth, u.gender, u.primary_language,
              up.total_xp, up.current_streak, up.longest_streak, up.words_learned,
              up.lessons_completed, up.quizzes_taken, up.average_score, up.total_time_minutes,
              us.daily_goal_minutes, us.notifications_enabled, us.reminder_time,
              us.app_language, us.dark_mode, us.sound_enabled
       FROM users u
       LEFT JOIN user_progress up ON u.id = up.user_id
       LEFT JOIN user_settings us ON u.id = us.user_id
       WHERE u.id = ?`,
            [req.user.id]
        );

        if (users.length === 0) {
            return res.status(404).json({
                success: false,
                message: 'User not found'
            });
        }

        const user = users[0];

        res.json({
            success: true,
            data: {
                id: user.id,
                email: user.email,
                displayName: user.display_name,
                photoUrl: user.photo_url,
                role: user.role,
                dateOfBirth: user.date_of_birth,
                gender: user.gender,
                primaryLanguage: user.primary_language,
                createdAt: user.created_at,
                progress: {
                    totalXp: user.total_xp || 0,
                    currentStreak: user.current_streak || 0,
                    longestStreak: user.longest_streak || 0,
                    wordsLearned: user.words_learned || 0,
                    lessonsCompleted: user.lessons_completed || 0,
                    quizzesTaken: user.quizzes_taken || 0,
                    averageScore: user.average_score || 0,
                    totalTimeMinutes: user.total_time_minutes || 0
                },
                settings: {
                    dailyGoalMinutes: user.daily_goal_minutes || 15,
                    notificationsEnabled: user.notifications_enabled ?? true,
                    reminderTime: user.reminder_time || '20:00',
                    appLanguage: user.app_language || 'vi',
                    darkMode: user.dark_mode ?? false,
                    soundEnabled: user.sound_enabled ?? true
                }
            }
        });

    } catch (error) {
        console.error('Profile error:', error);
        res.status(500).json({
            success: false,
            message: 'Failed to get profile',
            error: error.message
        });
    }
});

// ==================== UPDATE PROFILE ====================
router.put('/profile', authenticateToken, [
    body('displayName').optional().trim().isLength({ min: 2 }),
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

        const { displayName, photoUrl, dateOfBirth, gender, primaryLanguage } = req.body;

        await pool.query(
            `UPDATE users 
       SET display_name = COALESCE(?, display_name),
           photo_url = COALESCE(?, photo_url),
           date_of_birth = COALESCE(?, date_of_birth),
           gender = COALESCE(?, gender),
           primary_language = COALESCE(?, primary_language)
       WHERE id = ?`,
            [displayName, photoUrl, dateOfBirth, gender, primaryLanguage, req.user.id]
        );

        res.json({
            success: true,
            message: 'Profile updated'
        });

    } catch (error) {
        console.error('Update profile error:', error);
        res.status(500).json({
            success: false,
            message: 'Failed to update profile',
            error: error.message
        });
    }
});

// ==================== RESET PASSWORD REQUEST ====================
router.post('/reset-password-request', [
    body('email').isEmail().normalizeEmail()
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

        const { email } = req.body;
        const [users] = await pool.query(
            'SELECT id FROM users WHERE email = ?',
            [email]
        );

        // Always return success to avoid user enumeration
        if (users.length === 0) {
            return res.json({
                success: true,
                message: 'Nếu email tồn tại, chúng tôi đã gửi hướng dẫn đặt lại mật khẩu'
            });
        }

        const userId = users[0].id;
        const token = uuidv4();
        const tokenId = uuidv4();

        await pool.query(
            `INSERT INTO password_reset_tokens (id, user_id, token, expires_at)
       VALUES (?, ?, ?, DATE_ADD(NOW(), INTERVAL 1 HOUR))`,
            [tokenId, userId, token]
        );

        const response = {
            success: true,
            message: 'Nếu email tồn tại, chúng tôi đã gửi hướng dẫn đặt lại mật khẩu'
        };

        if (process.env.NODE_ENV !== 'production') {
            response.data = { resetToken: token };
        }

        res.json(response);
    } catch (error) {
        console.error('Reset password request error:', error);
        res.status(500).json({
            success: false,
            message: 'Failed to request password reset',
            error: error.message
        });
    }
});

// ==================== RESET PASSWORD CONFIRM ====================
router.post('/reset-password', [
    body('token').notEmpty(),
    body('newPassword').isLength({ min: 6 })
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

        const { token, newPassword } = req.body;
        const [tokens] = await pool.query(
            `SELECT id, user_id, expires_at, used_at
       FROM password_reset_tokens
       WHERE token = ?
       ORDER BY created_at DESC
       LIMIT 1`,
            [token]
        );

        if (tokens.length === 0) {
            return res.status(400).json({
                success: false,
                message: 'Token không hợp lệ'
            });
        }

        const resetToken = tokens[0];
        if (resetToken.used_at) {
            return res.status(400).json({
                success: false,
                message: 'Token đã được sử dụng'
            });
        }

        if (new Date(resetToken.expires_at) < new Date()) {
            return res.status(400).json({
                success: false,
                message: 'Token đã hết hạn'
            });
        }

        const salt = await bcrypt.genSalt(10);
        const passwordHash = await bcrypt.hash(newPassword, salt);

        await pool.query(
            'UPDATE users SET password_hash = ? WHERE id = ?',
            [passwordHash, resetToken.user_id]
        );

        // Invalidate all unused tokens for this user
        await pool.query(
            'UPDATE password_reset_tokens SET used_at = NOW() WHERE user_id = ? AND used_at IS NULL',
            [resetToken.user_id]
        );

        res.json({
            success: true,
            message: 'Đặt lại mật khẩu thành công'
        });
    } catch (error) {
        console.error('Reset password error:', error);
        res.status(500).json({
            success: false,
            message: 'Failed to reset password',
            error: error.message
        });
    }
});

module.exports = router;
