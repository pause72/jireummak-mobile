// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'nickname_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(NicknameNotifier)
final nicknameProvider = NicknameNotifierProvider._();

final class NicknameNotifierProvider
    extends $NotifierProvider<NicknameNotifier, NicknameState> {
  NicknameNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'nicknameProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$nicknameNotifierHash();

  @$internal
  @override
  NicknameNotifier create() => NicknameNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NicknameState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NicknameState>(value),
    );
  }
}

String _$nicknameNotifierHash() => r'da93d94a97ae057cc4a06feccfa6686583d05ade';

abstract class _$NicknameNotifier extends $Notifier<NicknameState> {
  NicknameState build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<NicknameState, NicknameState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<NicknameState, NicknameState>,
              NicknameState,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
