# BMW F36 무선 Android Auto (nbt-aad)

BMW F36 차량에서 nbt-aad로 무선 Android Auto를 연결한 과정과 기록을 모은 저장소입니다.

## 차량 / 환경

| 항목 | 값 |
|---|---|
| 차량 | BMW F36 420d Gran Coupé LCI (2018) |
| 헤드유닛 | NBT Evo ID6, 펌웨어 `NBTevo_N18032I` |
| 클러스터 | 6WB + HUD |
| 소프트웨어 | nbt-aad v1.9.131 (TurboCode installer로 설치) |
| 휴대폰 | Samsung Galaxy S25+, My BMW 앱 설치 상태 |

## 증상과 해결

- 증상: USB Android Auto는 동작, 무선은 연결되지 않음.
- 원인(로그 기준): 휴대폰이 연 Bluetooth SPP 링크가 Android Auto가 아니라 BMW 컴패니언 앱(BCL) 링크였음. nbt-aad 로그에 `this Bluetooth serial link is the BMW/Toyota companion app (BCL), not Android Auto` 출력.
- 해결:
  1. iDrive와 휴대폰 양쪽에서 Bluetooth 페어링 삭제, Android Auto의 이전 연결 차량에서도 삭제.
  2. iDrive AA 설정: USB AA 끔, Use WiFi Direct Network 켬.
  3. 재페어링 시 iDrive 서비스 선택 화면에서 **"Apps"(My BMW 앱) 체크 해제**, Phone/Audio는 유지.
  4. 무선 Android Auto 즉시 연결됨.

## 파일

모든 자료는 [`BMW F36 Android Auto 무선 연결 및 HUD 연동/`](BMW%20F36%20Android%20Auto%20무선%20연결%20및%20HUD%20연동/) 폴더에 있습니다. 전체 작업 기록: [`session-record.md`](BMW%20F36%20Android%20Auto%20무선%20연결%20및%20HUD%20연동/session-record.md)


- [`docs/github-issue-draft-bcl-wireless.md`](BMW%20F36%20Android%20Auto%20무선%20연결%20및%20HUD%20연동/docs/github-issue-draft-bcl-wireless.md): upstream nbt-aad 프로젝트에 올릴 GitHub 이슈 초안(영문). upstream 이슈 #37, #426, #239 참조.
- [`logs/before-fix-nbt-aad.log`](BMW%20F36%20Android%20Auto%20무선%20연결%20및%20HUD%20연동/logs/before-fix-nbt-aad.log): 해결 전(무선 연결 실패 상태) nbt-aad v1.9.131 로그, 3,575줄. BCL 판정 로그는 629행 부근. 공개 전 다음 값을 마스킹함: VIN 끝 5자리(SSID 내 `DIRECT-03-BMWXXXXX`), Wi-Fi Direct passphrase, WPS PIN, MAC/BSSID 전체, 휴대폰 Bluetooth 이름.
- [`nbt-6wbhud-kit/`](BMW%20F36%20Android%20Auto%20무선%20연결%20및%20HUD%20연동/nbt-6wbhud-kit/README-ko.md): upstream PR #468 테스트 빌드(v1.9.132-6wbhud) 간편 설치 키트. `prepare-usb.bat`(USB 준비, SHA-256 검증), `connect-hu.bat`(SSH 메뉴), `aa-6wbhud/*.sh`(설치·HUD ON·로그·롤백). `nbt-6wbhud-kit.zip`은 같은 내용의 압축본.
- [`docs/idrive6-aa-verification.html`](BMW%20F36%20Android%20Auto%20무선%20연결%20및%20HUD%20연동/docs/idrive6-aa-verification.html): iDrive 6 Android Auto 관련 기존 문서의 주장 검증 보고서(HTML, 2026-12-08 작성).

## 미검증 (확인 필요)

- 콜드 스타트마다 무선으로 재연결되는지.
- "Apps" 체크 해제로 잃는 My BMW 기능 범위. 원격 서비스는 차량 자체 모뎀을 쓰므로 영향 없을 것으로 추정.
- 6WB 클러스터 턴바이턴 화살표: v1.9.131은 `NBT_CLUSTER=6wb`를 인식하지 않음(로그상 지원값: j29, g30, 6wa, 6wa-f15, 6wa-f30).
- v1.9.132-6wbhud 실차 결과(2026-12-15): 설치·AA 정상, HUD 화살표 미표시, `NBT_HUDTERM=on`에서 거리(m) 표시 위치 어긋남(OFF 비교 미실시). Native Audio OFF(블루투스) 시 HUD에 곡 제목·모드 표시됨.

## 출처

`jclee0820/forpublicofficerinschools`의 `ccr-809491d7-2c7e2x` 브랜치(커밋 `afdccec`, `83e3b23`, `622d08a`, `a89591c`, `d9e68ce`, `6740af9`)에서 옮겨 온 파일입니다.
