// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wish_item_repository_impl.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(wishItemRepository)
final wishItemRepositoryProvider = WishItemRepositoryProvider._();

final class WishItemRepositoryProvider
    extends
        $FunctionalProvider<
          WishItemRepository,
          WishItemRepository,
          WishItemRepository
        >
    with $Provider<WishItemRepository> {
  WishItemRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'wishItemRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$wishItemRepositoryHash();

  @$internal
  @override
  $ProviderElement<WishItemRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  WishItemRepository create(Ref ref) {
    return wishItemRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WishItemRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WishItemRepository>(value),
    );
  }
}

String _$wishItemRepositoryHash() =>
    r'4f9bfe7992f81b44e5d41d8da88fa97f47825248';
