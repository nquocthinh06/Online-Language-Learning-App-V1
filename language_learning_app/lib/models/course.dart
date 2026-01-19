class Course {
  final String id;
  final String title;
  final String description;
  final String language;
  final String level; // beginner, intermediate, advanced
  final String imageUrl;
  final String? teacherId;
  final String? teacherName;
  final int totalLessons;
  final int enrolledCount;
  final double rating;
  final bool isPublished;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final List<String> tags;

  Course({
    required this.id,
    required this.title,
    required this.description,
    required this.language,
    required this.level,
    required this.imageUrl,
    this.teacherId,
    this.teacherName,
    required this.totalLessons,
    this.enrolledCount = 0,
    this.rating = 0.0,
    this.isPublished = true,
    required this.createdAt,
    this.updatedAt,
    this.tags = const [],
  });

  factory Course.fromJson(Map<String, dynamic> json) {
    DateTime createdAt;
    if (json['createdAt'] is String) {
      createdAt = DateTime.parse(json['createdAt']);
    } else if (json['createdAt'] != null) {
      createdAt = json['createdAt'].toDate();
    } else {
      createdAt = DateTime.now();
    }

    DateTime? updatedAt;
    if (json['updatedAt'] is String) {
      updatedAt = DateTime.parse(json['updatedAt']);
    } else if (json['updatedAt'] != null) {
      updatedAt = json['updatedAt'].toDate();
    }

    return Course(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      language: json['language'] ?? '',
      level: json['level'] ?? 'beginner',
      imageUrl: json['imageUrl'] ?? '',
      teacherId: json['teacherId'],
      teacherName: json['teacherName'],
      totalLessons: json['totalLessons'] ?? 0,
      enrolledCount: json['enrolledCount'] ?? 0,
      rating: (json['rating'] ?? 0.0).toDouble(),
      isPublished: json['isPublished'] ?? true,
      createdAt: createdAt,
      updatedAt: updatedAt,
      tags: List<String>.from(json['tags'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'language': language,
      'level': level,
      'imageUrl': imageUrl,
      'teacherId': teacherId,
      'teacherName': teacherName,
      'totalLessons': totalLessons,
      'enrolledCount': enrolledCount,
      'rating': rating,
      'isPublished': isPublished,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'tags': tags,
    };
  }
}

class Lesson {
  final String id;
  final String courseId;
  final String title;
  final String description;
  final String type; // vocabulary, grammar, listening, speaking, reading
  final int orderIndex;
  final int durationMinutes;
  final List<LessonContent> contents;
  final String? videoUrl;
  final String? audioUrl;
  final bool isPublished;

  Lesson({
    required this.id,
    required this.courseId,
    required this.title,
    required this.description,
    required this.type,
    required this.orderIndex,
    this.durationMinutes = 10,
    required this.contents,
    this.videoUrl,
    this.audioUrl,
    this.isPublished = true,
  });

  factory Lesson.fromJson(Map<String, dynamic> json) {
    return Lesson(
      id: json['id'] ?? '',
      courseId: json['courseId'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      type: json['type'] ?? 'vocabulary',
      orderIndex: json['orderIndex'] ?? 0,
      durationMinutes: json['durationMinutes'] ?? 10,
      contents:
          (json['contents'] as List<dynamic>?)
              ?.map((e) => LessonContent.fromJson(e))
              .toList() ??
          [],
      videoUrl: json['videoUrl'],
      audioUrl: json['audioUrl'],
      isPublished: json['isPublished'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'courseId': courseId,
      'title': title,
      'description': description,
      'type': type,
      'orderIndex': orderIndex,
      'durationMinutes': durationMinutes,
      'contents': contents.map((e) => e.toJson()).toList(),
      'videoUrl': videoUrl,
      'audioUrl': audioUrl,
      'isPublished': isPublished,
    };
  }
}

class LessonContent {
  final String id;
  final String word;
  final String translation;
  final String? pronunciation;
  final String? example;
  final String? exampleTranslation;
  final String? audioUrl;
  final String? imageUrl;

  LessonContent({
    required this.id,
    required this.word,
    required this.translation,
    this.pronunciation,
    this.example,
    this.exampleTranslation,
    this.audioUrl,
    this.imageUrl,
  });

  factory LessonContent.fromJson(Map<String, dynamic> json) {
    return LessonContent(
      id: json['id'] ?? '',
      word: json['word'] ?? '',
      translation: json['translation'] ?? '',
      pronunciation: json['pronunciation'],
      example: json['example'],
      exampleTranslation: json['exampleTranslation'],
      audioUrl: json['audioUrl'],
      imageUrl: json['imageUrl'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'word': word,
      'translation': translation,
      'pronunciation': pronunciation,
      'example': example,
      'exampleTranslation': exampleTranslation,
      'audioUrl': audioUrl,
      'imageUrl': imageUrl,
    };
  }
}

class Exercise {
  final String id;
  final String lessonId;
  final String
  type; // multiple_choice, fill_blank, listening, speaking, flashcard
  final String question;
  final List<String> options;
  final String correctAnswer;
  final String? audioUrl;
  final String? imageUrl;
  final String? explanation;
  final int points;

  Exercise({
    required this.id,
    required this.lessonId,
    required this.type,
    required this.question,
    required this.options,
    required this.correctAnswer,
    this.audioUrl,
    this.imageUrl,
    this.explanation,
    this.points = 10,
  });

  factory Exercise.fromJson(Map<String, dynamic> json) {
    return Exercise(
      id: json['id'] ?? '',
      lessonId: json['lessonId'] ?? '',
      type: json['type'] ?? 'multiple_choice',
      question: json['question'] ?? '',
      options: List<String>.from(json['options'] ?? []),
      correctAnswer: json['correctAnswer'] ?? '',
      audioUrl: json['audioUrl'],
      imageUrl: json['imageUrl'],
      explanation: json['explanation'],
      points: json['points'] ?? 10,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'lessonId': lessonId,
      'type': type,
      'question': question,
      'options': options,
      'correctAnswer': correctAnswer,
      'audioUrl': audioUrl,
      'imageUrl': imageUrl,
      'explanation': explanation,
      'points': points,
    };
  }
}

class QuizQuestion {
  final String id;
  final String? courseId;
  final String? language;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String? explanation;
  final String? audioUrl;
  final String type;

  QuizQuestion({
    required this.id,
    this.courseId,
    this.language,
    required this.question,
    required this.options,
    required this.correctIndex,
    this.explanation,
    this.audioUrl,
    this.type = 'multiple_choice',
  });

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    return QuizQuestion(
      id: json['id'] ?? '',
      courseId: json['courseId'],
      language: json['language'],
      question: json['question'] ?? '',
      options: List<String>.from(json['options'] ?? []),
      correctIndex: json['correctIndex'] ?? 0,
      explanation: json['explanation'],
      audioUrl: json['audioUrl'],
      type: json['type'] ?? 'multiple_choice',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'courseId': courseId,
      'language': language,
      'question': question,
      'options': options,
      'correctIndex': correctIndex,
      'explanation': explanation,
      'audioUrl': audioUrl,
      'type': type,
    };
  }
}

class ChatMessage {
  final String id;
  final String senderId;
  final String receiverId;
  final String content;
  final String type; // text, audio, image
  final String? mediaUrl;
  final DateTime createdAt;
  final bool isRead;

  ChatMessage({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.content,
    this.type = 'text',
    this.mediaUrl,
    required this.createdAt,
    this.isRead = false,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] ?? '',
      senderId: json['senderId'] ?? '',
      receiverId: json['receiverId'] ?? '',
      content: json['content'] ?? '',
      type: json['type'] ?? 'text',
      mediaUrl: json['mediaUrl'],
      createdAt: DateTime.parse(
        json['createdAt'] ?? DateTime.now().toIso8601String(),
      ),
      isRead: json['isRead'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'senderId': senderId,
      'receiverId': receiverId,
      'content': content,
      'type': type,
      'mediaUrl': mediaUrl,
      'createdAt': createdAt.toIso8601String(),
      'isRead': isRead,
    };
  }
}

class StudySchedule {
  final String id;
  final String userId;
  final String courseId;
  final String lessonId;
  final DateTime scheduledAt;
  final bool isCompleted;
  final bool reminderSent;

  StudySchedule({
    required this.id,
    required this.userId,
    required this.courseId,
    required this.lessonId,
    required this.scheduledAt,
    this.isCompleted = false,
    this.reminderSent = false,
  });

  factory StudySchedule.fromJson(Map<String, dynamic> json) {
    return StudySchedule(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      courseId: json['courseId'] ?? '',
      lessonId: json['lessonId'] ?? '',
      scheduledAt: DateTime.parse(
        json['scheduledAt'] ?? DateTime.now().toIso8601String(),
      ),
      isCompleted: json['isCompleted'] ?? false,
      reminderSent: json['reminderSent'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'courseId': courseId,
      'lessonId': lessonId,
      'scheduledAt': scheduledAt.toIso8601String(),
      'isCompleted': isCompleted,
      'reminderSent': reminderSent,
    };
  }
}
