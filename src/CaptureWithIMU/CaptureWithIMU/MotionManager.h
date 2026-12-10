//
//  MotionManager.h
//  CaptureWithIMU
//
//  Copyright (c) 2014 telequid. All rights reserved.
//

#import <CoreMotion/CoreMotion.h>
#import <Foundation/Foundation.h>

@interface MotionManager : NSObject {
    NSOperationQueue* motionQueue;
    /// Reference frame stored when the "Set ref attitude" button is pressed
    CMAttitude *referenceAttitude;
    /// We are recording IMU data or not
    BOOL isRecording;
}

@property (strong, nonatomic) CMMotionManager *manager;

/// DeviceMotion, contains the calibrated CMAttitude
@property (strong, atomic) CMDeviceMotion *deviceMotion;

/// Raw IMU value (no calibration)
@property (strong, atomic) CMAttitude *trueDeviceAttitude;

/// Recorded IMU values
@property (strong, atomic) NSMutableArray *imuValues;


/// Initialization
- (id) init;

/// Launch the IMU capture
- (void) start;

/// Set the current frame as a reference frame
- (void) setReference;

/** 
 @brief Start recording IMU data (used to compute the mean rotation on a short period)
 @return NO if we were already recording
*/
- (BOOL) startRecording;

/// Stop recording IMU data
- (void) stopRecording;

@end
