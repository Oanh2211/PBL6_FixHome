# 🏠 FIXHOME – ỨNG DỤNG KẾT NỐI KHÁCH HÀNG VỚI KỸ THUẬT VIÊN SỬA CHỮA

**FixHome** là ứng dụng di động được phát triển bằng Flutter, giúp kết nối khách hàng có nhu cầu sửa chữa thiết bị gia đình với đội ngũ kỹ thuật viên. Ứng dụng cung cấp quy trình đặt dịch vụ, tiếp nhận yêu cầu, gửi báo giá, theo dõi tiến độ sửa chữa và đánh giá chất lượng dịch vụ.

---

## 1. GIỚI THIỆU DỰ ÁN

### 1.1. Tổng quan

Hiện nay, khi các thiết bị gia đình như điều hòa, tủ lạnh, máy giặt, máy lọc nước hoặc thiết bị điện nước gặp sự cố, người dùng thường gặp khó khăn trong việc tìm kiếm kỹ thuật viên phù hợp, tham khảo chi phí sửa chữa và theo dõi quá trình thực hiện dịch vụ.

FixHome được xây dựng nhằm giải quyết những vấn đề trên thông qua một nền tảng kết nối trực tiếp giữa khách hàng và kỹ thuật viên.

Ứng dụng cung cấp hai vai trò sử dụng chính:

- **Customer (Khách hàng):** Tìm kiếm dịch vụ, tạo yêu cầu sửa chữa, nhận báo giá và theo dõi đơn hàng.
- **Technician (Kỹ thuật viên):** Quản lý hồ sơ chuyên môn, tiếp nhận yêu cầu, gửi báo giá và thực hiện công việc sửa chữa.

### 1.2. Thông tin dự án

| Thông tin          | Nội dung                           |
| ------------------ | ---------------------------------- |
| Tên dự án          | FixHome                            |
| Loại dự án         | Ứng dụng di động                   |
| Lĩnh vực           | Dịch vụ sửa chữa thiết bị gia đình |
| Nền tảng           | Android                            |
| Framework          | Flutter                            |
| Ngôn ngữ           | Dart                               |
| Kiến trúc tổ chức  | Feature-first Architecture         |
| Quản lý trạng thái | BLoC / Cubit                       |
| Giao tiếp Backend  | RESTful API                        |

### 1.3. Mục tiêu dự án

- Xây dựng nền tảng kết nối khách hàng và kỹ thuật viên sửa chữa.
- Đơn giản hóa quy trình tìm kiếm và đặt dịch vụ sửa chữa.
- Hỗ trợ khách hàng nhận và so sánh báo giá từ kỹ thuật viên.
- Cung cấp khả năng theo dõi tiến độ và vị trí kỹ thuật viên.
- Hỗ trợ kỹ thuật viên quản lý yêu cầu và công việc.
- Xây dựng ứng dụng có cấu trúc rõ ràng, dễ bảo trì và mở rộng.

## 2. CÁC CHỨC NĂNG CHÍNH

FixHome được chia thành hai nhóm chức năng chính tương ứng với hai vai trò Customer và Technician.

### 2.1. Chức năng dành cho khách hàng (Customer)

| Nhóm chức năng      | Mô tả                                           |
| ------------------- | ----------------------------------------------- |
| Đăng ký / Đăng nhập | Tạo tài khoản, đăng nhập và xác thực người dùng |
| Xác thực OTP        | Xác minh tài khoản thông qua mã OTP             |
| Quên mật khẩu       | Hỗ trợ yêu cầu và đặt lại mật khẩu              |
| Danh mục dịch vụ    | Hiển thị danh sách nhóm dịch vụ sửa chữa        |
| Danh sách thiết bị  | Hiển thị thiết bị tương ứng với từng danh mục   |
| Đặt lịch sửa chữa   | Tạo yêu cầu sửa chữa theo từng bước             |
| Cung cấp vị trí     | Chọn địa chỉ và vị trí trên bản đồ              |
| Mô tả sự cố         | Nhập nội dung mô tả và đính kèm hình ảnh, video |
| Nhận báo giá        | Xem thông tin báo giá từ kỹ thuật viên          |
| Theo dõi đơn hàng   | Theo dõi trạng thái xử lý yêu cầu sửa chữa      |
| Theo dõi vị trí     | Xem vị trí kỹ thuật viên trên bản đồ            |
| Trò chuyện          | Trao đổi thông tin với kỹ thuật viên            |
| Nghiệm thu          | Xác nhận kết quả hoàn thành dịch vụ             |
| Đánh giá            | Đánh giá chất lượng dịch vụ                     |
| Thông báo           | Nhận thông báo về hoạt động và đơn hàng         |
| Quản lý tài khoản   | Xem và cập nhật thông tin cá nhân               |

### 2.2. Chức năng dành cho kỹ thuật viên (Technician)

| Nhóm chức năng        | Mô tả                                               |
| --------------------- | --------------------------------------------------- |
| Đăng ký kỹ thuật viên | Tạo tài khoản với vai trò kỹ thuật viên             |
| Hồ sơ cá nhân         | Cập nhật thông tin cá nhân và ảnh đại diện          |
| Xác minh thông tin    | Cung cấp thông tin giấy tờ xác minh                 |
| Khu vực hoạt động     | Khai báo khu vực có thể nhận công việc              |
| Chuyên môn            | Đăng ký và quản lý lĩnh vực sửa chữa                |
| Trạng thái hoạt động  | Bật hoặc tắt trạng thái sẵn sàng nhận việc          |
| Yêu cầu sửa chữa      | Xem danh sách yêu cầu từ khách hàng                 |
| Chi tiết yêu cầu      | Xem mô tả sự cố và thông tin liên quan              |
| Quản lý báo giá       | Gửi, xem và quản lý báo giá                         |
| Quản lý công việc     | Theo dõi danh sách công việc và trạng thái đơn hàng |
| Cập nhật vị trí       | Chia sẻ vị trí phục vụ chức năng theo dõi           |
| Trò chuyện            | Trao đổi với khách hàng                             |
| Thông báo             | Nhận thông báo về yêu cầu và công việc              |
| Tài khoản ngân hàng   | Quản lý thông tin tài khoản ngân hàng               |
| Quản lý tài khoản     | Cập nhật thông tin cá nhân và thiết lập             |

### 2.3. Các chức năng dùng chung

- Xác thực và quản lý phiên đăng nhập.
- Quản lý thông tin người dùng.
- Hiển thị thông báo.
- Hỗ trợ đa ngôn ngữ Việt Nam và tiếng Anh.
- Hiển thị bản đồ và thông tin vị trí.
- Giao tiếp với hệ thống Backend thông qua API.
- Tổ chức các widget và thành phần giao diện dùng chung.

## 3. CÔNG NGHỆ SỬ DỤNG

Dự án sử dụng Flutter và hệ sinh thái thư viện Dart để xây dựng giao diện, quản lý trạng thái, giao tiếp API, xử lý dữ liệu và tích hợp các tính năng bản đồ.

| Nhóm                 | Công nghệ / Thư viện                                        | Vai trò                                 |
| -------------------- | ----------------------------------------------------------- | --------------------------------------- |
| Nền tảng             | Flutter, Dart                                               | Phát triển ứng dụng di động             |
| Quản lý trạng thái   | flutter_bloc, bloc, equatable                               | Quản lý trạng thái và sự kiện           |
| Gọi API              | Dio, Retrofit                                               | Giao tiếp với Backend                   |
| Model và JSON        | Freezed, json_annotation, json_serializable                 | Chuyển đổi và quản lý dữ liệu           |
| Dependency Injection | get_it                                                      | Quản lý và khởi tạo phụ thuộc           |
| Lưu trữ cục bộ       | shared_preferences                                          | Lưu trữ thông tin phiên đăng nhập       |
| Đa ngôn ngữ          | easy_localization                                           | Hỗ trợ nhiều ngôn ngữ                   |
| Bản đồ               | flutter_map, latlong2                                       | Hiển thị bản đồ và tọa độ               |
| Định vị              | geolocator, geocoding                                       | Xác định và chuyển đổi thông tin vị trí |
| Hình ảnh             | image_picker, cached_network_image                          | Chọn và hiển thị hình ảnh               |
| Đồ họa vector        | flutter_svg                                                 | Hiển thị hình ảnh SVG                   |
| Thời gian thực       | stomp_dart_client                                           | Giao tiếp WebSocket/STOMP               |
| Tiện ích             | intl, url_launcher, http                                    | Xử lý định dạng, liên kết và HTTP       |
| Kiểm thử             | flutter_test, integration_test, patrol, allure_flutter_test | Kiểm thử ứng dụng                       |

## 4. KIẾN TRÚC VÀ CẤU TRÚC THƯ MỤC

### 4.1. Kiến trúc dự án

FixHome tổ chức mã nguồn theo hướng **Feature-first Architecture**, trong đó các chức năng được phân chia thành từng module riêng biệt.

Cách tổ chức này giúp các thành phần trong cùng một chức năng được quản lý tập trung, hạn chế sự phụ thuộc không cần thiết giữa các module và hỗ trợ mở rộng ứng dụng.

Dự án sử dụng BLoC/Cubit để quản lý trạng thái giao diện và xử lý luồng sự kiện.

Các thành phần chính:

- **Presentation:** Chứa các màn hình và thành phần giao diện, tiếp nhận thao tác của người dùng.
- **BLoC/Cubit:** Tiếp nhận sự kiện, xử lý logic và phát trạng thái mới cho giao diện.
- **Data / Repository:** Quản lý dữ liệu và kết nối với các nguồn dữ liệu.
- **Network:** Cấu hình Dio, Retrofit và xử lý các yêu cầu API.
- **Core / Common:** Chứa các thành phần dùng chung như lưu trữ, cấu hình và tiện ích.

### 4.2. Cấu trúc thư mục

```text
PBL6_FixHome/
│
├── android/
│
├── assets/
│   ├── images/
│   └── translation/
│
├── lib/
│   ├── main.dart
│   ├── app.dart
│   │
│   ├── common/
│   │   └── network/
│   │       ├── api_constants.dart
│   │       └── dio_client.dart
│   │
│   ├── core/
│   │   └── storage/
│   │
│   └── features/
│       ├── auth/
│       │
│       ├── select_language/
│       │
│       ├── customer/
│       │   ├── home/
│       │   ├── activity/
│       │   ├── chat/
│       │   ├── notification/
│       │   ├── account/
│       │   └── main/
│       │
│       ├── technician/
│       │   ├── home/
│       │   ├── activity/
│       │   ├── register_profile/
│       │   ├── chat/
│       │   ├── notification/
│       │   ├── account/
│       │   └── main/
│       │
│       └── shared/
│           ├── tracking/
│           └── widget/
│
├── test/
│
├── integration_test/
│
├── pubspec.yaml
├── pubspec.lock
└── README.md
```

### 4.3. Vai trò các thư mục

| Thư mục                    | Chức năng                                             |
| -------------------------- | ----------------------------------------------------- |
| `android/`                 | Chứa cấu hình và thành phần dành cho nền tảng Android |
| `assets/`                  | Chứa hình ảnh, tài nguyên và file dịch ngôn ngữ       |
| `lib/common/`              | Chứa các thành phần dùng chung                        |
| `lib/common/network/`      | Quản lý cấu hình và kết nối API                       |
| `lib/core/`                | Chứa các thành phần nền tảng của ứng dụng             |
| `lib/features/auth/`       | Xử lý xác thực tài khoản                              |
| `lib/features/customer/`   | Các chức năng dành cho khách hàng                     |
| `lib/features/technician/` | Các chức năng dành cho kỹ thuật viên                  |
| `lib/features/shared/`     | Các thành phần được sử dụng chung giữa hai vai trò    |
| `test/`                    | Chứa các bài kiểm thử                                 |
| `integration_test/`        | Chứa các bài kiểm thử tích hợp                        |

## 5. YÊU CẦU MÔI TRƯỜNG VÀ CÀI ĐẶT

### 5.1. Yêu cầu môi trường

Để chạy dự án, cần chuẩn bị:

- Flutter SDK tương thích với phiên bản khai báo trong `pubspec.yaml`.
- Dart SDK với constraint `^3.12.2`.
- Android Studio hoặc Visual Studio Code.
- Android SDK.
- Android Emulator hoặc thiết bị Android thật.
- Git để quản lý mã nguồn.
- Kết nối Internet để giao tiếp với Backend API.

### 5.2. Clone dự án

Mở Terminal hoặc Command Prompt và chạy:

```bash
git clone https://github.com/Oanh2211/PBL6_FixHome.git
```

### 5.3. Di chuyển vào thư mục dự án

```bash
cd PBL6_FixHome
```

### 5.4. Cài đặt dependencies

```bash
flutter pub get
```

Lệnh này sẽ tải và cài đặt các thư viện được khai báo trong `pubspec.yaml`.

### 5.5. Sinh mã nguồn tự động

Dự án sử dụng Freezed, Retrofit và json_serializable để hỗ trợ sinh mã nguồn.

Chạy lệnh:

```bash
dart run build_runner build --delete-conflicting-outputs
```

### 5.6. Kiểm tra thiết bị

```bash
flutter devices
```

Nếu sử dụng Android Emulator, hãy khởi động máy ảo trước khi chạy ứng dụng.

### 5.7. Chạy ứng dụng

```bash
flutter run
```

Sau khi hoàn tất, ứng dụng FixHome sẽ được cài đặt và khởi chạy trên thiết bị đã chọn.

## 6. CẤU HÌNH VÀ TÍCH HỢP API

### 6.1. Kết nối Backend

Ứng dụng FixHome sử dụng RESTful API để trao đổi dữ liệu với hệ thống Backend.

**Base URL hiện tại:**

```text
https://fixhome-api-gateway.onrender.com/api/v1
```

File quản lý địa chỉ API:

```text
lib/common/network/api_constants.dart
```

### 6.2. Cấu hình Dio Client

Dio Client được quản lý tại:

```text
lib/common/network/dio_client.dart
```

Thành phần này đảm nhiệm:

- Cấu hình Base URL.
- Thiết lập thời gian chờ kết nối và phản hồi.
- Cấu hình Header cho các request.
- Gửi yêu cầu HTTP đến Backend.
- Xử lý phản hồi và lỗi từ API.
- Tự động đính kèm Bearer Token khi cần xác thực.
- Hỗ trợ bỏ qua xác thực đối với những request được cấu hình `skipAuth`.

### 6.3. Quản lý xác thực

Ứng dụng sử dụng cơ chế xác thực bằng Access Token và Refresh Token.

Các thông tin phiên đăng nhập được lưu trữ cục bộ thông qua `shared_preferences`.

Quy trình tổng quát:

1. Người dùng thực hiện đăng nhập.
2. Ứng dụng gửi thông tin đăng nhập đến Backend.
3. Backend trả về thông tin xác thực.
4. Ứng dụng lưu trữ token.
5. Các request cần xác thực sử dụng Bearer Token trong Header.
6. Khi đăng xuất, ứng dụng xử lý thông tin phiên đăng nhập cục bộ.

### 6.4. Giao tiếp thời gian thực

Dự án sử dụng `stomp_dart_client` để hỗ trợ giao tiếp WebSocket/STOMP cho các chức năng cần cập nhật dữ liệu theo thời gian thực.

Một số chức năng liên quan:

- Theo dõi vị trí trong quá trình thực hiện dịch vụ.
- Trao đổi dữ liệu giữa các bên.
- Cập nhật thông tin liên quan đến hoạt động của đơn hàng.

### 6.5. Bản đồ và định vị

Các thư viện được sử dụng:

- `flutter_map`: Hiển thị bản đồ.
- `latlong2`: Xử lý tọa độ địa lý.
- `geolocator`: Hỗ trợ xác định vị trí thiết bị.
- `geocoding`: Chuyển đổi thông tin địa chỉ và tọa độ.

Các chức năng liên quan bao gồm chọn vị trí sửa chữa, xác định vị trí và theo dõi quá trình di chuyển của kỹ thuật viên.

## 7. KIỂM THỬ VÀ KIỂM TRA CHẤT LƯỢNG

Dự án sử dụng các công cụ kiểm thử của Flutter và một số thư viện hỗ trợ kiểm thử tự động.

### 7.1. Công cụ kiểm thử

| Công cụ             | Mục đích                                       |
| ------------------- | ---------------------------------------------- |
| flutter_test        | Kiểm thử các thành phần và chức năng           |
| integration_test    | Kiểm thử tích hợp ứng dụng                     |
| patrol              | Hỗ trợ kiểm thử tự động giao diện và tương tác |
| allure_flutter_test | Hỗ trợ báo cáo kết quả kiểm thử                |

### 7.2. Chạy Unit Test và Widget Test

```bash
flutter test
```

### 7.3. Kiểm tra mã nguồn

```bash
flutter analyze
```

Lệnh này giúp phát hiện các vấn đề về cú pháp, kiểu dữ liệu và các cảnh báo trong mã nguồn Dart.

### 7.4. Kiểm thử tích hợp

```bash
flutter test integration_test
```

Lưu ý: Một số bài kiểm thử tích hợp cần thiết bị Android hoặc Emulator đang hoạt động.

### 7.5. Các nhóm chức năng cần kiểm thử

- Đăng ký, đăng nhập và xác thực OTP.
- Quên mật khẩu và đặt lại mật khẩu.
- Phân quyền và điều hướng theo vai trò.
- Tìm kiếm danh mục và thiết bị.
- Tạo yêu cầu sửa chữa.
- Gửi và xem báo giá.
- Theo dõi trạng thái đơn hàng.
- Theo dõi vị trí kỹ thuật viên.
- Trò chuyện và nhận thông báo.
- Quản lý hồ sơ khách hàng và kỹ thuật viên.

## 8. BUILD VÀ TRIỂN KHAI ỨNG DỤNG

### 8.1. Build APK Debug

```bash
flutter build apk --debug
```

### 8.2. Build APK Release

```bash
flutter build apk --release
```

Sau khi build thành công, file APK được tạo tại:

```text
build/app/outputs/flutter-apk/app-release.apk
```

### 8.3. Build APK theo từng kiến trúc thiết bị

```bash
flutter build apk --split-per-abi
```

Lệnh này tạo các file APK riêng cho những kiến trúc CPU được Flutter hỗ trợ.

### 8.4. Build App Bundle

Nếu cần chuẩn bị gói ứng dụng Android để phát hành thông qua Google Play:

```bash
flutter build appbundle --release
```

File App Bundle được tạo tại:

```text
build/app/outputs/bundle/release/app-release.aab
```

### 8.5. Cài đặt APK lên thiết bị

Có thể sử dụng ADB để cài đặt APK:

```bash
adb install build/app/outputs/flutter-apk/app-release.apk
```

### 8.6. Một số lệnh hữu ích

```bash
flutter clean
flutter pub get
flutter analyze
flutter test
flutter run
```

## 9. ĐỊNH HƯỚNG PHÁT TRIỂN

Trong các giai đoạn tiếp theo, dự án FixHome có thể được tiếp tục hoàn thiện theo những hướng sau:

### 9.1. Nâng cao trải nghiệm người dùng

- Tối ưu giao diện trên nhiều kích thước màn hình.
- Cải thiện khả năng điều hướng giữa các chức năng.
- Tối ưu tốc độ tải dữ liệu và hiển thị hình ảnh.
- Hoàn thiện trải nghiệm sử dụng cho cả hai vai trò.

### 9.2. Hoàn thiện chức năng quản lý dịch vụ

- Mở rộng khả năng tìm kiếm và lọc kỹ thuật viên.
- Cải thiện quy trình tiếp nhận và xử lý yêu cầu.
- Hoàn thiện quy trình báo giá và xác nhận dịch vụ.
- Tăng cường khả năng quản lý lịch sử sửa chữa.

### 9.3. Nâng cao khả năng cập nhật thời gian thực

- Tối ưu quá trình đồng bộ trạng thái đơn hàng.
- Cải thiện chức năng theo dõi vị trí kỹ thuật viên.
- Hoàn thiện hệ thống thông báo.
- Nâng cao trải nghiệm trò chuyện giữa khách hàng và kỹ thuật viên.

### 9.4. Tối ưu chất lượng phần mềm

- Bổ sung các trường hợp kiểm thử.
- Tăng độ bao phủ kiểm thử cho những chức năng quan trọng.
- Tối ưu hiệu năng ứng dụng.
- Cải thiện khả năng xử lý lỗi và kết nối mạng.
- Tiếp tục chuẩn hóa cấu trúc mã nguồn.

---

**FixHome – Connecting Customers with Trusted Technicians.**

_Dự án được xây dựng nhằm mang đến giải pháp kết nối khách hàng và kỹ thuật viên sửa chữa thiết bị gia đình thuận tiện, minh bạch và hiệu quả._
