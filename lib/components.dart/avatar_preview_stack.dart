import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AvatarPreviewStack extends StatelessWidget {
  final List<QueryDocumentSnapshot> docs;
  final int maxAvatars;
  final int totalCount;

  const AvatarPreviewStack({
    super.key,
    required this.docs,
    required this.maxAvatars,
    required this.totalCount,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    final displayDocs = docs.take(maxAvatars).toList();
    final showIndicator = totalCount > maxAvatars;
    
    double width = 0;
    if (displayDocs.isNotEmpty) {
      // 26 is avatar width, 18 is the offset
      width = 26.0 + (displayDocs.length - 1) * 18.0; 
      if (showIndicator) width += 18.0;
    }

    return SizedBox(
      height: 26,
      width: width + 10,
      child: Stack(
        children: [
          for (int i = 0; i < displayDocs.length; i++) ...[
            Positioned(
              left: i * 18.0,
              child: _buildAvatarCircle(context, displayDocs[i], theme, isDarkMode),
            ),
          ],
          if (showIndicator)
            Positioned(
              left: displayDocs.length * 18.0,
              child: _buildIndicatorCircle(context, totalCount - maxAvatars, isDarkMode),
            ),
        ],
      ),
    );
  }

  Widget _buildAvatarCircle(BuildContext context, QueryDocumentSnapshot doc, ThemeData theme, bool isDarkMode) {
    final data = doc.data() as Map<String, dynamic>;
    final url = data['userAvatarUrl'] as String?;
    final name = (data['userFirstName'] as String?) ?? '?';

    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: theme.colorScheme.primary.withOpacity(0.1),
        border: Border.all(
          color: isDarkMode ? const Color(0xFF2C2C2E) : Colors.white,
          width: 2,
        ),
      ),
      child: ClipOval(
        child: url != null 
          ? Image.network(
              url,
              fit: BoxFit.cover,
              width: 26,
              height: 26,
              // ⭐️ Shows spinner immediately via frameBuilder
              frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
                if (wasSynchronouslyLoaded) return child;
                if (frame == null) {
                  return const Padding(
                    padding: EdgeInsets.all(6.0), // Tiny spinner
                    child: CircularProgressIndicator(
                      strokeWidth: 1.5,
                    ),
                  );
                }
                return child;
              },
              // ⭐️ Shows spinner while downloading bytes
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return const Padding(
                  padding: EdgeInsets.all(6.0), 
                  child: CircularProgressIndicator(
                    strokeWidth: 1.5,
                  ),
                );
              },
              // ⭐️ Fallback if 403/404/Error occurs
              errorBuilder: (context, error, stackTrace) {
                // debugPrint("Avatar Load Error for $name: $error"); 
                return Center(
                  child: Text(
                    name.isNotEmpty ? name[0].toUpperCase() : '?',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                );
              },
            )
          : Center(
              child: Text(
                name.isNotEmpty ? name[0].toUpperCase() : '?',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
      ),
    );
  }

  Widget _buildIndicatorCircle(BuildContext context, int remaining, bool isDarkMode) {
    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isDarkMode ? Colors.grey[700] : Colors.grey[200],
        border: Border.all(
          color: isDarkMode ? const Color(0xFF2C2C2E) : Colors.white,
          width: 2,
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        '+$remaining',
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.bold,
          color: isDarkMode ? Colors.white : Colors.black87,
        ),
      ),
    );
  }
}