#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="290"
SKILL_SLUG="mfg-calibration-measuring-tools"
REPO_URL="https://github.com/vbc-official/mfg-calibration-measuring-tools.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Danh mục toàn bộ thiết bị đo" "Tên thiết bị, mã quản lý nội bộ, số Serial, dải đo (Range), độ phân giải (Resolution), vị trí sử dụng."
  printf '  - %s: %s\n' "Yêu cầu dung sai kỹ thuật" "Dung sai sản phẩm hoặc thông số quy trình cần đo để xác định độ chính xác thiết bị yêu cầu."
  printf '  - %s: %s\n' "Chứng nhận hiệu chuẩn/kiểm định cũ" "Ngày thực hiện gần nhất, chu kỳ khuyến cáo và giá trị sai số (Correction/Uncertainty) ghi trên giấy chứng nhận."
  printf '  - %s: %s\n' "Danh sách đơn vị hiệu chuẩn đạt chuẩn" "Các phòng thử nghiệm/hiệu chuẩn được công nhận ISO/IEC 17025 hoặc đơn vị kiểm định nhà nước có phạm vi phù hợp."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Danh mục quản lý thiết bị đo lường tổng thể (Calibration Master List) có phân nhóm và lịch nhắc hạn."
  printf '%s\n' "2. [ ] Quy trình quản lý thiết bị đo lường kèm hướng dẫn xử lý khi thiết bị Out-of-Calibration."
  printf '%s\n' "3. [ ] Biểu mẫu kiểm tra nhanh đầu ca (Daily Check Sheet) với quả cân/dưỡng chuẩn."
  printf '%s\n' "4. [ ] Hồ sơ Giấy chứng nhận hiệu chuẩn/kiểm định (bản scan & bản gốc) và báo cáo đánh giá Gauge R&R."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
