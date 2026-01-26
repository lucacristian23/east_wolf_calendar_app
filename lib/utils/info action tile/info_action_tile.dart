import 'package:flutter/material.dart';

class InfoActionTile extends StatelessWidget {
  final IconData leadingIcon;
  final Color leadingIconColor;
  final String text;
  final TextStyle textStyle;
  final Color backgroundColor;
  final Color actionIconColor;
  final VoidCallback onActionTap;
  final double borderRadius;
  final EdgeInsetsGeometry padding;

  const InfoActionTile({
    super.key,
    required this.leadingIcon,
    required this.leadingIconColor,
    required this.text,
    required this.textStyle,
    required this.backgroundColor,
    required this.actionIconColor,
    required this.onActionTap,
    this.borderRadius = 12.0,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Row(
        children: [
          Icon(
            leadingIcon,
            size: 16,
            color: leadingIconColor,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textStyle.copyWith(height: 1.1),
            ),
          ),
          const SizedBox(width: 6),
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: onActionTap,
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Icon(
                  Icons.edit_rounded,
                  size: 14,
                  color: actionIconColor,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}