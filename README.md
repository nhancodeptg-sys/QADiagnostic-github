# QA Diagnostic (deployment target iOS 17, build bằng SDK mới nhất)

## Cây thư mục
    QADiagnostic/
    ├── project.yml            (XcodeGen sinh ra .xcodeproj)
    ├── App/QADiagnosticApp.swift
    ├── Views/                 Root, Device, Network, Sensors, Notifications, Storage, Permissions, Export
    ├── Services/              DiagnosticLog, Device, Network, Sensor, Permission, Background
    ├── Resources/             Info.plist, QADiagnostic.entitlements, PrivacyInfo.xcprivacy
    ├── ci/                    ExportOptions-development.plist, ExportOptions-adhoc.plist
    └── .github/workflows/ios.yml

## A. Chạy ngay (không cần tài khoản trả phí)
    brew install xcodegen && xcodegen && open QADiagnostic.xcodeproj
Chọn Simulator rồi Run. Simulator không kiểm được đầy đủ cảm biến, haptics, camera, background.
Máy thật: chọn Team (Personal Team miễn phí được), đổi Bundle ID thành của bạn.
Nếu đổi Bundle ID, đổi cả: BackgroundService.id, Info.plist, ExportOptions.

## B. Cần Apple Developer Program (xuất IPA phân phối)
1. Đăng ký App ID, UDID thiết bị, tạo certificate và provisioning profile (Development hoặc Ad Hoc).
2. Xcode: chọn "Any iOS Device" > Product > Archive.
3. Organizer > Distribute App > Debugging (development) hoặc Release Testing (ad hoc) > Export.

Dòng lệnh (sửa YOUR_TEAM_ID / YOUR_PROFILE_NAME trước):

    xcodebuild -project QADiagnostic.xcodeproj -scheme QADiagnostic -destination 'generic/platform=iOS' -archivePath build/QA.xcarchive archive DEVELOPMENT_TEAM=TEAMID -allowProvisioningUpdates
    xcodebuild -exportArchive -archivePath build/QA.xcarchive -exportPath build/ipa -exportOptionsPlist ci/ExportOptions-development.plist

Hai file plist dùng signing thủ công, nên tên profile phải khớp loại (development / ad hoc).

## GitHub Secrets (job adhoc)
BUILD_CERTIFICATE_BASE64 (.p12 Apple Distribution), P12_PASSWORD, PROVISIONING_PROFILE_BASE64 (Ad Hoc),
PROFILE_NAME, TEAM_ID, KEYCHAIN_PASSWORD (tự đặt). Mã hoá: `base64 -i file | pbcopy`.

## Kiểm thử background
Chạy trên máy thật, bấm Schedule, pause debugger rồi gõ trong LLDB (chỉ để debug, không đưa vào code):

    e -l objc -- (void)[[BGTaskScheduler sharedScheduler] _simulateLaunchForTaskWithIdentifier:@"com.example.qadiagnostic.refresh"]

## [VERIFY] trước khi dùng
- BGContinuedProcessingTaskRequest (chưa triển khai).
- Mã lý do trong PrivacyInfo.xcprivacy (85F4.1, 7D9E.1, CA92.1).
- Giá trị method `debugging` / `release-testing`: xem `xcodebuild -help` của bản Xcode đang dùng.
- Phiên bản actions/checkout, upload-artifact mới nhất; hành vi API trên iOS 27.
