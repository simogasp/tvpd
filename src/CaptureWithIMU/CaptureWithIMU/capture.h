//
//  Capture.h
//
//  Copyright (c) 2013 telequid. All rights reserved.

#import <Foundation/Foundation.h>
#import <AVFoundation/AVFoundation.h>

#import "CaptureDelegate.h"


@interface Capture : UIViewController<AVCaptureVideoDataOutputSampleBufferDelegate> {
    @public AVCaptureSession *captureSession;
}

@property (nonatomic, weak) IBOutlet id <CaptureDelegate> captureDelegate;
@property (retain) AVCaptureStillImageOutput *stillImageOutput;

/// Take a photo
- (void)captureStillImage;

/// Initialization
- (void)initPhoto;
@end
