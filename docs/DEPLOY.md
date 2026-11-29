# iOS 배포 (Codemagic → TestFlight)

Mac 없이 Codemagic이 iOS 앱을 빌드해 App Store Connect에 올리고, iPhone의 TestFlight 앱으로 받는다.
설정은 저장소 맨 위 `codemagic.yaml`.

```
v1.0.0 태그 push ──▶ Codemagic: 테스트 → IPA 빌드(서명) → App Store Connect 업로드
                                                         │ 5~30분 처리
                                                         ▼
                                            iPhone TestFlight 앱에서 설치
```

| 항목 | 값 |
|---|---|
| 번들 ID | `com.lunchpick.app` (업로드 후에는 바꿀 수 없음) |
| App Store Connect API 키 (Codemagic) | `maeum_book_asc` — 팀 키라 maeum_book과 같이 쓴다 |
| 배포 인증서 | Apple Distribution (maeum_book과 같은 것) |
| 프로비저닝 프로파일 | `LunchPick AppStore` (이 앱 전용) |

## 처음 한 번만

1. **번들 ID 등록** — Apple Developer → Certificates, Identifiers & Profiles → Identifiers → **+**
   → App IDs → App → Description `LunchPick`, Bundle ID **Explicit** `com.lunchpick.app` → Continue → Register
2. **App Store Connect에 앱 만들기** — 앱 → **+** → 신규 앱
   - 플랫폼 iOS, 이름 `오늘 뭐 먹지` (App Store 전체에서 겹치면 안 됨. 쓰이고 있으면 `오늘 뭐 먹지 - 점심 뽑기` 등)
   - 기본 언어 한국어, 번들 ID `com.lunchpick.app`, SKU `menu-random`, 사용자 액세스 전체 액세스
   - 만든 뒤 **앱 정보 → 일반 정보 → Apple ID**(숫자)를 `codemagic.yaml`의 `APP_STORE_APPLE_ID`에 넣는다
3. **배포 인증서 확인 · 만들기** — 팀에 하나 있으면 모든 앱이 같이 쓴다. 아래 "배포 인증서" 참고
4. **프로비저닝 프로파일** — Apple Developer → Profiles → **+** → Distribution **App Store Connect**
   → App ID `com.lunchpick.app` → 3번의 **Apple Distribution** 인증서 선택 → 이름 `LunchPick AppStore` → Generate
5. **Codemagic에 앱 추가** — Apps → **Add application** → GitHub → `cwi112/menu-random` → Flutter App
   → 설정 방식은 `codemagic.yaml` 사용
6. **프로파일 가져오기** — Codemagic → Teams/Personal Account → **Code signing identities** → iOS provisioning profiles
   → **Fetch profiles** → `LunchPick AppStore` 체크 → reference name `lunchpick_appstore` → Save
7. **웹훅 확인** — 태그 push 소식이 Codemagic에 가야 빌드가 자동으로 시작된다.
   ```powershell
   gh api repos/cwi112/menu-random/hooks --jq '.[].config.url'
   ```
   `api.codemagic.io/hooks/...`가 없으면 Codemagic → 앱 설정 → **Webhooks** → Update webhook
8. **내부 테스터** — App Store Connect → 이 앱 → TestFlight → 내부 테스트 **+** → 그룹 만들고 본인 추가

## 배포 인증서 (Apple Distribution)

앱을 "이 개발자 팀이 만든 것"이라고 서명하는 인증서. **팀에 하나 있으면 모든 앱이 같이 쓰고**, 1년마다 만료된다.
Apple 사이트에서 직접 만들려면 Mac(키체인)으로 요청 파일을 만들어야 하므로, **Codemagic에서 만든다**.

**① 있는지 먼저 확인**
- Codemagic → Teams/Personal Account → **Code signing identities** → **iOS certificates** 탭
  - 종류 `Apple Distribution`, 만료일이 지나지 않은 것이 있으면 → 새로 만들지 않고 그대로 쓴다 (이 앱을 위해 할 일 없음)
- Apple Developer → **Certificates** 목록에서도 같은 인증서(Type `Distribution`)와 만료일이 보인다

**② 없거나 만료됐으면 새로 만들기**
1. Codemagic → Code signing identities → iOS certificates → **Generate certificate**
2. App Store Connect API key: `maeum_book_asc`
3. Certificate type: **Apple Distribution** (Development 아님)
4. Reference name: 알아보기 쉬운 이름 (예: `apple_distribution_2026`)
5. **Generate** → Codemagic이 개인 키와 인증서를 만들어 Apple에 등록하고 목록에 저장한다
6. 만든 인증서의 **Download**로 `.p12` 파일과 비밀번호를 받아 백업
   - 파일: `C:\Users\dnjsd\keys\apple-distribution\` (+ USB · 클라우드 백업)
   - 비밀번호: 비밀번호 관리자에 (파일 · 채팅 · Git에 적지 않는다)

**③ 주의**
- 팀당 배포 인증서 수에 한도가 있다(보통 2~3개). 한도에 걸리면 Apple Developer → Certificates에서 **안 쓰는 것**을 Revoke한 뒤 다시 만든다
- 인증서를 Revoke하거나 새로 만들면, 그 인증서로 만든 프로파일(maeum_book 포함)은 무효가 된다
  → 앱마다 처음 설정 4·6번(프로파일 만들기 · 가져오기)을 새 인증서로 다시 한다
- 이미 App Store에 나간 앱은 인증서가 만료 · 취소돼도 그대로 동작한다. 새 빌드를 올릴 때만 유효한 인증서가 필요하다

## 배포하기 (매번)

1. `pubspec.yaml`의 `version` 앞부분을 올린다 (예: `1.0.0+1` → `1.0.1+2`). 빌드 번호(`+` 뒤)는 Codemagic이 자동으로 맞춰 준다
2. 커밋 · push 후 태그를 붙여 push

   ```powershell
   git tag v1.0.1
   ```
   ```powershell
   git push origin v1.0.1
   ```
3. Codemagic에서 빌드 진행 확인 (약 10~20분). 성공 후 5~30분 지나면 iPhone **TestFlight** 앱에 새 빌드가 뜬다

태그 없이 해 보려면 Codemagic → 앱 → **Start new build** → 워크플로 `iOS TestFlight`, 브랜치 `master`.

## 실패했을 때

| 메시지 | 원인 · 해결 |
|---|---|
| `No matching profiles found for bundle identifier` | 처음 설정 3·4·6번 빠짐. 프로파일을 만들고 Codemagic에 가져온다 |
| `The bundle version must be higher than the previously uploaded version` | 빌드 번호 중복. `APP_STORE_APPLE_ID`를 넣거나 pubspec의 `+` 뒤 숫자를 올린다 |
| `post-processing failed` | `submit_to_testflight: true`인데 TestFlight 테스트 정보가 비어 있음 |
| 태그를 push했는데 빌드가 안 시작됨 | 처음 설정 7번 (웹훅). 이미 push한 태그는 Start new build → Build tag로 수동 실행 |

## 참고

- 이 앱은 iPad도 지원하는 설정이라, **App Store 출시**할 때는 iPad 스크린샷도 필요하다. TestFlight에는 필요 없다
- App Store 출시에는 개인정보 처리방침 URL이 필요하다. (이 앱은 메뉴 목록을 기기 안에만 저장하고 아무것도 수집하지 않음)
- 수출 규정(암호화) 질문은 `Info.plist`의 `ITSAppUsesNonExemptEncryption = false`로 미리 답해 두었다
