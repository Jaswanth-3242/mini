import 'package:flutter/material.dart';
import 'package:userapp/screens/create_post_screen.dart';
import 'package:userapp/screens/edit_post_screen.dart';
import 'package:userapp/screens/login_screen.dart';
import 'package:userapp/screens/posts_screen.dart';
import 'package:userapp/screens/signup_screen.dart';

class AppRoutes {
  // Route names
  static const String login = '/login';
  static const String signup = '/signup';
  static const String posts = '/posts';
  static const String createPost = '/create_post';
  static const String editPost = '/edit_post';

  // Map of routes (no '/' route here — that’s defined as 'home:' in main.dart)
  static Map<String, WidgetBuilder> getRoutes() {
    return {
      login: (context) => LoginScreen(),
      signup: (context) => SignupScreen(),
      posts: (context) => PostsScreen(),
      createPost: (context) => CreatePostScreen(),
      editPost: (context) => EditPostScreen(),
    };
  }

  // Handles undefined routes safely
  static MaterialPageRoute onGenerateRoute(RouteSettings settings) {
    final routes = getRoutes();
    final WidgetBuilder? builder = routes[settings.name];
    if (builder != null) {
      return MaterialPageRoute(builder: builder, settings: settings);
    }
    return MaterialPageRoute(
      builder: (context) => Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: Center(child: Text('No route defined for ${settings.name}')),
      ),
      settings: settings,
    );
  }
}
