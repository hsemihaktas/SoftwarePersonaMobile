import 'package:cineshelf/models/show_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Show.fromJson parses TVMaze payload and strips HTML tags', () {
    final json = {
      'id': 1,
      'name': 'Under the Dome',
      'genres': ['Drama', 'Science-Fiction'],
      'language': 'English',
      'status': 'Ended',
      'runtime': 60,
      'premiered': '2013-06-24',
      'rating': {'average': 6.6},
      'image': {
        'medium': 'https://static.tvmaze.com/medium.jpg',
        'original': 'https://static.tvmaze.com/original.jpg',
      },
      'summary': '<p><b>Under the Dome</b> is a story.</p>',
    };

    final show = Show.fromJson(json);

    expect(show.id, 1);
    expect(show.name, 'Under the Dome');
    expect(show.year, '2013');
    expect(show.rating, 6.6);
    expect(show.summary, 'Under the Dome is a story.');
    expect(show.toJson()['name'], 'Under the Dome');
  });
}
