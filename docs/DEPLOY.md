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
| 번들 ID | `com.jwi.menuRandom` (업로드 후에는 바꿀 수 없음) |
| App Store Connect API 키 (Codemagic) | `maeum_book_asc` — 팀 키라 maeum_book과 같이 쓴다 |
| 배포 인증서 | Apple Distribution (maeum_book과 같은 것) |
| 프로비저닝 프로파일 | `MenuRandom AppStore` (이 앱 전용) |

## 처음 한 번만

1. **번들 ID 등록** — Apple Developer → Certificates, Identifiers & Profiles → Identifiers → **+**
   → App IDs → App → Description `menu random`, Bundle ID **Explicit** `com.jwi.menuRandom` → Continue → Register
2. **App Store Connect에 앱 만들기** — 앱 → **+** → 신규 앱
   - 플랫폼 iOS, 이름 `오늘 뭐 먹지` (App Store 전체에서 겹치면 안 됨. 쓰이고 있으면 `오늘 뭐 먹지 - 점심 뽑기` 등)
   - 기본 언어 한국어, 번들 ID `com.jwi.menuRandom`, SKU `menu-random`, 사용자 액세스 전체 액세스
   - 만든 뒤 **앱 정보 → 일반 정보 → Apple ID**(숫자)를 `codemagic.yaml`의 `APP_STORE_APPLE_ID`에 넣는다
3. **프로비저닝 프로파일** — Apple Developer → Profiles → **+** → Distribution **App Store Connect**
   → App ID `com.jwi.menuRandom` → 인증서는 기존 **Apple Distribution** 선택 → 이름 `MenuRandom AppStore` → Generate
   - 인증서가 만료돼 목록에 없으면: Codemagic → Code signing identities → iOS certificates → Generate certificate
     (API 키 `maeum_book_asc`, 종류 Apple Distribution) 후 다시. 인증서 파일·비밀번호는 `C:\Users\dnjsd\keys`에 백업
4. **Codemagic에 앱 추가** — Apps → **Add application** → GitHub → `cwi112/menu-random` → Flutter App
   → 설정 방식은 `codemagic.yaml` 사용
5. **프로파일 가져오기** — Codemagic → Teams/Personal Account → **Code signing identities** → iOS provisioning profiles
   → **Fetch profiles** → `MenuRandom AppStore` 체크 → reference name `menu_random_appstore` → Save
6. **웹훅 확인** — 태그 push 소식이 Codemagic에 가야 빌드가 자동으로 시작된다.
   ```powershell
   gh api repos/cwi112/menu-random/hooks --jq '.[].config.url'
   ```
   `api.codemagic.io/hooks/...`가 없으면 Codemagic → 앱 설정 → **Webhooks** → Update webhook
7. **내부 테스터** — App Store Connect → 이 앱 → TestFlight → 내부 테스트 **+** → 그룹 만들고 본인 추가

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
| `No matching profiles found for bundle identifier` | 처음 설정 3·5번 빠짐. 프로파일을 만들고 Codemagic에 가져온다 |
| `The bundle version must be higher than the previously uploaded version` | 빌드 번호 중복. `APP_STORE_APPLE_ID`를 넣거나 pubspec의 `+` 뒤 숫자를 올린다 |
| `post-processing failed` | `submit_to_testflight: true`인데 TestFlight 테스트 정보가 비어 있음 |
| 태그를 push했는데 빌드가 안 시작됨 | 처음 설정 6번 (웹훅). 이미 push한 태그는 Start new build → Build tag로 수동 실행 |

## 참고

- 이 앱은 iPad도 지원하는 설정이라, **App Store 출시**할 때는 iPad 스크린샷도 필요하다. TestFlight에는 필요 없다
- App Store 출시에는 개인정보 처리방침 URL이 필요하다. (이 앱은 메뉴 목록을 기기 안에만 저장하고 아무것도 수집하지 않음)
- 수출 규정(암호화) 질문은 `Info.plist`의 `ITSAppUsesNonExemptEncryption = false`로 미리 답해 두었다
