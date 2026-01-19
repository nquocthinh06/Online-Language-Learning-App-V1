import '../models/course.dart';

class SampleData {
  static List<Course> getCourses() {
    return [
      Course(
        id: '1',
        title: 'Tiếng Anh cơ bản',
        description: 'Khóa học tiếng Anh dành cho người mới bắt đầu. Học từ vựng, ngữ pháp và giao tiếp cơ bản.',
        language: 'English',
        level: 'beginner',
        imageUrl: '🇬🇧',
        teacherId: 't1',
        teacherName: 'Nguyễn Văn A',
        totalLessons: 20,
        enrolledCount: 1250,
        rating: 4.8,
        createdAt: DateTime(2024, 1, 1),
        tags: ['giao tiếp', 'từ vựng', 'ngữ pháp'],
      ),
      Course(
        id: '2',
        title: 'Tiếng Nhật N5',
        description: 'Chuẩn bị cho kỳ thi JLPT N5. Học Hiragana, Katakana và Kanji cơ bản.',
        language: 'Japanese',
        level: 'beginner',
        imageUrl: '🇯🇵',
        teacherId: 't2',
        teacherName: 'Trần Thị B',
        totalLessons: 25,
        enrolledCount: 890,
        rating: 4.9,
        createdAt: DateTime(2024, 2, 15),
        tags: ['JLPT', 'N5', 'Kanji'],
      ),
      Course(
        id: '3',
        title: 'Tiếng Hàn cơ bản',
        description: 'Học bảng chữ cái Hangul và giao tiếp tiếng Hàn cơ bản.',
        language: 'Korean',
        level: 'beginner',
        imageUrl: '🇰🇷',
        teacherId: 't3',
        teacherName: 'Lê Văn C',
        totalLessons: 18,
        enrolledCount: 720,
        rating: 4.7,
        createdAt: DateTime(2024, 3, 10),
        tags: ['Hangul', 'TOPIK', 'giao tiếp'],
      ),
      Course(
        id: '4',
        title: 'Tiếng Trung HSK1',
        description: 'Khóa học chuẩn bị cho kỳ thi HSK cấp độ 1. Học 150 từ vựng cơ bản.',
        language: 'Chinese',
        level: 'beginner',
        imageUrl: '🇨🇳',
        teacherId: 't4',
        teacherName: 'Phạm Thị D',
        totalLessons: 22,
        enrolledCount: 650,
        rating: 4.6,
        createdAt: DateTime(2024, 4, 5),
        tags: ['HSK', 'Pinyin', 'Hán tự'],
      ),
      Course(
        id: '5',
        title: 'Tiếng Anh giao tiếp',
        description: 'Nâng cao kỹ năng giao tiếp tiếng Anh trong công việc và cuộc sống.',
        language: 'English',
        level: 'intermediate',
        imageUrl: '🇺🇸',
        teacherId: 't1',
        teacherName: 'Nguyễn Văn A',
        totalLessons: 30,
        enrolledCount: 980,
        rating: 4.8,
        createdAt: DateTime(2024, 5, 20),
        tags: ['business', 'speaking', 'IELTS'],
      ),
    ];
  }

  static List<Lesson> getLessons() {
    return [
      Lesson(
        id: 'l1',
        courseId: '1',
        title: 'Chào hỏi cơ bản',
        description: 'Học cách chào hỏi trong tiếng Anh',
        type: 'vocabulary',
        orderIndex: 1,
        durationMinutes: 15,
        contents: [
          LessonContent(
            id: 'c1',
            word: 'Hello',
            translation: 'Xin chào',
            pronunciation: '/həˈloʊ/',
            example: 'Hello, how are you?',
            exampleTranslation: 'Xin chào, bạn khỏe không?',
          ),
          LessonContent(
            id: 'c2',
            word: 'Goodbye',
            translation: 'Tạm biệt',
            pronunciation: '/ɡʊdˈbaɪ/',
            example: 'Goodbye, see you later!',
            exampleTranslation: 'Tạm biệt, hẹn gặp lại!',
          ),
          LessonContent(
            id: 'c3',
            word: 'Thank you',
            translation: 'Cảm ơn',
            pronunciation: '/θæŋk juː/',
            example: 'Thank you for your help.',
            exampleTranslation: 'Cảm ơn bạn đã giúp đỡ.',
          ),
          LessonContent(
            id: 'c4',
            word: 'Please',
            translation: 'Làm ơn',
            pronunciation: '/pliːz/',
            example: 'Please help me.',
            exampleTranslation: 'Làm ơn giúp tôi.',
          ),
          LessonContent(
            id: 'c5',
            word: 'Sorry',
            translation: 'Xin lỗi',
            pronunciation: '/ˈsɒri/',
            example: 'Sorry, I am late.',
            exampleTranslation: 'Xin lỗi, tôi đến muộn.',
          ),
        ],
      ),
      Lesson(
        id: 'l2',
        courseId: '1',
        title: 'Số đếm 1-20',
        description: 'Học số đếm cơ bản trong tiếng Anh',
        type: 'vocabulary',
        orderIndex: 2,
        durationMinutes: 20,
        contents: [
          LessonContent(id: 'n1', word: 'One', translation: 'Một', pronunciation: '/wʌn/'),
          LessonContent(id: 'n2', word: 'Two', translation: 'Hai', pronunciation: '/tuː/'),
          LessonContent(id: 'n3', word: 'Three', translation: 'Ba', pronunciation: '/θriː/'),
          LessonContent(id: 'n4', word: 'Four', translation: 'Bốn', pronunciation: '/fɔːr/'),
          LessonContent(id: 'n5', word: 'Five', translation: 'Năm', pronunciation: '/faɪv/'),
          LessonContent(id: 'n6', word: 'Six', translation: 'Sáu', pronunciation: '/sɪks/'),
          LessonContent(id: 'n7', word: 'Seven', translation: 'Bảy', pronunciation: '/ˈsevən/'),
          LessonContent(id: 'n8', word: 'Eight', translation: 'Tám', pronunciation: '/eɪt/'),
          LessonContent(id: 'n9', word: 'Nine', translation: 'Chín', pronunciation: '/naɪn/'),
          LessonContent(id: 'n10', word: 'Ten', translation: 'Mười', pronunciation: '/ten/'),
        ],
      ),
      Lesson(
        id: 'l3',
        courseId: '1',
        title: 'Màu sắc',
        description: 'Học các màu sắc cơ bản',
        type: 'vocabulary',
        orderIndex: 3,
        durationMinutes: 15,
        contents: [
          LessonContent(id: 'cl1', word: 'Red', translation: 'Đỏ', pronunciation: '/red/'),
          LessonContent(id: 'cl2', word: 'Blue', translation: 'Xanh dương', pronunciation: '/bluː/'),
          LessonContent(id: 'cl3', word: 'Green', translation: 'Xanh lá', pronunciation: '/ɡriːn/'),
          LessonContent(id: 'cl4', word: 'Yellow', translation: 'Vàng', pronunciation: '/ˈjeloʊ/'),
          LessonContent(id: 'cl5', word: 'Black', translation: 'Đen', pronunciation: '/blæk/'),
          LessonContent(id: 'cl6', word: 'White', translation: 'Trắng', pronunciation: '/waɪt/'),
        ],
      ),
      Lesson(
        id: 'l4',
        courseId: '1',
        title: 'Gia đình',
        description: 'Từ vựng về các thành viên trong gia đình',
        type: 'vocabulary',
        orderIndex: 4,
        durationMinutes: 20,
        contents: [
          LessonContent(id: 'f1', word: 'Father', translation: 'Bố', pronunciation: '/ˈfɑːðər/', example: 'My father is a teacher.'),
          LessonContent(id: 'f2', word: 'Mother', translation: 'Mẹ', pronunciation: '/ˈmʌðər/', example: 'My mother cooks well.'),
          LessonContent(id: 'f3', word: 'Brother', translation: 'Anh/Em trai', pronunciation: '/ˈbrʌðər/'),
          LessonContent(id: 'f4', word: 'Sister', translation: 'Chị/Em gái', pronunciation: '/ˈsɪstər/'),
          LessonContent(id: 'f5', word: 'Grandfather', translation: 'Ông', pronunciation: '/ˈɡrænfɑːðər/'),
          LessonContent(id: 'f6', word: 'Grandmother', translation: 'Bà', pronunciation: '/ˈɡrænmʌðər/'),
        ],
      ),
      Lesson(
        id: 'l5',
        courseId: '1',
        title: 'Thì hiện tại đơn',
        description: 'Học cấu trúc và cách sử dụng thì hiện tại đơn',
        type: 'grammar',
        orderIndex: 5,
        durationMinutes: 25,
        contents: [
          LessonContent(
            id: 'g1',
            word: 'I work',
            translation: 'Tôi làm việc',
            example: 'I work every day.',
            exampleTranslation: 'Tôi làm việc mỗi ngày.',
          ),
          LessonContent(
            id: 'g2',
            word: 'He/She works',
            translation: 'Anh ấy/Cô ấy làm việc',
            example: 'She works at a hospital.',
            exampleTranslation: 'Cô ấy làm việc ở bệnh viện.',
          ),
          LessonContent(
            id: 'g3',
            word: 'Do you...?',
            translation: 'Bạn có...?',
            example: 'Do you like coffee?',
            exampleTranslation: 'Bạn có thích cà phê không?',
          ),
        ],
      ),
    ];
  }

  static List<QuizQuestion> getQuizQuestions() {
    return [
      ...getEnglishQuizQuestions(),
      ...getJapaneseQuizQuestions(),
      ...getKoreanQuizQuestions(),
    ];
  }

  static List<QuizQuestion> getQuizQuestionsByCourse(String? courseId) {
    if (courseId == null || courseId.isEmpty) {
      return getQuizQuestions();
    }
    if (courseId == '1' || courseId == '5') {
      return getEnglishQuizQuestions();
    }
    if (courseId == '2') {
      return getJapaneseQuizQuestions();
    }
    if (courseId == '3') {
      return getKoreanQuizQuestions();
    }
    return getQuizQuestions();
  }

  static List<QuizQuestion> getQuizQuestionsByLanguage(String? language) {
    if (language == null || language.trim().isEmpty) {
      return getQuizQuestions();
    }
    final normalized = language.trim().toLowerCase();
    if (normalized.contains('english') || normalized.contains('tiếng anh')) {
      return getEnglishQuizQuestions();
    }
    if (normalized.contains('japanese') || normalized.contains('tiếng nhật')) {
      return getJapaneseQuizQuestions();
    }
    if (normalized.contains('korean') || normalized.contains('tiếng hàn')) {
      return getKoreanQuizQuestions();
    }
    return getQuizQuestions();
  }

  static List<QuizQuestion> getQuizQuestionsByCourseOrLanguage({
    String? courseId,
    String? language,
  }) {
    if (language != null && language.trim().isNotEmpty) {
      return getQuizQuestionsByLanguage(language);
    }
    if (courseId == null || courseId.isEmpty) {
      return getQuizQuestions();
    }
    if (courseId == '1' || courseId == '5') {
      return getEnglishQuizQuestions();
    }
    if (courseId == '2') {
      return getJapaneseQuizQuestions();
    }
    if (courseId == '3') {
      return getKoreanQuizQuestions();
    }
    return [];
  }

  static List<QuizQuestion> getEnglishQuizQuestions() {
    return [
      QuizQuestion(
        id: 'en-q1',
        courseId: '1',
        language: 'English',
        question: '"Hello" nghĩa là gì?',
        options: ['Tạm biệt', 'Xin chào', 'Cảm ơn', 'Xin lỗi'],
        correctIndex: 1,
      ),
      QuizQuestion(
        id: 'en-q2',
        courseId: '1',
        language: 'English',
        question: '"Goodbye" nghĩa là gì?',
        options: ['Chào buổi sáng', 'Tạm biệt', 'Cảm ơn', 'Xin lỗi'],
        correctIndex: 1,
      ),
      QuizQuestion(
        id: 'en-q3',
        courseId: '1',
        language: 'English',
        question: '"Thank you" nghĩa là gì?',
        options: ['Xin lỗi', 'Cảm ơn', 'Chào hỏi', 'Tạm biệt'],
        correctIndex: 1,
      ),
      QuizQuestion(
        id: 'en-q4',
        courseId: '1',
        language: 'English',
        question: '"Please" nghĩa là gì?',
        options: ['Làm ơn', 'Xin lỗi', 'Cảm ơn', 'Tạm biệt'],
        correctIndex: 0,
      ),
      QuizQuestion(
        id: 'en-q5',
        courseId: '1',
        language: 'English',
        question: '"Red" là màu gì?',
        options: ['Xanh', 'Vàng', 'Đỏ', 'Trắng'],
        correctIndex: 2,
      ),
      QuizQuestion(
        id: 'en-q6',
        courseId: '1',
        language: 'English',
        question: '"Blue" là màu gì?',
        options: ['Đỏ', 'Xanh dương', 'Xanh lá', 'Vàng'],
        correctIndex: 1,
      ),
      QuizQuestion(
        id: 'en-q7',
        courseId: '1',
        language: 'English',
        question: 'Số "5" trong tiếng Anh là gì?',
        options: ['Four', 'Five', 'Six', 'Seven'],
        correctIndex: 1,
      ),
      QuizQuestion(
        id: 'en-q8',
        courseId: '1',
        language: 'English',
        question: 'Số "10" trong tiếng Anh là?',
        options: ['Nine', 'Ten', 'Eleven', 'Eight'],
        correctIndex: 1,
      ),
      QuizQuestion(
        id: 'en-q9',
        courseId: '1',
        language: 'English',
        question: '"Father" nghĩa là gì?',
        options: ['Mẹ', 'Bố', 'Anh trai', 'Chị gái'],
        correctIndex: 1,
      ),
      QuizQuestion(
        id: 'en-q10',
        courseId: '1',
        language: 'English',
        question: '"Mother" nghĩa là gì?',
        options: ['Bố', 'Mẹ', 'Anh trai', 'Chị gái'],
        correctIndex: 1,
      ),
      QuizQuestion(
        id: 'en-q11',
        courseId: '1',
        language: 'English',
        question: '"How are you?" nghĩa là gì?',
        options: [
          'Bạn tên gì?',
          'Bạn khỏe không?',
          'Bạn đi đâu?',
          'Bạn bao nhiêu tuổi?',
        ],
        correctIndex: 1,
      ),
      QuizQuestion(
        id: 'en-q12',
        courseId: '1',
        language: 'English',
        question: '"Good morning" dùng vào buổi sáng.',
        options: ['Đúng', 'Sai'],
        correctIndex: 0,
        type: 'true_false',
      ),
      QuizQuestion(
        id: 'en-q13',
        courseId: '1',
        language: 'English',
        question: '"Sorry" nghĩa là gì?',
        options: ['Xin lỗi', 'Cảm ơn', 'Xin chào', 'Tạm biệt'],
        correctIndex: 0,
      ),
      QuizQuestion(
        id: 'en-q14',
        courseId: '1',
        language: 'English',
        question: 'Điền vào chỗ trống: "She ___ to school every day."',
        options: ['go', 'goes', 'going', 'went'],
        correctIndex: 1,
        type: 'fill_blank',
      ),
      QuizQuestion(
        id: 'en-q15',
        courseId: '1',
        language: 'English',
        question: '"Do you like coffee?" nghĩa là gì?',
        options: [
          'Bạn có thích cà phê không?',
          'Bạn uống cà phê chứ?',
          'Bạn đang uống cà phê?',
          'Bạn muốn cà phê?',
        ],
        correctIndex: 0,
      ),
      QuizQuestion(
        id: 'en-q16',
        courseId: '1',
        language: 'English',
        question: '"Book" nghĩa là gì?',
        options: ['Bút', 'Sách', 'Vở', 'Bàn'],
        correctIndex: 1,
      ),
      QuizQuestion(
        id: 'en-q17',
        courseId: '1',
        language: 'English',
        question: '"Teacher" nghĩa là gì?',
        options: ['Học sinh', 'Giáo viên', 'Bác sĩ', 'Kỹ sư'],
        correctIndex: 1,
      ),
      QuizQuestion(
        id: 'en-q18',
        courseId: '1',
        language: 'English',
        question: '"See you later" nghĩa là?',
        options: ['Hẹn gặp lại', 'Chúc ngủ ngon', 'Xin lỗi', 'Cảm ơn'],
        correctIndex: 0,
      ),
      QuizQuestion(
        id: 'en-q19',
        courseId: '1',
        language: 'English',
        question: '"My name is ..." dùng để?',
        options: ['Giới thiệu tên', 'Xin lỗi', 'Chào tạm biệt', 'Hỏi đường'],
        correctIndex: 0,
      ),
      QuizQuestion(
        id: 'en-q20',
        courseId: '1',
        language: 'English',
        question: '"Good night" dùng khi nào?',
        options: ['Buổi sáng', 'Buổi trưa', 'Buổi tối', 'Trước khi ngủ'],
        correctIndex: 3,
      ),
    ];
  }

  static List<QuizQuestion> getJapaneseQuizQuestions() {
    return [
      QuizQuestion(
        id: 'jp-q1',
        courseId: '2',
        language: 'Japanese',
        question: '"Xin chào" trong tiếng Nhật là gì?',
        options: ['Ohayo', 'Konnichiwa', 'Sayounara', 'Arigatou'],
        correctIndex: 1,
      ),
      QuizQuestion(
        id: 'jp-q2',
        courseId: '2',
        language: 'Japanese',
        question: '"Chào buổi sáng" là?',
        options: ['Ohayo', 'Konbanwa', 'Konnichiwa', 'Arigatou'],
        correctIndex: 0,
      ),
      QuizQuestion(
        id: 'jp-q3',
        courseId: '2',
        language: 'Japanese',
        question: '"Chào buổi tối" là?',
        options: ['Ohayo', 'Konbanwa', 'Sayounara', 'Gomen'],
        correctIndex: 1,
      ),
      QuizQuestion(
        id: 'jp-q4',
        courseId: '2',
        language: 'Japanese',
        question: '"Cảm ơn" là?',
        options: ['Sumimasen', 'Arigatou', 'Ohayo', 'Konnichiwa'],
        correctIndex: 1,
      ),
      QuizQuestion(
        id: 'jp-q5',
        courseId: '2',
        language: 'Japanese',
        question: '"Xin lỗi/ Làm phiền" là?',
        options: ['Sumimasen', 'Arigatou', 'Sayounara', 'Ohayo'],
        correctIndex: 0,
      ),
      QuizQuestion(
        id: 'jp-q6',
        courseId: '2',
        language: 'Japanese',
        question: '"Tạm biệt" là?',
        options: ['Sayounara', 'Konnichiwa', 'Arigatou', 'Konbanwa'],
        correctIndex: 0,
      ),
      QuizQuestion(
        id: 'jp-q7',
        courseId: '2',
        language: 'Japanese',
        question: 'Số 1 trong tiếng Nhật là?',
        options: ['Ni', 'Ichi', 'San', 'Shi'],
        correctIndex: 1,
      ),
      QuizQuestion(
        id: 'jp-q8',
        courseId: '2',
        language: 'Japanese',
        question: 'Số 2 trong tiếng Nhật là?',
        options: ['Ni', 'Ichi', 'San', 'Go'],
        correctIndex: 0,
      ),
      QuizQuestion(
        id: 'jp-q9',
        courseId: '2',
        language: 'Japanese',
        question: 'Số 3 trong tiếng Nhật là?',
        options: ['San', 'Shi', 'Go', 'Roku'],
        correctIndex: 0,
      ),
      QuizQuestion(
        id: 'jp-q10',
        courseId: '2',
        language: 'Japanese',
        question: 'Số 4 trong tiếng Nhật là?',
        options: ['Yon', 'Ichi', 'Roku', 'Hachi'],
        correctIndex: 0,
      ),
      QuizQuestion(
        id: 'jp-q11',
        courseId: '2',
        language: 'Japanese',
        question: 'Số 5 trong tiếng Nhật là?',
        options: ['Go', 'Ni', 'San', 'Ju'],
        correctIndex: 0,
      ),
      QuizQuestion(
        id: 'jp-q12',
        courseId: '2',
        language: 'Japanese',
        question: '"Hai" nghĩa là?',
        options: ['Không', 'Có/Vâng', 'Xin lỗi', 'Cảm ơn'],
        correctIndex: 1,
      ),
      QuizQuestion(
        id: 'jp-q13',
        courseId: '2',
        language: 'Japanese',
        question: '"Iie" nghĩa là?',
        options: ['Có', 'Không', 'Xin lỗi', 'Tạm biệt'],
        correctIndex: 1,
      ),
      QuizQuestion(
        id: 'jp-q14',
        courseId: '2',
        language: 'Japanese',
        question: '"Namae" nghĩa là?',
        options: ['Tên', 'Tuổi', 'Nhà', 'Trường'],
        correctIndex: 0,
      ),
      QuizQuestion(
        id: 'jp-q15',
        courseId: '2',
        language: 'Japanese',
        question: '"Gakusei" nghĩa là?',
        options: ['Giáo viên', 'Học sinh', 'Bác sĩ', 'Bạn bè'],
        correctIndex: 1,
      ),
      QuizQuestion(
        id: 'jp-q16',
        courseId: '2',
        language: 'Japanese',
        question: '"Sensei" nghĩa là?',
        options: ['Giáo viên', 'Học sinh', 'Bố', 'Mẹ'],
        correctIndex: 0,
      ),
      QuizQuestion(
        id: 'jp-q17',
        courseId: '2',
        language: 'Japanese',
        question: 'Chữ "あ" đọc là?',
        options: ['a', 'ka', 'sa', 'ta'],
        correctIndex: 0,
      ),
      QuizQuestion(
        id: 'jp-q18',
        courseId: '2',
        language: 'Japanese',
        question: 'Chữ "さ" đọc là?',
        options: ['sa', 'shi', 'su', 'se'],
        correctIndex: 0,
      ),
      QuizQuestion(
        id: 'jp-q19',
        courseId: '2',
        language: 'Japanese',
        question: '"Ohayo" dùng vào buổi sáng.',
        options: ['Đúng', 'Sai'],
        correctIndex: 0,
        type: 'true_false',
      ),
      QuizQuestion(
        id: 'jp-q20',
        courseId: '2',
        language: 'Japanese',
        question: '"Kudasai" nghĩa là?',
        options: ['Làm ơn/ Xin vui lòng', 'Cảm ơn', 'Xin lỗi', 'Tạm biệt'],
        correctIndex: 0,
      ),
    ];
  }

  static List<QuizQuestion> getKoreanQuizQuestions() {
    return [
      QuizQuestion(
        id: 'kr-q1',
        courseId: '3',
        language: 'Korean',
        question: '"Xin chào" trong tiếng Hàn là gì?',
        options: ['Annyeonghaseyo', 'Gamsahamnida', 'Mianhamnida', 'Juseyo'],
        correctIndex: 0,
      ),
      QuizQuestion(
        id: 'kr-q2',
        courseId: '3',
        language: 'Korean',
        question: '"Cảm ơn" trong tiếng Hàn là gì?',
        options: ['Gamsahamnida', 'Annyeong', 'Saranghae', 'Juseyo'],
        correctIndex: 0,
      ),
      QuizQuestion(
        id: 'kr-q3',
        courseId: '3',
        language: 'Korean',
        question: '"Xin lỗi" lịch sự là?',
        options: ['Mianhamnida', 'Annyeong', 'Gaja', 'Juseyo'],
        correctIndex: 0,
      ),
      QuizQuestion(
        id: 'kr-q4',
        courseId: '3',
        language: 'Korean',
        question: 'Điền vào chỗ trống: "___" có nghĩa là tạm biệt.',
        options: ['Jalga', 'Annyeong', 'Gamsahamnida', 'Mianhae'],
        correctIndex: 0,
        type: 'fill_blank',
      ),
      QuizQuestion(
        id: 'kr-q5',
        courseId: '3',
        language: 'Korean',
        question: '"네" nghĩa là?',
        options: ['Có/Vâng', 'Không', 'Xin lỗi', 'Cảm ơn'],
        correctIndex: 0,
      ),
      QuizQuestion(
        id: 'kr-q6',
        courseId: '3',
        language: 'Korean',
        question: '"아니요" nghĩa là?',
        options: ['Có', 'Không', 'Xin lỗi', 'Cảm ơn'],
        correctIndex: 1,
      ),
      QuizQuestion(
        id: 'kr-q7',
        courseId: '3',
        language: 'Korean',
        question: 'Số 1 trong tiếng Hàn là?',
        options: ['Hana', 'Dul', 'Set', 'Net'],
        correctIndex: 0,
      ),
      QuizQuestion(
        id: 'kr-q8',
        courseId: '3',
        language: 'Korean',
        question: 'Số 2 trong tiếng Hàn là?',
        options: ['Hana', 'Dul', 'Set', 'Net'],
        correctIndex: 1,
      ),
      QuizQuestion(
        id: 'kr-q9',
        courseId: '3',
        language: 'Korean',
        question: 'Số 3 trong tiếng Hàn là?',
        options: ['Hana', 'Dul', 'Set', 'Net'],
        correctIndex: 2,
      ),
      QuizQuestion(
        id: 'kr-q10',
        courseId: '3',
        language: 'Korean',
        question: 'Số 4 trong tiếng Hàn là?',
        options: ['Net', 'Dul', 'Hana', 'Set'],
        correctIndex: 0,
      ),
      QuizQuestion(
        id: 'kr-q11',
        courseId: '3',
        language: 'Korean',
        question: '"Hangul" là bảng chữ cái.',
        options: ['Đúng', 'Sai'],
        correctIndex: 0,
        type: 'true_false',
      ),
      QuizQuestion(
        id: 'kr-q12',
        courseId: '3',
        language: 'Korean',
        question: '"Saranghae" nghĩa là?',
        options: ['Tôi yêu bạn', 'Xin lỗi', 'Cảm ơn', 'Tạm biệt'],
        correctIndex: 0,
      ),
      QuizQuestion(
        id: 'kr-q13',
        courseId: '3',
        language: 'Korean',
        question: '"Juseyo" nghĩa là?',
        options: ['Xin vui lòng', 'Xin lỗi', 'Cảm ơn', 'Xin chào'],
        correctIndex: 0,
      ),
      QuizQuestion(
        id: 'kr-q14',
        courseId: '3',
        language: 'Korean',
        question: '"Eopseoyo" nghĩa là?',
        options: ['Không có', 'Có', 'Xin lỗi', 'Cảm ơn'],
        correctIndex: 0,
      ),
      QuizQuestion(
        id: 'kr-q15',
        courseId: '3',
        language: 'Korean',
        question: '"Masisseoyo" nghĩa là?',
        options: ['Ngon', 'Lạnh', 'Nóng', 'Đắt'],
        correctIndex: 0,
      ),
      QuizQuestion(
        id: 'kr-q16',
        courseId: '3',
        language: 'Korean',
        question: '"Joayo" nghĩa là?',
        options: ['Tốt/Thích', 'Xấu', 'Buồn', 'Nóng'],
        correctIndex: 0,
      ),
      QuizQuestion(
        id: 'kr-q17',
        courseId: '3',
        language: 'Korean',
        question: '"Gaja" nghĩa là?',
        options: ['Đi thôi', 'Dừng lại', 'Ngồi xuống', 'Đợi'],
        correctIndex: 0,
      ),
      QuizQuestion(
        id: 'kr-q18',
        courseId: '3',
        language: 'Korean',
        question: '"Bogo shipda" nghĩa là?',
        options: ['Tôi nhớ bạn', 'Tôi đói', 'Tôi buồn', 'Tôi mệt'],
        correctIndex: 0,
      ),
      QuizQuestion(
        id: 'kr-q19',
        courseId: '3',
        language: 'Korean',
        question: '"Seonsaengnim" nghĩa là?',
        options: ['Giáo viên', 'Học sinh', 'Bác sĩ', 'Bạn bè'],
        correctIndex: 0,
      ),
      QuizQuestion(
        id: 'kr-q20',
        courseId: '3',
        language: 'Korean',
        question: '"Haksaeng" nghĩa là?',
        options: ['Học sinh', 'Giáo viên', 'Bác sĩ', 'Nhân viên'],
        correctIndex: 0,
      ),
    ];
  }

  static List<Exercise> getExercises() {
    return [
      Exercise(
        id: 'e1',
        lessonId: 'l1',
        type: 'multiple_choice',
        question: 'Chọn cách chào phù hợp khi gặp ai đó:',
        options: ['Goodbye', 'Hello', 'Sorry', 'Thank you'],
        correctAnswer: 'Hello',
        points: 10,
      ),
      Exercise(
        id: 'e2',
        lessonId: 'l1',
        type: 'fill_blank',
        question: 'Điền từ thích hợp: "___, how are you?"',
        options: ['Hello', 'Goodbye', 'Sorry'],
        correctAnswer: 'Hello',
        points: 10,
      ),
      Exercise(
        id: 'e3',
        lessonId: 'l2',
        type: 'multiple_choice',
        question: 'Số nào sau đây là "Seven"?',
        options: ['5', '6', '7', '8'],
        correctAnswer: '7',
        points: 10,
      ),
      Exercise(
        id: 'e4',
        lessonId: 'l3',
        type: 'flashcard',
        question: 'Green',
        options: [],
        correctAnswer: 'Xanh lá',
        points: 5,
      ),
    ];
  }
}
