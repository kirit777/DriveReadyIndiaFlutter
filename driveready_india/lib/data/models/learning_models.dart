enum SignCategory {
  mandatory,
  cautionary,
  informatory;

  static SignCategory fromKey(String key) {
    return switch (key.toLowerCase()) {
      'mandatory' => SignCategory.mandatory,
      'cautionary' => SignCategory.cautionary,
      _ => SignCategory.informatory,
    };
  }
}

class TrafficSignItem {
  const TrafficSignItem({
    required this.id,
    required this.code,
    required this.category,
    required this.name,
    required this.meaning,
    required this.explanation,
    required this.assetPath,
    required this.isBookmarked,
  });

  final String id;
  final String code;
  final SignCategory category;
  final String name;
  final String meaning;
  final String explanation;
  final String assetPath;
  final bool isBookmarked;

  TrafficSignItem copyWith({bool? isBookmarked}) {
    return TrafficSignItem(
      id: id,
      code: code,
      category: category,
      name: name,
      meaning: meaning,
      explanation: explanation,
      assetPath: assetPath,
      isBookmarked: isBookmarked ?? this.isBookmarked,
    );
  }
}

class LearningTopicItem {
  const LearningTopicItem({
    required this.id,
    required this.category,
    required this.title,
    required this.summary,
    required this.explanation,
    required this.examples,
    required this.importantNote,
    required this.sortOrder,
    required this.isCompleted,
    required this.progressPercent,
    this.relatedSignIds = const <String>[],
  });

  final String id;
  final String category;
  final String title;
  final String summary;
  final String explanation;
  final List<String> examples;
  final String importantNote;
  final int sortOrder;
  final bool isCompleted;
  final double progressPercent;
  final List<String> relatedSignIds;
}

class StudyQuestionItem {
  const StudyQuestionItem({
    required this.id,
    required this.topicId,
    required this.questionText,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    required this.difficulty,
    this.signId,
    this.provenance = 'bundled_curated',
  });

  final String id;
  final String topicId;
  final String questionText;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final String difficulty;
  final String? signId;
  final String provenance;
}
