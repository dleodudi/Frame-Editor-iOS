# Frame Editor

> Every frame, your way.

SwiftUI 기반의 네이티브 iOS 사진 및 영상 편집 애플리케이션입니다.

별도의 서버 및 외부 라이브러리 없이 Apple의 네이티브 프레임워크를 활용하여 미디어 편집 기능을 구현합니다.

## 프로젝트 소개

Frame Editor는 사진 및 영상 편집 기능을 제공하는 iOS 애플리케이션입니다.

단순한 편집 기능 구현을 넘어 이미지 처리, 영상 처리, GPU 렌더링, 메모리 관리 및 성능 최적화에 대한 이해를 높이는 것을 목표로 합니다.

## 개발 환경

- Platform: iOS 17.0+
- Language: Swift
- UI Framework: SwiftUI
- Architecture: MVVM + Media Engine
- Dependency: Apple Native Frameworks Only

## 기술 스택 (예정)

| Framework | Description |
|---|---|
| SwiftUI | 선언형 UI 및 상태 관리 |
| PhotosUI | 사진 및 영상 불러오기 |
| PhotoKit | 편집 결과 앨범 저장 |
| Core Image | 이미지 필터 및 색상 보정 |
| Core Graphics | 이미지 변환 및 그래픽 처리 |
| AVFoundation | 영상 및 오디오 편집 |
| Core Media | 미디어 시간 및 프레임 관리 |
| Metal / MetalKit | GPU 기반 렌더링 및 이미지 처리 |
| Swift Concurrency | 비동기 처리 및 동시성 관리 |
| FileManager / Codable | 로컬 프로젝트 관리 |
| Instruments | 메모리 및 성능 분석 |

## 주요 기능

### Photo Editor

- [ ] 사진 불러오기
- [ ] 밝기, 대비, 채도 조절
- [ ] 이미지 필터
- [ ] 이미지 자르기 및 회전
- [ ] 원본 및 편집 결과 비교
- [ ] 이미지 내보내기

### Video Editor

- [ ] 영상 불러오기 및 재생
- [ ] 타임라인 및 썸네일 생성
- [ ] 영상 구간 자르기
- [ ] 재생 속도 조절
- [ ] 오디오 조절
- [ ] 영상 필터
- [ ] 영상 내보내기

### Advanced Features

- [ ] 비파괴 편집 (Non-destructive Editing)
- [ ] Undo / Redo
- [ ] 로컬 프로젝트 저장 및 복원
- [ ] 이미지 및 영상 썸네일 캐싱
- [ ] Metal 기반 커스텀 셰이더
- [ ] CPU / GPU 처리 성능 비교
- [ ] 메모리 및 렌더링 최적화

## 개발 목표

- Apple 네이티브 미디어 프레임워크의 동작 원리 이해
- UI와 미디어 처리 엔진의 책임 분리
- 확장 가능하고 유지보수하기 쉬운 아키텍처 설계
- 효율적인 메모리 관리 및 렌더링 성능 최적화
- 단위 테스트를 통한 편집 엔진의 안정성 확보

## Development Status

🚧 Under Development