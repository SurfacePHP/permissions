#import "SurfaceApplePlugin.h"
#import <AVFoundation/AVFoundation.h>
#import <Contacts/Contacts.h>
#import <UserNotifications/UserNotifications.h>

SURFACE_APPLE_PLUGIN(permissions, ^(NSString *op, NSDictionary *args, SurfaceCompletion done) {
    NSString *name = args[@"permission"];
    BOOL request = [op isEqualToString:@"request"];
    if (![name isKindOfClass:NSString.class] || (!request && ![op isEqualToString:@"status"])) {
        done(nil, @"Invalid permission request"); return;
    }
    void (^reply)(BOOL) = ^(BOOL granted) {
        done(@{@"permission":name, @"granted":@(granted), @"shouldShowRationale":@NO}, nil);
    };
    if ([name isEqualToString:@"notifications"]) {
        UNUserNotificationCenter *center = UNUserNotificationCenter.currentNotificationCenter;
        if (request) {
            [center requestAuthorizationWithOptions:UNAuthorizationOptionAlert | UNAuthorizationOptionSound
                completionHandler:^(BOOL granted, NSError *error) {
                    if (error) done(nil, error.localizedDescription); else reply(granted);
                }];
        } else {
            [center getNotificationSettingsWithCompletionHandler:^(UNNotificationSettings *settings) {
                reply(settings.authorizationStatus == UNAuthorizationStatusAuthorized ||
                      settings.authorizationStatus == UNAuthorizationStatusProvisional ||
                      settings.authorizationStatus == UNAuthorizationStatusEphemeral);
            }];
        }
        return;
    }
    NSString *key = @{@"camera":@"NSCameraUsageDescription", @"microphone":@"NSMicrophoneUsageDescription",
                      @"contacts":@"NSContactsUsageDescription"}[name];
    if (!key) { done(nil, @"Unknown iOS permission"); return; }
    if (request && ![NSBundle.mainBundle objectForInfoDictionaryKey:key]) {
        done(nil, [key stringByAppendingString:@" is required"]); return;
    }
    if ([name isEqualToString:@"contacts"]) {
        if (request) {
            [[CNContactStore new] requestAccessForEntityType:CNEntityTypeContacts completionHandler:^(BOOL ok, NSError *error) {
                if (error) done(nil, error.localizedDescription); else reply(ok);
            }];
        } else reply([CNContactStore authorizationStatusForEntityType:CNEntityTypeContacts] == CNAuthorizationStatusAuthorized);
        return;
    }
    AVMediaType type = [name isEqualToString:@"camera"] ? AVMediaTypeVideo : AVMediaTypeAudio;
    if (request) [AVCaptureDevice requestAccessForMediaType:type completionHandler:reply];
    else reply([AVCaptureDevice authorizationStatusForMediaType:type] == AVAuthorizationStatusAuthorized);
})
