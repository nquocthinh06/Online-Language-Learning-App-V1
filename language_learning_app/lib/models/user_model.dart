class UserModel {
  final String id;
  final String email;
  final String displayName;
  final String? photoUrl;
  final String role; // student, teacher, admin
  final DateTime? dateOfBirth;
  final String? gender; // male, female, other
  final String? primaryLanguage;
  final String? phoneNumber;
  final String? location;
  final DateTime createdAt;
  final UserProgress progress;
  final UserSettings settings;

  UserModel({
    required this.id,
    required this.email,
    required this.displayName,
    this.photoUrl,
    this.role = 'student',
    this.dateOfBirth,
    this.gender,
    this.primaryLanguage,
    this.phoneNumber,
    this.location,
    required this.createdAt,
    required this.progress,
    required this.settings,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    DateTime createdAt;
    if (json['createdAt'] is String) {
      createdAt = DateTime.parse(json['createdAt']);
    } else if (json['createdAt'] != null) {
      // MySQL Timestamp (via backend API)
      createdAt = json['createdAt'].toDate();
    } else {
      createdAt = DateTime.now();
    }

    DateTime? dateOfBirth;
    if (json['dateOfBirth'] is String) {
      dateOfBirth = DateTime.tryParse(json['dateOfBirth']);
    }

    return UserModel(
      id: json['id'] ?? '',
      email: json['email'] ?? '',
      displayName: json['displayName'] ?? '',
      photoUrl: json['photoUrl'],
      role: json['role'] ?? 'student',
      dateOfBirth: dateOfBirth,
      gender: json['gender'],
      primaryLanguage: json['primaryLanguage'],
      phoneNumber: json['phoneNumber'],
      location: json['location'],
      createdAt: createdAt,
      progress: UserProgress.fromJson(json['progress'] ?? {}),
      settings: UserSettings.fromJson(json['settings'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'displayName': displayName,
      'photoUrl': photoUrl,
      'role': role,
      'dateOfBirth': dateOfBirth?.toIso8601String(),
      'gender': gender,
      'primaryLanguage': primaryLanguage,
      'phoneNumber': phoneNumber,
      'location': location,
      'createdAt': createdAt.toIso8601String(),
      'progress': progress.toJson(),
      'settings': settings.toJson(),
    };
  }
}

class UserProgress {
  final int totalXp;
  final int currentStreak;
  final int longestStreak;
  final int wordsLearned;
  final int lessonsCompleted;
  final int quizzesTaken;
  final double averageScore;
  final int totalTimeMinutes;
  final Map<String, CourseProgress> courseProgress;

  UserProgress({
    this.totalXp = 0,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.wordsLearned = 0,
    this.lessonsCompleted = 0,
    this.quizzesTaken = 0,
    this.averageScore = 0.0,
    this.totalTimeMinutes = 0,
    this.courseProgress = const {},
  });

  factory UserProgress.fromJson(Map<String, dynamic> json) {
    Map<String, CourseProgress> courses = {};
    if (json['courseProgress'] != null) {
      (json['courseProgress'] as Map<String, dynamic>).forEach((key, value) {
        courses[key] = CourseProgress.fromJson(value);
      });
    }
    return UserProgress(
      totalXp: json['totalXp'] ?? 0,
      currentStreak: json['currentStreak'] ?? 0,
      longestStreak: json['longestStreak'] ?? 0,
      wordsLearned: json['wordsLearned'] ?? 0,
      lessonsCompleted: json['lessonsCompleted'] ?? 0,
      quizzesTaken: json['quizzesTaken'] ?? 0,
      averageScore: (json['averageScore'] ?? 0.0).toDouble(),
      totalTimeMinutes: json['totalTimeMinutes'] ?? 0,
      courseProgress: courses,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalXp': totalXp,
      'currentStreak': currentStreak,
      'longestStreak': longestStreak,
      'wordsLearned': wordsLearned,
      'lessonsCompleted': lessonsCompleted,
      'quizzesTaken': quizzesTaken,
      'averageScore': averageScore,
      'totalTimeMinutes': totalTimeMinutes,
      'courseProgress': courseProgress.map((k, v) => MapEntry(k, v.toJson())),
    };
  }
}

class CourseProgress {
  final String courseId;
  final int completedLessons;
  final int totalLessons;
  final double progressPercent;
  final DateTime? lastAccessedAt;

  CourseProgress({
    required this.courseId,
    this.completedLessons = 0,
    this.totalLessons = 0,
    this.progressPercent = 0.0,
    this.lastAccessedAt,
  });

  factory CourseProgress.fromJson(Map<String, dynamic> json) {
    DateTime? lastAccessedAt;
    if (json['lastAccessedAt'] is String) {
      lastAccessedAt = DateTime.parse(json['lastAccessedAt']);
    } else if (json['lastAccessedAt'] != null) {
      lastAccessedAt = json['lastAccessedAt'].toDate();
    }

    return CourseProgress(
      courseId: json['courseId'] ?? '',
      completedLessons: json['completedLessons'] ?? 0,
      totalLessons: json['totalLessons'] ?? 0,
      progressPercent: (json['progressPercent'] ?? 0.0).toDouble(),
      lastAccessedAt: lastAccessedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'courseId': courseId,
      'completedLessons': completedLessons,
      'totalLessons': totalLessons,
      'progressPercent': progressPercent,
      'lastAccessedAt': lastAccessedAt?.toIso8601String(),
    };
  }
}

class UserSettings {
  final int dailyGoalMinutes;
  final bool notificationsEnabled;
  final String reminderTime;
  final String appLanguage;
  final bool darkMode;
  final bool soundEnabled;

  UserSettings({
    this.dailyGoalMinutes = 15,
    this.notificationsEnabled = true,
    this.reminderTime = '20:00',
    this.appLanguage = 'vi',
    this.darkMode = false,
    this.soundEnabled = true,
  });

  factory UserSettings.fromJson(Map<String, dynamic> json) {
    return UserSettings(
      dailyGoalMinutes: json['dailyGoalMinutes'] ?? 15,
      notificationsEnabled: json['notificationsEnabled'] ?? true,
      reminderTime: json['reminderTime'] ?? '20:00',
      appLanguage: json['appLanguage'] ?? 'vi',
      darkMode: json['darkMode'] ?? false,
      soundEnabled: json['soundEnabled'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'dailyGoalMinutes': dailyGoalMinutes,
      'notificationsEnabled': notificationsEnabled,
      'reminderTime': reminderTime,
      'appLanguage': appLanguage,
      'darkMode': darkMode,
      'soundEnabled': soundEnabled,
    };
  }
}
