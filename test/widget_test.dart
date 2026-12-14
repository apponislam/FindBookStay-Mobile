import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:findbookstay/main.dart';
import 'package:findbookstay/screens/splash/splash_screen.dart';
import 'package:findbookstay/screens/onboarding/onboarding_screen.dart';
import 'package:findbookstay/screens/auth/register_role_screen.dart';
import 'package:findbookstay/screens/auth/register_form_screen.dart';
import 'package:findbookstay/screens/auth/forgot_password_screen.dart';
import 'package:findbookstay/screens/auth/otp_verification_screen.dart';
import 'package:findbookstay/screens/auth/reset_password_screen.dart';
import 'package:findbookstay/screens/auth/sign_in_screen.dart';
import 'package:findbookstay/screens/home/home_screen.dart';
import 'package:findbookstay/core/services/auth_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('App starts with SplashScreen showing logo and tagline', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const ProviderScope(child: FindBookStayApp()));
    await tester.pump(); // Initial frame

    // Verify SplashScreen is loaded
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.text('0% Broker Fee | Stays, Rentals & Turfs'), findsOneWidget);
    expect(find.text('FINDBOOKSTAY'), findsOneWidget);

    // Let the splash timer finish (2.1s) and transition to Onboarding
    await tester.pumpAndSettle(const Duration(milliseconds: 2500));
    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.text('Rent Verified Spaces'), findsOneWidget);
  });

  testWidgets('Navigates across exact onboarding slide sequence (RENT -> BOOK -> SPORTS -> BUY)', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const MaterialApp(home: OnboardingScreen()));
    await tester.pumpAndSettle();

    // 01 / RENT
    expect(find.text('01 / RENT'), findsOneWidget);
    expect(find.text('Rent Verified Spaces'), findsOneWidget);

    // Tap Next -> 02 / BOOK
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('02 / BOOK'), findsOneWidget);
    expect(find.text('Book Stays & Getaways'), findsOneWidget);

    // Tap Next -> 03 / SPORTS
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('03 / SPORTS'), findsOneWidget);
    expect(find.text('Reserve Sports Turfs'), findsOneWidget);

    // Tap Next -> 04 / BUY
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('04 / BUY'), findsOneWidget);
    expect(find.text('Buy Verified Properties'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
  });

  testWidgets('Role Selection Screen allows choosing between Tenant and Host', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: RegisterRoleScreen())));
    await tester.pumpAndSettle();

    expect(find.text('Step 1 of 2'), findsOneWidget);
    expect(find.text('Select your role'), findsOneWidget);
    expect(find.text('Tenant, Guest or Player'), findsOneWidget);
    expect(find.text('Host, Landlord or Turf Owner'), findsOneWidget);

    // Tap Host role card
    await tester.tap(find.text('Host, Landlord or Turf Owner'));
    await tester.pumpAndSettle();

    // Tap Continue
    await tester.tap(find.text('Continue to Sign Up'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Verifies transition to Step 1 of Sign Up
    expect(find.byType(RegisterFormScreen), findsOneWidget);
    expect(find.text('Create your account'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
  });

  testWidgets('Register Form validates required fields across 3 steps', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: RegisterFormScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Tap Continue without inputs
    await tester.tap(find.text('Continue'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Verify Step 1 error badges appear
    expect(find.text('Full name is required'), findsOneWidget);
    expect(find.text('Email address is required'), findsOneWidget);

    // Enter valid Step 1 details
    await tester.enterText(find.byType(TextField).at(0), 'John Doe');
    await tester.enterText(find.byType(TextField).at(1), 'john@example.com');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Tap Continue with valid Step 1 inputs
    await tester.tap(find.text('Continue'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Verify transitioned to Step 2 (Addresses & Referral)
    expect(find.text('Where are you located?'), findsOneWidget);

    // Tap Continue in Step 2
    await tester.tap(find.text('Continue'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Verify transitioned to Step 3 (Security)
    expect(find.text('Secure your account'), findsOneWidget);
    expect(find.text('Create Account'), findsOneWidget);

    // Tap Create Account without entering password and terms
    await tester.tap(find.text('Create Account'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Verify Step 3 error badges appear
    expect(find.text('Password is required'), findsOneWidget);
    expect(find.text('Please accept the Terms to continue'), findsOneWidget);
  });

  testWidgets('Forgot Password and OTP Verification flow', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: ForgotPasswordScreen())));
    await tester.pumpAndSettle();

    expect(find.text('Account Recovery'), findsOneWidget);
    expect(find.text('Forgot your password?'), findsOneWidget);

    // Direct verification of OtpVerificationScreen UI
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: OtpVerificationScreen(
            email: 'test@findbookstay.com',
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(OtpVerificationScreen), findsOneWidget);
    expect(find.text('Enter 6-Digit Code'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (w) => w is RichText && w.text.toPlainText().contains('test@findbookstay.com'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('Reset Password Screen verifies real-time match indicator', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: ResetPasswordScreen(email: 'user@example.com'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Create New Password'), findsOneWidget);

    final textFields = find.byType(TextField);
    expect(textFields, findsNWidgets(2));

    // Enter matching passwords
    await tester.enterText(textFields.at(0), 'Secret123');
    await tester.enterText(textFields.at(1), 'Secret123');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Verify real-time match indicator
    expect(find.text('Passwords match perfectly'), findsOneWidget);
  });

  testWidgets('Bottom navigation handles Guest and Signed-in user states dynamically', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    // Ensure logged out (Guest) state
    await AuthService.instance.signOut();

    await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: HomeScreen())));
    await tester.pumpAndSettle();

    // Verify all 4 bottom navigation tabs, center + button, and Inbox header action exist
    expect(find.text('Explore'), findsOneWidget);
    expect(find.text('Saved'), findsOneWidget);
    expect(find.byKey(const ValueKey('center_radial_menu_button')), findsOneWidget);
    expect(find.text('Bookings'), findsOneWidget);
    expect(find.byTooltip('Inbox'), findsOneWidget);
    expect(find.text('Account'), findsOneWidget); // In guest mode, label is Account

    // 0. Tap Center + button and verify the 4 radial items open around it
    await tester.tap(find.byKey(const ValueKey('center_radial_menu_button')));
    await tester.pumpAndSettle();
    expect(find.text('Rent'), findsOneWidget);
    expect(find.text('Stays'), findsOneWidget);
    expect(find.text('Turfs'), findsOneWidget);
    expect(find.text('Buy'), findsOneWidget);

    // Tap 'Turfs' radial action in Guest mode -> closes radial menu & opens SignInScreen
    // Note: SignInScreen runs a repeating glow animation, so advance fixed frames instead of pumpAndSettle.
    await tester.tap(find.text('Turfs'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.byType(SignInScreen), findsOneWidget);
    // Return back to HomeScreen
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    expect(find.byType(SignInScreen), findsNothing);

    // 1. In Guest mode: Check Saved tab displays guest auth gate
    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    expect(find.text('Save your favorite spots'), findsOneWidget);
    expect(find.text('Sign In to View Wishlist'), findsOneWidget);

    // 2. In Guest mode: Check Bookings tab displays guest auth gate
    await tester.tap(find.text('Bookings'));
    await tester.pumpAndSettle();
    expect(find.text('Manage your reservations'), findsOneWidget);
    expect(find.text('Sign In to View Bookings'), findsOneWidget);

    // 3. In Guest mode: Check Profile / Account tab displays Join hero
    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();
    expect(find.text('Join FindBookStay'), findsOneWidget);

    // 4. Now Sign In user and verify reactive state update
    await AuthService.instance.signIn(name: 'Alex Tan', email: 'alex@findbookstay.com');
    await tester.pumpAndSettle();

    // Bottom bar profile tab now says Profile instead of Account
    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('Alex Tan'), findsOneWidget);
    expect(find.text('Sign Out'), findsOneWidget);

    // 5. In Signed-in mode: Check Saved tab displays empty wishlist
    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    expect(find.text('Saved Wishlist'), findsOneWidget);
    expect(find.text('Your wishlist is empty'), findsOneWidget);

    // 6. In Signed-in mode: Check Bookings tab displays active bookings
    await tester.tap(find.text('Bookings'));
    await tester.pumpAndSettle();
    expect(find.text('My Bookings & Stays'), findsOneWidget);
    expect(find.text('No reservations found'), findsOneWidget);
  });
}
