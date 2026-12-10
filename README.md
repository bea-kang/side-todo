# Side Todo

연필로 적은 듯한 투명 유리 Todo 앱 (macOS 26+). 하루 단위로 적고, 체크하면 줄이 그어진 뒤 지워집니다.
A see-through, pencil-drawn todo app for macOS 26+. Write per day; check an item and it gets crossed out, then erased.

## 기능 | Features

- 일 단위 할 일, 날짜 이동 (⌘← / ⌘→, 오늘 ⌘T) | Per-day lists with day navigation
- 체크하면 연필 줄 긋기 후 지우개처럼 사라짐 | Pencil strike-through, then an eraser fade
- 완료 기록 보관, 되돌리기 가능 (⌘⇧H) | Completed history with restore
- 못 끝낸 일은 수동으로 넘기기: 오늘 화면의 "지난 할 일 가져오기" 또는 우클릭 "다음 날로 넘기기" | Manual carry-over
- 잉크 색 흰색 또는 검정 | White or black ink
- 하루 한 마디 (한국어, English, 둘 다) | Daily encouraging line
- 항상 위에 띄우기, 메뉴 막대 아이콘 | Always on top, menu bar item
- 데스크톱 위젯 (작게, 중간, 크게), 위젯에서 바로 체크 | Desktop widgets with tap-to-complete

## 빌드 | Build

필요한 것 | Requirements: macOS 26, Xcode 26, [XcodeGen](https://github.com/yonaskolb/XcodeGen)

```bash
brew install xcodegen
```

```bash
cp Configs/Local.xcconfig.example Configs/Local.xcconfig
```

`Configs/Local.xcconfig` 에 Team ID와 번들 ID 접두사를 적어주세요. 무료 Apple ID 팀도 Mac에서는 실행됩니다.
Fill in your Team ID and bundle ID prefix. A free Apple ID team works for running on your own Mac.

```bash
xcodegen generate && open SideTodo.xcodeproj
```

Xcode에서 `SideTodo` 스킴을 선택하고 실행(⌘R)하면 됩니다. 위젯은 데스크톱 우클릭 > 위젯 편집에서 "Side Todo"를 찾아 추가하세요.
Pick the `SideTodo` scheme and run (⌘R). Add the widget from desktop right-click > Edit Widgets.

## 구조 | Layout

| 경로 Path | 내용 Contents |
|---|---|
| `Shared/` | 모델, 저장소, 손그림 도형, 한 마디, 위젯 인텐트 (앱과 위젯 공용) |
| `App/Views/` | 화면 (iOS 버전에서 재사용 예정) |
| `App/macOS/` | Mac 전용: 투명 창, 메뉴 막대 |
| `Widget/` | WidgetKit 위젯 |
| `Resources/` | 아이콘, 폰트 |

## 다음 단계 | Next

- iPhone 앱과 위젯 | iPhone app and widgets
- iCloud 싱크: `SharedStore.makeContainer()` 의 `cloudKitDatabase` 를 `.automatic` 으로 바꾸고 iCloud 기능 추가 (유료 Developer Program 필요)
  iCloud sync: switch `cloudKitDatabase` to `.automatic` and add the iCloud capability (paid Developer Program required)

## 라이선스 | Credits

손글씨 폰트: Nanum Pen Script, SIL Open Font License 1.1 (`Resources/Fonts/OFL.txt`)
Handwriting font: Nanum Pen Script, SIL Open Font License 1.1
