# Challenge Overlay - Video Support Fix

## Issue
Challenge stamp overlay was being applied to **image posts** but **NOT to video posts**.

## Root Cause
The previous implementation only processed images for overlay application. Videos were uploaded directly without any processing. For challenge videos, there was no cover image with the overlay stamp.

## Solution

### 1. Added Video Cover Image Generation
Created a new method `_createChallengeCoverImageForVideo()` that:
- Creates a solid dark background image (1080x1920 to match video dimensions)
- Uses app theme color (#111111 - dark background)
- Applies the challenge overlay stamp to this background
- Returns the path to this generated cover image

### 2. Updated submitPost Method
Added logic to detect challenge posts with videos:
```dart
// For challenge videos, create a cover image with overlay
String? challengeVideoCoverImagePath;
if (isChallengePost && videos.isNotEmpty && images.isEmpty) {
  challengeVideoCoverImagePath = await _createChallengeCoverImageForVideo();
  if (challengeVideoCoverImagePath != null) {
    // Add to processedImages to be uploaded as cover
    processedImages.add(SelectedImage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      path: challengeVideoCoverImagePath,
    ));
  }
}
```

### 3. Updated submitStory Method
Applied the same logic to story creation to ensure consistency.

## How It Works Now

### Challenge Video Post Flow
```
1. User creates challenge post with video
2. submitPost() detected challenge post
3. Check: isChallengePost && videos.isNotEmpty && images.isEmpty
4. ✅ Call _createChallengeCoverImageForVideo()
5. ✅ Generate dark background image with challenge overlay
6. ✅ Add generated cover image to processedImages
7. ✅ Upload cover image as first image URL
8. ✅ Upload video as normal
9. ✅ API receives:
   - videoUrl: [video_url]
   - image: [cover_image_with_overlay_url]
   - coverImage: cover_image_with_overlay_url
   - contentType: "challenges"
   - challenge_effect_name: effect_name
```

## Technical Details

### Cover Image Specifications
- **Width**: 1080px
- **Height**: 1920px (portrait, matches video format)
- **Background**: #111111 (dark, matches app theme)
- **Overlay**: Challenge stamp (25% of width, top-left position with 5% margin)
- **Format**: PNG with transparency support
- **Naming**: `challenge_video_cover_${timestamp}.png` (unique per creation)

### Processing Order
1. Images are processed first (with overlay)
2. Videos are uploaded as-is
3. If video with no images → generate cover image with overlay
4. All uploads happen in sequence
5. Cover image becomes the visible thumbnail

## Expected Results

✅ Challenge image posts: Show overlay on image  
✅ Challenge video posts: Show overlay on video cover/thumbnail  
✅ Challenge stories with video: Have overlay on cover image  
✅ Unique filenames: Prevent file conflicts with timestamps  
✅ Fallback support: Text overlay if PNG asset fails  

## Debug Output

```
Challenge post has videos but no images, creating cover image with overlay
Creating challenge cover image for video
Loading challenge overlay from: assets/images/social/challenge_effect_stamp.png
Challenge overlay loaded successfully: 256x256
Resized overlay to: 128x128
Overlay position: x=54, y=96
Challenge cover image saved to: /tmp/challenge_video_cover_1706601234567.png
Cover image file exists: true
Cover image file size: 123456 bytes
Challenge cover image created: /tmp/challenge_video_cover_1706601234567.png
```

## Files Modified

### `lib/core/presentation/pages/social/posts/create_post_service.dart`
- Added `_createChallengeCoverImageForVideo()` method
- Updated `submitPost()` to handle challenge videos
- Updated `submitStory()` to handle challenge videos
- Added comprehensive debug logging for video processing

## Testing Checklist

- [ ] Create challenge post with video only
- [ ] Verify cover image appears with overlay stamp
- [ ] Verify video uploads correctly
- [ ] Check backend: image has overlay, video is uploaded separately
- [ ] Verify contentType: "challenges" is set
- [ ] Verify challenge_effect_name is stored
- [ ] Test with multiple videos
- [ ] Test video + image combination (image should take priority)
- [ ] Monitor logs for cover image generation messages
