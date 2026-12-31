import 'package:flutter_test/flutter_test.dart';

import 'package:jcf_mobile/features/lessons/course_models.dart';
import 'package:jcf_mobile/features/practice/journey_models.dart';
import 'package:jcf_mobile/features/practice/practice_api.dart';
import 'package:jcf_mobile/features/practice/practice_repository.dart';
import 'package:jcf_mobile/features/practice/practice_tracking.dart';

const _id = '019b6a2e-0000-7000-8000-000000000001';
const _course = '019b6a2e-0000-7000-8000-0000000000c1';

Map<String, dynamic> _practice({
  bool locked = false,
  String audience = 'PROGRAM_MEMBERS',
}) => {
  'id': _id,
  'slug': 'deep-stillness',
  'title': 'Deep Stillness',
  'summary': '',
  'instructions': ' Sit and rest. ',
  'category': 'BREATH',
  'minutes': 30,
  'length': 'long',
  'audience': audience,
  'program': audience == 'PROGRAM_MEMBERS' ? 'INNER_SPACE' : null,
  'min_level': null,
  'is_free': audience == 'PUBLIC',
  'image': 'https://cdn.example/p.jpg',
  'guide': 'Dr. Baffour Jan',
  'languages': ['en', 'tw'],
  'steps': [
    {'title': 'Settle', 'detail': '', 'start_seconds': 0},
  ],
  'level': {
    'number': 2,
    'title': 'Going Deeper',
    'course': 'going-deeper',
    'level_id': _course,
  },
  'locked': locked,
  'audio_url': locked ? null : 'https://r2.example/a.mp3',
  'media': null,
};

Map<String, dynamic> _row(String slug, {bool locked = false}) => {
  'id': '019b-$slug',
  'slug': slug,
  'title': slug,
  'summary': '',
  'position': 1,
  'is_preview': false,
  'locked': locked,
  'thumbnail': null,
  'duration_sec': 600,
  'kind': 'VIDEO',
  'position_sec': 0,
  'completed': false,
};

void main() {
  test('a JIVA practice reads as the library card', () {
    final p = practiceFromJiva(_practice());
    expect(p.id, _id);
    expect(p.kind, PracticeCategory.breath);
    expect(p.description, 'Sit and rest.');
    expect(p.access, PracticeAccess.student);
    expect(p.languages, ['english', 'twi']);
    expect(p.level!.number, 2);
    expect(p.level!.seriesSlug, 'going-deeper');
    expect(p.hasAudio, isTrue);
    expect(p.followsSteps, isTrue);
  });

  test('a locked practice has no audio; audiences map to badges', () {
    expect(practiceFromJiva(_practice(locked: true)).hasAudio, isFalse);
    expect(
      practiceFromJiva(_practice(audience: 'PUBLIC')).access,
      PracticeAccess.free,
    );
    expect(
      practiceFromJiva(_practice(audience: 'SIGNED_IN')).access,
      PracticeAccess.signedIn,
    );
  });

  test('upper-case kinds, moods and UUIDs read in tracking', () {
    final log = PracticeLogEntry.fromJson({
      'id': 'log-1',
      'kind': 'GUIDED',
      'practice_id': _id,
      'practice_title': 'Deep Stillness',
      'practice_category': 'BREATH',
      'date': '2026-12-28',
      'started_at': '2026-12-28T06:10:00Z',
      'created_at': '2026-12-28T06:40:00Z',
      'minutes': 30,
      'mood': 'CALM',
      'note': '',
    });
    expect(log.id, 'log-1');
    expect(log.kind, PracticeLogKind.guided);
    expect(log.mood, PracticeMood.calm);
    expect(log.practiceId, _id);
    expect(log.practiceCategory, 'breath');
  });

  test('a level reads its course lessons and where to pick up', () {
    final d = levelDetailFromJiva({
      'id': _course,
      'number': 2,
      'title': 'Going Deeper',
      'summary': '',
      'icon': '',
      'state': 'current',
      'percent': 50,
      'lessons_done': 1,
      'lessons_total': 2,
      'started_at': null,
      'completed_at': null,
      'description': 'More.',
      'course': 'going-deeper',
      'course_title': 'Going Deeper',
      'level_count': 3,
      'requirements': [
        {'kind': 'lessons', 'done': 1, 'required': 2, 'met': false},
      ],
      'lessons': [
        {..._row('one'), 'completed': true},
        _row('two'),
      ],
      'practices': [_practice()],
      'unlock': null,
      'next_lesson': _row('two'),
      'primary_action': 'continue',
    });
    expect(d.level.id, _course);
    expect(d.level.state, JourneyLevelState.current);
    expect(d.seriesSlug, 'going-deeper');
    expect(d.lessons.map((l) => l.slug), ['one', 'two']);
    expect(d.nextLesson!.slug, 'two');
    expect(d.lessons.last.isNext, isTrue);
    expect(d.primaryAction, CoursePrimaryAction.resume);
    expect(d.practices.single.id, _id);
  });

  test('a locked level says what is left in the level before', () {
    final d = levelDetailFromJiva({
      'id': _course,
      'number': 3,
      'state': 'locked',
      'lessons': [_row('x', locked: true)],
      'unlock': {
        'after_level': 2,
        'after_title': 'Going Deeper',
        'after_level_id': '019b-two',
        'prerequisite_title': '',
        'prerequisite_slug': null,
        'lessons_left': 1,
        'practice_days_left': 0,
        'min_level': 'ADVANCED',
      },
      'primary_action': null,
    });
    expect(d.unlock!.afterLevelId, '019b-two');
    expect(d.unlock!.lessonsLeft, 1);
    expect(d.primaryAction, isNull);
    expect(d.nextLesson, isNull);
  });

  test('the journey, completed levels and progress', () {
    final j = journeyFromJiva({
      'has_journey': true,
      'reason': '',
      'program_title': 'Inner Space',
      'level_number': 1,
      'level_count': 1,
      'current_level_id': _course,
      'percent': 40,
      'levels': [
        {'id': _course, 'number': 1, 'title': 'Foundations', 'state': 'open'},
      ],
    });
    expect(j.currentLevelId, _course);
    expect(j.levels.single.state, JourneyLevelState.open);

    final done = completedLevelsFromJiva({
      'has_journey': true,
      'results': [
        {
          'id': _course,
          'number': 1,
          'title': 'Foundations',
          'days_taken': 12,
          'practice_days': 9,
          'lessons_done': 4,
        },
      ],
      'next': null,
    });
    expect(done.results.single.daysTaken, 12);
    expect(done.results.single.certificateCode, isNull);

    final p = studentProgressFromJiva({
      'enrolment': {
        'program_title': 'Inner Space',
        'status': 'ended',
        'enrolled_at': '2026-01-01T00:00:00Z',
      },
      'has_journey': false,
      'practice_days': 3,
    });
    expect(p.enrolment!.status, 'expired');
    expect(p.practiceDays, 3);
    expect(p.mentor, isNull);
  });

  test('level ids are UUIDs', () {
    expect(isLevelId(_course), isTrue);
    expect(isLevelId('9'), isFalse);
  });
}
