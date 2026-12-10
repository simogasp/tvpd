//
//  ViewController.m
//  CaptureWithIMU
//
//  Copyright (c) 2014 telequid. All rights reserved.
//

#import "ViewController.h"
#import <AssetsLibrary/ALAssetsLibrary.h>
#import <UIKit/UIKit.h>
#import <ImageIO/ImageIO.h>

// C++ headers
#include "eigen3/Eigen/Dense"
#include <iostream>

using namespace Eigen;

@interface ViewController ()

@end

@implementation ViewController

- (void)viewDidLoad
{
    [super viewDidLoad];
    // Initialize and start the video capture
	capture = [Capture alloc];
    capture.captureDelegate = self;
    [capture initPhoto];
    [capture->captureSession startRunning];
    // Initialize and start the motion capture
    motionManager = [[MotionManager alloc] init];
    [motionManager start];
    // Set the timer to refresh the IMU data labels
    [NSTimer scheduledTimerWithTimeInterval:0.1
                                     target:self
                                   selector:@selector(updateIMU)
                                   userInfo:nil
                                    repeats:YES];
}


- (void) updateIMU
{
    [_pitchRollYawLabel setText:[NSString stringWithFormat:@"Pitch %5.2f ; Roll %5.2f ; Yaw %5.2f", 180.0/M_PI*[motionManager deviceMotion].attitude.pitch, 180.0/M_PI*[motionManager deviceMotion].attitude.roll, 180.0/M_PI*[motionManager deviceMotion].attitude.yaw]];
}
/**
 @details Stop recording IMU data. Save the IMU data in JSON format, store it in the EXIF UserComment field. Save the image.
 
 */
- (void)saveImage:(NSData*) image :(CMRotationMatrix)rawRot :(CMRotationMatrix)calibRot
{
    [motionManager stopRecording];
    
    // Uncalibrated IMU data in camera frame
    NSString* rawAttitudeString = [NSString stringWithFormat:@"\"raw_rot\":[%f, %f, %f, %f, %f, %f, %f, %f, %f]", -rawRot.m21, -rawRot.m22, -rawRot.m23, -rawRot.m11, -rawRot.m12, -rawRot.m13, -rawRot.m31, -rawRot.m32, -rawRot.m33];
    // Calibrated IMU data in camera frame
    NSString* calibratedAttitudeString = [NSString stringWithFormat:@"\"calib_rot\":[%f, %f, %f, %f, %f, %f, %f, %f, %f]", -calibRot.m21, -calibRot.m22, -calibRot.m23, -calibRot.m11, -calibRot.m12, -calibRot.m13, -calibRot.m31, -calibRot.m32, -calibRot.m33];
    
    // All stored IMU data
    Matrix3f sum = Matrix3f::Zero();
    NSString* imuDataList = @"\"imu_values\":[";
    for (int i=0; i < motionManager.imuValues.count ; i++)
    {
        CMAttitude *cmAttitude = [motionManager.imuValues objectAtIndex:i];
        CMRotationMatrix calibRot = cmAttitude.rotationMatrix;
        if (i>0)
            imuDataList = [imuDataList stringByAppendingString:@","];
        imuDataList = [imuDataList stringByAppendingString:[NSString stringWithFormat:@"[%f, %f, %f, %f, %f, %f, %f, %f, %f]", -calibRot.m21, -calibRot.m22, -calibRot.m23, -calibRot.m11, -calibRot.m12, -calibRot.m13, -calibRot.m31, -calibRot.m32, -calibRot.m33]];
        Matrix3f rot;
        rot << -calibRot.m21 , -calibRot.m22 , -calibRot.m23 , -calibRot.m11 , -calibRot.m12 , -calibRot.m13 , -calibRot.m31 , -calibRot.m32 , -calibRot.m33;
        sum += rot;
    }
    imuDataList = [imuDataList stringByAppendingString:@"]"];
    
    // Compute the mean rotation
    JacobiSVD<MatrixXf> svd(sum/(float)motionManager.imuValues.count, ComputeThinU | ComputeThinV);
    MatrixXf meanRot = svd.matrixU() * svd.matrixV().transpose();
    NSString* meanRotString = [NSString stringWithFormat:@"\"mean_rot\":[%f, %f, %f, %f, %f, %f, %f, %f, %f]", meanRot(0,0), meanRot(0,1), meanRot(0,2), meanRot(1,0), meanRot(1,1), meanRot(1,2), meanRot(2,0), meanRot(2,1), meanRot(2,2)];
    
    
    CGImageSourceRef imgSource = CGImageSourceCreateWithData((__bridge_retained CFDataRef)image, NULL);
    // Get all the metadata in the image
    NSDictionary *metadata = (__bridge NSDictionary *)CGImageSourceCopyPropertiesAtIndex(imgSource, 0, NULL);
    NSMutableDictionary* _metadataAsMutable = [metadata mutableCopy];
    NSMutableDictionary *EXIFDictionary = [[_metadataAsMutable objectForKey:(__bridge NSString *)kCGImagePropertyExifDictionary]mutableCopy];
    
    if(!EXIFDictionary)
        EXIFDictionary = [[NSMutableDictionary dictionary] init];
    
    // Replace the UserComment value
    [EXIFDictionary setObject:[NSString stringWithFormat:@"{%@, %@, %@, %@}", rawAttitudeString, calibratedAttitudeString, imuDataList, meanRotString]
                           forKey:(__bridge NSString *)kCGImagePropertyExifUserComment];
    
    // Add the modified Data back into the image’s metadata
    [_metadataAsMutable setObject:EXIFDictionary forKey:(__bridge NSString *)kCGImagePropertyExifDictionary];
    
    ALAssetsLibrary *library = [[ALAssetsLibrary alloc] init];
    [library writeImageDataToSavedPhotosAlbum:image
                                      metadata:_metadataAsMutable
                               completionBlock:^(NSURL *assetURL, NSError *error2)
     {
         if (error2) {
             NSLog(@"ERROR: the image failed to be written");
         }
         else {
             NSLog(@"PHOTO SAVED - assetURL: %@", assetURL);
         }
     }
         ];
}

- (void)takePhoto
{
    [capture captureStillImage];
}


#pragma mark - CaptureDelegate implementation

- (void)initDisplay:(AVCaptureVideoPreviewLayer *)layer
{
    // Set the camera preview layer
    CGRect layerRect = [self.view.layer bounds];
    [layer setBounds:layerRect];
    layer.frame = CGRectMake(0, 0, self.view.frame.size.width, self.view.frame.size.height); // FIXME pas standard
    [self.view.layer addSublayer: layer];
    // Put the button on top of the preview layer
    [layer addSublayer:_snapButtonOutlet.layer];
    [layer addSublayer:_calimbIMUButton.layer];
    [layer addSublayer:_warningTextOutlet.layer];
    [layer addSublayer:_pitchRollYawLabel.layer];
}

- (void)onImageCaptured:(NSData *)image
{
    // Store the current IMU values for comparison purpose
    CMRotationMatrix rawRot = [motionManager trueDeviceAttitude].rotationMatrix;
    CMRotationMatrix calibRot = [motionManager deviceMotion].attitude.rotationMatrix;
    // Wait 60 micro seconds before saving the image
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 60ull * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{
        [self saveImage: image: rawRot: calibRot];});
}


#pragma mark - UI

- (IBAction)snapButtonAction:(id)sender {
    // Start recording IMU data
    BOOL isRecordingStarted = [motionManager startRecording];
    // Wait 60 micro seconds before taking the photo
    // Note: dispatch_after is more accurate than NSTimer
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 60ull * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{
        [self takePhoto];});
    if (!isRecordingStarted)
    {
        [_warningTextOutlet setText: @"Failed to start the IMU recording."];
    }
    else
    {
        [_warningTextOutlet setText: @""];
    }
}

- (IBAction)calimbIMUButtonAction:(id)sender {
    [motionManager setReference];
}


#pragma mark - Lifecycle

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
