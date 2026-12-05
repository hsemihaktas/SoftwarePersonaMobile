class Show {
  final int id;
  final String name;
  final List<String> genres;
  final String language;
  final String status;
  final int runtime;
  final String premiered;
  final double rating;
  final String posterMedium;
  final String posterOriginal;
  final String summary;

  const Show({
    required this.id,
    required this.name,
    required this.genres,
    required this.language,
    required this.status,
    required this.runtime,
    required this.premiered,
    required this.rating,
    required this.posterMedium,
    required this.posterOriginal,
    required this.summary,
  });

  String get year => premiered.length >= 4 ? premiered.substring(0, 4) : '—';

  String get primaryGenre => genres.isNotEmpty ? genres.first : 'Genel';

  factory Show.fromJson(Map<String, dynamic> json) {
    final imageMap = json['image'] as Map<String, dynamic>?;
    final ratingMap = json['rating'] as Map<String, dynamic>?;
    final rawGenres = json['genres'] as List<dynamic>? ?? const [];
    final rawSummary = (json['summary'] as String?) ?? '';
    final cleanSummary = rawSummary
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .trim();

    return Show(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?) ?? 'Bilinmeyen Yapım',
      genres: rawGenres.map((e) => e.toString()).toList(),
      language: (json['language'] as String?) ?? '—',
      status: (json['status'] as String?) ?? '—',
      runtime: (json['runtime'] as num?)?.toInt() ??
          (json['averageRuntime'] as num?)?.toInt() ??
          0,
      premiered: (json['premiered'] as String?) ?? '',
      rating: (ratingMap?['average'] as num?)?.toDouble() ?? 0.0,
      posterMedium: (imageMap?['medium'] as String?) ?? '',
      posterOriginal:
          (imageMap?['original'] as String?) ?? (imageMap?['medium'] as String?) ?? '',
      summary: cleanSummary.isNotEmpty
          ? cleanSummary
          : 'Bu yapım için açıklama bulunmuyor.',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'genres': genres,
      'language': language,
      'status': status,
      'runtime': runtime,
      'premiered': premiered,
      'rating': {'average': rating},
      'image': {
        'medium': posterMedium,
        'original': posterOriginal,
      },
      'summary': summary,
    };
  }
}
