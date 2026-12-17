# nbt-aad v1.9.132-6wbhud 간편 설치 키트 (PR #468 테스트 빌드)

## PC (한 번)
1. USB 메모리(FAT32)를 꽂고 `prepare-usb.bat` 더블클릭 → 드라이브 문자 입력.
   - 릴리스 파일 3개를 내려받고 SHA-256을 검증한 뒤 USB의 `aa-6wbhud` 폴더에 정리합니다.
   - `.sh` 파일을 메모장으로 열어 저장하지 마세요(줄바꿈이 바뀌면 차에서 실행되지 않습니다).

## 차 (P단, 시동 ON 또는 충전기 연결)
1. USB를 차에 꽂고 ENET 케이블 연결, SSH 접속(비밀번호는 updating.md Step 1).
   ```
   ssh -o HostKeyAlgorithms=+ssh-rsa -m hmac-sha1 root@169.254.199.99
   ```
2. 세 줄 입력:
   ```
   mount -o remount rw /net/hu-omap/fs/sda0
   on -f /net/hu-omap/ /bin/sh
   sh /mnt/umass*/aa-6wbhud/install.sh
   ```
3. iDrive 전원 버튼 30초 → 재부팅. (관찰 모드: HUD에는 아직 아무것도 안 나오는 게 정상)

## 시험 순서
| 단계 | 명령 (위 2번의 앞 두 줄 입력 후) | 이후 |
|---|---|---|
| 1. 관찰 모드 | (설치 직후 상태) | AA 경로 안내 몇 분 → `collect-logs.sh` |
| 2. HUD 출력 ON | `sh /mnt/umass*/aa-6wbhud/hud-on.sh` | 재부팅 → 경로 안내 중 HUD 사진 → `collect-logs.sh` |
| 3. 순정 내비 비교 | — | iDrive 순정 내비 경로 시 HUD가 어느 쪽을 보여주는지 |
| 로그 저장 | `sh /mnt/umass*/aa-6wbhud/collect-logs.sh` | USB의 `aa-logs` 폴더 |
| 되돌리기 | `sh /mnt/umass*/aa-6wbhud/rollback.sh` | 재부팅 → 이전 버전 + 원래 env |

## 주의
- 이 스크립트는 리눅스에서 가짜 경로로만 시험했습니다. 실제 QNX 헤드유닛에서는 아직 실행해 보지 않았습니다.
- 실패하면 오류 메시지에서 멈춥니다. 파일이 이미 옮겨진 뒤라면 `rollback.sh`로 되돌리세요.
- 로그를 공유할 때는 SSID, 비밀번호, VIN이 들어간 줄을 지우세요.

## SSH 도우미 (`connect-hu.bat`)
Bavarian SSH로 SSH를 연 뒤 더블클릭 → 번호 선택 → 비밀번호 입력(화면에 비밀번호가 표시됨).
1 셸 접속 · 2 로그 요약 · 3 로그를 PC로 받기 · 4 로그 USB 저장 · 5 HUD 출력 ON · 6 되돌리기(YES 입력 필요)
