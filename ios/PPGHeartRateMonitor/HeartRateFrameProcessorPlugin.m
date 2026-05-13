//
//  HeartRateFrameProcessorPlugin.m
//  AtRisk_Mobile_App
//
//  Created by Meghashreehs on 13/06/25.
//

#if __has_include(<VisionCamera/FrameProcessorPlugin.h>)
#import <VisionCamera/FrameProcessorPlugin.h>
#import <VisionCamera/FrameProcessorPluginRegistry.h>

#import "AtRisk_Mobile_App-Swift.h"

// Swift Frame Processor plugin automatic registration
VISION_EXPORT_SWIFT_FRAME_PROCESSOR(HeartRateFrameProcessorPlugin, getHeartRate)

#endif
