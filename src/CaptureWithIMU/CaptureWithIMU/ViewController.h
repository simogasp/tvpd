//
//  ViewController.h
//  CaptureWithIMU
//
//  Copyright (c) 2014 telequid. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "capture.h"
#import "CaptureDelegate.h"
#import "MotionManager.h"

@interface ViewController : UIViewController<CaptureDelegate>
{
    MotionManager* motionManager;
    Capture* capture;
}
@property (weak, nonatomic) IBOutlet UITextField *pitchRollYawLabel;
@property (weak, nonatomic) IBOutlet UITextField *warningTextOutlet;
@property (weak, nonatomic) IBOutlet UIButton *calimbIMUButton;
@property (weak, nonatomic) IBOutlet UIButton *snapButtonOutlet;


/// CaptureDelegate implementation: make UI adjustements with respect to the camera preview layer
- (void)initDisplay:(AVCaptureVideoPreviewLayer *)layer;

/// CaptureDelegate implementation: the photo was taken
- (void)onImageCaptured:(NSData *)image;

- (void)saveImage:(NSData*) image :(CMRotationMatrix)rawRot :(CMRotationMatrix)calibRot;

/// Update the IMU data labels
- (void) updateIMU;


#pragma mark - UI

/// On Snap button press
- (IBAction)snapButtonAction:(id)sender;

/// On Set ref Attitude button press
- (IBAction)calimbIMUButtonAction:(id)sender;

@end
