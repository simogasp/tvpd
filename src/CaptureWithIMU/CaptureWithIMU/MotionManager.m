//
//  MotionManager.m
//  CaptureWithIMU
//
//  Copyright (c) 2014 telequid. All rights reserved.
//

#import "MotionManager.h"


@implementation MotionManager

- (id) init {
    self = [super init];
    if(self)
    {
        motionQueue = [[NSOperationQueue alloc] init];
        _manager = [[CMMotionManager alloc] init];
        _manager.deviceMotionUpdateInterval = 1/30.0;
        _imuValues = [[NSMutableArray alloc] init];
        isRecording = NO;
    }
    return self;
    
}

/**
 Start the motion data acquisition
 */
- (void) start {
    [_manager startDeviceMotionUpdatesUsingReferenceFrame:CMAttitudeReferenceFrameXMagneticNorthZVertical toQueue:motionQueue withHandler:
     ^(CMDeviceMotion *deviceMotionData, NSError *error) {
         // We store first the uncalibrated IMU data before going to the reference frame
         _trueDeviceAttitude = [deviceMotionData.attitude copy];
         if (referenceAttitude != nil)
         {
             [deviceMotionData.attitude multiplyByInverseOfAttitude: referenceAttitude];
         }
         _deviceMotion = deviceMotionData;
         // Store IMU data
         if (isRecording)
         {
             [_imuValues addObject:[deviceMotionData.attitude copy]];
         }
     }];
}

- (void) setReference
{
    referenceAttitude = [_trueDeviceAttitude copy];
}

- (BOOL) startRecording
{
    if (isRecording)
        return NO;
    _imuValues = [[NSMutableArray alloc] init];
    isRecording = YES;
    return YES;
}

- (void) stopRecording
{
    isRecording = NO;
}

@end
