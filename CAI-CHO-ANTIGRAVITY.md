# Hướng dẫn cài HP MCP AutoCAD — dành cho Antigravity đọc và làm

> Người dùng chỉ cần dán link repo này vào ô chat Antigravity kèm câu:
> **"Cài MCP này cho tôi theo file CAI-CHO-ANTIGRAVITY.md"**

## Việc agent (Antigravity) làm

1. Mở terminal PowerShell, chạy kiểm tra máy (chỉ đọc):
   ```powershell
   irm https://raw.githubusercontent.com/HuuPhucGL/HP-MCP-Autocad/main/cai-antigravity.ps1 -OutFile $env:TEMP\cai-antigravity.ps1
   powershell -ExecutionPolicy Bypass -File $env:TEMP\cai-antigravity.ps1 -ChiKiemTra
   ```
   Báo người dùng bảng kết quả. Thiếu Git hoặc uv: chỉ trang chính thức (git-scm.com, docs.astral.sh/uv) để người dùng tự cài, không tải phần mềm từ nguồn khác.
2. Đọc nội dung `cai-antigravity.ps1` trước khi chạy, rồi chạy:
   ```powershell
   powershell -ExecutionPolicy Bypass -File $env:TEMP\cai-antigravity.ps1
   ```
   Script tải repo vào `C:\HP-MCP-Autocad`, chạy `uv sync`, sao lưu rồi thêm mục `hp-mcp-autocad` vào `%USERPROFILE%\.gemini\config\mcp_config.json`. Script không xóa, không ghi đè MCP khác.
3. Mở lại file `mcp_config.json`, xác nhận có mục `hp-mcp-autocad` và các mục cũ vẫn còn nguyên.
4. Nhắc người dùng 2 việc phải tự làm:
   - Trong AutoCAD: gõ `APPLOAD`, chọn `C:\HP-MCP-Autocad\lisp-code\mcp_dispatch.lsp`, bấm **Load**, thêm vào **Startup Suite**. Dòng lệnh báo `MCP Dispatch ... loaded` là được.
   - Trong Antigravity: **Manage MCP Servers → Refresh**, hoặc khởi động lại Antigravity.
5. Sau khi Refresh: gọi công cụ `system` với `operation: "status"`. Đúng là `backend: file_ipc` (đang nối AutoCAD). Ra `ezdxf` nghĩa là AutoCAD chưa mở hoặc chưa nạp LSP.
6. Báo người dùng bằng tiếng Việt: phần nào ĐẠT, phần nào họ cần tự làm.

## Quy tắc khi dùng
- Không xóa đối tượng có sẵn, không ghi đè file bản vẽ. Gặp lỗi `[HP an toàn]` thì dừng lại hỏi người dùng, không tự mở khóa.
- Đơn vị mm. Lưu bản mới với tên `YYMMDD - tên file`.
- Kết quả vẽ phải đo lại (đếm đối tượng, diện tích) trước khi báo "đạt".
