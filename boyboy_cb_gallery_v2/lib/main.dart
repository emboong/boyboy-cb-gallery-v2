import 'package:boyboy_cb_gallery_v2/controller/data_controller.dart';
import 'package:boyboy_cb_gallery_v2/page/landing_page.dart';
import 'package:boyboy_cb_gallery_v2/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => GalleryController()..loadItems(),
      child: const BoyboyGalleryApp(),
    ),
  );
}

class BoyboyGalleryApp extends StatelessWidget {
  const BoyboyGalleryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Boyboy & CB',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const LandingPage(),
    );
  }
}
