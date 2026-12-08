// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'community_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(communityPosts)
final communityPostsProvider = CommunityPostsProvider._();

final class CommunityPostsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<CommunityPost>>,
          List<CommunityPost>,
          Stream<List<CommunityPost>>
        >
    with
        $FutureModifier<List<CommunityPost>>,
        $StreamProvider<List<CommunityPost>> {
  CommunityPostsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'communityPostsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$communityPostsHash();

  @$internal
  @override
  $StreamProviderElement<List<CommunityPost>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<CommunityPost>> create(Ref ref) {
    return communityPosts(ref);
  }
}

String _$communityPostsHash() => r'be52ed78a904455f6f49ce123fbb855654e39f20';

@ProviderFor(authorNickname)
final authorNicknameProvider = AuthorNicknameFamily._();

final class AuthorNicknameProvider
    extends $FunctionalProvider<AsyncValue<String>, String, FutureOr<String>>
    with $FutureModifier<String>, $FutureProvider<String> {
  AuthorNicknameProvider._({
    required AuthorNicknameFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'authorNicknameProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$authorNicknameHash();

  @override
  String toString() {
    return r'authorNicknameProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<String> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<String> create(Ref ref) {
    final argument = this.argument as String;
    return authorNickname(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is AuthorNicknameProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$authorNicknameHash() => r'dc0a89fda97d25eed668b76535738eaf195d3272';

final class AuthorNicknameFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<String>, String> {
  AuthorNicknameFamily._()
    : super(
        retry: null,
        name: r'authorNicknameProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  AuthorNicknameProvider call(String uid) =>
      AuthorNicknameProvider._(argument: uid, from: this);

  @override
  String toString() => r'authorNicknameProvider';
}
