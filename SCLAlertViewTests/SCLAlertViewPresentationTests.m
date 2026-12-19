//
//  SCLAlertViewPresentationTests.m
//  SCLAlertViewTests
//
//  Created by Diogo Autilio on 9/26/14.
//  Copyright (c) 2014-2016 AnyKey Entertainment. All rights reserved.
//

#import "SCLAlertViewTestHelpers.h"
#import "SCLAlertViewResponder.h"

@interface SCLAlertViewPresentationTests : SCLAlertViewTestCase
@end

@implementation SCLAlertViewPresentationTests

- (void)testDefaultInitializerConfiguresVisibleDefaults
{
    SCLAlertView *alertView = [[SCLAlertView alloc] init];

    XCTAssertNotNil(alertView.labelTitle);
    XCTAssertNotNil(alertView.viewText);
    XCTAssertEqual(alertView.showAnimationType, SCLAlertViewShowAnimationSlideInFromTop);
    XCTAssertEqual(alertView.hideAnimationType, SCLAlertViewHideAnimationFadeOut);
    XCTAssertEqual(alertView.backgroundType, SCLAlertViewBackgroundShadow);
    XCTAssertTrue(alertView.tintTopCircle);
    XCTAssertFalse(alertView.shouldDismissOnTapOutside);
    XCTAssertNil(alertView.view.superview);
}

- (void)testCustomWidthControlsInitialButtonWidth
{
    SCLAlertView *alertView = [[SCLAlertView alloc] initWithWidth:300.0f];

    SCLButton *button = [alertView addButton:@"Continue" actionBlock:^{
    }];

    XCTAssertEqualWithAccuracy(button.frame.size.width, 276.0f, 0.001f);
}

- (void)testFontSettersApplyToExistingLabelsAndFutureButtons
{
    SCLAlertView *alertView = [[SCLAlertView alloc] init];

    [alertView setTitleFontFamily:@"HelveticaNeue-Bold" withSize:24.0f];
    [alertView setBodyTextFontFamily:@"HelveticaNeue-Italic" withSize:16.0f];
    [alertView setButtonsTextFontFamily:@"HelveticaNeue-Light" withSize:18.0f];
    SCLButton *button = [alertView addButton:@"OK" actionBlock:^{
    }];

    XCTAssertEqualWithAccuracy(alertView.labelTitle.font.pointSize, 24.0f, 0.001f);
    XCTAssertEqualObjects(alertView.labelTitle.font.fontName, @"HelveticaNeue-Bold");
    XCTAssertEqualWithAccuracy(alertView.viewText.font.pointSize, 16.0f, 0.001f);
    XCTAssertEqualObjects(alertView.viewText.font.fontName, @"HelveticaNeue-Italic");
    XCTAssertEqualWithAccuracy(button.titleLabel.font.pointSize, 18.0f, 0.001f);
}

- (void)testShowSuccessConfiguresTitleSubtitleVisibilityAndDismissCallback
{
    UIViewController *viewController = [self presentingViewController];
    SCLAlertView *alertView = [[SCLAlertView alloc] init];
    __block NSUInteger dismissCount = 0;
    [alertView alertIsDismissed:^{
        dismissCount += 1;
    }];

    [alertView showSuccess:viewController title:@"Saved" subTitle:@"Done" closeButtonTitle:@"OK" duration:0.0];

    XCTAssertTrue([alertView isVisible]);
    XCTAssertEqualObjects(alertView.labelTitle.text, @"Saved");
    XCTAssertEqualObjects(alertView.viewText.text, @"Done");
    XCTAssertEqual(alertView.parentViewController, viewController);
    XCTAssertEqual([self buttonsInView:alertView.view].count, 1U);

    [alertView hideView];

    XCTAssertEqual(dismissCount, 1U);
}

- (void)testShowWithoutTitleRemovesTitleLabel
{
    SCLAlertView *alertView = [[SCLAlertView alloc] init];

    [alertView showInfo:[self presentingViewController] title:@"  " subTitle:@"Body" closeButtonTitle:nil duration:0.0];

    XCTAssertNil(alertView.labelTitle);
    XCTAssertEqualObjects(alertView.viewText.text, @"Body");

    [alertView hideView];
}

- (void)testShowWithoutSubtitleRemovesBodyText
{
    SCLAlertView *alertView = [[SCLAlertView alloc] init];

    [alertView showWarning:[self presentingViewController] title:@"Warning" subTitle:@"\n" closeButtonTitle:nil duration:0.0];

    XCTAssertEqualObjects(alertView.labelTitle.text, @"Warning");
    XCTAssertNil(alertView.viewText);

    [alertView hideView];
}

- (void)testAttributedFormatBlockIsAppliedWhenShowingSubtitle
{
    SCLAlertView *alertView = [[SCLAlertView alloc] init];
    alertView.attributedFormatBlock = ^NSAttributedString *(NSString *value) {
        return [[NSAttributedString alloc] initWithString:value attributes:@{
            NSForegroundColorAttributeName: UIColor.redColor
        }];
    };

    [alertView showNotice:[self presentingViewController] title:@"Notice" subTitle:@"Body" closeButtonTitle:nil duration:0.0];

    UIColor *color = [alertView.viewText.attributedText attribute:NSForegroundColorAttributeName atIndex:0 effectiveRange:nil];
    XCTAssertEqualObjects(color, UIColor.redColor);

    [alertView hideView];
}

- (void)testButtonFormatBlockIsAppliedDuringShow
{
    SCLAlertView *alertView = [[SCLAlertView alloc] init];
    alertView.buttonFormatBlock = ^NSDictionary *{
        return @{
            @"backgroundColor": UIColor.blackColor,
            @"textColor": UIColor.yellowColor,
            @"borderWidth": @1.0f,
            @"borderColor": UIColor.redColor
        };
    };
    SCLButton *button = [alertView addButton:@"Custom" actionBlock:^{
    }];

    [alertView showQuestion:[self presentingViewController] title:@"Question" subTitle:@"Body" closeButtonTitle:nil duration:0.0];

    XCTAssertEqualObjects(button.defaultBackgroundColor, UIColor.blackColor);
    XCTAssertEqualObjects([button titleColorForState:UIControlStateNormal], UIColor.yellowColor);
    XCTAssertEqualWithAccuracy(button.layer.borderWidth, 1.0f, 0.001f);
    XCTAssertEqual(button.layer.borderColor, UIColor.redColor.CGColor);

    [alertView hideView];
}

- (void)testCompleteButtonFormatBlockIsAppliedToCloseButton
{
    SCLAlertView *alertView = [[SCLAlertView alloc] init];
    alertView.completeButtonFormatBlock = ^NSDictionary *{
        return @{
            @"backgroundColor": UIColor.grayColor,
            @"textColor": UIColor.whiteColor
        };
    };

    [alertView showError:[self presentingViewController] title:@"Error" subTitle:@"Body" closeButtonTitle:@"Close" duration:0.0];

    SCLButton *button = [self buttonsInView:alertView.view].firstObject;
    XCTAssertEqualObjects(button.defaultBackgroundColor, UIColor.grayColor);
    XCTAssertEqualObjects([button titleColorForState:UIControlStateNormal], UIColor.whiteColor);

    [alertView hideView];
}

- (void)testButtonTimerClampsOutOfRangeIndex
{
    SCLAlertView *alertView = [[SCLAlertView alloc] init];
    [alertView addButton:@"OK" actionBlock:^{
    }];
    [alertView addTimerToButtonIndex:NSIntegerMax reverse:YES];

    XCTAssertNoThrow([alertView showSuccess:[self presentingViewController]
                                      title:@"Saved"
                                   subTitle:@"Done"
                           closeButtonTitle:nil
                                   duration:1.0]);
    [alertView hideView];
}

- (void)testButtonTimerBeforeButtonsIsIgnored
{
    SCLAlertView *alertView = [[SCLAlertView alloc] init];

    XCTAssertNoThrow([alertView addTimerToButtonIndex:0 reverse:NO]);
    XCTAssertNoThrow([alertView showSuccess:[self presentingViewController]
                                      title:@"Saved"
                                   subTitle:@"Done"
                           closeButtonTitle:nil
                                   duration:1.0]);
    [alertView hideView];
}

- (void)testBackSwipeIsRestoredWhenRetainedAlertIsDismissed
{
    UIViewController *rootViewController = [self presentingViewController];
    UINavigationController *navigationController = [[UINavigationController alloc] initWithRootViewController:rootViewController];
    [navigationController loadViewIfNeeded];
    UIGestureRecognizer *backSwipe = navigationController.interactivePopGestureRecognizer;
    XCTAssertTrue(backSwipe.enabled);

    // Held strongly, like an app keeping the alert in a property
    SCLAlertView *alertView = [[SCLAlertView alloc] init];
    XCTestExpectation *dismissed = [self expectationWithDescription:@"dismiss animation completed"];
    [alertView alertDismissAnimationIsCompleted:^{
        [dismissed fulfill];
    }];

    [alertView showSuccess:rootViewController title:@"Saved" subTitle:@"Done" closeButtonTitle:nil duration:0.0];
    XCTAssertFalse(backSwipe.enabled);

    [alertView hideView];
    [self waitForExpectationsWithTimeout:2.0 handler:nil];

    XCTAssertTrue(backSwipe.enabled);
    XCTAssertNotNil(alertView);
}

- (void)testBackSwipeStaysOffWhileAlertShownFromDismissBlockIsVisible
{
    UIViewController *rootViewController = [self presentingViewController];
    UINavigationController *navigationController = [[UINavigationController alloc] initWithRootViewController:rootViewController];
    [navigationController loadViewIfNeeded];
    UIGestureRecognizer *backSwipe = navigationController.interactivePopGestureRecognizer;
    id<UIGestureRecognizerDelegate> originalDelegate = backSwipe.delegate;

    SCLAlertView *first = [[SCLAlertView alloc] init];
    SCLAlertView *second = [[SCLAlertView alloc] init];
    XCTestExpectation *firstGone = [self expectationWithDescription:@"first dismiss animation completed"];
    XCTestExpectation *secondGone = [self expectationWithDescription:@"second dismiss animation completed"];
    [first alertIsDismissed:^{
        [second showSuccess:rootViewController title:@"Second" subTitle:@"Body" closeButtonTitle:nil duration:0.0];
    }];
    [first alertDismissAnimationIsCompleted:^{
        [firstGone fulfill];
    }];
    [second alertDismissAnimationIsCompleted:^{
        [secondGone fulfill];
    }];

    [first showSuccess:rootViewController title:@"First" subTitle:@"Body" closeButtonTitle:nil duration:0.0];
    [first hideView];
    [self waitForExpectations:@[firstGone] timeout:2.0];

    XCTAssertFalse(backSwipe.enabled, @"second alert is still visible");
    XCTAssertEqual(backSwipe.delegate, (id)second);

    [second hideView];
    [self waitForExpectations:@[secondGone] timeout:2.0];

    XCTAssertTrue(backSwipe.enabled, @"both alerts are gone");
    XCTAssertEqual(backSwipe.delegate, originalDelegate);
    XCTAssertNotNil(first);
}

- (void)testBackSwipeStaysOffWhileLowerStackedAlertIsVisible
{
    UIViewController *rootViewController = [self presentingViewController];
    UINavigationController *navigationController = [[UINavigationController alloc] initWithRootViewController:rootViewController];
    [navigationController loadViewIfNeeded];
    UIGestureRecognizer *backSwipe = navigationController.interactivePopGestureRecognizer;
    id<UIGestureRecognizerDelegate> originalDelegate = backSwipe.delegate;

    SCLAlertView *lower = [[SCLAlertView alloc] init];
    SCLAlertView *upper = [[SCLAlertView alloc] init];
    XCTestExpectation *upperGone = [self expectationWithDescription:@"upper dismiss animation completed"];
    XCTestExpectation *lowerGone = [self expectationWithDescription:@"lower dismiss animation completed"];
    [upper alertDismissAnimationIsCompleted:^{
        [upperGone fulfill];
    }];
    [lower alertDismissAnimationIsCompleted:^{
        [lowerGone fulfill];
    }];

    [lower showSuccess:rootViewController title:@"Lower" subTitle:@"Body" closeButtonTitle:nil duration:0.0];
    [upper showSuccess:rootViewController title:@"Upper" subTitle:@"Body" closeButtonTitle:nil duration:0.0];

    [upper hideView];
    [self waitForExpectations:@[upperGone] timeout:2.0];
    XCTAssertFalse(backSwipe.enabled, @"lower alert is still visible");
    XCTAssertEqual(backSwipe.delegate, (id)lower);

    [lower hideView];
    [self waitForExpectations:@[lowerGone] timeout:2.0];
    XCTAssertTrue(backSwipe.enabled, @"both alerts are gone");
    XCTAssertEqual(backSwipe.delegate, originalDelegate);
}

- (void)testBackSwipeRestoredWhenLowerStackedAlertIsDismissedFirst
{
    UIViewController *rootViewController = [self presentingViewController];
    UINavigationController *navigationController = [[UINavigationController alloc] initWithRootViewController:rootViewController];
    [navigationController loadViewIfNeeded];
    UIGestureRecognizer *backSwipe = navigationController.interactivePopGestureRecognizer;
    id<UIGestureRecognizerDelegate> originalDelegate = backSwipe.delegate;

    SCLAlertView *lower = [[SCLAlertView alloc] init];
    SCLAlertView *upper = [[SCLAlertView alloc] init];
    XCTestExpectation *lowerGone = [self expectationWithDescription:@"lower dismiss animation completed"];
    XCTestExpectation *upperGone = [self expectationWithDescription:@"upper dismiss animation completed"];
    [lower alertDismissAnimationIsCompleted:^{
        [lowerGone fulfill];
    }];
    [upper alertDismissAnimationIsCompleted:^{
        [upperGone fulfill];
    }];

    [lower showSuccess:rootViewController title:@"Lower" subTitle:@"Body" closeButtonTitle:nil duration:0.0];
    [upper showSuccess:rootViewController title:@"Upper" subTitle:@"Body" closeButtonTitle:nil duration:0.0];

    [lower hideView];
    [self waitForExpectations:@[lowerGone] timeout:2.0];
    XCTAssertFalse(backSwipe.enabled, @"upper alert is still visible");
    XCTAssertEqual(backSwipe.delegate, (id)upper);

    [upper hideView];
    [self waitForExpectations:@[upperGone] timeout:2.0];
    XCTAssertTrue(backSwipe.enabled, @"both alerts are gone");
    XCTAssertEqual(backSwipe.delegate, originalDelegate);
}

- (void)testDurationOfOneAlertDoesNotCancelAnother
{
    XCTestExpectation *dismissed = [self expectationWithDescription:@"first alert auto-dismissed"];
    SCLAlertView *first = [[SCLAlertView alloc] init];
    [first alertIsDismissed:^{
        [dismissed fulfill];
    }];
    SCLAlertView *second = [[SCLAlertView alloc] init];

    [first showSuccess:[self presentingViewController] title:@"First" subTitle:@"Body" closeButtonTitle:nil duration:0.2];
    [second showSuccess:[self presentingViewController] title:@"Second" subTitle:@"Body" closeButtonTitle:nil duration:10.0];

    [self waitForExpectationsWithTimeout:2.0 handler:nil];
    [second hideView];
}

- (void)testButtonTimerOfOneAlertIsNotUsedByAnother
{
    SCLAlertView *first = [[SCLAlertView alloc] init];
    [first addButton:@"OK" actionBlock:^{
    }];
    [first addTimerToButtonIndex:0 reverse:NO];
    SCLAlertView *second = [[SCLAlertView alloc] init];
    SCLButton *button = [second addButton:@"OK" actionBlock:^{
    }];

    [second showSuccess:[self presentingViewController] title:@"Second" subTitle:@"Body" closeButtonTitle:nil duration:5.0];

    XCTAssertNil(button.timer);
    [second hideView];
}

- (void)testLargerIconOnOneAlertDoesNotResizeAnother
{
    SCLAlertView *normal = [[SCLAlertView alloc] init];
    SCLAlertView *large = [[SCLAlertView alloc] init];
    large.useLargerIcon = YES;

    [large viewWillLayoutSubviews];
    [normal viewWillLayoutSubviews];

    UIView *circle = [normal valueForKey:@"circleViewBackground"];
    XCTAssertEqualWithAccuracy(circle.frame.size.height, 62.0f, 0.001f);
}

- (void)testResponderUpdatesAlertAndClosesIt
{
    SCLAlertView *alertView = [[SCLAlertView alloc] init];
    [alertView showSuccess:[self presentingViewController] title:@"Old" subTitle:@"Old body" closeButtonTitle:nil duration:0.0];
    SCLAlertViewResponder *responder = [[SCLAlertViewResponder alloc] init:alertView];

    [responder setTitle:@"New"];
    [responder setSubTitle:@"New body"];

    XCTAssertEqualObjects(alertView.labelTitle.text, @"New");
    XCTAssertEqualObjects(alertView.viewText.text, @"New body");

    [responder close];
    XCTAssertFalse([alertView isVisible]);
}

@end
