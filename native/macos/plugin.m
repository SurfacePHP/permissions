#import <AVFoundation/AVFoundation.h>
#import <CoreLocation/CoreLocation.h>
#define PLUGIN_ID "permissions"
#include "abi.h"

static NSDictionary *dispatch(NSString *operation, NSDictionary *payload) {
    if (![operation isEqualToString:@"status"] && ![operation isEqualToString:@"request"])
        return failure(@"Unknown permissions operation.");
    NSString *permission = text(payload, @"permission");
    BOOL granted;
    if ([permission isEqualToString:@"android.permission.CAMERA"] || [permission isEqualToString:@"camera"]) {
        granted = [AVCaptureDevice authorizationStatusForMediaType:AVMediaTypeVideo] == AVAuthorizationStatusAuthorized;
    } else if ([permission isEqualToString:@"android.permission.RECORD_AUDIO"] || [permission isEqualToString:@"microphone"]) {
        granted = [AVCaptureDevice authorizationStatusForMediaType:AVMediaTypeAudio] == AVAuthorizationStatusAuthorized;
    } else if ([permission isEqualToString:@"android.permission.ACCESS_FINE_LOCATION"] ||
        [permission isEqualToString:@"android.permission.ACCESS_COARSE_LOCATION"] || [permission isEqualToString:@"location"]) {
        CLAuthorizationStatus status = CLLocationManager.authorizationStatus;
        granted = status == kCLAuthorizationStatusAuthorizedAlways || status == kCLAuthorizationStatusAuthorizedWhenInUse;
    } else {
        return failure(@"Unsupported macOS permission.");
    }
    if (!granted && [operation isEqualToString:@"request"])
        return failure(@"Permission prompts require asynchronous host integration on macOS.");
    return success(@{@"permission": permission, @"granted": @(granted), @"shouldShowRationale": @NO});
}
