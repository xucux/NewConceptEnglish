/// 课文页三个 Tab。
enum LessonTab { sentences, words, practice }

/// 路由 query `?tab=words|practice` 解析。
LessonTab lessonTabFromQuery(String? raw) {
  switch (raw) {
    case 'words':
      return LessonTab.words;
    case 'practice':
      return LessonTab.practice;
    default:
      return LessonTab.sentences;
  }
}
