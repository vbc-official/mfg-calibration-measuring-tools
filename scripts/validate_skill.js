#!/usr/bin/env node
"use strict";

const fs = require("fs");
const path = require("path");

const SKILL_SPEC = {
  "id": "290",
  "slug": "mfg-calibration-measuring-tools",
  "title": "Quản lý kế hoạch kiểm định và hiệu chuẩn thiết bị đo lường định kỳ",
  "description": "Xây dựng danh mục thiết bị đo lường, lập kế hoạch hiệu chuẩn (Calibration) và kiểm định (Verification) định kỳ, đánh giá sai số đo (MSA/GR&R) và xử lý khi phát hiện thiết bị đo bị lệch chuẩn.",
  "category": "Sản xuất, Chất lượng, ISO & An toàn",
  "language": "vi",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Danh mục toàn bộ thiết bị đo",
      "detail": "Tên thiết bị, mã quản lý nội bộ, số Serial, dải đo (Range), độ phân giải (Resolution), vị trí sử dụng."
    },
    {
      "field": "Yêu cầu dung sai kỹ thuật",
      "detail": "Dung sai sản phẩm hoặc thông số quy trình cần đo để xác định độ chính xác thiết bị yêu cầu."
    },
    {
      "field": "Chứng nhận hiệu chuẩn/kiểm định cũ",
      "detail": "Ngày thực hiện gần nhất, chu kỳ khuyến cáo và giá trị sai số (Correction/Uncertainty) ghi trên giấy chứng nhận."
    },
    {
      "field": "Danh sách đơn vị hiệu chuẩn đạt chuẩn",
      "detail": "Các phòng thử nghiệm/hiệu chuẩn được công nhận ISO/IEC 17025 hoặc đơn vị kiểm định nhà nước có phạm vi phù hợp."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Kiểm kê, gắn mã ID và phân nhóm thiết bị đo lường",
      "actions": [
        "Thu thập và gắn mã tài sản duy nhất cho 100% thiết bị đo từ phòng QC, phòng Lab đến trên chuyền sản xuất và kho.",
        "Phân loại 3 nhóm: (1) Bắt buộc Kiểm định nhà nước (cân thương mại, đồng hồ áp suất nồi hơi, cột đo xăng dầu), (2) Cần Hiệu chuẩn định kỳ (dùng kiểm tra chất lượng/CCP), (3) Chỉ dùng tham khảo (Reference Only - dán nhãn 'Không dùng để nghiệm thu')."
      ]
    },
    {
      "stepTitle": "Lập Kế hoạch hiệu chuẩn tổng thể (Master Calibration Plan)",
      "actions": [
        "Thiết lập chu kỳ hiệu chuẩn hợp lý (thường 6-12 tháng tùy tần suất sử dụng và độ nhạy) trên bảng theo dõi có cảnh báo màu trước 30 ngày đến hạn.",
        "Chọn đơn vị hiệu chuẩn đạt chuẩn ISO/IEC 17025 có phạm vi công nhận phù hợp với từng loại thiết bị."
      ]
    },
    {
      "stepTitle": "Đánh giá kết quả hiệu chuẩn so với Tiêu chí chấp nhận nội bộ",
      "actions": [
        "Không chỉ nhìn chữ 'Đạt' chung chung; đọc bảng sai số và độ không đảm bảo đo (Uncertainty) trên Giấy chứng nhận hiệu chuẩn để đối chiếu với dung sai sản phẩm.",
        "Dán tem hiệu chuẩn trực tiếp lên thân thiết bị ghi rõ: Mã thiết bị, Ngày hiệu chuẩn, Ngày hết hạn và Trạng thái."
      ]
    },
    {
      "stepTitle": "Kiểm tra nhanh hằng ngày (Daily Verification) và MSA / Gauge R&R",
      "actions": [
        "Trang bị quả cân chuẩn, dưỡng chuẩn (Gauge Block) để nhân viên QC kiểm tra nhanh cân/thước trước mỗi ca làm việc.",
        "Thực hiện nghiên cứu độ lặp lại và độ tái lập (Gauge R&R) cho các phép đo quan trọng có sự tham gia của nhiều nhân viên QC."
      ]
    },
    {
      "stepTitle": "Xử lý khi thiết bị đo bị lệch chuẩn hoặc quá hạn (Out-of-Calibration)",
      "actions": [
        "Ngay lập tức thu hồi và cách ly thiết bị bị hỏng/lệch chuẩn/quá hạn để không ai sử dụng tiếp.",
        "Truy xuất ngược lại danh sách các lô sản phẩm đã đo bằng thiết bị này từ lần kiểm tra đạt gần nhất để đánh giá rủi ro và kiểm tra lại nếu cần."
      ]
    }
  ],
  "rules": [
    "Quy tắc tỷ lệ 10:1 (hoặc tối thiểu 4:1): Độ phân giải của dụng cụ đo phải nhỏ hơn ít nhất 10 lần so với dung sai cần đo (ví dụ: dung sai +/- 0.1mm thì dùng thước có độ chia <= 0.01mm).",
    "Tiêu chuẩn Gauge R&R (%GRR): < 10% (Hệ thống đo xuất sắc), 10% - 30% (Có thể chấp nhận tùy mức độ quan trọng), > 30% (Không đạt, phải sửa hoặc thay đổi phương pháp đo).",
    "Tuyệt đối không dùng thiết bị đo đã hết hạn tem hiệu chuẩn hoặc bị vỡ/mất tem để nghiệm thu sản phẩm."
  ],
  "pitfalls": [
    "Gửi thiết bị đi hiệu chuẩn nhưng chỉ cất giấy chứng nhận vào tủ, không kiểm tra xem sai số ghi trên giấy có vượt quá giới hạn cho phép của quy trình hay không.",
    "Để lẫn lộn các thiết bị chỉ dùng để tham khảo (như đồng hồ đo nhiệt độ phòng thông thường) không dán nhãn 'Reference Only', dẫn đến đánh giá viên ISO bắt lỗi thiếu hiệu chuẩn.",
    "Không có quy trình xử lý truy ngược sản phẩm khi phát hiện thước đo bị lệch chuẩn."
  ],
  "checklist": [
    "Danh mục quản lý thiết bị đo lường tổng thể (Calibration Master List) có phân nhóm và lịch nhắc hạn.",
    "Quy trình quản lý thiết bị đo lường kèm hướng dẫn xử lý khi thiết bị Out-of-Calibration.",
    "Biểu mẫu kiểm tra nhanh đầu ca (Daily Check Sheet) với quả cân/dưỡng chuẩn.",
    "Hồ sơ Giấy chứng nhận hiệu chuẩn/kiểm định (bản scan & bản gốc) và báo cáo đánh giá Gauge R&R."
  ]
};

function buildTemplate() {
  const tpl = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    tpl[item.field] = "";
  }
  return tpl;
}

function validateInput(payload) {
  const present = [];
  const missing = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const val = payload[item.field];
    if (val === undefined || val === null || String(val).trim() === "") missing.push(item.field);
    else present.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const score = total > 0 ? Math.round((present.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missing.length === 0, readinessPercent: score, presentFields: present, missingFields: missing };
}

function main() {
  const args = process.argv.slice(2);
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const target = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(target, JSON.stringify(buildTemplate(), null, 2) + "\n", "utf8");
    console.log("Created template:", target);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const result = validateInput(JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")));
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  if (args.includes("--checklist")) {
    SKILL_SPEC.checklist.forEach((item, i) => console.log(`${i + 1}. [ ] ${item}`));
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    requiredFields: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (require.main === module) {
  main();
}

module.exports = { SKILL_SPEC, buildTemplate, validateInput };
