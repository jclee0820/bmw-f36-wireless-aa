# nbt-aad 패치

| 파일 | 내용 | 기준 |
|---|---|---|
| `0001-HUD-opt-in-6WB-windscreen-HUD-profile-on-HUDTerminal.patch` | `NBT_CLUSTER=6wb-hud`: 6WB의 HUD 단말 82/02에 턴바이턴을 그리는 프로필. 기본값은 shadow(로그만) | upstream `Sq00ky/Supra-iDrive6-Android-Auto` `83f2057` |

- upstream 라이선스: PolyForm Noncommercial 1.0.0. 패치는 upstream 파일의 수정본이며 각 파일의 `Required Notice`를 유지한다. 비상업 목적 외 사용 불가.
- 적용: `git am 0001-*.patch`. 호스트 테스트: `make -C milestone-7 check`.
- 실차 시험 절차: [docs/6wb-hud-test-procedure.md](../../docs/6wb-hud-test-procedure.md)
- upstream 영문 설명: 패치 안의 `milestone-7/docs/hud-6wb.md`
