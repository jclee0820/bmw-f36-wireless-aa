# Android Auto 턴바이턴 → F36 6WB HUD 표시 타당성 조사

작성일: 2026-12-10 · 대상: F36 420d GC LCI, NBT Evo ID6 `NBTevo_N18032I`, 6WB 계기판 + HUD, nbt-aad v1.9.131, Galaxy S25+

목표: 티맵, 카카오(지도/내비), 네이버 지도를 Android Auto(AA)에서 실행하고 경로를 설정했을 때 HUD에 턴바이턴(TBT) 화살표가 나오게 한다.

---

## 0. 결론 요약

| 경로 | 판정 | 핵심 제약 |
|---|---|---|
| A. nbt-aad가 받는 AA 내비 상태(ch10) → HUD 화살표 | **조건부 가능, 현재 미구현** | nbt-aad에 6WB용 화살표 드라이버가 없음. 6WB HUD 단말이 외부 MOST 클라이언트의 그리기 호출을 받는지 미확인(MINI 6WB에서는 전부 거부됨) |
| B. nbt-aad "Cluster map profile: BMW F-series 6WB HUD"(앱의 계기판용 지도 영상 → HUD) | **시험 가능(v1.9.131에 있음), F시리즈 실차 미검증** | 앱이 AA 계기판 디스플레이를 지원해야 함. 화살표가 아니라 지도 그림. A와 같은 HUD 단말 수락 문제 |
| C. AAIdrive / BMW Connected(ETCH) | **목표 달성 불가** | ETCH 앱 API에 HUD 길안내 쓰기 기능이 확인되지 않음. BCL 링크가 무선 AA 해결책("Apps" 체크 해제)과 충돌. AAIdrive는 개발 종료 |
| D. 폰 앱이 알림 등을 읽어 차로 전송 | **단독으로는 불가, A의 보조 수단으로만 의미** | 전송 채널(ETCH)에 HUD 쓰기가 없고, nbt-aad로 보내려면 nbt-aad 수정 필요. HUD 쓰기는 결국 A와 같은 문제 |
| E. 목적지만 iDrive 순정 내비로 넘김 | **HUD 화살표는 확실히 나옴, 단 목표와 다름** | 경로 계산·안내는 iDrive 순정 내비가 함. 앱의 경로·안내가 아님 |

권장: **A를 목표로 하되, 코드 작성 전에 실차 측정 2건(앱별 ch10 수신 여부, 6WB HUD 단말의 쓰기 수락 여부)을 먼저 한다.** 둘 다 통과해야 6WB 드라이버 개발(업스트림 기여)이 의미가 있다. 두 번째가 실패(ErrorAck)하면 현재 알려진 방법으로는 HUD TBT가 불가능하다고 판단한다.

---

## 1. 전제 교정

- **"NBTevo가 AA 내비 정보를 HUD로 네이티브 전달하는가"라는 질문은 전제가 다르다.** NBT Evo ID6에는 순정 AA가 없다. BMW의 공식 AA 지원은 iDrive 7(OS 7)부터다 [1]. 이 차의 AA는 헤드유닛에 설치한 서드파티 데몬 nbt-aad가 AA 프로토콜을 직접 구현한 것이다 [2]. 따라서 HUD 연동은 "순정 기능을 켜는 일"이 아니라 **nbt-aad가 받은 데이터를 nbt-aad가 직접 HUD 단말에 그리는 일**이다. [신뢰도: 높음]
- iDrive 7 차량에서 구글 지도·Waze 안내가 계기판·HUD에 뜨는 것 [1]은 BMW 순정 AA 수신부가 해 주는 일이며, 이 차에는 해당하지 않는다.
- "카카오지도"는 AA 지원 앱이 **카카오내비**(`com.locnall.KimGiSa`)인지 **카카오맵**인지 구분이 필요하다. 카카오맵이 AA 런처에 나오는지는 확인하지 못했다. 카카오내비는 AA를 지원하고 계기판(보조 화면) 지도도 낸다 [9]. **확인 필요**: 폰 AA 런처에 카카오맵이 보이는지.

---

## 2. 데이터 경로: 폰 → nbt-aad → HUD

```
[폰 내비 앱] --(Car App Library: NavigationManager.updateTrip)--> [AA 호스트(폰)]
      │                                                          │
      │ (계기판 디스플레이 지원 앱: 별도 지도 세션 렌더링)              │ AA 프로토콜
      ▼                                                          ▼
 ch 2 / display 2 H.264 (계기판용 지도 영상)         ch 10 내비 상태 (다음 회전 종류·거리·도로명·차로)
      │                                                          │
      └──────────────► nbt-aad (헤드유닛) ◄───────────────────────┘
                              │
                 MOST HUDTerminal FB 82/00 (F시리즈) / SOME/IP KOMBI (J29)
                              │
                           HUD / 계기판
```

### 2.1 폰 쪽: 앱이 보내는 것

- AA 내비 앱(Car App Library 기반)은 안내 중 `NavigationManager.updateTrip`을 호출하고, 그 정보는 "차량의 계기판과 HUD가 사용할 수 있다"고 공식 문서에 적혀 있다. 차량에 따라 일부만 표시된다 [3]. [신뢰도: 높음]
- 계기판 지도: Car App API Level 6부터 앱이 `androidx.car.app.category.FEATURE_CLUSTER`를 선언하면 계기판 디스플레이에 지도를 그릴 수 있다. 단 "계기판에서 일관되게 표시되는 것은 지도 타일뿐"이며 TBT·ETA는 보장되지 않는다 [3]. [신뢰도: 높음]
- 이 ch10은 nbt-aad 소스 기준으로 `0x8003 NavigationStatus`(ACTIVE/INACTIVE/REROUTING), `0x8006 NavigationState`(회전 종류 `Maneuver.TYPE_*`, 출구 번호·각도, 도로명, 차로), `0x8007 NavigationCurrentPosition`(남은 거리·초), 구형 `0x8004/0x8005 NextTurn(Distance)Event`로 디코딩된다 [4]. 회전 종류가 androidx `Maneuver.TYPE_*`와 같은 번호라는 점은 `updateTrip` 데이터가 ch10으로 변환된다는 정황이다. **확인 필요**: AA 호스트의 변환 규칙 자체는 공개 문서에 없다.

### 2.2 앱별 현황

| 앱 | AA 지원 | AA ch10 TBT 송신 | AA 계기판 지도 | 근거·신뢰도 |
|---|---|---|---|---|
| 티맵 (`com.skt.tmap.ku`) | 있음(2021-04 출시) [10] | **확인 필요**. 현대 CCNC 차에서 AA 티맵 안내가 계기판·HUD에 표시된 사용자 보고 1건(2023-09) [11] | 업데이트 후 AA 지도가 계기판에 보인다는 게시물 제목 확인, 본문은 못 읽음 [12] | 중간~낮음 |
| 카카오내비 | 있음(2018 국내 AA 출시 때부터) [13] | **확인 필요** | **있음**. 카카오 측 답변(2026-11-03)에서 "Android Auto 계기판(보조 화면) 지도"를 언급 [9] | 계기판 지도: 높음 / TBT: 미확인 |
| 카카오맵 | **확인 필요** | 확인 필요 | 확인 필요 | 낮음 |
| 네이버 지도 (`com.nhn.android.nmap`) | 있음 [14] | **확인 필요** | 확인 필요 | 낮음 |

참고(카플레이 쪽, AA 아님): 현대·기아용 Korea Projection 문서는 카플레이에서 "카카오맵·카카오내비·네이버 지도는 그대로, T맵은 연구소 → '카플레이 HUD 연동'을 켜야" 계기판 안내가 나온다고 한다 [5]. 또 "앱마다 보내는 정보가 달라" 같은 길도 그림이 다르고, 카카오내비는 회전 각도를 보내지 않으며 [6], 네이버 지도는 회전교차로 직진을 각도 없이 보낸다고 기록했다 [7]. **AA에서도 앱마다 필드 충실도가 다를 가능성이 높지만, AA 기준 실측 자료는 찾지 못했다.** 프로젝트 문서도 AA 계기판 안내는 실차 미확인이라고 적었다 [6].

> 주의: 국내에서는 구글 지도 자동차 길찾기가 출시되지 않아(2026-12 기준, 기존 검증 보고서 기재) nbt-aad가 실차 검증에 쓴 기준 앱(구글 지도)으로 비교할 수 없다. **확인 필요**.

### 2.3 헤드유닛 쪽: nbt-aad의 현재 구현 (upstream `Sq00ky/Supra-iDrive6-Android-Auto`, 2026-12-06 커밋 `83f2057` 기준)

- **ch10은 항상 광고·수신한다.** 서비스 목록에 `navStatusChannel()`이 무조건 들어가며(`sdr_builder.cpp`), 수신 시 `[AASession] nav status ch10: msg 0x8003 ... guidance ACTIVE` 형태로 로그를 남긴다(0x8003마다, 그 외 50건마다 1회)(`aa_session.cpp`). 따라서 **앱별 송신 여부는 설정 변경 없이 로그만으로 판정 가능**하다. [신뢰도: 높음, 소스 확인]
- **화살표 드라이버(`NBT_CLUSTER`)**: `j29`, `g30`(SOME/IP KOMBI), `6wa`, `6wa-f15`, `6wa-f30`(MOST HUDTerminal 82/00)만 있다. `6wb`는 "no driver yet, nothing is shown"이며, 넣으면 사용자 로그와 같이 `cluster arrows disabled`가 된다(`nav_core.cpp` 601행) [2][8]. [신뢰도: 높음]
- **계기판 지도 영상(`Cluster map profile`)**: v1.9.131에 `BMW F-series 6WB HUD`(고전 HUD 단말의 250×116 교차로 그림 칸)와 `6WB NBT HUD`(NBT 코딩 HUD 단말의 184×89 칸) 두 프로필이 있다. 앱의 계기판 H.264를 하드웨어 디코딩해 MOST 비트맵으로 압축, HUD 단말이 세그먼트마다 ACK한 뒤 표시한다. **순정 HUD 내비 코딩과 등록된 MOST 단말이 필요**하고, 순정 안내 프레임이 활성화되면 전송을 멈춘다. 실차 검증은 J29뿐이다 [2]. [신뢰도: 높음(문서), 동작 여부는 미검증]
- **6WB HUD 단말의 쓰기 수락 여부가 최대 위험**이다. Issue #176(MINI F60, 6WB + HUD, NBT Evo ID6)에서 HUDTerminal(FB 82/00, 노드 0x0101)이 외부 MOST 클라이언트의 모든 호출(CreateInstance, ImageGetSize 등)에 **ErrorAck 0x41**로 응답했고, `NBT_CLUSTER=6wa`+`NBT_HUDTERM=on`으로도 아무것도 표시되지 않았다. 2026-11-10 이후 메인테이너 답변·해결 없음 [8]. 0x41의 MOST 오류 의미(예: "not available" 계열)는 **확인 필요**. BMW 6WB가 MINI 6WB와 같은 동작인지도 **확인 필요**(같은 이슈에 "BMW 6WB도 색만 다르고 비슷해 보인다"는 댓글만 있음).

---

## 3. 대안 경로 검토

### 3.1 AAIdrive / BMW Connected(ETCH, BCL)

- AAIdrive는 BMW Connected Apps 프로토콜(RHMI over ETCH)로 동작하며, 기능은 알림·음악·캘린더·차량 정보·Mapbox 지도(CID 창 안)·**목적지를 순정 내비로 넘기기** 정도다. 계기판에는 음악 목록(`RHMIComponent.InstrumentCluster`)만 쓴다. HUD에 길안내를 쓰는 기능은 README·소스(`app/src/main`)에서 찾지 못했다 [15]. [신뢰도: 중간, "없음"의 증명은 아님]
- README에 "feature-complete, 더 이상 개발하지 않음, 작성자에게 지원 차량 없음"이라고 명시 [15].
- **무선 AA와 충돌**: AAIdrive·My BMW·BMW Connected는 BCL Bluetooth SPP 링크를 쓴다. 이 차의 무선 AA 실패 원인이 바로 그 링크가 AA SPP 자리를 차지한 것이었고, 해결책은 페어링 시 "Apps" 체크 해제였다(저장소 README, `logs/before-fix-nbt-aad.log` 629행 부근). nbt-aad v1.9.131에 공존용 옵션(`NBT_SPP_PEEK_MS`, `NBT_SPP_SILENT_STRIKES`)이 있으나 이 차에서는 해결되지 않았다. nbt-aad install.md도 AAIDrive가 설치·실행 중이면 안 된다고 한다(기존 이슈 초안에 인용). [신뢰도: 높음]
- 판정: **HUD TBT 목적에는 쓸 수 없다.** 쓸 수 있는 것은 3.3의 목적지 넘기기뿐이며 그것도 "Apps" 재활성화가 필요해 무선 AA와 충돌한다.

### 3.2 폰 측 알림·내비 데이터 읽기 후 차로 전송

- 구성: `NotificationListenerService`(또는 접근성 서비스)로 앱의 안내 알림을 읽어 회전 정보 추출 → 차로 전송.
- 제약:
  1. 티맵·카카오내비·네이버 지도가 회전 종류·거리를 알림에 구조적으로 싣는지 **확인 필요**. 텍스트 파싱이면 앱 업데이트마다 깨질 수 있다.
  2. 전송 채널이 ETCH(BMW Connected)이면 3.1과 같이 HUD 쓰기 기능이 없고 무선 AA와 충돌한다.
  3. 전송 채널을 nbt-aad로 하면(폰은 이미 헤드유닛 Wi-Fi Direct 망 `172.16.222.1`에 있음) 기술적으로 가능하나 **nbt-aad에 수신 엔드포인트를 새로 만들어야 한다**. 그리고 HUD에 그리는 부분은 결국 경로 A의 6WB 드라이버가 필요하다.
- 판정: **앱이 ch10을 보내지 않는 경우에만 데이터 원천을 대체하는 보조 수단.** HUD 쓰기 문제는 해결하지 못한다.

### 3.3 목적지를 iDrive 순정 내비로 넘기기

- AAIdrive의 "Android Navigation Intents → 차 내비" 기능 [15], 또는 My BMW의 차량으로 목적지 보내기.
- 순정 내비 안내이므로 6WB HUD에 화살표가 확실히 나온다. 그러나 경로·교통정보는 iDrive 지도 데이터 기준이며 **앱의 안내가 HUD에 뜨는 것이 아니다.** 목표와 다르다.
- AAIdrive 방식은 BCL이 필요(무선 AA 충돌). My BMW 클라우드 전송이 국내 이 차량에서 되는지는 **확인 필요**.
- nbt-aad 쪽 주의: iDrive 순정 경로가 시작되면 nbt-aad 화살표는 양보(쓰기 중단)한다 [2].

---

## 4. 권장 실행 경로

### 1단계: 실측(코드 없음, 정차 상태)

1. **앱별 ch10 수신 확인**: 설정 변경 없이 각 앱(티맵, 카카오내비, 카카오맵이 AA에 있으면 포함, 네이버 지도)으로 경로 안내를 시작하고 주행(또는 실제 이동) 후 로그 저장. 주행해야 앱이 안내를 보낼 수 있다 [5].
   ```sh
   grep -E "nav status ch10" /dev/shmem/nbt-aad.log     # 0x8003 ACTIVE, 0x8006/0x8007(신형) 또는 0x8004/0x8005(구형)
   ```
2. **회전 종류까지 보기(쓰기 없음)**: `nbt-aad.env`에 아래를 넣고 nbt-aad 재시작. `NBT_HUDTERM=log`는 shadow 모드로 MOST에 아무것도 보내지 않는다(`nav_core.cpp` 568행). 로그의 `[KombiNav] WARN type N` / `MAIN type N` 줄로 앱별 회전 종류·거리·초 송신 여부를 표로 만든다.
   ```
   NBT_CLUSTER=6wa
   NBT_HUDTERM=log
   ```
   설정의 "Show navigation in HUD/gauge cluster"가 켜져 있어야 한다. shadow 모드에서 상태 머신 로그가 모두 나오는지는 **확인 필요**.
3. **앱 계기판 지도 지원 확인(폰)**: USB 디버깅 후
   ```sh
   adb shell dumpsys package com.skt.tmap.ku | grep -i "car.app"
   adb shell dumpsys package com.locnall.KimGiSa | grep -i "car.app"
   adb shell dumpsys package com.nhn.android.nmap | grep -i "car.app"
   ```
   `androidx.car.app.category.NAVIGATION` / `FEATURE_CLUSTER` 유무로 Car App Library 사용 여부와 계기판 지도 지원을 판단한다(출력 형식은 **확인 필요**).
4. **경로 B 시험**: 설정 → Cluster & HUD → Cluster map profile을 `BMW F-series 6WB HUD`, `BMW F-series 6WB HUD (NBT layout)`로 각각 바꿔 시험. 로그의 MOST/HUD 응답 줄을 저장.

### 2단계: 6WB HUD 단말 쓰기 수락 판정(정차, 단시간)

- `NBT_CLUSTER=6wa` + `NBT_HUDTERM=on`으로 #176과 같은 조건을 한 번 시험하고 `[HudTerm]` 줄을 저장. 6WA 프로필은 6WB 레이아웃과 다르므로 그림이 맞지 않아도 정상이며, 판정 기준은 **ErrorAck 여부**다.
- 6WB LCD가 간헐적으로 꺼진 이력이 있으므로 정차 상태에서만 한다(기존 검증 보고서).
- 결과 분기:
  - **ErrorAck 0x41** → #176과 같은 차단. 현재 알려진 방법으로는 HUD TBT 불가. 로그(VIN·MAC 마스킹)를 #176에 BMW F36 사례로 추가하고 중단.
  - **정상 Ack** → 3단계 진행.

### 3단계: 6WB 화살표 드라이버(업스트림 기여)

- iDrive 순정 경로 안내 중 MOST 트래픽을 수동 캡처(전송 없음)해 6WB HUD의 핸들·버퍼 크기·호출 순서를 확보 → `hud6wa_profile.hpp`와 같은 6WB 프로필 추가 → shadow 모드 → 정차 실차 → 주행.
- 라이선스: nbt-aad는 PolyForm Noncommercial 1.0.0(소스 헤더). 개인 비상업 사용·기여는 가능하나 배포 조건은 라이선스 원문 **확인 필요**.
- 1단계에서 ch10을 보내지 않는 앱이 있으면 그 앱에 한해 3.2(폰 측 브리지 → nbt-aad 엔드포인트)를 추가 검토.

### 예상 결과

| 항목 | 판단 |
|---|---|
| 기술적으로 가능한 상한 | 다음 회전 종류·거리·도로명(+일부 차로). 지하차도·방면 표시 등은 앱이 보내지 않으므로 불가 [5] |
| 가장 큰 불확실성 | 6WB HUD 단말이 nbt-aad의 쓰기를 받는지(2단계) |
| 두 번째 불확실성 | 국내 3개 앱의 AA ch10 송신 여부와 필드 충실도(1단계) |

---

## 5. 출처

1. BMWBLOG, "BMW Android Auto compatibility" (2021-02-01): AA 공식 지원은 OS 7(iDrive 7), 구글 지도·Waze 방향이 계기판·HUD에 표시. https://www.bmwblog.com/2021/02/01/bmw-android-auto-compatibility/ [신뢰도: 중간~높음]
2. nbt-aad upstream, `milestone-7/readme.md`, `src/cluster/video/README.md`, `src/cluster/nav_core.cpp`, `src/aa_session.cpp`, `src/sdr_builder.cpp` (커밋 `83f2057`, 2026-12-06). https://github.com/Sq00ky/Supra-iDrive6-Android-Auto [신뢰도: 높음, 소스 직접 확인]
3. Android Developers, "Build a navigation app" (updateTrip, 계기판 디스플레이, FEATURE_CLUSTER). https://developer.android.com/training/cars/apps/navigation [신뢰도: 높음]
4. nbt-aad `src/cluster/nav_msg.hpp` (ch10 메시지 정의, opencardev/aasdk 필드 번호 기준). 출처 2와 동일 저장소 [신뢰도: 높음]
5. StopDragon/korea-projection `docs/install-guide.md` (계기판 길안내 한계, 앱별 설정). https://github.com/StopDragon/korea-projection/blob/main/docs/install-guide.md [신뢰도: 중간, 현대·기아·주로 카플레이]
6. korea-projection Releases (v1.7.0 카카오내비 회전 각도 미송신, v1.7.1 AA 계기판 안내 실차 미확인). https://github.com/StopDragon/korea-projection/releases [신뢰도: 중간]
7. korea-projection Issue #647 (네이버 지도 회전교차로 직진 각도 없음, 카플레이). https://github.com/StopDragon/korea-projection/issues/647 [신뢰도: 중간]
8. nbt-aad Issue #176 (MINI F60 6WB HUDTerminal ErrorAck 0x41, 2026-11-10, 미해결). https://github.com/Sq00ky/Supra-iDrive6-Android-Auto/issues/176 [신뢰도: 높음(사실 기록), 원인 미확정]
9. 카카오 데브톡, "Android Auto 계기판 지도 방향·차량 추적 설정 문의" (2026-10-30, 카카오내비 답변 2026-11-03). https://devtalk.kakao.com/t/android-auto/152472 [신뢰도: 높음]
10. 아시아경제, T map Android Auto 출시 (2021-04-08). https://www.asiae.co.kr/en/article/2021040810100150424 [신뢰도: 높음]
11. 루리웹, "현대차 CCNC 네비는 티맵 길안내해도 계기판과 HUD 턴바이턴 지원 되네요" (2023-09-24, 사용자 보고). https://bbs.ruliweb.com/hobby/board/320044/read/379955 [신뢰도: 낮음]
12. 다모앙, "티맵 업데이트 후 차량클러스터에 안드로이드오토 지도가 보이네요" (제목만 확인, 본문 접근 실패). https://damoang.net/car/122540 [신뢰도: 낮음]
13. 아시아경제, 카카오내비 탑재 안드로이드 오토 국내 출시 (2018-07-09). https://view.asiae.co.kr/article/2018070911402476713 [신뢰도: 높음]
14. 머니투데이, 네이버 vs 카카오 안드로이드 오토 맞대결 (2021-06-07). https://www.mt.co.kr/tech/2021/06/07/2021060613213726525 [신뢰도: 중간, 본문 미확인]
15. BimmerGestalt/AAIdrive README·`docs/faq.md`·소스. https://github.com/BimmerGestalt/AAIdrive [신뢰도: 높음(기능 목록), HUD 기능 부재는 검색 기반]

조사하지 못한 것: supramkv.com 개발 스레드(접근 실패), 티맵·네이버 지도 APK 매니페스트(외부 APK 다운로드는 하지 않음, 1단계 3번의 `adb`로 대체), MOST ErrorAck 코드표 원문.

---

## 부록 A. 현재 nbt-aad에서 구글 지도 HUD 화살표가 실제로 나오는가 (2026-12-10 추가)

기준: upstream 커밋 `83f2057`(2026-12-06, v1.9.132 pre-release 노트 포함), PR #420, Issue #176.

### A.1 차종별 상태

| 차종 / 프로필 | 전달 경로 | 실차 확인 | 앱 | 근거 |
|---|---|---|---|---|
| J29 수프라 (`j29`) | SOME/IP KOMBI `BMW.IC.Guidance` `160.48.199.96:30502` | **확인됨**. 데몬 자체로 계기판 + HUD에 화살표·거리·재탐색·지우기·iDrive 경로 양보 확인(2026-11-01). 차로 표시는 테스트 클라이언트로 같은 프레임을 보내 확인, 이후 구글 지도 주행으로도 확인 | 구글 지도 | readme 829행, 1074행 [신뢰도: 높음, 개발자 기록] |
| G30 (`g30`) | J29와 같은 Guidance 드라이버, 같은 엔드포인트 | 소스 주석: "G30 엔드포인트와 상호 운용은 차에서 확인". 화살표가 G30 HUD에 나온 기록은 찾지 못함 | 미기재 | `profiles/guidance.hpp` [신뢰도: 중간] |
| F30 LCI 6WA + HUD (`6wa`, `6wa-f30`, `6wa-f15`) | MOST HUDTerminal FB 82/00 | **사용자 실차 보고 2건**. PR #420 작성자(sabifa)가 2026-12-02 F30 LCI 6WA+HUD에서 원거리 화살표·교차로 그림·차로 확인. araemo(F30 LCI 6WA)가 2026-12-05 v1.9.129에서 "작동한다" 보고. 릴리스 노트는 "작성자들이 F30에서 주행, 이 릴리스 빌드로는 아님" | **앱 이름 미기재** | readme 57~70행, PR #420 [신뢰도: 중간] |
| MINI F60 6WB + HUD | 같은 HUDTerminal에 `6wa`로 시도 | **실패**. 모든 호출에 ErrorAck 0x41, 표시 없음(2026-11-10, 미해결) | - | Issue #176 [신뢰도: 높음] |
| **BMW F 6WB (이 차)** | 드라이버 없음 | **나오지 않음**. `NBT_CLUSTER=6wb`는 `cluster arrows disabled`. 이 차 로그에서 확인 | - | `nav_core.cpp` 601행, `logs/before-fix-nbt-aad.log` 70행 [신뢰도: 높음] |

별도 기능인 "Cluster map profile"(앱의 계기판 지도 영상)은 J29에서 구글 지도의 두 번째 지도가 계기판에 460×237로 표시되는 것이 확인됐다(v1.9.131). F시리즈 6WB HUD 프로필 두 종은 실차 확인 기록이 없다. v1.9.132에서 J29 HUD에 영상 경로의 화살표 표시가 바뀌었으나 "HUD 화살표는 아직 실차 미시험"이라고 적혀 있다(readme 22~28행).

### A.2 판정

- **확인된 사실**: nbt-aad는 구글 지도의 AA 턴바이턴을 J29 수프라의 계기판·HUD에 표시한다(개발자 실차 확인). F30 LCI 6WA HUD에서도 사용자 2명이 동작을 보고했다.
- **미확인**: F30 6WA 보고에 쓴 앱이 구글 지도인지 기재되지 않았다. G30 HUD 화살표 표시 기록이 없다. 6WB 계열에서 성공한 보고는 찾지 못했다.
- **이 차(F36 6WB)에서는 현재 나오지 않는다.** 6WB 드라이버가 없고, 같은 6WB 계열인 MINI F60에서는 HUD 단말이 외부 쓰기를 거부했다.
- **국내 조건**: 구글 지도 자동차 길찾기는 2026-11-29 기사 기준 국내 사용자에게 제공되지 않는다. 구글이 약관을 바꿨지만 출시일은 발표되지 않았다 [16]. 따라서 이 차에서는 구글 지도로 ch10 기준 시험을 할 수 없을 가능성이 높다. 현재 제공 여부는 **확인 필요**(폰에서 목적지 → 운전 경로 → 안내 시작 버튼 유무).

### A.3 접근하지 못한 자료

GitHub 이슈 검색 페이지(robots 차단), Issue #134(가져오기 한도 초과), supramkv.com 개발 스레드(접근 실패). 이 자료에 6WB 성공 사례가 있을 가능성은 배제하지 못한다.

16. 파이낸셜뉴스, "구글, 韓 내비시장 진출 길 열었다… 차량용 앱 약관 손질" (2026-11-29). https://www.fnnews.com/news/202611291807475277 [신뢰도: 중간~높음]

---

## 부록 B. ID6 순정 카플레이 HUD 턴바이턴 구현 사례와 경로 A에 주는 의미 (2026-12-10 추가)

### B.1 무엇이 구현됐나

BMW 펌웨어 업데이트, 코딩, FSC 변경이 아니다. **서드파티 프로젝트**가 헤드유닛 프로세스에 후킹해서 구현했다.

| 프로젝트 | 방식 | 6WB HUD | 실차 확인 | 근거 |
|---|---|---|---|---|
| st1ng/nbtevo-carplay-advanced (ghackt 설치판, 1.5.x) | `mm-ipod` 안의 `librghook.so`가 iPhone의 iAP2 Route Guidance를 받아 공유 메모리에 기록. HMI 플러그인(HmiMain3D 안)이 **자기 DSYSMOSTServer 클라이언트**로 HUDTerminal에 다각형을 직접 그림. 순정 내비가 만든 핸들을 재사용하고, 6WB에서는 82/02(HUD)에도 복사 | 지원(메뉴: BMW 6WB cluster + HUD) | MINI F54, BMW F30(2026-11-21). 6WB+HUD는 원본 문서에 실차 기록 없음 | README, `src/hud.h` [신뢰도: 높음, 소스] |
| PirouetteFlip/bmw-evo-id6-carplay-advanced-6wb (위의 개인 수정판, v1.9 2026-12-10) | 같음. 6WB 칸 번호를 고정값으로 사용 | **지원** | **BMW F33 LCI, NBT Evo ID6, 6WB + HUD, 한국, 네이버지도, 무선 CarPlay** 1대. 계기판·HUD 사진 공개 | README, `findings/cells-6wb.md` [신뢰도: 중간~높음, 1대] |
| andytrofimov/BMW-iDrive6-CarPlay-HUD | iAP2 훅 → SOME/IP KOMBI(nbt-aad 코드 차용) | 해당 없음(G30 Ethernet KOMBI 전용) | G30 1대 | README [신뢰도: 중간] |
| JayJay3071/nbt-android-auto | 구형 NBT(Evo 아님)에서 CarPlay·AA, 6WB 계기판 길안내 | 계기판(82/00). HUD 미기재 | F07, F30 | README [신뢰도: 중간] |

이 차 적용 조건: CarPlay Advanced는 순정 CarPlay 스택(`mm-ipod`)에 붙으므로 **순정 CarPlay가 켜져 있어야 하고 iPhone이 필요**하다. 이 차는 CarPlay FSC가 없다(기존 이슈 초안). FSC 없이 동작하는지는 **확인 필요**. Galaxy 사용 중이므로 이 경로를 그대로 쓰는 것은 목표와 맞지 않는다.

### B.2 6WB HUD 단말에 대해 새로 확인된 사실

- **6WB의 HUD는 HUDTerminal 82/02, 계기판 화면은 82/00**이다. 둘 다 계기판(MOST 장치 0x0101) 안에 있다(PirouetteFlip `findings/cells-6wb.md`, F33 LCI 실측; st1ng `docs/HUD_COLOURS.md`).
- 6WB 핸들은 6WA와 다르다: 길안내 판 0x17(계기판 309×330, HUD 250×116), 글자 0x1A 길 이름 / 0x1B 거리 / 0x1C 단위, 그림판 0x1F/0x20(계기판 221×158). 6WA는 1~6번이다(st1ng `src/hud.h` 주석, PirouetteFlip `findings/cells-6wb.md`).
- 그리기 호출은 82/00 소유자에게 보내는 StartResultAck(op 6)이고, 계기판은 ResultAck(op 0xD)로 답한다. **순정 내비가 만든 인스턴스를 재사용하며 CreateInstance를 하지 않는다**(st1ng `src/hud.h`).
- nbt-aad의 HUDTerminal 코드는 인스턴스를 `kInst = 0x00`(82/00)으로 고정한다(`src/cluster/hudterm.hpp` 44행). 6WB HUD인 82/02로는 화살표를 그리지 않는다.

### B.3 #176(ErrorAck 0x41)에 대한 해석

- #176은 "외부 MOST 클라이언트는 6WB HUDTerminal에 쓸 수 없다"는 근거로 읽혔다. 그러나 CarPlay Advanced도 nbt-aad와 같은 DSYSMOSTServer의 **별도 클라이언트**로 6WB에 그리고, F33 LCI에서는 HUD까지 표시됐다. 따라서 **외부 클라이언트를 일괄 거부하는 것은 아니다.** [신뢰도: 중간~높음]
- #176에서 거부된 호출은 CreateInstance(0x7E20)와 ImageGetSize, 그리고 6WA 프로필(6WA 핸들 1~6, 82/00)이었다. 거부 원인 후보는 (1) 순정 내비가 아닌 클라이언트의 인스턴스 생성, (2) 6WB에 없는 6WA 핸들 사용, (3) MINI 6WB와 BMW 6WB의 차이다. 어느 것인지는 **확인 필요**(추정).
- 결론: 경로 A의 최대 위험이 "불가능 가능성 높음"에서 **"구현 방법이 공개된 기술 문제"로 낮아졌다.** nbt-aad에 6WB 프로필(핸들 0x17/0x1A–0x1C/0x1F–0x20, 82/02 복사, 순정 핸들 재사용)을 추가하면 되는 구조다. 필요한 칸 정보는 위 두 프로젝트에 정리돼 있다.
- 라이선스: st1ng, PirouetteFlip, nbt-aad 모두 PolyForm Noncommercial 1.0.0이다. 개인 비상업 사용은 가능하나 코드 재사용·배포 조건은 원문 **확인 필요**. 구현은 nbt-aad 업스트림 기여 형태가 맞다.

### B.4 권장 경로 수정

4장의 2단계(ErrorAck 시험)는 그대로 하되, 6WA 프로필 대신 **6WB 핸들로 82/00과 82/02에 쓰는 최소 시험**이 판정에 더 맞다. 이를 위해 nbt-aad에 6WB 프로필 초안이 필요하므로, 1단계(앱별 ch10 수신 확인) 후 바로 3단계 설계로 넘어가도 된다.
