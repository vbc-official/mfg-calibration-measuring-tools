<#
.SYNOPSIS
PowerShell runner for standalone skill repository mfg-calibration-measuring-tools.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal', 'Playbook')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/mfg-calibration-measuring-tools'
)

$ErrorActionPreference = 'Stop'
$SkillId = '290'
$SkillSlug = 'mfg-calibration-measuring-tools'
$RepoUrl = 'https://github.com/vbc-official/mfg-calibration-measuring-tools.git'

$RequiredInputs = @(
    @{ Field = 'Danh mục toàn bộ thiết bị đo'; Detail = 'Tên thiết bị, mã quản lý nội bộ, số Serial, dải đo (Range), độ phân giải (Resolution), vị trí sử dụng.' },
    @{ Field = 'Yêu cầu dung sai kỹ thuật'; Detail = 'Dung sai sản phẩm hoặc thông số quy trình cần đo để xác định độ chính xác thiết bị yêu cầu.' },
    @{ Field = 'Chứng nhận hiệu chuẩn/kiểm định cũ'; Detail = 'Ngày thực hiện gần nhất, chu kỳ khuyến cáo và giá trị sai số (Correction/Uncertainty) ghi trên giấy chứng nhận.' },
    @{ Field = 'Danh sách đơn vị hiệu chuẩn đạt chuẩn'; Detail = 'Các phòng thử nghiệm/hiệu chuẩn được công nhận ISO/IEC 17025 hoặc đơn vị kiểm định nhà nước có phạm vi phù hợp.' }
)
$Checklist = @(
    'Danh mục quản lý thiết bị đo lường tổng thể (Calibration Master List) có phân nhóm và lịch nhắc hạn.',
    'Quy trình quản lý thiết bị đo lường kèm hướng dẫn xử lý khi thiết bị Out-of-Calibration.',
    'Biểu mẫu kiểm tra nhanh đầu ca (Daily Check Sheet) với quả cân/dưỡng chuẩn.',
    'Hồ sơ Giấy chứng nhận hiệu chuẩn/kiểm định (bản scan & bản gốc) và báo cáo đánh giá Gauge R&R.'
)

$WorkflowSteps = @(
    @{ Step = 'Kiểm kê, gắn mã ID và phân nhóm thiết bị đo lường'; Actions = @('Thu thập và gắn mã tài sản duy nhất cho 100% thiết bị đo từ phòng QC, phòng Lab đến trên chuyền sản xuất và kho.', 'Phân loại 3 nhóm: (1) Bắt buộc Kiểm định nhà nước (cân thương mại, đồng hồ áp suất nồi hơi, cột đo xăng dầu), (2) Cần Hiệu chuẩn định kỳ (dùng kiểm tra chất lượng/CCP), (3) Chỉ dùng tham khảo (Reference Only - dán nhãn ''Không dùng để nghiệm thu'').') },
    @{ Step = 'Lập Kế hoạch hiệu chuẩn tổng thể (Master Calibration Plan)'; Actions = @('Thiết lập chu kỳ hiệu chuẩn hợp lý (thường 6-12 tháng tùy tần suất sử dụng và độ nhạy) trên bảng theo dõi có cảnh báo màu trước 30 ngày đến hạn.', 'Chọn đơn vị hiệu chuẩn đạt chuẩn ISO/IEC 17025 có phạm vi công nhận phù hợp với từng loại thiết bị.') },
    @{ Step = 'Đánh giá kết quả hiệu chuẩn so với Tiêu chí chấp nhận nội bộ'; Actions = @('Không chỉ nhìn chữ ''Đạt'' chung chung; đọc bảng sai số và độ không đảm bảo đo (Uncertainty) trên Giấy chứng nhận hiệu chuẩn để đối chiếu với dung sai sản phẩm.', 'Dán tem hiệu chuẩn trực tiếp lên thân thiết bị ghi rõ: Mã thiết bị, Ngày hiệu chuẩn, Ngày hết hạn và Trạng thái.') },
    @{ Step = 'Kiểm tra nhanh hằng ngày (Daily Verification) và MSA / Gauge R&R'; Actions = @('Trang bị quả cân chuẩn, dưỡng chuẩn (Gauge Block) để nhân viên QC kiểm tra nhanh cân/thước trước mỗi ca làm việc.', 'Thực hiện nghiên cứu độ lặp lại và độ tái lập (Gauge R&R) cho các phép đo quan trọng có sự tham gia của nhiều nhân viên QC.') },
    @{ Step = 'Xử lý khi thiết bị đo bị lệch chuẩn hoặc quá hạn (Out-of-Calibration)'; Actions = @('Ngay lập tức thu hồi và cách ly thiết bị bị hỏng/lệch chuẩn/quá hạn để không ai sử dụng tiếp.', 'Truy xuất ngược lại danh sách các lô sản phẩm đã đo bằng thiết bị này từ lần kiểm tra đạt gần nhất để đánh giá rủi ro và kiểm tra lại nếu cần.') }
)
$Rules = @(
    'Quy tắc tỷ lệ 10:1 (hoặc tối thiểu 4:1): Độ phân giải của dụng cụ đo phải nhỏ hơn ít nhất 10 lần so với dung sai cần đo (ví dụ: dung sai +/- 0.1mm thì dùng thước có độ chia <= 0.01mm).',
    'Tiêu chuẩn Gauge R&R (%GRR): < 10% (Hệ thống đo xuất sắc), 10% - 30% (Có thể chấp nhận tùy mức độ quan trọng), > 30% (Không đạt, phải sửa hoặc thay đổi phương pháp đo).',
    'Tuyệt đối không dùng thiết bị đo đã hết hạn tem hiệu chuẩn hoặc bị vỡ/mất tem để nghiệm thu sản phẩm.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Quản lý kế hoạch kiểm định và hiệu chuẩn thiết bị đo lường định kỳ'
            Category = 'Sản xuất, Chất lượng, ISO & An toàn'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Playbook' {
        Write-Output "Playbook for $SkillSlug ($SkillId)"
        for ($i = 0; $i -lt $WorkflowSteps.Count; $i++) {
            Write-Output ("{0}. {1}" -f ($i + 1), $WorkflowSteps[$i].Step)
            foreach ($act in $WorkflowSteps[$i].Actions) { Write-Output "   - $act" }
        }
        Write-Output "Rules:"
        foreach ($r in $Rules) { Write-Output "  * $r" }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
