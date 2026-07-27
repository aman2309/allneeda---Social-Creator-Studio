import 'package:flutter_test/flutter_test.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/home/dashboard_page.dart';

void main() {
  test('video poster stays separate from carousel media', () {
    const data = DashboardFeedItemData(
      imageAssets: [],
      videoPosterUrl: 'https://cdn.example.com/poster.jpg',
      creatorAvatar: '',
      creatorNameKey: 'creator',
      creatorSubtitleKey: '',
      overlayWordKey: '',
      captionKey: '',
      productLabelKey: '',
      songLabelKey: '',
      likes: 0,
      shares: 0,
      comments: 0,
      gifts: 0,
      saves: 0,
      videoUrl: ['https://cdn.example.com/video.mp4'],
      postType: 'video',
    );

    expect(data.isVideo, isTrue);
    expect(data.imageAsset, 'https://cdn.example.com/poster.jpg');
    expect(data.mediaItems, hasLength(1));
    expect(data.mediaItems.single.isVideo, isTrue);
  });
}
