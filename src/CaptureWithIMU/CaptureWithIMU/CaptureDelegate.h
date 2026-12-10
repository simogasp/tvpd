//
//  Copyright (c) 2013 telequid. All rights reserved.
//

#import <AVFoundation/AVFoundation.h>
#import <Foundation/Foundation.h>

@protocol CaptureDelegate <NSObject>

/// Callback to retrieve the CALayer of the preview layer
- (void)initDisplay:(AVCaptureVideoPreviewLayer *)layer;

/// Triggered when the photo is taken
- (void)onImageCaptured:(NSData *)image;

@end
