# ChiikawaTV v2.0.0 듀얼 릴리즈 노트 (tvOS 16.6)

한 저장소에서 **두 개의 독립 앱**(Bundle ID 분리)을 동시에 빌드해 Apple TV에 나란히 설치할 수 있습니다.

## 배포 파일
1. **오리지널 버전 (`ChiikawaTV-Original-tvOS16.6.ipa` / `.tipa`)**
   - Bundle ID: `com.sojubada.chiikawatv`
   - 순수 한국어 UI·대사, 4종 캐릭터 + 배경 친구 캐릭터 자율 산책, 간식 먹기, 쓰다듬기, 휴식 알림.
2. **영어 학습 버전 (`ChiikawaTV-English-tvOS16.6.ipa` / `.tipa`)**
   - Bundle ID: `com.sojubada.chiikawatv.english`
   - **100% 영어 UI·대화 + `AVSpeechSynthesizer` 영어 원어민 발음 읽어주기**.
   - **요일(7개)·월(12개) 집중 보강 알고리즘**: 틀리거나 숙련도가 낮은 요일/월 단어에 2.4~4.5배 가중치를 부여해 반복 출제.
   - **초등 3~4학년(9~10세 여아) 맞춤 단어 24종 추가**: 학교(library, recess, notebook), 감정(curious, brave, cheerful), 일상/취미(diary, bracelet, ribbon, melody), 자연(rainbow, butterfly, snowflake).
   - **자연스러운 학습 흐름**: 간식/쓰다듬기 3회마다 미니 퀴즈 자동 등장 + 상단 오늘의 영어 날짜 배너 + `Smart Mix` / `Days & Months` / `Daily Words` 모드 전환.

## 되돌리는 법
- 두 앱의 Bundle ID가 분리되어 있어 서로 덮어쓰지 않습니다. TrollStore에서 개별 삭제·재설치 가능.

## 실기기(Apple TV 4K A15 / tvOS 16.6) 확인 항목
1. 오리지널·영어 버전 2개가 Apple TV 홈 화면에 나란히 설치되는지 확인.
2. 영어 버전에서 `Quiz Time!` 실행 시 4지선다 포커스 이동, `Listen Again` 음성 출력, 오답 시 힌트 및 재출제 동작 확인.
3. 상단 `Days/Months %` 숙련도와 `Stars ★` 카운트가 앱 재실행 후에도 `UserDefaults`에 보존되는지 확인.
