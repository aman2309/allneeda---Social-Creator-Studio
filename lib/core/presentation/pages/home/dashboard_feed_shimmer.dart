part of 'dashboard_page.dart';

class DashboardFeedShimmer extends StatelessWidget {
  const DashboardFeedShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return PageView.builder(
      scrollDirection: Axis.vertical,
      itemCount: 3,
      itemBuilder: (_, __) {
        return Stack(
          fit: StackFit.expand,
          children: [
            // Background shimmer (video/image area)
            Shimmer.fromColors(
              baseColor: Color(0xFF1A1A1A),
              highlightColor: Color(0xFF2A2A2A),
              child: Container(color: Colors.black),
            ),

            // Right side icons
            Positioned(
              right: 12,
              bottom: 100,
              child: Column(
                children: List.generate(
                  5,
                  (_) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: shimmerCircle(40),
                  ),
                ),
              ),
            ),

            // Bottom text area
            Positioned(
              left: 12,
              right: 80,
              bottom: 40,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  shimmerBox(width: 120, height: 14),
                  const SizedBox(height: 8),
                  shimmerBox(width: double.infinity, height: 12),
                  const SizedBox(height: 6),
                  shimmerBox(width: 200, height: 12),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget shimmerBox({double? width, double? height}) {
    return Shimmer.fromColors(
      baseColor: Color(0xFF2A2A2A),
      highlightColor: Color(0xFF3A3A3A),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.grey,
          borderRadius: BorderRadius.circular(6),
        ),
      ),
    );
  }

  Widget shimmerCircle(double size) {
    return Shimmer.fromColors(
      baseColor: Color(0xFF2A2A2A),
      highlightColor: Color(0xFF3A3A3A),
      child: Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          color: Colors.grey,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
