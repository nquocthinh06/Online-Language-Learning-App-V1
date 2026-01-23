const express = require('express');
const { v4: uuidv4 } = require('uuid');
const { body, validationResult } = require('express-validator');

const { pool } = require('../config/database');
const { authenticateToken, optionalAuth, requireTeacher } = require('../middleware/auth');

const router = express.Router();

// ==================== GET ALL COURSES ====================
router.get('/', optionalAuth, async (req, res) => {
    try {
        const { language, level, search, sort, includeUnpublished } = req.query;
        const allowUnpublished =
            includeUnpublished === 'true' &&
            req.user &&
            ['admin', 'teacher'].includes(req.user.role);

        let query = `
      SELECT c.*, 
             GROUP_CONCAT(ct.tag) as tags,
             car.status as approval_status,
             car.requested_at as approval_requested_at
      FROM courses c
      LEFT JOIN course_tags ct ON c.id = ct.course_id
      LEFT JOIN course_approval_requests car ON c.id = car.course_id
      WHERE 1=1
    `;
        const params = [];

        if (!allowUnpublished) {
            query += ' AND c.is_published = TRUE';
        }
        if (allowUnpublished && req.user.role === 'teacher') {
            query += ' AND c.teacher_id = ?';
            params.push(req.user.id);
        }

        if (language) {
            query += ' AND c.language = ?';
            params.push(language);
        }

        if (level) {
            query += ' AND c.level = ?';
            params.push(level);
        }

        if (search) {
            query += ' AND (c.title LIKE ? OR c.description LIKE ?)';
            params.push(`%${search}%`, `%${search}%`);
        }

        let orderBy = 'c.created_at DESC';
        switch (sort) {
            case 'popular':
                orderBy = 'c.enrolled_count DESC';
                break;
            case 'rating':
                orderBy = 'c.rating DESC';
                break;
            case 'lessons':
                orderBy = 'c.total_lessons DESC';
                break;
            case 'level':
                orderBy = `CASE c.level 
          WHEN 'beginner' THEN 1
          WHEN 'intermediate' THEN 2
          WHEN 'advanced' THEN 3
          ELSE 4 END ASC`;
                break;
            case 'newest':
            default:
                orderBy = 'c.created_at DESC';
        }

        query += ` GROUP BY c.id ORDER BY ${orderBy}`;

        const [courses] = await pool.query(query, params);

        // Format response
        const formattedCourses = courses.map(course => ({
            id: course.id,
            title: course.title,
            description: course.description,
            language: course.language,
            level: course.level,
            imageUrl: course.image_url,
            teacherId: course.teacher_id,
            teacherName: course.teacher_name,
            totalLessons: course.total_lessons,
            enrolledCount: course.enrolled_count,
            rating: parseFloat(course.rating) || 0,
            isPublished: course.is_published,
            approvalStatus: course.approval_status,
            approvalRequestedAt: course.approval_requested_at,
            createdAt: course.created_at,
            updatedAt: course.updated_at,
            tags: course.tags ? course.tags.split(',') : []
        }));

        res.json({
            success: true,
            data: formattedCourses
        });

    } catch (error) {
        console.error('Get courses error:', error);
        res.status(500).json({
            success: false,
            message: 'Failed to get courses',
            error: error.message
        });
    }
});

// ==================== GET COURSE BY ID ====================
router.get('/:id', optionalAuth, async (req, res) => {
    try {
        const allowUnpublished =
            req.user && ['admin', 'teacher'].includes(req.user.role);
        const [courses] = await pool.query(
            `SELECT c.*, GROUP_CONCAT(ct.tag) as tags,
                    car.status as approval_status,
                    car.requested_at as approval_requested_at
       FROM courses c
       LEFT JOIN course_tags ct ON c.id = ct.course_id
       LEFT JOIN course_approval_requests car ON c.id = car.course_id
       WHERE c.id = ?
       GROUP BY c.id`,
            [req.params.id]
        );

        if (courses.length === 0) {
            return res.status(404).json({
                success: false,
                message: 'Course not found'
            });
        }

        const course = courses[0];
        if (!allowUnpublished && !course.is_published) {
            return res.status(403).json({
                success: false,
                message: 'Course not published'
            });
        }
        if (
            allowUnpublished &&
            req.user &&
            req.user.role === 'teacher' &&
            course.teacher_id !== req.user.id &&
            !course.is_published
        ) {
            return res.status(403).json({
                success: false,
                message: 'Not allowed to access this course'
            });
        }

        // Get lessons
        let lessonsQuery =
            'SELECT * FROM lessons WHERE course_id = ?';
        const lessonParams = [req.params.id];
        if (!allowUnpublished) {
            lessonsQuery += ' AND is_published = TRUE';
        }
        lessonsQuery += ' ORDER BY order_index';
        const [lessons] = await pool.query(lessonsQuery, lessonParams);

        res.json({
            success: true,
            data: {
                id: course.id,
                title: course.title,
                description: course.description,
                language: course.language,
                level: course.level,
                imageUrl: course.image_url,
                teacherId: course.teacher_id,
                teacherName: course.teacher_name,
                totalLessons: course.total_lessons,
                enrolledCount: course.enrolled_count,
                rating: parseFloat(course.rating) || 0,
                isPublished: course.is_published,
                approvalStatus: course.approval_status,
                approvalRequestedAt: course.approval_requested_at,
                createdAt: course.created_at,
                updatedAt: course.updated_at,
                tags: course.tags ? course.tags.split(',') : [],
                lessons: lessons.map(l => ({
                    id: l.id,
                    title: l.title,
                    description: l.description,
                    type: l.type,
                    orderIndex: l.order_index,
                    durationMinutes: l.duration_minutes,
                    isPublished: l.is_published
                }))
            }
        });

    } catch (error) {
        console.error('Get course error:', error);
        res.status(500).json({
            success: false,
            message: 'Failed to get course',
            error: error.message
        });
    }
});

// ==================== CREATE COURSE ====================
router.post('/', authenticateToken, requireTeacher, [
    body('title').trim().isLength({ min: 3 }),
    body('description').trim().isLength({ min: 10 }),
    body('language').trim().notEmpty(),
    body('level').isIn(['beginner', 'intermediate', 'advanced'])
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

        const { title, description, language, level, imageUrl, tags } = req.body;
        const courseId = uuidv4();
        const isPublished = req.user.role === 'admin';

        // Get teacher name
        const [users] = await pool.query('SELECT display_name FROM users WHERE id = ?', [req.user.id]);
        const teacherName = users[0]?.display_name || 'Unknown';

        await pool.query(
            `INSERT INTO courses (id, title, description, language, level, image_url, teacher_id, teacher_name, is_published)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`,
            [courseId, title, description, language, level, imageUrl, req.user.id, teacherName, isPublished]
        );

        // Add tags
        if (tags && Array.isArray(tags)) {
            for (const tag of tags) {
                await pool.query(
                    'INSERT INTO course_tags (course_id, tag) VALUES (?, ?)',
                    [courseId, tag]
                );
            }
        }

        res.status(201).json({
            success: true,
            message: 'Course created',
            data: { id: courseId }
        });

    } catch (error) {
        console.error('Create course error:', error);
        res.status(500).json({
            success: false,
            message: 'Failed to create course',
            error: error.message
        });
    }
});

// ==================== REQUEST COURSE APPROVAL ====================
router.post('/:id/request-approval', authenticateToken, requireTeacher, [
    body('note').optional().isString().trim().isLength({ max: 500 })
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

        const courseId = req.params.id;
        const note = req.body.note || null;

        const [courses] = await pool.query(
            'SELECT id, teacher_id, is_published FROM courses WHERE id = ?',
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
                message: 'Not allowed to request approval for this course'
            });
        }
        if (course.is_published) {
            return res.status(400).json({
                success: false,
                message: 'Course is already published'
            });
        }

        const requestId = uuidv4();
        await pool.query(
            `INSERT INTO course_approval_requests
       (id, course_id, teacher_id, status, note)
       VALUES (?, ?, ?, 'pending', ?)
       ON DUPLICATE KEY UPDATE
         status = 'pending',
         note = VALUES(note),
         requested_at = CURRENT_TIMESTAMP,
         reviewed_by = NULL,
         reviewed_at = NULL`,
            [requestId, courseId, req.user.id, note]
        );

        res.json({
            success: true,
            message: 'Approval request sent'
        });
    } catch (error) {
        console.error('Request approval error:', error);
        res.status(500).json({
            success: false,
            message: 'Failed to request approval',
            error: error.message
        });
    }
});

// ==================== UPDATE COURSE ====================
router.put('/:id', authenticateToken, requireTeacher, [
    body('title').optional().trim().isLength({ min: 3 }),
    body('description').optional().trim().isLength({ min: 10 }),
    body('language').optional().trim().notEmpty(),
    body('level').optional().isIn(['beginner', 'intermediate', 'advanced']),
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

        const courseId = req.params.id;
        const { title, description, language, level, imageUrl, isPublished } = req.body;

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
                message: 'Not allowed to update this course'
            });
        }

        await pool.query(
            `UPDATE courses 
       SET title = COALESCE(?, title),
           description = COALESCE(?, description),
           language = COALESCE(?, language),
           level = COALESCE(?, level),
           image_url = COALESCE(?, image_url),
           is_published = COALESCE(?, is_published)
       WHERE id = ?`,
            [title, description, language, level, imageUrl, isPublished, courseId]
        );

        res.json({
            success: true,
            message: 'Course updated'
        });
    } catch (error) {
        console.error('Update course error:', error);
        res.status(500).json({
            success: false,
            message: 'Failed to update course',
            error: error.message
        });
    }
});

// ==================== DELETE COURSE ====================
router.delete('/:id', authenticateToken, requireTeacher, async (req, res) => {
    try {
        const courseId = req.params.id;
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
                message: 'Not allowed to delete this course'
            });
        }

        await pool.query('DELETE FROM courses WHERE id = ?', [courseId]);

        res.json({
            success: true,
            message: 'Course deleted'
        });
    } catch (error) {
        console.error('Delete course error:', error);
        res.status(500).json({
            success: false,
            message: 'Failed to delete course',
            error: error.message
        });
    }
});

// ==================== ENROLL IN COURSE ====================
router.post('/:id/enroll', authenticateToken, async (req, res) => {
    try {
        const courseId = req.params.id;
        const userId = req.user.id;

        // Check if course exists
        const [courses] = await pool.query(
            'SELECT id, total_lessons FROM courses WHERE id = ?',
            [courseId]
        );

        if (courses.length === 0) {
            return res.status(404).json({
                success: false,
                message: 'Course not found'
            });
        }

        // Check if already enrolled
        const [existing] = await pool.query(
            'SELECT id FROM user_course_progress WHERE user_id = ? AND course_id = ?',
            [userId, courseId]
        );

        if (existing.length > 0) {
            return res.status(400).json({
                success: false,
                message: 'Already enrolled in this course'
            });
        }

        // Enroll
        await pool.query(
            `INSERT INTO user_course_progress (user_id, course_id, total_lessons)
       VALUES (?, ?, ?)`,
            [userId, courseId, courses[0].total_lessons]
        );

        // Update enrolled count
        await pool.query(
            'UPDATE courses SET enrolled_count = enrolled_count + 1 WHERE id = ?',
            [courseId]
        );

        res.json({
            success: true,
            message: 'Enrolled successfully'
        });

    } catch (error) {
        console.error('Enroll error:', error);
        res.status(500).json({
            success: false,
            message: 'Failed to enroll',
            error: error.message
        });
    }
});

module.exports = router;
