#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <AVFoundation/AVFoundation.h>

/// Simulator-only DeepAR dylib. The vendor framework is device (iphoneos) only.
@interface DeepAR : NSObject
@property (nonatomic, weak) id delegate;
@property (nonatomic, assign) BOOL videoRecordingWarmupEnabled;
@property (nonatomic, readonly) CGSize renderingResolution;
- (void)setLicenseKey:(NSString *)key;
- (void)changeLiveMode:(BOOL)live;
- (UIView *)createARViewWithFrame:(CGRect)frame;
- (void)shutdown;
@end

@implementation DeepAR
- (void)setLicenseKey:(NSString *)key {}
- (void)changeLiveMode:(BOOL)live {}
- (void)shutdown {}
- (CGSize)renderingResolution {
  return CGSizeMake(640, 480);
}
- (UIView *)createARViewWithFrame:(CGRect)frame {
  return [[UIView alloc] initWithFrame:frame];
}
- (NSMethodSignature *)methodSignatureForSelector:(SEL)aSelector {
  NSMethodSignature *signature = [super methodSignatureForSelector:aSelector];
  return signature ?: [NSMethodSignature signatureWithObjCTypes:"v@:"];
}
- (void)forwardInvocation:(NSInvocation *)anInvocation {
}
@end

@interface CameraController : NSObject
@property (nonatomic, weak) DeepAR *deepAR;
@property (nonatomic, assign) AVCaptureDevicePosition position;
@property (nonatomic, strong) AVCaptureSessionPreset preset;
@property (nonatomic, assign) AVCaptureVideoOrientation videoOrientation;
@end

@implementation CameraController
- (NSMethodSignature *)methodSignatureForSelector:(SEL)aSelector {
  NSMethodSignature *signature = [super methodSignatureForSelector:aSelector];
  return signature ?: [NSMethodSignature signatureWithObjCTypes:"v@:"];
}
- (void)forwardInvocation:(NSInvocation *)anInvocation {
}
@end

@interface LogEntry : NSObject
@end
@implementation LogEntry
@end
