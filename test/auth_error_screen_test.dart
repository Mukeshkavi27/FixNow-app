import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fixnow/features/auth/data/auth_repository.dart';
import 'package:fixnow/features/auth/presentation/auth_error_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('missing profile explains that authentication succeeded',
      (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [
        currentUserProvider.overrideWith((ref) => Stream.value(null)),
      ],
      child: const MaterialApp(home: AuthErrorScreen()),
    ));
    await tester.pumpAndSettle();
    expect(find.textContaining('Your sign-in succeeded'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
    expect(find.text('Sign out'), findsOneWidget);
  });

  testWidgets('retry restarts a failed profile subscription', (tester) async {
    var subscriptions = 0;
    await tester.pumpWidget(ProviderScope(
      overrides: [
        currentUserProvider.overrideWith((ref) {
          subscriptions++;
          return Stream.error(FirebaseException(
            plugin: 'cloud_firestore',
            code: 'unavailable',
            message: 'Internal service details',
          ));
        }),
      ],
      child: const MaterialApp(home: AuthErrorScreen()),
    ));
    await tester.pumpAndSettle();
    expect(find.textContaining('temporarily unavailable'), findsOneWidget);
    expect(find.textContaining('Internal service details'), findsNothing);
    expect(subscriptions, 1);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(subscriptions, 2);
  });
}
