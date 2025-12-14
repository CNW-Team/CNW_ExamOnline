# Phân Công Công Việc Dự Án CNW_ExamOnline

Dựa trên cấu trúc source code hiện tại và schema cơ sở dữ liệu, dưới đây là bảng phân công công việc chi tiết cho 3 thành viên, đảm bảo tính cân bằng và phù hợp với vai trò trong ảnh bạn cung cấp.

| MSSV | Tên thành viên | Phân công công việc (Hệ thống Thi Trắc Nghiệm) |
| :--- | :--- | :--- |
| **102200131** | **Nguyễn Thanh Huyền** | **1. Cơ sở dữ liệu & Quản lý đề thi (Core)**<br>- Thiết kế và quản lý Database (MySQL).<br>- Xây dựng DAO/Models cho các thực thể chính.<br>**2. Chức năng Admin - Quản lý Ngân hàng câu hỏi:**<br>- CRUD Môn học (Subjects).<br>- CRUD Câu hỏi & Nhóm câu hỏi (Questions, QuestionGroups).<br>**3. Quản lý Sinh viên (Admin side):**<br>- Xem danh sách, Thêm/Sửa/Xóa tài khoản sinh viên.<br>- Quản lý Lớp học (Classes). |
| **102230097** | **Hà Thị Kim Oanh** | **1. Tài liệu & Thiết kế:**<br>- Vẽ Use-case Diagram, ERD, Class Diagram.<br>- Sơ đồ luồng dữ liệu (Data Flow).<br>**2. Chức năng Sinh viên (Student Portal):**<br>- Dashboard sinh viên (Xem kỳ thi sắp tới, kết quả).<br>- Chức năng Làm bài thi (Giao diện thi, đếm ngược, nộp bài).<br>- Xem lịch sử thi và chi tiết kết quả.<br>**3. Quản lý Lớp học (Admin side):**<br>- CRUD Lớp học (Classes).<br>- Gán sinh viên vào lớp. |
| **102230099** | **Nguyễn Thị Bích Uyên** | **1. Hệ thống & Báo cáo:**<br>- Viết báo cáo tổng kết đồ án.<br>**2. Chức năng Chung (UI/Auth):**<br>- Đăng nhập, Đăng xuất.<br>- Thiết kế Layout chung (Header, Footer, Sidebar).<br>**3. Quản lý Đề thi (Admin side):**<br>- Tạo và Cấu hình Đề thi (Exams) (Thay cho "Quản lý thiết bị").<br>- Phân quyền đề thi, trộn đề, thiết lập thời gian. |

## Ghi chú về sự thay đổi so với ảnh gốc:
*   **Huyền**: Giữ nguyên vai trò Database và Quản lý câu hỏi/Sinh viên.
*   **Oanh**: Giữ nguyên phần Biểu đồ. Phần "Đăng ký phòng" được chuyển đổi thành **"Chức năng Làm bài thi & Xem lịch sử"** (phù hợp với Student side của web thi).
*   **Uyên**: Giữ nguyên phần Báo cáo & Đăng nhập. Phần "Quản lý thiết bị" (không tồn tại trong web thi) được thay thế bằng **"Quản lý Kỳ thi (Exams)"** - đây là chức năng quan trọng tương đương.
