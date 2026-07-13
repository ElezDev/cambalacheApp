import 'package:go_router/go_router.dart';

import '../providers/auth_provider.dart';
import '../screens/auth/auth_screen.dart';
import '../screens/chat/chat_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/item_detail/item_detail_screen.dart';
import '../screens/item_detail/propose_exchange_screen.dart';
import '../screens/notifications/notifications_screen.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/profile/edit_profile_screen.dart';
import '../screens/profile/follow_list_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/profile/user_profile_screen.dart';
import '../screens/proposals/proposals_screen.dart';
import '../screens/publish/publish_screen.dart';
import '../screens/splash/splash_screen.dart';

class AppRouter {
  static GoRouter create(AuthProvider authProvider) {
    return GoRouter(
      initialLocation: '/',
      refreshListenable: authProvider,
      redirect: (context, state) {
        final initialized = authProvider.initialized;
        final isAuth = authProvider.isAuthenticated;
        final path = state.matchedLocation;

        final publicRoutes = ['/', '/onboarding', '/auth'];
        final isPublic = publicRoutes.contains(path);

        if (!initialized) return null;
        if (!isAuth && !isPublic) return '/auth';
        if (isAuth && (path == '/auth' || path == '/onboarding')) {
          return '/home';
        }
        return null;
      },
      routes: [
        GoRoute(
          path: '/',
          builder: (_, __) => const SplashScreen(),
        ),
        GoRoute(
          path: '/onboarding',
          builder: (_, __) => const OnboardingScreen(),
        ),
        GoRoute(
          path: '/auth',
          builder: (_, __) => const AuthScreen(),
        ),
        GoRoute(
          path: '/home',
          builder: (_, __) => const HomeScreen(),
        ),
        GoRoute(
          path: '/proposals',
          builder: (_, __) => const ProposalsScreen(),
        ),
        GoRoute(
          path: '/publish',
          builder: (_, __) => const PublishScreen(),
        ),
        GoRoute(
          path: '/chats',
          builder: (_, __) => const ChatsListScreen(),
        ),
        GoRoute(
          path: '/chats/:id',
          builder: (_, state) => ChatDetailScreen(
            conversationId: int.parse(state.pathParameters['id']!),
          ),
        ),
        GoRoute(
          path: '/profile',
          builder: (_, __) => const ProfileScreen(),
        ),
        GoRoute(
          path: '/profile/edit',
          builder: (_, __) => const EditProfileScreen(),
        ),
        GoRoute(
          path: '/users/:id',
          builder: (_, state) => UserProfileScreen(
            userId: int.parse(state.pathParameters['id']!),
          ),
        ),
        GoRoute(
          path: '/users/:id/followers',
          builder: (_, state) => FollowListScreen(
            userId: int.parse(state.pathParameters['id']!),
            type: FollowListType.followers,
          ),
        ),
        GoRoute(
          path: '/users/:id/following',
          builder: (_, state) => FollowListScreen(
            userId: int.parse(state.pathParameters['id']!),
            type: FollowListType.following,
          ),
        ),
        GoRoute(
          path: '/notifications',
          builder: (_, __) => const NotificationsScreen(),
        ),
        GoRoute(
          path: '/items/:id',
          builder: (_, state) => ItemDetailScreen(
            itemId: int.parse(state.pathParameters['id']!),
          ),
        ),
        GoRoute(
          path: '/items/:id/propose',
          builder: (_, state) => ProposeExchangeScreen(
            itemId: int.parse(state.pathParameters['id']!),
          ),
        ),
      ],
    );
  }
}
