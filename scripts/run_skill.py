#!/usr/bin/env python3
"""Python runner and input validator for mfg-calibration-measuring-tools."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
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
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
