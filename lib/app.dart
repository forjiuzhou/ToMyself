import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'domain/letter_repository.dart';
import 'presentation/home/home_screen.dart';

class ToMyselfApp extends StatelessWidget {
  const ToMyselfApp({super.key, required this.repository});

  final LetterRepository repository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ToMyself',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: HomeScreen(repository: repository),
    );
  }
}
