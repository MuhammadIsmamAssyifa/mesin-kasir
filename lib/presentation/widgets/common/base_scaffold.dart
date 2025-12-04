import 'package:flutter/material.dart';
import '../../screens/common/custom_app_bar.dart';

class BaseScaffold extends StatelessWidget {
  final String title;
  final Widget body;
  final bool showBackButton;
  final bool showMenuButton;
  final List<Widget>? actions;
  final VoidCallback? onBackPressed;
  final Drawer? drawer;
  final Widget? floatingActionButton;
  final FloatingActionButtonLocation? floatingActionButtonLocation;
  final Color? backgroundColor;
  final bool safeArea;
  final bool scrollable;

  const BaseScaffold({
    super.key,
    required this.title,
    required this.body,
    this.showBackButton = false,
    this.showMenuButton = true,
    this.actions,
    this.onBackPressed,
    this.drawer,
    this.floatingActionButton,
    this.floatingActionButtonLocation,
    this.backgroundColor,
    this.safeArea = true,
    this.scrollable = true,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: title,
        showBackButton: showBackButton,
        showMenuButton: showMenuButton,
        actions: actions,
        onBackPressed: onBackPressed,
        backgroundColor: backgroundColor,
      ),
      drawer: drawer,
      body: _buildBody(context),
      floatingActionButton: floatingActionButton,
      floatingActionButtonLocation: floatingActionButtonLocation,
      backgroundColor: backgroundColor ?? Colors.grey.shade50,
    );
  }

  Widget _buildBody(BuildContext context) {
    Widget content = body;

    if (scrollable && !_isScrollableWidget(body)) {
      content = SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: content,
      );
    }

    if (safeArea) {
      content = SafeArea(child: content);
    }

    return content;
  }

  bool _isScrollableWidget(Widget widget) {
    return widget is ListView ||
        widget is GridView ||
        widget is CustomScrollView ||
        widget is NestedScrollView;
  }
}
