//
//  SCLAlertViewLifecycleTests.m
//  SCLAlertViewTests
//
//  Created by Diogo Autilio on 9/26/14.
//  Copyright (c) 2014-2016 AnyKey Entertainment. All rights reserved.
//

#import "SCLAlertViewTestHelpers.h"
#import "SCLAlertView+WindowResolver.h"
@import AudioToolbox;

@interface SCLAlertViewLifecycleTests : SCLAlertViewTestCase
@end

@implementation SCLAlertViewLifecycleTests

- (void)testUnsupportedCoderInitializerThrows
{
    NSCoder *coder = (NSCoder *)[NSNull null];
    XCTAssertThrows([[SCLAlertView alloc] initWithCoder:coder]);
}

- (void)testInitializersAndStatusBarAccessors
{
    SCLAlertView *widthAlert = [[SCLAlertView alloc] initWithWindowWidth:280.0f];
    SCLAlertView *newWindowAlert = [[SCLAlertView alloc] initWithNewWindowWidth:260.0f];

    widthAlert.statusBarHidden = YES;
    widthAlert.statusBarStyle = UIStatusBarStyleLightContent;

    XCTAssertNotNil(widthAlert.view);
    XCTAssertNotNil(newWindowAlert.view);
    XCTAssertTrue(widthAlert.prefersStatusBarHidden);
    XCTAssertEqual(widthAlert.preferredStatusBarStyle, UIStatusBarStyleLightContent);
    XCTAssertNotNil([SCLAlertView alertWithNewWindow]);
}

- (void)testWindowResolverReturnsResolvedViewOrFallback
{
    UIView *fallback = [[UIView alloc] initWithFrame:CGRectMake(0.0f, 0.0f, 10.0f, 10.0f)];
    UIView *resolved = [SCLAlertView scl_resolveAppViewWithFallback:fallback];

    XCTAssertNotNil(resolved);
}

- (void)testHostApplicationAdoptsSceneLifecycle
{
    NSDictionary *info = NSBundle.mainBundle.infoDictionary;
    NSDictionary *sceneManifest = info[@"UIApplicationSceneManifest"];
    XCTAssertNotNil(sceneManifest);

    NSDictionary *sceneConfigurations = sceneManifest[@"UISceneConfigurations"];
    NSArray<NSDictionary *> *appRoleConfigs = sceneConfigurations[@"UIWindowSceneSessionRoleApplication"];
    XCTAssertGreaterThan(appRoleConfigs.count, 0U);

    NSDictionary *defaultConfig = appRoleConfigs.firstObject;
    XCTAssertEqualObjects(defaultConfig[@"UISceneConfigurationName"], @"Default Configuration");
    XCTAssertEqualObjects(defaultConfig[@"UISceneDelegateClassName"], @"SceneDelegate");
    XCTAssertEqualObjects(defaultConfig[@"UISceneStoryboardFile"], @"Storyboard");

    if (@available(iOS 13.0, *)) {
        UIWindowScene *windowScene = nil;
        for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
            if ([scene isKindOfClass:[UIWindowScene class]]) {
                windowScene = (UIWindowScene *)scene;
                break;
            }
        }
        XCTAssertNotNil(windowScene);
        XCTAssertEqualObjects(NSStringFromClass([windowScene.delegate class]), @"SceneDelegate");
        XCTAssertNotNil([SCLAlertView scl_currentKeyWindow]);
    }
}

- (void)testSoundIsDisposedWhenAlertIsDeallocated
{
    NSURL *soundURL = [NSBundle.mainBundle URLForResource:@"right_answer" withExtension:@"mp3"];
    XCTAssertNotNil(soundURL);
    SystemSoundID soundID = 0;
    __weak SCLAlertView *weakAlert = nil;

    @autoreleasepool {
        SCLAlertView *alertView = [[SCLAlertView alloc] init];
        alertView.soundURL = soundURL;
        soundID = [[alertView valueForKey:@"soundID"] unsignedIntValue];
        weakAlert = alertView;
    }

    XCTAssertNil(weakAlert);
    UInt32 isUISound = 0;
    UInt32 size = sizeof(isUISound);
    OSStatus status = AudioServicesGetProperty(kAudioServicesPropertyIsUISound, sizeof(soundID), &soundID, &size, &isUISound);
    XCTAssertNotEqual(status, noErr, @"sound %u is still allocated after the alert was freed", (unsigned)soundID);
}

@end
