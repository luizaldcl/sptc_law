import 'package:flutter/material.dart';

class SptcAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Widget? leading;
  final String? titleText;
  final bool centerTitle;
  final List<Widget>? actions;

  final Color backgroundColor;
  final Color titleColor;
  final double titleFontSize;

  // 🔹 NOVOS
  final bool showBack;
  final Color backIconColor;
  final double backIconSize;

  const SptcAppBar({
    Key? key,
    this.leading,
    this.titleText,
    this.centerTitle = true,
    this.actions,
    this.backgroundColor = Colors.black,
    this.titleColor = Colors.white,
    this.titleFontSize = 20,
    this.showBack = false,
    this.backIconColor = Colors.white,
    this.backIconSize = 28,
  }) : super(key: key);

  @override
  Size get preferredSize => const Size.fromHeight(80);

  @override
  Widget build(BuildContext context) {
    final Widget? computedLeading = showBack
        ? IconButton(
      icon: Icon(
        Icons.arrow_back,
        color: backIconColor,
        size: backIconSize, // 👈 agora funciona 100%
      ),
      onPressed: () => Navigator.maybePop(context),
    )
        : leading;

    return AppBar(
      toolbarHeight: 80,
      backgroundColor: backgroundColor,
      leading: computedLeading,
      leadingWidth: showBack ? 56 : null,
      iconTheme: IconThemeData(
        color: backIconColor,
        size: backIconSize,
      ),
      centerTitle: centerTitle,
      title: titleText != null
          ? Text(
        titleText!,
        style: TextStyle(
          fontSize: titleFontSize,
          fontWeight: FontWeight.w600,
          color: titleColor,
        ),
      )
          : SizedBox(
        width: 220,
        child: Image.asset("lib/images/Logo Policia Cientifica.jpg"),
      ),
      actions: actions ??
          [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Image.asset(
                "lib/images/brasao_sptc.jpg",
                height: 60,
                width: 90,
              ),
            ),
          ],
    );
  }
}
