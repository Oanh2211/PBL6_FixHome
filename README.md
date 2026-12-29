# 🏠 FixHome – Nền tảng kết nối khách hàng và kỹ thuật viên sửa chữa


## 1. Giới thiệu dự án

### 1.1. Tổng quan

**FixHome** là ứng dụng di động được phát triển bằng Flutter, hướng đến việc kết nối khách hàng có nhu cầu sửa chữa thiết bị gia đình với đội ngũ kỹ thuật viên phù hợp.

Ứng dụng xây dựng quy trình sửa chữa trực tuyến, từ tìm kiếm dịch vụ, tạo yêu cầu, tiếp nhận báo giá, lựa chọn kỹ thuật viên đến theo dõi tiến độ và nghiệm thu kết quả sửa chữa.

FixHome hướng đến việc giải quyết những khó khăn thường gặp khi người dùng cần tìm kiếm kỹ thuật viên, tham khảo chi phí và quản lý quá trình sửa chữa thiết bị gia đình.

### 1.2. Hai vai trò sử dụng chính

| Vai trò                    | Mô tả                                                                                     |
| -------------------------- | ----------------------------------------------------------------------------------------- |
| Customer (Khách hàng)      | Tìm kiếm dịch vụ, tạo yêu cầu sửa chữa, nhận báo giá và theo dõi đơn hàng.                |
| Technician (Kỹ thuật viên) | Quản lý hồ sơ chuyên môn, tiếp nhận yêu cầu, gửi báo giá và thực hiện công việc sửa chữa. |

### 1.3. Thông tin dự án

| Thông tin               | Nội dung                   |
| ----------------------- | -------------------------- |
| Tên dự án               | FixHome                    |
| Loại dự án              | Mobile Application         |
| Lĩnh vực                | Home Repair Services       |
| Nền tảng                | Android                    |
| Framework               | Flutter                    |
| Ngôn ngữ                | Dart                       |
| Kiến trúc               | Feature-first Architecture |
| State Management        | BLoC / Cubit               |
| Backend Communication   | RESTful API                |
| Real-time Communication | WebSocket / STOMP          |
| API Gateway             | Render                     |

---

## 2. Chức năng hệ thống

FixHome được phát triển với hai nhóm chức năng chính dành cho khách hàng và kỹ thuật viên.

### 2.1. Customer – Khách hàng

| Chức năng              | Mô tả                                                            |
| ---------------------- | ---------------------------------------------------------------- |
| Splash Screen          | Hiển thị màn hình khởi động ứng dụng.                            |
| Đăng ký / Đăng nhập    | Tạo tài khoản và xác thực người dùng.                            |
| Xác thực OTP           | Xác minh tài khoản bằng mã OTP.                                  |
| Quên mật khẩu          | Hỗ trợ khôi phục và đặt lại mật khẩu.                            |
| Danh mục dịch vụ       | Tìm kiếm và lựa chọn nhóm dịch vụ sửa chữa.                      |
| Danh sách thiết bị     | Lựa chọn thiết bị cần sửa chữa.                                  |
| Tạo yêu cầu sửa chữa   | Cung cấp thông tin sự cố, hình ảnh và video.                     |
| Định vị                | Chọn địa chỉ và vị trí cần sửa chữa trên bản đồ.                 |
| Đặt lịch               | Lựa chọn thời gian và cung cấp ghi chú cho yêu cầu.              |
| Nhận báo giá           | Xem thông tin và chi phí báo giá từ kỹ thuật viên.               |
| Quản lý đơn hàng       | Theo dõi các yêu cầu và trạng thái xử lý.                        |
| Theo dõi kỹ thuật viên | Theo dõi vị trí kỹ thuật viên trong quá trình thực hiện dịch vụ. |
| Trò chuyện             | Trao đổi thông tin với kỹ thuật viên.                            |
| Nghiệm thu             | Xem và xác nhận kết quả nghiệm thu dịch vụ.                      |
| Hủy đơn hàng           | Thực hiện hủy yêu cầu theo trạng thái và quy định của hệ thống.  |
| Đánh giá               | Đánh giá chất lượng dịch vụ sau khi hoàn thành.                  |
| Thông báo              | Nhận thông tin cập nhật về đơn hàng.                             |
| Quản lý tài khoản      | Xem và cập nhật thông tin cá nhân.                               |

### 2.2. Technician – Kỹ thuật viên

| Chức năng             | Mô tả                                                     |
| --------------------- | --------------------------------------------------------- |
| Đăng ký kỹ thuật viên | Tạo tài khoản với vai trò kỹ thuật viên.                  |
| Hoàn thiện hồ sơ      | Cập nhật thông tin cá nhân và ảnh đại diện.               |
| Xác minh danh tính    | Cung cấp hình ảnh giấy tờ tùy thân.                       |
| Đăng ký chuyên môn    | Khai báo lĩnh vực và chuyên môn sửa chữa.                 |
| Khu vực hoạt động     | Thiết lập khu vực có thể nhận công việc.                  |
| Trạng thái hoạt động  | Bật hoặc tắt trạng thái sẵn sàng nhận việc.               |
| Quản lý yêu cầu       | Xem danh sách yêu cầu sửa chữa từ khách hàng.             |
| Chi tiết yêu cầu      | Xem thông tin thiết bị, mô tả sự cố và vị trí khách hàng. |
| Tiếp nhận công việc   | Chấp nhận hoặc từ chối yêu cầu phù hợp.                   |
| Quản lý báo giá       | Tạo và quản lý báo giá sửa chữa.                          |
| Quản lý đơn hàng      | Theo dõi các công việc đang thực hiện và đã hoàn thành.   |
| Cập nhật tiến độ      | Cập nhật trạng thái thực hiện dịch vụ.                    |
| Theo dõi vị trí       | Chia sẻ vị trí phục vụ quá trình theo dõi đơn hàng.       |
| Kết quả nghiệm thu    | Theo dõi kết quả nghiệm thu dịch vụ.                      |
| Hủy công việc         | Hỗ trợ hủy đơn hàng theo điều kiện nghiệp vụ.             |
| Trò chuyện            | Trao đổi với khách hàng.                                  |
| Thông báo             | Nhận thông báo về yêu cầu và công việc.                   |
| Tài khoản ngân hàng   | Quản lý thông tin tài khoản ngân hàng.                    |
| Quản lý tài khoản     | Cập nhật thông tin cá nhân và thiết lập.                  |

### 2.3. Các chức năng dùng chung

- Hỗ trợ hai ngôn ngữ: Tiếng Việt và Tiếng Anh.
- Quản lý phiên đăng nhập bằng Access Token và Refresh Token.
- Tích hợp bản đồ và định vị GPS.
- Giao tiếp với Backend thông qua RESTful API.
- Hỗ trợ cập nhật dữ liệu thời gian thực.
- Quản lý thông báo.
- Tổ chức các thành phần giao diện dùng chung.

---

## 3. Công nghệ sử dụng

### 3.1. Công nghệ chính

| Công nghệ          | Vai trò                                     |
| ------------------ | ------------------------------------------- |
| Flutter            | Framework phát triển ứng dụng di động.      |
| Dart               | Ngôn ngữ lập trình chính.                   |
| BLoC / Cubit       | Quản lý trạng thái ứng dụng.                |
| Dio                | Thực hiện các HTTP request.                 |
| Retrofit           | Định nghĩa và quản lý API Service.          |
| Freezed            | Hỗ trợ tạo immutable models và union types. |
| JSON Serializable  | Chuyển đổi dữ liệu JSON.                    |
| GetIt              | Quản lý Dependency Injection.               |
| Shared Preferences | Lưu trữ dữ liệu cục bộ.                     |
| Easy Localization  | Quản lý đa ngôn ngữ.                        |
| STOMP              | Giao tiếp thời gian thực qua WebSocket.     |

### 3.2. Thư viện hỗ trợ

| Thư viện             | Chức năng                              |
| -------------------- | -------------------------------------- |
| flutter_map          | Hiển thị bản đồ.                       |
| latlong2             | Xử lý tọa độ địa lý.                   |
| geolocator           | Xác định vị trí thiết bị.              |
| geocoding            | Chuyển đổi địa chỉ và tọa độ.          |
| image_picker         | Chọn hình ảnh và video.                |
| cached_network_image | Tải và lưu cache hình ảnh.             |
| flutter_svg          | Hiển thị hình ảnh SVG.                 |
| url_launcher         | Mở liên kết bên ngoài.                 |
| speech_to_text       | Hỗ trợ nhận diện giọng nói.            |
| qr_flutter           | Tạo mã QR.                             |
| intl                 | Định dạng ngày tháng và dữ liệu.       |
| Equatable            | Hỗ trợ so sánh đối tượng.              |
| Dartz                | Hỗ trợ các kiểu dữ liệu xử lý kết quả. |

### 3.3. Môi trường phát triển

- Visual Studio Code.
- Android Studio.
- Flutter SDK.
- Dart SDK.
- Git và GitHub.
- Android Emulator hoặc thiết bị Android thật.

---

## 4. Kiến trúc hệ thống

### 4.1. Feature-first Architecture

FixHome sử dụng mô hình tổ chức mã nguồn **Feature-first Architecture**. Các chức năng được chia thành từng module độc lập, giúp dễ dàng quản lý, phát triển và bảo trì.

Mỗi feature có thể tổ chức các thành phần theo nhiệm vụ:

- **Data:** Quản lý nguồn dữ liệu và các thao tác truy xuất dữ liệu.
- **API:** Định nghĩa các phương thức giao tiếp với Backend.
- **Model:** Định nghĩa cấu trúc dữ liệu và chuyển đổi JSON.
- **Bloc / Cubit:** Quản lý trạng thái và xử lý nghiệp vụ.
- **Page:** Xây dựng các màn hình giao diện.
- **Widget:** Chứa các thành phần giao diện tái sử dụng.

### 4.2. Luồng xử lý dữ liệu

```text
        USER INTERACTION
               |
               v
       PRESENTATION LAYER
         (Page / Widget)
               |
               v
         BLOC / CUBIT
       (Business Logic)
               |
               v
       DATA / API LAYER
         (Retrofit / Dio)
               |
               v
          BACKEND API
               |
               v
          DATABASE
               |
               v
       API RESPONSE (JSON)
               |
               v
        MODEL / BLOC
               |
               v
       UPDATE UI STATE
```

### 4.3. Cấu trúc thư mục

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
│   │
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
│       │
│       ├── splash_screen/
│       │
│       ├── auth/
│       │   ├── login/
│       │   ├── register/
│       │   └── forgot_password/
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
├── pubspec.yaml
├── pubspec.lock
└── README.md
```

*Lưu ý: Đây là cấu trúc tổng quan các module chính, không phải danh sách toàn bộ file trong repository.*

---

## 5. Tích hợp Backend API

### 5.1. Base URL

Ứng dụng kết nối với Backend thông qua API Gateway:

```text
https://fixhome-api-gateway.onrender.com/api/v1
```

File cấu hình:

```text
lib/common/network/api_constants.dart
```

### 5.2. Cấu hình Dio Client

Dio Client được khởi tạo tập trung tại:

```text
lib/common/network/dio_client.dart
```

Các nhiệm vụ chính:

- Cấu hình Base URL.
- Thiết lập Connect Timeout và Receive Timeout.
- Thiết lập HTTP Headers.
- Tự động đính kèm Access Token.
- Hỗ trợ request không yêu cầu xác thực thông qua `skipAuth`.
- Xử lý phản hồi và lỗi từ Backend.

### 5.3. Quản lý xác thực

Ứng dụng sử dụng:

- Access Token.
- Refresh Token.
- Bearer Authentication.
- Shared Preferences.

Các khóa lưu trữ phiên đăng nhập:

```text
access_token
refresh_token
```

Luồng xác thực cơ bản:

1. Người dùng đăng nhập.
2. Ứng dụng gửi thông tin xác thực đến Backend.
3. Backend trả về token.
4. Ứng dụng lưu token cục bộ.
5. Dio Interceptor tự động đính kèm Access Token vào request cần xác thực.
6. Khi đăng xuất, ứng dụng xử lý thông tin phiên đăng nhập.

### 5.4. Real-time Communication

Ứng dụng sử dụng thư viện `stomp_dart_client` để hỗ trợ giao tiếp thời gian thực.

Các nghiệp vụ liên quan:

- Cập nhật thông tin trong quá trình xử lý đơn hàng.
- Trao đổi thông tin giữa khách hàng và kỹ thuật viên.
- Hỗ trợ đồng bộ dữ liệu vị trí.
- Cập nhật thông tin liên quan đến hoạt động dịch vụ.

---

## 6. Hướng dẫn cài đặt và chạy dự án

### 6.1. Yêu cầu

Trước khi cài đặt, cần chuẩn bị:

- Flutter SDK tương thích.
- Dart SDK `^3.12.2`.
- Android Studio hoặc Visual Studio Code.
- Android SDK.
- Git.
- Thiết bị Android hoặc Android Emulator.
- Kết nối Internet.

### 6.2. Clone repository

```bash
git clone https://github.com/Oanh2211/PBL6_FixHome.git
```

### 6.3. Di chuyển vào thư mục dự án

```bash
cd PBL6_FixHome
```

### 6.4. Cài đặt dependencies

```bash
flutter pub get
```

### 6.5. Generate code

Dự án sử dụng Freezed, Retrofit và JSON Serializable để hỗ trợ sinh mã nguồn.

Chạy lệnh:

```bash
dart run build_runner build --delete-conflicting-outputs
```

### 6.6. Kiểm tra thiết bị

```bash
flutter devices
```

### 6.7. Chạy ứng dụng

```bash
flutter run
```

Ứng dụng sẽ được khởi chạy trên thiết bị Android hoặc Emulator đã kết nối.

---

## 7. Build ứng dụng Android

### 7.1. Build APK Release

```bash
flutter build apk --release
```

File APK sau khi build thành công:

```text
build/app/outputs/flutter-apk/app-release.apk
```

### 7.2. Build APK theo từng kiến trúc CPU

```bash
flutter build apk --split-per-abi
```

### 7.3. Build Android App Bundle

```bash
flutter build appbundle --release
```

File AAB:

```text
build/app/outputs/bundle/release/app-release.aab
```

### 7.4. Cài đặt APK bằng ADB

```bash
adb install build/app/outputs/flutter-apk/app-release.apk
```

---

## 8. Giao diện ứng dụng

FixHome được xây dựng với giao diện dành riêng cho hai vai trò Customer và Technician.

Các khu vực giao diện chính:

| Khu vực             | Nội dung                                        |
| ------------------- | ----------------------------------------------- |
| Splash Screen       | Màn hình khởi động ứng dụng.                    |
| Authentication      | Đăng nhập, đăng ký và xác thực tài khoản.       |
| Customer Home       | Trang chủ khách hàng và danh mục dịch vụ.       |
| Customer Activity   | Quản lý yêu cầu và lịch sử sửa chữa.            |
| Technician Home     | Trang chủ và danh sách yêu cầu sửa chữa.        |
| Technician Activity | Quản lý công việc và báo giá.                   |
| Chat                | Trao đổi thông tin giữa hai bên.                |
| Notification        | Quản lý thông báo.                              |
| Account             | Quản lý hồ sơ và thông tin cá nhân.             |
| Tracking            | Theo dõi vị trí và quá trình thực hiện dịch vụ. |

---

## 9. Định hướng phát triển

Các hướng có thể tiếp tục cải thiện:

- Tối ưu hiệu năng tải dữ liệu và hình ảnh.
- Hoàn thiện trải nghiệm người dùng trên nhiều kích thước màn hình.
- Nâng cao khả năng đồng bộ dữ liệu thời gian thực.
- Mở rộng chức năng quản lý lịch sử sửa chữa.
- Tối ưu quy trình đặt lịch và báo giá.
- Cải thiện hệ thống thông báo.
- Nâng cao khả năng xử lý lỗi và mất kết nối mạng.
- Hoàn thiện khả năng bảo trì và mở rộng mã nguồn.

---

## 10. Repository

**GitHub:** [Oanh2211/PBL6_FixHome](https://github.com/Oanh2211/PBL6_FixHome)

**Branch phát triển:** `FE_Mobile`

---

\<p align="center">   \<strong>FIXHOME\</strong>   \<br/>   Connecting Customers with Trusted Technicians.   \<br/>   \<i>A convenient and transparent home repair service platform.\</i> \</p>
