<div align="center">

<img src="https://play-lh.googleusercontent.com/rg4cd8ImucJXNXNtKHImg0rKlXstO0NdETPEDpISHwuiRNpje9GEn7Hcl_ysg_5t_6WLmTDg02poJrLumatALQ=w120-h120" width="80" />

# 지름막

**사기 전에, 72시간.**

충동구매를 막아주는 72시간 보류 습관 앱

[![Google Play](https://img.shields.io/badge/Google_Play-지름막-7C3AED?style=for-the-badge&logo=google-play&logoColor=white)](https://play.google.com/store/apps/details?id=com.pause72.jireummak&hl=ko)
![Platform](https://img.shields.io/badge/Platform-Android-3DDC84?style=for-the-badge&logo=android&logoColor=white)
[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)

<!--
  동적 릴리즈 배지는 레포가 public이고 GitHub Releases에 릴리즈가 1개 이상 있을 때만 표시됩니다.
  릴리즈를 만든 뒤 아래 줄을 위 배지 목록에 추가하세요.
  [![Release](https://img.shields.io/github/v/release/pause72/jireummak?style=for-the-badge&color=7C3AED)](https://github.com/pause72/jireummak/releases)
-->

</div>

---

## 💡 About

사고 싶은 물건이 생기면 바로 결제하지 말고 지름막에 등록하세요.  
**72시간 후에도 여전히 필요하다면**, 그건 진짜 필요한 거예요.

> 지름막은 소비를 **막는** 앱이 아닙니다. 한 번 더 **생각하게** 해주는 앱입니다.

<!--
## 📸 Screenshots

| 홈 | 등록 | 알림 |
|---|---|---|
| <img src="docs/images/home.png" width="220" /> | <img src="docs/images/add.png" width="220" /> | <img src="docs/images/noti.png" width="220" /> |
-->

---

## 🛠 Tech Stack

| Category | Stack |
|---|---|
| Framework | Flutter 3.x / Dart 3.x |
| State Management | [flutter_riverpod](https://pub.dev/packages/flutter_riverpod) + [riverpod_generator](https://pub.dev/packages/riverpod_generator) |
| Navigation | [go_router](https://pub.dev/packages/go_router) |
| Backend | Firebase Auth · Cloud Firestore · Firebase Functions · FastAPI(AI 코칭) |
| Data Modeling | [freezed](https://pub.dev/packages/freezed) + [json_serializable](https://pub.dev/packages/json_serializable) |
| Linting | [riverpod_lint](https://pub.dev/packages/riverpod_lint) + [custom_lint](https://pub.dev/packages/custom_lint) |

---

## AI 구매 코칭 개발 테스트

보류 중인 상품 카드를 눌러 상세 화면을 열고 **AI 코칭 받기**를 선택합니다. 첫 요청에는 사용 동의 화면이 표시됩니다. 기본 질문을 선택하거나 직접 입력해 답변을 받고, 완료된 답변은 같은 상품의 코칭 이력에서 다시 볼 수 있습니다. 응답이 지연됐을 때 **다시 확인**을 누르면 Firestore 상태를 먼저 읽고 필요한 경우 같은 요청 ID로 재시도합니다.

앱 빌드에 `JIREUMMAK_API_BASE_URL`을 지정하면 코칭 진입 버튼이 표시됩니다. Android 에뮬레이터에서 PC의 로컬 API를 쓸 때 명령은 다음과 같습니다.

```powershell
flutter run --dart-define=JIREUMMAK_API_BASE_URL=http://10.0.2.2:8000
```

이때 Flutter의 로그인·데이터 저장 프로젝트와 FastAPI의 `FIREBASE_PROJECT_ID`를 맞춥니다. 기존 앱의 기본 Firebase 설정은 운영 앱용이므로 개발 테스트 시 별도의 개발 앱 설정을 준비합니다. 외부 URL에는 HTTPS가 필요합니다. `JIREUMMAK_AI_POLICY_VERSION`의 기본값은 `1.0`이며 FastAPI의 `AI_POLICY_VERSION`과 일치해야 합니다.

클라우드 연결 없이 HTTP 계약과 동의·답변·재시도 화면을 검증할 수 있습니다.

```powershell
flutter test test/coaching_api_test.dart test/coaching_screen_test.dart
```

## 🏗 Architecture

Feature-first Clean Architecture — 각 feature는 3개의 레이어로 분리됩니다.

```mermaid
flowchart LR
    P["Presentation<br/>(Riverpod)"] --> D["Domain<br/>(Models · Repository interfaces)"]
    DA["Data<br/>(Firebase / Functions)"] --> D
```

- **domain** — 순수 Dart. 외부 의존성 없음. 비즈니스 로직의 계약서.
- **data** — Firebase/Functions 구현체. domain의 repository 인터페이스를 구현.
- **presentation** — UI + Riverpod provider. domain을 통해서만 data에 접근.

---

## 📁 Project Structure

```
jireummak/
├── lib/
│   ├── main.dart                        # ProviderScope + Firebase init
│   ├── firebase_options.dart            # flutterfire CLI 자동 생성
│   ├── app/
│   │   ├── app.dart                     # MaterialApp.router + theme
│   │   └── router.dart                  # GoRouter (Riverpod provider)
│   ├── core/
│   │   ├── constants/
│   │   ├── errors/                      # Typed failure classes
│   │   ├── extensions/                  # Dart extension methods
│   │   ├── theme/                       # Light / Dark ThemeData
│   │   └── utils/
│   ├── features/
│   │   ├── auth/
│   │   │   ├── data/
│   │   │   ├── domain/
│   │   │   └── presentation/
│   │   ├── home/
│   │   │   ├── data/
│   │   │   ├── domain/
│   │   │   └── presentation/
│   │   └── coaching/                    # AI 코칭 API, 화면, 저장 이력
│   └── shared/
│       ├── providers/
│       └── widgets/
├── functions/                           # Firebase Cloud Functions (Node.js)
├── assets/
│   ├── images/
│   └── icons/
├── firebase.json
└── firestore.rules
```

---

## 🚀 Getting Started

### 0. 사전 준비

- [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.x
- [Firebase CLI](https://firebase.google.com/docs/cli) 및 본인의 Firebase 프로젝트 (Auth, Firestore 활성화)

### 1. 패키지 설치

```bash
flutter pub get
```

### 2. Firebase 연결

```bash
# FlutterFire CLI 설치
dart pub global activate flutterfire_cli

# Firebase 연결 (firebase_options.dart 자동 생성)
flutterfire configure
```

### 3. 코드 생성

```bash
# 1회 빌드
dart run build_runner build --delete-conflicting-outputs

# 변경 감지 (개발 중)
dart run build_runner watch --delete-conflicting-outputs
```

### 4. 실행

```bash
flutter run
```

### 5. 릴리즈 빌드 (Android)

```bash
flutter build appbundle --release
```

---

## ➕ Adding a New Feature

```
lib/features/<feature_name>/
├── data/
│   ├── datasources/<feature>_remote_datasource.dart
│   └── repositories/<feature>_repository_impl.dart
├── domain/
│   ├── models/<feature>_model.dart          # @freezed
│   └── repositories/<feature>_repository.dart
└── presentation/
    ├── pages/<feature>_page.dart
    ├── providers/<feature>_provider.dart    # @riverpod
    └── widgets/
```

---

## 📦 Code Generation

> `.g.dart`, `.freezed.dart` 파일은 git에 포함합니다 (CI 빌드 단순화).

| Generated File | Source |
|---|---|
| `*.g.dart` | `@riverpod`, `@JsonSerializable` |
| `*.freezed.dart` | `@freezed` |
| `router.g.dart` | `@riverpod` on GoRouter |

---

<div align="center">

Made with ❤️ by [pause72](https://github.com/pause72)

</div>
