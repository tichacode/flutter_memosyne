import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:memosyne/features/notes/presentation/editor/note_editor_page.dart';
import 'package:memosyne/features/notes/presentation/notes_page.dart';
import 'package:memosyne/features/notes/presentation/note_search_page.dart';
import 'package:memosyne/features/tasks/presentation/calendar_page.dart';
import 'package:memosyne/features/tasks/presentation/task_edit_page.dart';
import 'package:memosyne/features/tasks/presentation/task_read_page.dart';
import 'package:memosyne/features/tasks/presentation/month_page.dart';
import 'package:memosyne/features/tasks/presentation/task_search_page.dart';
import 'package:memosyne/features/settings/settings_page.dart';
import 'package:memosyne/features/settings/reminders_check_page.dart';
import 'package:memosyne/features/onboarding/onboarding_screen.dart';
import 'package:memosyne/shared/widgets/blank_page.dart';
import 'package:memosyne/shared/widgets/main_shell.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();

/// Tabs (shell): 0 = Bot, 1 = Calendar (home), 2 = Notes.
/// Full-screen pages (no bottom bar): note editor, search.
final GoRouter appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/calendar',
  redirect: (BuildContext context, GoRouterState state) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final bool onboardingCompleted = prefs.getBool("onboarding_completed") ?? false;
      if (!onboardingCompleted) {
        return '/onboarding';
      }
      return null;
  },
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          MainShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/bot', 
              builder: (context, state) => const BlankPage()
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/calendar',
              builder: (context, state) => const CalendarPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/notes',
              builder: (context, state) => const NotesPage(),
            ),
          ],
        ),
      ],
    ),

    // ------------------------ note

    // '/note/new' (optional ?folder=3) creates a note; '/note/12' edits note 12.
    GoRoute(
      path: '/note/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) {
        final id = int.tryParse(state.pathParameters['id'] ?? '');
        final folder = int.tryParse(state.uri.queryParameters['folder'] ?? '');
        return NoteEditorPage(noteId: id, initialFolderId: folder);
      },
    ),
    // Blank for now (Phase 3: search and filter).
    GoRoute(
      path: '/search/notes',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const NoteSearchPage(),
    ),

    // ------------------------ task

    GoRoute(
      path: '/task/new',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => TaskEditPage(
        initialDate: DateTime.tryParse(state.uri.queryParameters['date'] ?? ''),
      ),
    ),
    GoRoute(
      path: '/task/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => TaskReadPage(
        taskId: int.parse(state.pathParameters['id']!),
        occurrenceDate: DateTime.tryParse(
          state.uri.queryParameters['date'] ?? '',
        ),
      ),
    ),
    GoRoute(
      path: '/task/:id/edit',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => TaskEditPage(
        taskId: int.tryParse(state.pathParameters['id'] ?? ''),
        occurrenceDate: DateTime.tryParse(state.uri.queryParameters['date'] ?? ''),
      ),
    ),
    GoRoute(
      path: '/month',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const MonthPage()
    ),
    GoRoute(
      path: '/search/tasks',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const TaskSearchPage(),
    ),
    
    // ------------------------ setting

    GoRoute(
      path: '/settings',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const SettingsPage(),
    ),
    GoRoute(
      path: '/settings/reminders',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const RemindersCheckPage(),
    ),

    GoRoute(
      path: '/onboarding',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const OnboardingScreen(),
    ),
  ],
);
