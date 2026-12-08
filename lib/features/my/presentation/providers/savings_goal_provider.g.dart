// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'savings_goal_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(SavingsGoalNotifier)
final savingsGoalProvider = SavingsGoalNotifierProvider._();

final class SavingsGoalNotifierProvider
    extends $NotifierProvider<SavingsGoalNotifier, List<SavingsGoal>> {
  SavingsGoalNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'savingsGoalProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$savingsGoalNotifierHash();

  @$internal
  @override
  SavingsGoalNotifier create() => SavingsGoalNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<SavingsGoal> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<SavingsGoal>>(value),
    );
  }
}

String _$savingsGoalNotifierHash() =>
    r'024a80f649ba01d573c5f06ce13e55c3827556d2';

abstract class _$SavingsGoalNotifier extends $Notifier<List<SavingsGoal>> {
  List<SavingsGoal> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<List<SavingsGoal>, List<SavingsGoal>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<List<SavingsGoal>, List<SavingsGoal>>,
              List<SavingsGoal>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
