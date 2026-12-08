// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wish_item_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(WishItemNotifier)
final wishItemProvider = WishItemNotifierProvider._();

final class WishItemNotifierProvider
    extends $NotifierProvider<WishItemNotifier, AsyncValue<List<WishItem>>> {
  WishItemNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'wishItemProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$wishItemNotifierHash();

  @$internal
  @override
  WishItemNotifier create() => WishItemNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<WishItem>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<List<WishItem>>>(value),
    );
  }
}

String _$wishItemNotifierHash() => r'307d0d22aacc99d3772c7174b7fd95ec9dea7e21';

abstract class _$WishItemNotifier
    extends $Notifier<AsyncValue<List<WishItem>>> {
  AsyncValue<List<WishItem>> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref =
        this.ref
            as $Ref<AsyncValue<List<WishItem>>, AsyncValue<List<WishItem>>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<List<WishItem>>,
                AsyncValue<List<WishItem>>
              >,
              AsyncValue<List<WishItem>>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

@ProviderFor(waitingItems)
final waitingItemsProvider = WaitingItemsProvider._();

final class WaitingItemsProvider
    extends $FunctionalProvider<List<WishItem>, List<WishItem>, List<WishItem>>
    with $Provider<List<WishItem>> {
  WaitingItemsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'waitingItemsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$waitingItemsHash();

  @$internal
  @override
  $ProviderElement<List<WishItem>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<WishItem> create(Ref ref) {
    return waitingItems(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<WishItem> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<WishItem>>(value),
    );
  }
}

String _$waitingItemsHash() => r'0db5824e1f0e4b93141a36d0f8ef82a07240668e';

@ProviderFor(allItems)
final allItemsProvider = AllItemsProvider._();

final class AllItemsProvider
    extends $FunctionalProvider<List<WishItem>, List<WishItem>, List<WishItem>>
    with $Provider<List<WishItem>> {
  AllItemsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'allItemsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$allItemsHash();

  @$internal
  @override
  $ProviderElement<List<WishItem>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<WishItem> create(Ref ref) {
    return allItems(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<WishItem> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<WishItem>>(value),
    );
  }
}

String _$allItemsHash() => r'cb1343f12df33719b19bf94467a3f2a48afc7f66';

@ProviderFor(wishStats)
final wishStatsProvider = WishStatsProvider._();

final class WishStatsProvider
    extends $FunctionalProvider<WishStats, WishStats, WishStats>
    with $Provider<WishStats> {
  WishStatsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'wishStatsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$wishStatsHash();

  @$internal
  @override
  $ProviderElement<WishStats> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  WishStats create(Ref ref) {
    return wishStats(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WishStats value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WishStats>(value),
    );
  }
}

String _$wishStatsHash() => r'f9ea60942ec98e5b4166a7605ef9fec67b9ff0e9';

@ProviderFor(clockTick)
final clockTickProvider = ClockTickProvider._();

final class ClockTickProvider
    extends
        $FunctionalProvider<AsyncValue<DateTime>, DateTime, Stream<DateTime>>
    with $FutureModifier<DateTime>, $StreamProvider<DateTime> {
  ClockTickProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'clockTickProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$clockTickHash();

  @$internal
  @override
  $StreamProviderElement<DateTime> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<DateTime> create(Ref ref) {
    return clockTick(ref);
  }
}

String _$clockTickHash() => r'93252ef83b2838c23cb01d17dc013ed6903cb019';
