/*
 * Apache 2.0 License
 *
 * Copyright (c) Sebastian Katzer 2017
 *
 * This file contains Original Code and/or Modifications of Original Code
 * as defined in and that are subject to the Apache License
 * Version 2.0 (the 'License'). You may not use this file except in
 * compliance with the License. Please obtain a copy of the License at
 * http://opensource.org/licenses/Apache-2.0/ and read it before using this
 * file.
 *
 * The Original Code and all software distributed under the License are
 * distributed on an 'AS IS' basis, WITHOUT WARRANTY OF ANY KIND, EITHER
 * EXPRESS OR IMPLIED, AND APPLE HEREBY DISCLAIMS ALL SUCH WARRANTIES,
 * INCLUDING WITHOUT LIMITATION, ANY WARRANTIES OF MERCHANTABILITY,
 * FITNESS FOR A PARTICULAR PURPOSE, QUIET ENJOYMENT OR NON-INFRINGEMENT.
 * Please see the License for the specific language governing rights and
 * limitations under the License.
 */

// codebeat:disable[TOO_MANY_FUNCTIONS]

#import "CDVLocalNotifications.h"
#import "CDVLocalNotificationContent.h"
#import "CDVLocalNotificationOptions.h"
#import "CDVLocalNotificationCategory.h"
#import "UNUserNotificationCenter+CDVLocalNotifications.h"
#import "UNNotificationRequest+CDVLocalNotifications.h"

@interface CDVLocalNotifications ()

@property (strong, nonatomic) UNUserNotificationCenter* center;
@property (NS_NONATOMIC_IOSONLY, nullable, weak) id <UNUserNotificationCenterDelegate> delegate;
@property (readwrite, assign) BOOL deviceready;
@property (readwrite, assign) BOOL isActive;
@property (readonly, nonatomic, retain) NSArray* launchDetails;
@property (readonly, nonatomic, retain) NSMutableArray* eventQueue;

@end

@implementation CDVLocalNotifications

@synthesize deviceready, isActive, eventQueue;

#pragma mark -
#pragma mark Life Cycle

/**
 * Registers obervers after plugin was initialized.
 */
- (void) pluginInitialize
{
    NSLog(@"LocalNotification: pluginInitialize");
    eventQueue = [[NSMutableArray alloc] init];
    _center = [UNUserNotificationCenter currentNotificationCenter];
    _delegate = _center.delegate;

    _center.delegate = self;
    [_center registerGeneralNotificationCategory];

    [self monitorAppStateChanges];
}

/**
 * Monitor changes of the app state and update the _isActive flag.
 */
- (void) monitorAppStateChanges
{
    NSNotificationCenter *center = [NSNotificationCenter defaultCenter];

    [center addObserverForName:UIApplicationDidBecomeActiveNotification
                        object:NULL queue:[NSOperationQueue mainQueue]
                    usingBlock:^(NSNotification *e) { self->isActive = YES; }];

    [center addObserverForName:UIApplicationDidEnterBackgroundNotification
                        object:NULL queue:[NSOperationQueue mainQueue]
                    usingBlock:^(NSNotification *e) { self->isActive = NO; }];
}

#pragma mark -
#pragma mark Interface


/**
 * Set launchDetails object.
 */
- (void) launch:(CDVInvokedUrlCommand*)command
{
    if (!_launchDetails) return;

    [self.commandDelegate evalJs:[NSString
        stringWithFormat:@"cordova.plugins.notification.local.launchDetails = {id:%@, action:'%@'}",
        _launchDetails[0], _launchDetails[1]]];

    _launchDetails = NULL;
}

/**
 * Execute all queued events.
 */
- (void) ready:(CDVInvokedUrlCommand*)command
{
    deviceready = YES;

    [self.commandDelegate runInBackground:^{
        for (NSString* js in self->eventQueue) {
            [self.commandDelegate evalJs:js];
        }
        [self->eventQueue removeAllObjects];
    }];
}

/**
 * Schedule notifications.
 */
- (void) schedule:(CDVInvokedUrlCommand*)command
{
    [self.commandDelegate runInBackground:^{
        [self processNotifications:command.arguments atIndex:0 updating:NO command:command];
    }];
}

/** Update existing notifications, waiting for each native result. */
- (void) update:(CDVInvokedUrlCommand*)command
{
    [self.commandDelegate runInBackground:^{
        [self processNotifications:command.arguments atIndex:0 updating:YES command:command];
    }];
}

/**
 * Clear notifications by id.
 * @param command Contains the IDs of the notifications to clear.
 */
- (void) clear:(CDVInvokedUrlCommand*)command
{
    [self.commandDelegate runInBackground:^{
        for (NSNumber* id in command.arguments) {
            UNNotificationRequest* notification = [self->_center getNotificationWithId:id];
            if (!notification) continue;
            [self->_center clearNotification:notification];
            [self fireEvent:@"clear" notification:notification];
        }

        [self execCallback:command];
    }];
}

/**
 * Clear all local notifications.
 */
- (void) clearAll:(CDVInvokedUrlCommand*)command
{
    [self.commandDelegate runInBackground:^{
        [self->_center clearNotifications];
        [self clearApplicationIconBadgeNumber];
        [self fireEvent:@"clearall"];
        [self execCallback:command];
    }];
}

/**
 * Cancel notifications by id.
 * @param command Contains the IDs of the notifications to clear.
 */
- (void) cancel:(CDVInvokedUrlCommand*)command
{
    [self.commandDelegate runInBackground:^{
        for (NSNumber* id in command.arguments) {
            UNNotificationRequest* notification = [self->_center getNotificationWithId:id];
            if (!notification) continue;
            [self->_center cancelNotification:notification];
            [self fireEvent:@"cancel" notification:notification];
        }

        [self execCallback:command];
    }];
}

/**
 * Cancel all local notifications.
 */
- (void) cancelAll:(CDVInvokedUrlCommand*)command
{
    [self.commandDelegate runInBackground:^{
        [self->_center cancelNotifications];
        [self clearApplicationIconBadgeNumber];
        [self fireEvent:@"cancelall"];
        [self execCallback:command];
    }];
}

/**
 * Get type of notification.
 * @param command Contains the type to check.
 */
- (void) type:(CDVInvokedUrlCommand*)command
{
    [self.commandDelegate runInBackground:^{
        NSString* type;

        switch ([self->_center getTypeOfNotificationWithId:[command argumentAtIndex:0]]) {
            case NotifcationTypeScheduled:
                type = @"scheduled";
                break;
            case NotifcationTypeTriggered:
                type = @"triggered";
                break;
            default:
                type = @"unknown";
        }

        [self.commandDelegate sendPluginResult:[CDVPluginResult resultWithStatus:CDVCommandStatus_OK
                                                                 messageAsString:type]
                                    callbackId:command.callbackId];
    }];
}

/**
 * List of notification IDs by type.
 */
- (void) ids:(CDVInvokedUrlCommand*)command
{
    [self.commandDelegate runInBackground:^{
        CDVLocalNotificationType type = NotifcationTypeUnknown;

        switch ([command.arguments[0] intValue]) {
            case 0:
                type = NotifcationTypeAll;
                break;
            case 1:
                type = NotifcationTypeScheduled;
                break;
            case 2:
                type = NotifcationTypeTriggered;
                break;
        }

        [self.commandDelegate sendPluginResult:[CDVPluginResult resultWithStatus:CDVCommandStatus_OK
                                                                  messageAsArray:[self->_center getNotificationIdsByType:type]]
                                    callbackId:command.callbackId];
    }];
}

/**
 * Notification by id.
 * @param command Contains the id of the notification to return.
 */
- (void) notification:(CDVInvokedUrlCommand*)command
{
    [self.commandDelegate runInBackground:^{
        // command.arguments is a list of ids
        NSArray* notifications = [self->_center getNotificationOptionsById:command.arguments];
        
        [self.commandDelegate sendPluginResult:[CDVPluginResult resultWithStatus:CDVCommandStatus_OK
                                                             messageAsDictionary:[notifications firstObject]]
                                    callbackId:command.callbackId];
    }];
}

/**
 * Get notifications by type or ids.
 * @param command Contains the ids of the notifications to return.
 */
- (void) notifications:(CDVInvokedUrlCommand*)command
{
    [self.commandDelegate runInBackground:^{
        CDVLocalNotificationType type = NotifcationTypeUnknown;
        NSArray* notifications;

        switch ([command.arguments[0] intValue]) {
            case 0:
                type = NotifcationTypeAll;
                break;
            case 1:
                type = NotifcationTypeScheduled;
                break;
            case 2:
                type = NotifcationTypeTriggered;
                break;
                
                // Get notifications by ids
            case 3:
                notifications = [self->_center getNotificationOptionsById:command.arguments[1]];
                break;
        }
        
        // Get notifications by type
        if (notifications == nil) {
            notifications = [self->_center getNotificationOptionsByType:type];
        }

        [self.commandDelegate sendPluginResult:[CDVPluginResult resultWithStatus:CDVCommandStatus_OK
                                                                  messageAsArray:notifications]
                                    callbackId:command.callbackId];
    }];
}

/**
 * Check for permission to show notifications.
 */
- (void) hasPermission:(CDVInvokedUrlCommand*)command
{
    [_center getNotificationSettingsWithCompletionHandler:^(UNNotificationSettings* settings) {
        BOOL authorized = settings.authorizationStatus == UNAuthorizationStatusAuthorized;
        BOOL enabled = settings.notificationCenterSetting == UNNotificationSettingEnabled;
        [self execCallback:command arg:authorized && enabled];
    }];
}

/**
 * Request for permission to show notifcations.
 */
- (void) requestPermission:(CDVInvokedUrlCommand*)command
{
    [_center requestAuthorizationWithOptions:(UNAuthorizationOptionBadge | UNAuthorizationOptionSound | UNAuthorizationOptionAlert)
                           completionHandler:^(BOOL granted, NSError* e) {
                               if (e) {
                                   [self reportError:e command:command context:@"requestPermission"];
                               } else {
                                   [self hasPermission:command];
                               }
                           }
    ];
}

/**
 * Register, removes or checks for an action group.
 */
- (void) actions:(CDVInvokedUrlCommand *)command
{
    [self.commandDelegate runInBackground:^{
        NSString* actionGroupId = [command argumentAtIndex:1];

        // The first agrument defines, which method was called
        switch ([command.arguments[0] intValue]) {
            // addActions was called
            case 0: {
                NSArray* actions = [command argumentAtIndex:2];
                [self->_center addActionGroup:[CDVLocalNotificationCategory parse:actions
                                                                      withId:actionGroupId]];
                [self execCallback:command];
                break;
            }
            // removeActions was called
            case 1:
                [self->_center removeActionGroup:actionGroupId];
                [self execCallback:command];
                break;
            // hasActions was called
            case 2:
                [self execCallback:command arg:[self->_center hasActionGroup:actionGroupId]];
                break;
        }
    }];
}

/**
 * Open native settings to enable notifications.
 * In iOS it's not possible to open the notification settings, only the app settings.
 */
- (void) openNotificationSettings:(CDVInvokedUrlCommand*)command
{
    @try {
        [[UIApplication sharedApplication] openURL:[NSURL URLWithString:UIApplicationOpenSettingsURLString]
                                           options:@{}
                                 completionHandler:^(BOOL success) {
            if (success) {
                [self.commandDelegate sendPluginResult:[CDVPluginResult resultWithStatus:CDVCommandStatus_OK]
                                            callbackId:command.callbackId];
            } else {
                [self.commandDelegate sendPluginResult:[CDVPluginResult resultWithStatus:CDVCommandStatus_ERROR]
                                            callbackId:command.callbackId];
            }
        }];
    }
    @catch (NSException *exception) {
        [self.commandDelegate sendPluginResult:[CDVPluginResult resultWithStatus:CDVCommandStatus_ERROR
                                                                 messageAsString:exception.reason]
                                    callbackId:command.callbackId];
    }
}

/**
 * Clear the badge number on the app icon. Called from JavaScript.
 */
- (void) clearBadge:(CDVInvokedUrlCommand*)command
{
    [self clearApplicationIconBadgeNumber];
    [self execCallback:command];
}

#pragma mark -
#pragma mark Private

/**
 * Schedule the local notification.
 */
- (void) processNotifications:(NSArray*)notifications
                     atIndex:(NSUInteger)index
                    updating:(BOOL)updating
                     command:(CDVInvokedUrlCommand*)command
{
    // Skip unknown update IDs, matching the existing API behavior.
    NSMutableDictionary* options = nil;
    while (index < notifications.count) {
        NSDictionary* supplied = notifications[index];
        index++;
        if (updating) {
            UNNotificationRequest* existing = [_center getNotificationWithId:supplied[@"id"]];
            if (!existing) continue;
            options = [existing.content.userInfo mutableCopy];
            [options addEntriesFromDictionary:supplied];
            if (supplied[@"trigger"]) {
                // A replacement trigger defines its own deadline, even if the old one was relative.
                [options removeObjectForKey:@"relativeTriggerDate"];
            } else if (!options[@"relativeTriggerDate"] && options[@"trigger"][@"in"] &&
                       [existing.trigger isKindOfClass:UNTimeIntervalNotificationTrigger.class] && !existing.trigger.repeats) {
                // Older builds stored the interval alone. Ask the existing native
                // trigger for its next date before replacing the request.
                options[@"relativeTriggerDate"] = [(UNTimeIntervalNotificationTrigger*)existing.trigger nextTriggerDate];
            }
            options[@"updatedAt"] = [NSDate date];
        } else {
            options = [supplied mutableCopy];
            [options removeObjectForKey:@"relativeTriggerDate"];
        }
        break;
    }
    if (!options) {
        [self hasPermission:command];
        return;
    }

    CDVLocalNotificationContent* content = [[CDVLocalNotificationContent alloc] initWithOptions:options];
    UNNotificationRequest* request = content.request;
    NSString* event = [request wasUpdated] ? @"update" : @"add";
    NSLog(@"Schedule notification, event=%@, trigger=%@, options=%@", event, request.trigger, options);
    [_center addNotificationRequest:request withCompletionHandler:^(NSError* error) {
        if (error) {
            NSString* context = [NSString stringWithFormat:@"%@ notificationId=%@",
                                 updating ? @"update" : @"schedule", request.identifier];
            [self reportError:error command:command context:context];
            return;
        }
        [self fireEvent:event notification:request];
        [self processNotifications:notifications atIndex:index updating:updating command:command];
    }];
}

/** Log full native diagnostics and send one error result to JavaScript. */
- (void) reportError:(NSError*)error command:(CDVInvokedUrlCommand*)command context:(NSString*)context
{
    NSLog(@"LocalNotification: %@ failed, domain=%@, code=%ld, userInfo=%@",
          context, error.domain, (long)error.code, error.userInfo);
    CDVPluginResult* result = [CDVPluginResult resultWithStatus:CDVCommandStatus_ERROR
                                             messageAsString:error.localizedDescription];
    [self.commandDelegate sendPluginResult:result callbackId:command.callbackId];
}

#pragma mark -
#pragma mark UNUserNotificationCenterDelegate

/**
 * Handle only this plugin's local requests. Other plugins may own remote or
 * local notifications and must retain control of their presentation and events.
 * Accept the original plugin name for notifications scheduled before the fork.
 */
- (BOOL) isPluginNotification:(UNNotificationRequest*)request
{
    if ([request.trigger isKindOfClass:UNPushNotificationTrigger.class]) return NO;
    id meta = request.content.userInfo[@"meta"];
    if (![meta isKindOfClass:NSDictionary.class]) return NO;
    id plugin = meta[@"plugin"];
    return [plugin isEqual:@"cordova-plugin-local-notifications-continued"] ||
           [plugin isEqual:@"cordova-plugin-local-notification"];
}

/**
 * iOS asks for presentation options while the app is in the foreground.
 * Forwarding a foreign request gives the previous delegate responsibility for
 * calling completionHandler. If it has no such method, complete here with no presentation.
 */
- (void) userNotificationCenter:(UNUserNotificationCenter *)center
        willPresentNotification:(UNNotification *)notification
          withCompletionHandler:(void (^)(UNNotificationPresentationOptions))completionHandler
{
    if (![self isPluginNotification:notification.request]) {
        id<UNUserNotificationCenterDelegate> delegate = self.delegate;
        if ([delegate respondsToSelector:_cmd]) {
            [delegate userNotificationCenter:center
                    willPresentNotification:notification
                      withCompletionHandler:completionHandler];
        } else {
            completionHandler(UNNotificationPresentationOptionNone);
        }
        return;
    }

    CDVLocalNotificationOptions* notificationOptions = notification.request.options;
    NSLog(@"Handle notification while app is in foreground: %@", notificationOptions);
    
    if (![notification.request wasUpdated]) {
        [self fireEvent:@"trigger" notification:notification.request];
    }

    // Init to None, if notification should be silent
    UNNotificationPresentationOptions presentationOptions = UNNotificationPresentationOptionNone;
    
    // Notification should not be silent
    if (!notificationOptions.silent) {
        // Default is badge, sound and notification center like in Android
        presentationOptions = UNNotificationPresentationOptionBadge | UNNotificationPresentationOptionSound;
        
        // Display notification always in Notification Center like in Android
        // Only works since iOS 14, UNNotificationPresentationOptionAlert was splitted in
        // UNNotificationPresentationOptionList and UNNotificationPresentationOptionBanner
        if (@available(iOS 14, *)) {
            presentationOptions |= UNNotificationPresentationOptionList;
        }
        
        // Show banner only when option iOSForeground is true, or app is in background
        if (notificationOptions.iOSForeground || !isActive) {
            // UNNotificationPresentationOptionBanner available since iOS 14
            if (@available(iOS 14, *)) {
                presentationOptions |= UNNotificationPresentationOptionBanner;
                
                // iOS older then 14: Show notification as banner and in notification center
            } else {
                #pragma clang diagnostic push
                #pragma clang diagnostic ignored "-Wdeprecated-declarations"
                presentationOptions |= UNNotificationPresentationOptionAlert;
                #pragma clang diagnostic pop
            }
        }
    }

    completionHandler(presentationOptions);
}

/**
 * Forward foreign responses with their completion handler. For a local response,
 * record the launch details and dispatch the Cordova events before completing.
 */
- (void) userNotificationCenter:(UNUserNotificationCenter *)center
 didReceiveNotificationResponse:(UNNotificationResponse *)response
          withCompletionHandler:(void (^)(void))handler
{
    UNNotificationRequest* toast = response.notification.request;

    if (![self isPluginNotification:toast]) {
        id<UNUserNotificationCenterDelegate> delegate = self.delegate;
        if ([delegate respondsToSelector:_cmd]) {
            [delegate userNotificationCenter:center
             didReceiveNotificationResponse:response
                      withCompletionHandler:handler];
        } else {
            handler();
        }
        return;
    }

    NSString* action = response.actionIdentifier;
    NSString* event = action;

    if ([action isEqualToString:UNNotificationDefaultActionIdentifier]) {
        event = @"click";
    } else
    if ([action isEqualToString:UNNotificationDismissActionIdentifier]) {
        event = @"clear";
    }

    if (!deviceready && [event isEqualToString:@"click"]) {
        _launchDetails = @[toast.options.id, event];
    }

    if (![event isEqualToString:@"clear"]) {
        [self fireEvent:@"clear" notification:toast];
    }

    NSMutableDictionary* data = [[NSMutableDictionary alloc] init];

    if ([response isKindOfClass:UNTextInputNotificationResponse.class]) {
        [data setObject:((UNTextInputNotificationResponse*) response).userText
                 forKey:@"text"];
    }

    [self fireEvent:event notification:toast data:data];
    handler();
}

#pragma mark -
#pragma mark Helper

/**
 * Removes the badge number from the app icon.
 */
- (void) clearApplicationIconBadgeNumber
{
    NSLog(@"LocalNotification: clear application badge");
    dispatch_async(dispatch_get_main_queue(), ^{
        [UIApplication sharedApplication].applicationIconBadgeNumber = 0;
    });
}

/**
 * Invokes the callback without any parameter.
 */
- (void) execCallback:(CDVInvokedUrlCommand*)command
{
    [self.commandDelegate sendPluginResult:[CDVPluginResult resultWithStatus:CDVCommandStatus_OK]
                                callbackId:command.callbackId];
}

/**
 * Invokes the callback with a single boolean parameter.
 */
- (void) execCallback:(CDVInvokedUrlCommand*)command arg:(BOOL)arg
{
    [self.commandDelegate sendPluginResult:[CDVPluginResult resultWithStatus:CDVCommandStatus_OK
                                                               messageAsBool:arg]
                                callbackId:command.callbackId];
}

/**
 * Fire general event.
 * @param event The name of the event to fire.
 */
- (void) fireEvent:(NSString*)event
{
    [self fireEvent:event notification:NULL data:[[NSMutableDictionary alloc] init]];
}

/**
 * Fire event for about a local notification.
 * @param event The name of the event to fire.
 * @param notificationRequest The UNNotificationRequest
 */
- (void) fireEvent:(NSString*)event
      notification:(UNNotificationRequest*)notificationRequest
{
    [self fireEvent:event notification:notificationRequest data:[[NSMutableDictionary alloc] init]];
}

/**
 * Fire event for about a local notification.
 * @param event The name of the event to fire.
 * @param notificationRequest The UNNotificationRequest
 * @param data Event object with additional data.
 */
- (void) fireEvent:(NSString*)event
      notification:(UNNotificationRequest*)notificationRequest
              data:(NSMutableDictionary*)data
{
    [data setObject:event forKey:@"event"];
    [data setObject:@(isActive) forKey:@"foreground"];
    [data setObject:@(!deviceready) forKey:@"queued"];
    
    if (notificationRequest) {
        [data setObject:notificationRequest.options.id forKey:@"notification"];
    }

    NSString *params;
    NSString *dataAsJSON = [[NSString alloc] initWithData:[NSJSONSerialization dataWithJSONObject:data
                                                                                          options:0
                                                                                            error:NULL]
                                                 encoding:NSUTF8StringEncoding];
    
    if (notificationRequest) {
        params = [NSString stringWithFormat:@"%@,%@", [notificationRequest encodeToJSON], dataAsJSON];
    } else {
        params = [NSString stringWithFormat:@"%@", dataAsJSON];
    }

    NSString *js = [NSString stringWithFormat:@"cordova.plugins.notification.local.fireEvent('%@', %@)", event, params];
    
    NSLog(@"%@", js);
    
    if (deviceready) {
        [self.commandDelegate evalJs:js];
    } else {
        [self.eventQueue addObject:js];
    }
}

@end

// codebeat:enable[TOO_MANY_FUNCTIONS]
