# The Toulouse Vanishing Point Dataset

The Toulouse Vanishing Points Dataset is a public photograph database of Manhattan scenes taken with an iPad Air 1. The purpose of this dataset is the evaluation of vanishing point estimation algorithms. Its originality is the addition of Inertial Measurement Unit (IMU) data synchronized with the camera in the form of rotation matrices. Moreover, contrary to existing works which provide vanishing points of reference in the form of single points, we computed uncertainty regions.

## Dataset Composition & Capture Specs

* **Image Count & Scenes**: Contains 114 total photographs split between 40 indoor scenes (typically low clutter) and 74 outdoor scenes (often featuring heavy occlusions such as trees and vehicles).

* **Camera Pose Variety**: Captured across various times of day and device attitudes, with an absolute angle between the camera's principal axis and the horizon averaging 6.7° and reaching up to 26°.

* **Hardware & Resolution**: Recorded on an iPad Air 1 (iOS 8) in landscape mode at 1920×1080 resolution.

* **Capture Presets**: Configured with automatic white balance, auto-exposure, and fixed focus (auto-focus was disabled to avoid variable shutter lag).

* **Camera Calibration**: Intrinsics were calibrated offline using Bouguet’s Camera Calibration Toolbox for MATLAB.

## Ground Truth Annotations

* **Manually Annotated Line Segments**: Users manually drew line segments and assigned each to one of the three mutually orthogonal Manhattan directions, yielding an average of 16.7 segments per image.
* **Polygonal Uncertainty Regions (Instead of Single Points)**: Rather than fitting single ground-truth vanishing points—which can introduce bias when enforcing orthogonality—the authors define ground truth as convex polygons in the projective plane:
  * Each segment endpoint is assigned a 4-pixel circular uncertainty radius.
  * Connecting all possible endpoints within those circles forms a double wedge (an area bounded by two lines) where the true vanishing point must lie.
  * Intersecting the double wedges of all segments in a Manhattan cluster via half-plane Boolean operations produces the exact confidence polygon (handling both finite vanishing points and points at infinity).

## Inertial Measurement Unit (IMU) Data

* **Attitude Representation**: Provides device orientation at capture time via iOS CMDeviceMotion (sensor-fused accelerometer, gyroscope, and magnetometer data) as a world-to-camera change-of-basis rotation matrix. From this matrix and the camera calibration K, the zenith vanishing point and horizon line can be directly estimated.
* **Sampling & Synchronization**: IMU readings were sampled at 30 Hz. Because preliminary tests showed a camera-to-IMU lag averaging 16 ms (with a 140 ms standard deviation), the stored rotation matrix is computed by averaging rotations over a time window covering that lag.
* **Sensor Error Profile**: The IMU sensors were left uncalibrated relative to the ground plane and exhibit a worst-case bias of up to 2° in roll and pitch.

## File Organization & Licensing

* **Data Formats**: Every image embeds its JSON-formatted rotation matrix inside the EXIF UserComment tag. Companion files per image include a JSON text file (imagename.txt) for line segments and a MATLAB binary file (imagename.mat) bundling both segments and device attitude.
* **License**: The dataset content is released under a Creative Commons BY-NC-SA license.

## Citation

If you use this dataset in your research, please cite the following paper:

```none
@inproceedings{angladon2015,
  TITLE = {{The toulouse vanishing points dataset}},
  AUTHOR = {Angladon, Vincent and Gasparini, Simone and Charvillat, Vincent},
  BOOKTITLE = {{Proceedings of the 6th ACM Multimedia Systems Conference (MMSys '15)}},
  ADDRESS = {Portland, OR, United States},
  YEAR = {2015},
  MONTH = Mar,
  DOI = {10.1145/2713168.2713196}
}
```
