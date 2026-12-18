# Quản lý kế hoạch kiểm định và hiệu chuẩn thiết bị đo lường định kỳ

> **Nhóm chuyên môn:** Sản xuất, Chất lượng, ISO & An toàn | **Kho độc lập:** `vbc-official/mfg-calibration-measuring-tools` | **Giấy phép:** MIT

Xây dựng danh mục thiết bị đo lường, lập kế hoạch hiệu chuẩn (Calibration) và kiểm định (Verification) định kỳ, đánh giá sai số đo (MSA/GR&R) và xử lý khi phát hiện thiết bị đo bị lệch chuẩn.

---

## 1. Chức năng cốt lõi của Skill

Skill này giúp AI Agent và người dùng thực hiện trọn vẹn nghiệp vụ **Quản lý kế hoạch kiểm định và hiệu chuẩn thiết bị đo lường định kỳ** theo quy trình chuẩn hóa:
1. **Kiểm tra & thu thập đủ đầu vào bắt buộc:** Tự động rà soát 4 trường dữ liệu đầu vào trước khi xử lý.
2. **Thực thi theo quy trình 5 bước chuẩn:** Dẫn dắt từng bước từ phân tích điều kiện, áp dụng căn cứ pháp lý đến hoàn thiện hồ sơ/kết quả đầu ra.
3. **Kiểm soát rủi ro & nghiệm thu:** Áp dụng các quy tắc kiểm soát bắt buộc, cảnh báo lỗi thường gặp và xuất checklist nghiệm thu 4 điểm.

## 2. Khi nào kích hoạt & Câu lệnh gọi mẫu

- Nhà máy có nhiều thước cặp, panme, cân điện tử, nhiệt kế, đồng hồ áp suất, máy đo lực cần quản lý hạn hiệu chuẩn theo yêu cầu ISO 9001 / IATF 16949.
- Cần phân biệt rõ thiết bị nào bắt buộc phải Kiểm định nhà nước (phương tiện đo nhóm 2) và thiết bị nào chỉ cần Hiệu chuẩn.
- Phát hiện một dụng cụ đo bị rơi hỏng hoặc lệch sai số khi đi hiệu chuẩn, cần đánh giá lại các lô sản phẩm đã đo bằng dụng cụ đó.

**Ví dụ câu lệnh gọi AI Agent (Prompt mẫu):**
- *"Áp dụng skill `mfg-calibration-measuring-tools` để thực hiện: Quản lý kế hoạch kiểm định và hiệu chuẩn thiết bị đo lường định kỳ."*
- *"Kiểm tra dữ liệu đầu vào và lập checklist nghiệm thu cho nghiệp vụ Quản lý kế hoạch kiểm định và hiệu chuẩn thiết bị đo lường định kỳ."*
- *"Hướng dẫn chi tiết từng bước và cảnh báo lỗi thường gặp khi làm Quản lý kế hoạch kiểm định và hiệu chuẩn thiết bị đo lường định kỳ."*

## 3. Căn cứ pháp lý & Chuẩn nghiệp vụ

- Tiêu chuẩn ISO 9001:2015 điều khoản 7.1.5 (Nguồn lực theo dõi và đo lường) và ISO/IEC 17025 (Yêu cầu năng lực phòng thử nghiệm và hiệu chuẩn).
- Luật Đo lường 04/2011/QH13 và Thông tư 23/2013/TT-BKHCN (sửa đổi bởi Thông tư 07/2019/TT-BKHCN) về phương tiện đo nhóm 2 bắt buộc kiểm định.
- Tài liệu tham chiếu MSA (Measurement System Analysis - Phân tích hệ thống đo lường, Gauge R&R).

## 4. Dữ liệu đầu vào cần chuẩn bị

| Trường dữ liệu | Mô tả & Yêu cầu cụ thể |
| :--- | :--- |
| **Danh mục toàn bộ thiết bị đo** | Tên thiết bị, mã quản lý nội bộ, số Serial, dải đo (Range), độ phân giải (Resolution), vị trí sử dụng. |
| **Yêu cầu dung sai kỹ thuật** | Dung sai sản phẩm hoặc thông số quy trình cần đo để xác định độ chính xác thiết bị yêu cầu. |
| **Chứng nhận hiệu chuẩn/kiểm định cũ** | Ngày thực hiện gần nhất, chu kỳ khuyến cáo và giá trị sai số (Correction/Uncertainty) ghi trên giấy chứng nhận. |
| **Danh sách đơn vị hiệu chuẩn đạt chuẩn** | Các phòng thử nghiệm/hiệu chuẩn được công nhận ISO/IEC 17025 hoặc đơn vị kiểm định nhà nước có phạm vi phù hợp. |

**Mẫu JSON đầu vào (`input.json`):**
```json
{
  "Danh mục toàn bộ thiết bị đo": "<Tên thiết bị, mã quản lý nội bộ, số Serial, dải >",
  "Yêu cầu dung sai kỹ thuật": "<Dung sai sản phẩm hoặc thông số quy trình cần đo>",
  "Chứng nhận hiệu chuẩn/kiểm định cũ": "<Ngày thực hiện gần nhất, chu kỳ khuyến cáo và gi>",
  "Danh sách đơn vị hiệu chuẩn đạt chuẩn": "<Các phòng thử nghiệm/hiệu chuẩn được công nhận I>"
}
```

## 5. Quy trình thực hiện chi tiết từng bước

### Bước 1: Kiểm kê, gắn mã ID và phân nhóm thiết bị đo lường
  - Thu thập và gắn mã tài sản duy nhất cho 100% thiết bị đo từ phòng QC, phòng Lab đến trên chuyền sản xuất và kho.
  - Phân loại 3 nhóm: (1) Bắt buộc Kiểm định nhà nước (cân thương mại, đồng hồ áp suất nồi hơi, cột đo xăng dầu), (2) Cần Hiệu chuẩn định kỳ (dùng kiểm tra chất lượng/CCP), (3) Chỉ dùng tham khảo (Reference Only - dán nhãn 'Không dùng để nghiệm thu').

### Bước 2: Lập Kế hoạch hiệu chuẩn tổng thể (Master Calibration Plan)
  - Thiết lập chu kỳ hiệu chuẩn hợp lý (thường 6-12 tháng tùy tần suất sử dụng và độ nhạy) trên bảng theo dõi có cảnh báo màu trước 30 ngày đến hạn.
  - Chọn đơn vị hiệu chuẩn đạt chuẩn ISO/IEC 17025 có phạm vi công nhận phù hợp với từng loại thiết bị.

### Bước 3: Đánh giá kết quả hiệu chuẩn so với Tiêu chí chấp nhận nội bộ
  - Không chỉ nhìn chữ 'Đạt' chung chung; đọc bảng sai số và độ không đảm bảo đo (Uncertainty) trên Giấy chứng nhận hiệu chuẩn để đối chiếu với dung sai sản phẩm.
  - Dán tem hiệu chuẩn trực tiếp lên thân thiết bị ghi rõ: Mã thiết bị, Ngày hiệu chuẩn, Ngày hết hạn và Trạng thái.

### Bước 4: Kiểm tra nhanh hằng ngày (Daily Verification) và MSA / Gauge R&R
  - Trang bị quả cân chuẩn, dưỡng chuẩn (Gauge Block) để nhân viên QC kiểm tra nhanh cân/thước trước mỗi ca làm việc.
  - Thực hiện nghiên cứu độ lặp lại và độ tái lập (Gauge R&R) cho các phép đo quan trọng có sự tham gia của nhiều nhân viên QC.

### Bước 5: Xử lý khi thiết bị đo bị lệch chuẩn hoặc quá hạn (Out-of-Calibration)
  - Ngay lập tức thu hồi và cách ly thiết bị bị hỏng/lệch chuẩn/quá hạn để không ai sử dụng tiếp.
  - Truy xuất ngược lại danh sách các lô sản phẩm đã đo bằng thiết bị này từ lần kiểm tra đạt gần nhất để đánh giá rủi ro và kiểm tra lại nếu cần.

## 6. Công thức, Định mức & Quy tắc kiểm soát

- Quy tắc tỷ lệ 10:1 (hoặc tối thiểu 4:1): Độ phân giải của dụng cụ đo phải nhỏ hơn ít nhất 10 lần so với dung sai cần đo (ví dụ: dung sai +/- 0.1mm thì dùng thước có độ chia <= 0.01mm).
- Tiêu chuẩn Gauge R&R (%GRR): < 10% (Hệ thống đo xuất sắc), 10% - 30% (Có thể chấp nhận tùy mức độ quan trọng), > 30% (Không đạt, phải sửa hoặc thay đổi phương pháp đo).
- Tuyệt đối không dùng thiết bị đo đã hết hạn tem hiệu chuẩn hoặc bị vỡ/mất tem để nghiệm thu sản phẩm.

## 7. Lỗi thường gặp & Checklist nghiệm thu

### Lỗi thực tế cần tránh
- [!] Gửi thiết bị đi hiệu chuẩn nhưng chỉ cất giấy chứng nhận vào tủ, không kiểm tra xem sai số ghi trên giấy có vượt quá giới hạn cho phép của quy trình hay không.
- [!] Để lẫn lộn các thiết bị chỉ dùng để tham khảo (như đồng hồ đo nhiệt độ phòng thông thường) không dán nhãn 'Reference Only', dẫn đến đánh giá viên ISO bắt lỗi thiếu hiệu chuẩn.
- [!] Không có quy trình xử lý truy ngược sản phẩm khi phát hiện thước đo bị lệch chuẩn.

### Checklist đầu ra bắt buộc
- [ ] Danh mục quản lý thiết bị đo lường tổng thể (Calibration Master List) có phân nhóm và lịch nhắc hạn.
- [ ] Quy trình quản lý thiết bị đo lường kèm hướng dẫn xử lý khi thiết bị Out-of-Calibration.
- [ ] Biểu mẫu kiểm tra nhanh đầu ca (Daily Check Sheet) với quả cân/dưỡng chuẩn.
- [ ] Hồ sơ Giấy chứng nhận hiệu chuẩn/kiểm định (bản scan & bản gốc) và báo cáo đánh giá Gauge R&R.

## 8. Hướng dẫn Cài đặt & Cấu trúc Kho

### Cài đặt trực tiếp vào dự án / công cụ AI
```bash
git clone https://github.com/vbc-official/mfg-calibration-measuring-tools.git
```

- **Antigravity Plugin:** chép thư mục này vào `%USERPROFILE%\.gemini\config\plugins\mfg-calibration-measuring-tools` (Windows) hoặc `~/.gemini/config/plugins/mfg-calibration-measuring-tools` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** chép `skills/mfg-calibration-measuring-tools/` vào `.agents/skills/mfg-calibration-measuring-tools` hoặc `.claude/skills/mfg-calibration-measuring-tools`.

### Cấu trúc tệp trong Repository
```text
mfg-calibration-measuring-tools/
├── SKILL.md                              # Hướng dẫn chuẩn cho AI Agent (YAML + 6 mục)
├── skills/mfg-calibration-measuring-tools/SKILL.md         # Bản tương thích Plugin/Agents
├── plugin.json                           # Metadata Antigravity Plugin
├── README.md                             # Tài liệu hướng dẫn đầy đủ
└── assets/icon.svg
```

## Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
