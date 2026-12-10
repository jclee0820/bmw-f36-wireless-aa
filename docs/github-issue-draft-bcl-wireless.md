**Title:** [Wireless] F36 / NBTevo_N18032I: wireless AA fails while the BMW companion app (BCL) holds the Bluetooth SPP link. Fixed by unticking "Apps" when re-pairing

### Car / setup
- BMW F36 420d Gran Coupé LCI (2018), NBT Evo ID6, firmware `NBTevo_N18032I`
- 6WB instrument cluster + HUD
- No CarPlay FSC. No extra coding (BimmerCode cannot enter the head unit on this car)
- nbt-aad v1.9.131, installed with the TurboCode installer
- Phone: Samsung Galaxy S25+, My BMW app installed

### Symptom
USB Android Auto worked. Wireless never connected.

### What the log showed
- Wi-Fi Direct was up: `wfd0` on `172.16.222.1:5277`, and the SSID/passphrase were derived correctly (values omitted here).
- The Android Auto SPP service registered fine: `SppUuidRegister(name='AndroidAuto')` → `GapErrorCode=0`.
- Every time the phone opened the Bluetooth serial link, nbt-aad sent the Wi-Fi credentials. The data coming back from the phone was not Android Auto, though. It was a `-----BEGIN PKCS7-----` blob from the BMW companion app, and nbt-aad logged:
  ```
  [Wireless] this Bluetooth serial link is the BMW/Toyota companion app (BCL), not Android Auto
  ```
- In the runs where "Android Auto over USB" was ticked, wireless was disabled. This matches #239.

### Fix that worked
1. iDrive → Mobile devices: delete the phone. Phone: forget the car in Bluetooth, and remove the car from Android Auto → Previously connected cars.
2. In iDrive AA settings: **USB AA off**, **Use WiFi Direct Network on**.
3. Re-pair the phone. On the iDrive service selection, **untick "Apps"** and keep Phone / Audio ticked.
4. Wireless Android Auto connected right away.

### Related
- #37: the reporter said "MyBMW app blocks connection" and that force-stopping it helps. There was no maintainer reply on that point. This report adds the log line above and the "untick Apps" workaround.
- #426: Apps unticked there did **not** fix an SPP-triggered minimize. That is a different symptom from this one.
- install.md already says AAIDrive cannot be running/installed. It may be worth adding a line that the BMW companion app's BT link ("Apps" in pairing) can take the SPP channel that wireless AA needs.

### Side note (6WB HUD)
With `NBT_CLUSTER=6wb` in `nbt-aad.env`, v1.9.131 logs:
```
[KombiNav] NBT_CLUSTER=6wb unknown (j29, g30, 6wa, 6wa-f15, 6wa-f30): cluster arrows disabled
```
So `6wb` is not a valid value yet. I've removed it. Posting this so other 6WB owners don't try it.

### Not yet verified
- Whether it reconnects wirelessly on every cold start.
- What My BMW features are lost by unticking "Apps". Remote services run over the car's own modem, so they should be unaffected.
