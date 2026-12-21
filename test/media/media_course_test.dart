import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/media/media_course.dart';
import 'package:plezy/media/media_item.dart';
import 'package:plezy/media/media_kind.dart';
import 'package:plezy/media/media_role.dart';
import 'package:plezy/media/media_trailer.dart';

void main() {
  group('courseKey', () {
    test('reads the course from a Jellyfin series ProviderIds', () {
      const series = JellyfinMediaItem(
        id: 'abc',
        kind: MediaKind.show,
        raw: {
          'ProviderIds': {'Tvdb': '1', 'PmbMasterClass': 'pc-mc60'},
        },
      );
      const plain = JellyfinMediaItem(
        id: 'def',
        kind: MediaKind.show,
        raw: {
          'ProviderIds': {'Tvdb': '1'},
        },
      );
      expect(series.courseKey, 'pc-mc60');
      expect(series.isCourse, isTrue);
      expect(plain.courseKey, isNull);
      expect(plain.isCourse, isFalse);
    });
  });

  group('courseInstructors', () {
    test('takes the people PMB names as Instructor', () {
      const course = JellyfinMediaItem(
        id: '1',
        kind: MediaKind.show,
        roles: [
          MediaRole(tag: 'Alex Honnold', role: 'Instructor'),
          MediaRole(tag: 'Tommy Caldwell', role: 'instructor'),
          MediaRole(tag: 'Someone Else', role: 'Narrator'),
        ],
      );
      expect(course.courseInstructors, ['Alex Honnold', 'Tommy Caldwell']);
    });
  });

  group('splitCourseTitle', () {
    test('splits "<instructor> Teaches <subject>"', () {
      final split = splitCourseTitle('Aaron Franklin Teaches Texas Style BBQ');
      expect(split.instructor, 'Aaron Franklin');
      expect(split.subject, 'Texas Style BBQ');
    });

    test('splits "<instructors> Teach <subject>"', () {
      final split = splitCourseTitle('Alex Honnold & Tommy Caldwell Teach Rock Climbing');
      expect(split.instructor, 'Alex Honnold & Tommy Caldwell');
      expect(split.subject, 'Rock Climbing');
    });

    test('splits "<subject> with <instructor>"', () {
      final split = splitCourseTitle('Bake Like a Pro With Joanne Chang');
      expect(split.instructor, 'Joanne Chang');
      expect(split.subject, 'Bake Like a Pro');
    });

    test('drops a dash before "With"', () {
      final split = splitCourseTitle('AI Strategy at Work - With Amy Webb Featuring Nichol Bradford');
      expect(split.instructor, 'Amy Webb Featuring Nichol Bradford');
      expect(split.subject, 'AI Strategy at Work');
    });

    test('keeps the whole title when it names nobody', () {
      final split = splitCourseTitle('Mastering Negotiation');
      expect(split.instructor, isEmpty);
      expect(split.subject, 'Mastering Negotiation');
    });

    test('prefers the instructors PMB supplies', () {
      final split = splitCourseTitle('The Dealmaker\'s Mindset with Super Agent Rich Paul', instructors: ['Rich Paul']);
      expect(split.instructor, 'Rich Paul');
      expect(split.subject, 'The Dealmaker\'s Mindset');
    });

    test('removes a supplied instructor from a "Teaches" title', () {
      final split = splitCourseTitle('Aaron Franklin Teaches Texas Style BBQ', instructors: ['Aaron Franklin']);
      expect(split.instructor, 'Aaron Franklin');
      expect(split.subject, 'Texas Style BBQ');
    });
  });

  group('courseSummary', () {
    test('drops PMB\'s leading Folder line', () {
      const raw =
          'Folder: Aaron Franklin Teaches Texas Style BBQ [pmb-mc60]\n\nMeet your new instructor: Aaron Franklin.';
      expect(courseSummary(raw), 'Meet your new instructor: Aaron Franklin.');
    });

    test('leaves other summaries alone', () {
      expect(courseSummary('Folders and files explained.'), 'Folders and files explained.');
      expect(courseSummary(null), isNull);
    });
  });

  group('pickTrailer', () {
    const course = JellyfinMediaItem(id: 's', kind: MediaKind.show);

    test('picks the extra marked as a trailer', () {
      const extras = [
        JellyfinMediaItem(id: 'a', kind: MediaKind.clip, raw: {'ExtraType': 'BehindTheScenes'}),
        JellyfinMediaItem(id: 'b', kind: MediaKind.clip, raw: {'ExtraType': 'Trailer'}),
      ];
      expect(pickTrailer(course, extras)?.id, 'b');
    });

    test('reads the Jellyfin trailer type', () {
      const extras = [
        JellyfinMediaItem(id: 'j', kind: MediaKind.clip, raw: {'Type': 'Trailer', 'ExtraType': 'Trailer'}),
      ];
      expect(pickTrailer(course, extras)?.id, 'j');
    });

    test('is null without a trailer', () {
      expect(pickTrailer(course, const []), isNull);
      expect(
        pickTrailer(course, const [
          JellyfinMediaItem(id: 'a', kind: MediaKind.clip, raw: {'ExtraType': 'Interview'}),
        ]),
        isNull,
      );
    });
  });
}
