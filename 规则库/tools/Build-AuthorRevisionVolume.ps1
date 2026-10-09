param(
    [Parameter(Mandatory = $true)][string]$RootDir,
    [Parameter(Mandatory = $true)][string]$ProjectName,
    [Parameter(Mandatory = $true)][string]$VolumeDirectoryName,
    [Parameter(Mandatory = $true)][string]$BaselineStatus,
    [string]$VolumeEndGatePath = '',
    [string]$VolumeEndGateSHA256 = '',
    [string]$CrossVolumeGatePath = '',
    [string]$CrossVolumeGateSHA256 = '',
    [string]$RelationshipGatePath = '',
    [string]$RelationshipGateSHA256 = ''
)

$ErrorActionPreference = 'Stop'

function Get-RelativeMarkdownPath {
    param([string]$FromDirectory, [string]$ToPath)
    return ([System.IO.Path]::GetRelativePath($FromDirectory, $ToPath) -replace '\\', '/')
}

function Get-SHA256FromText {
    param([AllowEmptyString()][string]$Text)
    $algorithm = [System.Security.Cryptography.SHA256]::Create()
    try {
        $bytes = [System.Text.Encoding]::UTF8.GetBytes($Text)
        return ([System.BitConverter]::ToString($algorithm.ComputeHash($bytes)) -replace '-', '')
    } finally {
        $algorithm.Dispose()
    }
}

function ConvertTo-SingleQuotedYaml {
    param([AllowEmptyString()][string]$Value)
    return "'$(($Value -replace "'", "''"))'"
}

function Resolve-GateEvidence {
    param([string]$Kind, [string]$Path, [string]$ExpectedSHA256, [string]$Root)
    if ([string]::IsNullOrWhiteSpace($Path)) {
        throw "$Kind gate path is required. BaselineStatus is informational and cannot replace gate evidence."
    }
    if ($ExpectedSHA256 -notmatch '^[A-Fa-f0-9]{64}$') {
        throw "$Kind gate expected SHA256 is required and must contain exactly 64 hexadecimal characters."
    }
    $candidate = if ([System.IO.Path]::IsPathFullyQualified($Path)) { $Path } else { Join-Path $Root $Path }
    $resolved = [System.IO.Path]::GetFullPath($candidate)
    $rootFull = [System.IO.Path]::GetFullPath($Root).TrimEnd('\\')
    if (-not $resolved.StartsWith($rootFull + '\\', [System.StringComparison]::OrdinalIgnoreCase)) {
        throw "$Kind gate file must remain inside the project root: $resolved"
    }
    if (-not (Test-Path -LiteralPath $resolved -PathType Leaf)) {
        throw "$Kind gate file missing: $resolved"
    }
    if ([System.IO.Path]::GetExtension($resolved) -ne '.md') {
        throw "$Kind gate must be a Markdown evidence file: $resolved"
    }
    $actual = (Get-FileHash -Algorithm SHA256 -LiteralPath $resolved).Hash.ToUpperInvariant()
    $expected = $ExpectedSHA256.ToUpperInvariant()
    if ($actual -ne $expected) {
        throw "$Kind gate SHA256 mismatch: $resolved (expected $expected, actual $actual)"
    }
    return [pscustomobject][ordered]@{ kind = $Kind; path = $resolved; sha256 = $actual }
}

function Assert-TemporaryDirectoryIdentity {
    param([string]$TemporaryDirectory, [string]$ExpectedParent, [string]$RequiredLeafPrefix)
    $temporaryFull = [System.IO.Path]::GetFullPath($TemporaryDirectory).TrimEnd('\\')
    $actualParent = [System.IO.Path]::GetFullPath((Split-Path -Parent $temporaryFull)).TrimEnd('\\')
    $requiredParent = [System.IO.Path]::GetFullPath($ExpectedParent).TrimEnd('\\')
    $leaf = Split-Path -Leaf $temporaryFull
    if (-not $actualParent.Equals($requiredParent, [System.StringComparison]::OrdinalIgnoreCase)) {
        throw "Temporary directory parent is outside the author revision root: $temporaryFull"
    }
    if (-not $leaf.StartsWith($RequiredLeafPrefix, [System.StringComparison]::Ordinal)) {
        throw "Temporary directory name does not have the required prefix: $temporaryFull"
    }
    return $temporaryFull
}

$root = [System.IO.Path]::GetFullPath($RootDir).TrimEnd('\\')
if (-not (Test-Path -LiteralPath $root -PathType Container)) { throw "Project root missing: $root" }
$projectNameValue = ($ProjectName -replace '[\r\n]+', ' ').Trim()
if ([string]::IsNullOrWhiteSpace($projectNameValue)) { throw 'ProjectName cannot be empty.' }
if ($projectNameValue.Length -gt 200) { throw 'ProjectName must not exceed 200 characters.' }
$match = [regex]::Match($VolumeDirectoryName, '^第(?<number>\d{2})卷_(?<title>[^\\/:*?"<>|]+)$')
if (-not $match.Success) { throw "Invalid volume directory name: $VolumeDirectoryName" }
$number = $match.Groups['number'].Value
$title = $match.Groups['title'].Value
$baselineStatusNote = ($BaselineStatus -replace '[\r\n]+', ' ').Trim()
if ([string]::IsNullOrWhiteSpace($baselineStatusNote)) { throw 'BaselineStatus cannot be empty.' }
if ($baselineStatusNote.Length -gt 500) { throw 'BaselineStatus informational note must not exceed 500 characters.' }

$sourceVolume = Join-Path $root ("02_写作库\06_当前卷执行包\{0}" -f $VolumeDirectoryName)
$sourceFormal = Join-Path $sourceVolume '02_正式章节'
$sourceIndex = Join-Path $sourceVolume ("04_卷内索引\第{0}卷_卷内索引.md" -f $number)
$sourceProfile = Join-Path $sourceVolume ("04_卷内索引\第{0}卷_现行正式章TXT来源清单.json" -f $number)
$volumeOutline = Join-Path $root ("02_写作库\04_卷纲\{0}.md" -f $VolumeDirectoryName)
$detailOutline = Join-Path $root ("02_写作库\05_细纲\{0}.md" -f $VolumeDirectoryName)
$authorRoot = Join-Path $root '02_写作库\07_正式正文库\作者修改库'
$destination = Join-Path $authorRoot $VolumeDirectoryName
$volumeEndRoot = Join-Path $root ("05_核验库\05_卷终核验\{0}" -f $VolumeDirectoryName)
if ([string]::IsNullOrWhiteSpace($VolumeEndGatePath)) {
    $VolumeEndGatePath = Join-Path $volumeEndRoot ("第{0}卷_卷终总卡.md" -f $number)
}
if ([string]::IsNullOrWhiteSpace($CrossVolumeGatePath)) {
    $CrossVolumeGatePath = Join-Path $volumeEndRoot ("第{0}卷_跨卷交接.md" -f $number)
}
if ([string]::IsNullOrWhiteSpace($RelationshipGatePath)) {
    $RelationshipGatePath = Join-Path $root ("06_工具\机械验收报告\第{0}卷_关系机械验收.md" -f $number)
}

foreach ($requiredDirectory in @($sourceFormal, $authorRoot)) {
    if (-not (Test-Path -LiteralPath $requiredDirectory -PathType Container)) { throw "Required directory missing: $requiredDirectory" }
}
foreach ($requiredFile in @($sourceIndex, $sourceProfile, $volumeOutline, $detailOutline)) {
    if (-not (Test-Path -LiteralPath $requiredFile -PathType Leaf)) { throw "Required file missing: $requiredFile" }
}
if (Test-Path -LiteralPath $destination) {
    throw "Author revision volume already exists and must not be overwritten: $destination"
}

# Immutable evidence files and their expected hashes are the gates. BaselineStatus is stored only as a note.
$gateEvidence = @(
    Resolve-GateEvidence -Kind 'volume-end' -Path $VolumeEndGatePath -ExpectedSHA256 $VolumeEndGateSHA256 -Root $root
    Resolve-GateEvidence -Kind 'cross-volume' -Path $CrossVolumeGatePath -ExpectedSHA256 $CrossVolumeGateSHA256 -Root $root
    Resolve-GateEvidence -Kind 'relationship' -Path $RelationshipGatePath -ExpectedSHA256 $RelationshipGateSHA256 -Root $root
)

try { $profile = Get-Content -Raw -LiteralPath $sourceProfile -Encoding UTF8 | ConvertFrom-Json }
catch { throw "Source profile is not valid JSON: $sourceProfile. $($_.Exception.Message)" }
$sourceProfileSHA256 = (Get-FileHash -Algorithm SHA256 -LiteralPath $sourceProfile).Hash.ToUpperInvariant()
$profileChapters = @($profile.chapters)
if ($profileChapters.Count -eq 0) { throw "Empty source profile: $sourceProfile" }
$actualFormalFiles = @(Get-ChildItem -LiteralPath $sourceFormal -File -Filter '*.md' | Sort-Object Name)
if ($actualFormalFiles.Count -ne $profileChapters.Count) {
    throw "Formal chapter count differs from source profile: files=$($actualFormalFiles.Count), profile=$($profileChapters.Count)"
}

$chapterBuilds = [System.Collections.Generic.List[object]]::new()
$chapterRows = [System.Collections.Generic.List[object]]::new()
$chapterLinks = [System.Collections.Generic.List[string]]::new()
$seenIds = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
$seenFiles = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
$sourceFormalFull = [System.IO.Path]::GetFullPath($sourceFormal).TrimEnd('\\')
$sourceFormalPrefix = $sourceFormalFull + '\\'
$entryName = "00_第{0}卷作者修改入口.md" -f $number
$sourceIndexLink = Get-RelativeMarkdownPath $destination $sourceIndex
$sourceProfileLink = Get-RelativeMarkdownPath $destination $sourceProfile
$volumeOutlineLink = Get-RelativeMarkdownPath $destination $volumeOutline
$detailOutlineLink = Get-RelativeMarkdownPath $destination $detailOutline

# Full read-only preflight: every source chapter is checked before the temporary directory exists.
foreach ($chapter in $profileChapters) {
    $chapterId = ([string]$chapter.id).Trim()
    $chapterFile = ([string]$chapter.file).Trim()
    $chapterTitle = [string]$chapter.title
    $profileSHA256 = ([string]$chapter.sha256).Trim().ToUpperInvariant()
    if ($chapterId -notmatch '^C\d{3}$') { throw "Invalid chapter id in source profile: $chapterId" }
    if (-not $seenIds.Add($chapterId)) { throw "Duplicate chapter id in source profile: $chapterId" }
    if ([string]::IsNullOrWhiteSpace($chapterFile) -or $chapterFile -ne [System.IO.Path]::GetFileName($chapterFile) -or [System.IO.Path]::GetExtension($chapterFile) -ne '.md') {
        throw "Invalid chapter file name in source profile: $chapterFile"
    }
    if (-not $seenFiles.Add($chapterFile)) { throw "Duplicate chapter file in source profile: $chapterFile" }
    if ([string]::IsNullOrWhiteSpace($chapterTitle)) { throw "Empty chapter title in source profile: $chapterId" }
    if ($profileSHA256 -notmatch '^[A-F0-9]{64}$') { throw "Missing or invalid source SHA256: $chapterId" }
    $expectedBodyNonspace = 0
    if (-not [int]::TryParse([string]$chapter.expectedBodyNonspace, [ref]$expectedBodyNonspace) -or $expectedBodyNonspace -le 0) {
        throw "Missing or invalid expectedBodyNonspace: $chapterId"
    }

    $sourcePath = [System.IO.Path]::GetFullPath((Join-Path $sourceFormal $chapterFile))
    if (-not $sourcePath.StartsWith($sourceFormalPrefix, [System.StringComparison]::OrdinalIgnoreCase)) { throw "Chapter path escapes source directory: $sourcePath" }
    if (-not (Test-Path -LiteralPath $sourcePath -PathType Leaf)) { throw "Formal source chapter missing: $sourcePath" }
    $raw = [System.IO.File]::ReadAllText($sourcePath, [System.Text.Encoding]::UTF8)
    if ($raw.IndexOf([char]0) -ge 0) { throw "Formal source chapter contains a NUL character: $sourcePath" }
    $normalized = ($raw -replace "`r`n", "`n") -replace "`r", "`n"
    $titleMatch = [regex]::Match($normalized, '(?m)^# .+$')
    if (-not $titleMatch.Success -or $titleMatch.Value.TrimEnd() -ne ('# ' + $chapterTitle)) { throw "Formal title differs from source profile: $sourcePath" }
    $associationMatch = [regex]::Match($normalized, '(?m)^## 文件关联\s*$')
    $bodyEnd = if ($associationMatch.Success -and $associationMatch.Index -gt $titleMatch.Index) { $associationMatch.Index } else { $normalized.Length }
    $chapterText = $normalized.Substring($titleMatch.Index, $bodyEnd - $titleMatch.Index).TrimEnd()
    $bodyStart = $titleMatch.Index + $titleMatch.Length
    $body = $normalized.Substring($bodyStart, $bodyEnd - $bodyStart).Trim()
    $bodyNonspace = ($body -replace '\s', '').Length
    if ($bodyNonspace -ne $expectedBodyNonspace) { throw "Formal body length differs from source profile: $sourcePath" }
    $sourceSHA256 = (Get-FileHash -Algorithm SHA256 -LiteralPath $sourcePath).Hash.ToUpperInvariant()
    if ($sourceSHA256 -ne $profileSHA256) { throw "Formal source SHA256 differs from source profile: $sourcePath" }

    $sourceLink = Get-RelativeMarkdownPath $destination $sourcePath
    $frontMatter = @(
        '---',
        ("project: {0}" -f (ConvertTo-SingleQuotedYaml $projectNameValue)),
        ("volume: {0}" -f (ConvertTo-SingleQuotedYaml $VolumeDirectoryName)),
        '文件类型: 作者修改正文',
        ("正式章: {0}" -f $chapterId),
        'status: 待作者阅读修改',
        ("created: {0}" -f (Get-Date -Format 'yyyy-MM-dd')),
        ("源正式章SHA256: {0}" -f $sourceSHA256),
        ("卷纲: {0}" -f (ConvertTo-SingleQuotedYaml "[现行卷纲](<$volumeOutlineLink>)")),
        ("细纲: {0}" -f (ConvertTo-SingleQuotedYaml "[现行细纲](<$detailOutlineLink>)")),
        ("执行入口: {0}" -f (ConvertTo-SingleQuotedYaml "[本卷作者修改入口](<$entryName>)")),
        ("来源工作单元: {0}" -f (ConvertTo-SingleQuotedYaml "[AI验收后现行正式章](<$sourceLink>)")),
        ("核验记录: {0}" -f (ConvertTo-SingleQuotedYaml '门1：作者修改完成后锁定并逐章对比；门2：仅作者另行要求时生成独立润色候选并按新SHA重核；门3：作者复读候选并二次明确确认后才可扶正入库')),
        ("修改记录: {0}" -f (ConvertTo-SingleQuotedYaml "待创建：05_核验库/04_修改记录/$VolumeDirectoryName/第${number}卷_作者修改对比与润色记录.md")),
        '---',
        ''
    ) -join "`n"
    $destinationText = $frontMatter + $chapterText + "`n"
    if ($destinationText.IndexOf([char]0) -ge 0) { throw "Generated copy contains a NUL character: $chapterFile" }
    $storySHA256 = Get-SHA256FromText ($chapterText + "`n")
    $copySHA256 = Get-SHA256FromText $destinationText
    $chapterBuilds.Add([pscustomobject][ordered]@{ id=$chapterId; file=$chapterFile; title=$chapterTitle; sourcePath=$sourcePath; sourceSHA256=$sourceSHA256; bodyNonspace=$bodyNonspace; destinationText=$destinationText; authorCopyInitialSHA256=$copySHA256 })
    $chapterRows.Add([pscustomobject][ordered]@{ id=$chapterId; file=$chapterFile; title=$chapterTitle; sourceFile=$sourceLink; sourceSHA256=$sourceSHA256; baselineStorySHA256=$storySHA256; baselineBodyNonspace=$bodyNonspace; authorCopyInitialSHA256=$copySHA256 })
    $chapterLinks.Add(("- [{0} {1}](<{2}>)" -f $chapterId, $chapterTitle, $chapterFile))
}
$profileFiles = @($profileChapters | ForEach-Object { ([string]$_.file).Trim() } | Sort-Object)
$diskFiles = @($actualFormalFiles | ForEach-Object Name | Sort-Object)
if ((Compare-Object $profileFiles $diskFiles).Count -ne 0) { throw 'Formal chapter file set differs from the source profile.' }

$totalBodyNonspace = [int64](($chapterRows | Measure-Object baselineBodyNonspace -Sum).Sum)
$gateRows = @($gateEvidence | ForEach-Object { [pscustomobject][ordered]@{ kind=$_.kind; file=Get-RelativeMarkdownPath $destination $_.path; sha256=$_.sha256 } })
$manifest = [ordered]@{
    project=$projectNameValue; volume=$VolumeDirectoryName; created=(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')
    status='待作者阅读修改；不是作者扶正版本'; baselineStatusNote=$baselineStatusNote; gateEvidence=$gateRows
    sourceIndex=$sourceIndexLink; sourceProfile=$sourceProfileLink; sourceProfileSHA256=$sourceProfileSHA256; expectedChapters=$chapterRows.Count
    expectedBodyNonspaceTotal=$totalBodyNonspace; chapters=$chapterRows.ToArray()
}
$manifestText = ($manifest | ConvertTo-Json -Depth 10) + "`n"
$libraryReadme = Get-RelativeMarkdownPath $destination (Join-Path $authorRoot 'README_作者修改与扶正流程.md')
$entryLines = @(
    ("# 第{0}卷《{1}》作者修改入口" -f $number, $title), '',
    '> 当前状态：待作者阅读修改；不是作者扶正版本。  ',
    ("> 建立日期：{0}  " -f (Get-Date -Format 'yyyy-MM-dd')),
    ("> AI验收来源说明（仅说明，不作为门禁）：{0}  " -f $baselineStatusNote),
    ("> 章节范围：{0}—{1}，共{2}章。  " -f $chapterBuilds[0].id, $chapterBuilds[$chapterBuilds.Count - 1].id, $chapterRows.Count),
    ("> 正文基线非空白字符：{0}。" -f $totalBodyNonspace), '',
    '## 作者怎样修改', '',
    '1. 按下列章序逐章阅读并直接修改章文件中的标题或故事正文。',
    '2. 文件顶部属性用于记录来源与SHA，原则上不要删除；误删或改名时，AI对比前先恢复文件身份，不擅自覆盖正文。',
    '3. 本目录是作者修改稿唯一工作区；不要反向修改“06_当前卷执行包”中的AI验收源章。',
    ('4. 全卷修改完成后明确说：`第{0}卷作者修改完成，请锁定并逐章对比`。这只启动快照、对比和核验，不启动润色或扶正。' -f $number),
    ('5. 需要润色时另说：`第{0}卷需要润色，请基于作者完成稿生成润色候选`。候选独立存放并按新SHA重核，不覆盖作者稿。' -f $number),
    ('6. 复读候选后明确说：`第{0}卷最终稿没问题，确认扶正并放入正式正文库`，才可把作者点名的最终版本入库。' -f $number), '',
    '## 构建门禁存证', '',
    '以下证据文件及SHA是机械门禁；自由文本状态说明不参与放行：'
)
$entryLines += @($gateRows | ForEach-Object { '- {0}：[{1}](<{1}>)；SHA256 `{2}`' -f $_.kind, $_.file, $_.sha256 })
$entryLines += @('', '## 来源存证', '',
    ("- [AI验收卷内索引](<{0}>)" -f $sourceIndexLink),
    ("- [AI验收TXT来源清单](<{0}>)" -f $sourceProfileLink),
    ("- [本卷作者修改基线清单](<00_第{0}卷作者修改基线清单.json>)" -f $number),
    ("- [作者修改与扶正总流程](<{0}>)" -f $libraryReadme), '', '## 章节入口', '')
$entryLines += $chapterLinks.ToArray()
$entryLines += @('', '## 文件关联', '',
    ("- 上游依据：[AI验收卷内索引](<{0}>)、[AI验收TXT来源清单](<{1}>)、[作者修改与扶正总流程](<{2}>)。" -f $sourceIndexLink, $sourceProfileLink, $libraryReadme),
    ("- 同层互证：[本卷作者修改基线清单](<00_第{0}卷作者修改基线清单.json>)及本页所列全部作者修改章。" -f $number),
    '- 下游使用：门1锁定与逐章差异；作者另行要求时进入门2独立润色候选及新SHA重核；作者复读并二次确认后才进入门3扶正记录与正式正文库。',
    '- 变更回写：任一作者修改章变化后，保留作者完成版快照，更新差异记录、SHA、索引、TXT及受影响连续性证据；不得覆盖AI验收源章。', '')
$entryText = $entryLines -join "`n"
if ($manifestText.IndexOf([char]0) -ge 0 -or $entryText.IndexOf([char]0) -ge 0) { throw 'Generated manifest or entry contains a NUL character.' }

$temporaryPrefix = ".anwf-author-revision-$number-"
$temporaryDirectory = Join-Path $authorRoot ($temporaryPrefix + [guid]::NewGuid().ToString('N') + '.pending')
$temporaryDirectory = Assert-TemporaryDirectoryIdentity $temporaryDirectory $authorRoot $temporaryPrefix
$temporaryIdentityValidated = $true
$temporaryCreated = $false
$committed = $false
$utf8NoBom = [System.Text.UTF8Encoding]::new($false)

try {
    if (Test-Path -LiteralPath $temporaryDirectory) { throw "Validated temporary directory unexpectedly exists: $temporaryDirectory" }
    [System.IO.Directory]::CreateDirectory($temporaryDirectory) | Out-Null
    $temporaryCreated = $true
    foreach ($chapterBuild in $chapterBuilds) {
        [System.IO.File]::WriteAllText((Join-Path $temporaryDirectory $chapterBuild.file), $chapterBuild.destinationText, $utf8NoBom)
    }
    $temporaryManifestPath = Join-Path $temporaryDirectory ("00_第{0}卷作者修改基线清单.json" -f $number)
    $temporaryEntryPath = Join-Path $temporaryDirectory $entryName
    [System.IO.File]::WriteAllText($temporaryManifestPath, $manifestText, $utf8NoBom)
    [System.IO.File]::WriteAllText($temporaryEntryPath, $entryText, $utf8NoBom)

    $temporaryFiles = @(Get-ChildItem -LiteralPath $temporaryDirectory -File)
    $temporaryDirectories = @(Get-ChildItem -LiteralPath $temporaryDirectory -Directory)
    if ($temporaryDirectories.Count -ne 0 -or $temporaryFiles.Count -ne ($chapterBuilds.Count + 2)) { throw 'Temporary output file set is invalid.' }
    foreach ($chapterBuild in $chapterBuilds) {
        $path = Join-Path $temporaryDirectory $chapterBuild.file
        $text = [System.IO.File]::ReadAllText($path, [System.Text.Encoding]::UTF8)
        if ($text.IndexOf([char]0) -ge 0 -or (Get-FileHash -Algorithm SHA256 -LiteralPath $path).Hash -ne $chapterBuild.authorCopyInitialSHA256) { throw "Temporary chapter failed NUL or SHA verification: $path" }
        if (-not $text.Contains("源正式章SHA256: $($chapterBuild.sourceSHA256)")) { throw "Temporary chapter lost source SHA: $path" }
        $titleCheck = [regex]::Match($text, '(?m)^# .+$')
        if (-not $titleCheck.Success -or $titleCheck.Value.TrimEnd() -ne ('# ' + $chapterBuild.title)) { throw "Temporary chapter title mismatch: $path" }
        $bodyCheck = $text.Substring($titleCheck.Index + $titleCheck.Length).Trim()
        if (($bodyCheck -replace '\s', '').Length -ne $chapterBuild.bodyNonspace) { throw "Temporary chapter body length mismatch: $path" }
    }
    try { $verifiedManifest = Get-Content -Raw -LiteralPath $temporaryManifestPath -Encoding UTF8 | ConvertFrom-Json }
    catch { throw "Temporary manifest is invalid JSON: $($_.Exception.Message)" }
    if ([int]$verifiedManifest.expectedChapters -ne $chapterBuilds.Count -or [int64]$verifiedManifest.expectedBodyNonspaceTotal -ne $totalBodyNonspace -or @($verifiedManifest.chapters).Count -ne $chapterBuilds.Count -or @($verifiedManifest.gateEvidence).Count -ne 3) { throw 'Temporary manifest totals are invalid.' }
    foreach ($row in @($verifiedManifest.chapters)) {
        $matching = @($chapterBuilds | Where-Object id -eq ([string]$row.id))
        if ($matching.Count -ne 1 -or (Get-FileHash -Algorithm SHA256 -LiteralPath (Join-Path $temporaryDirectory ([string]$row.file))).Hash -ne [string]$row.authorCopyInitialSHA256) { throw "Temporary manifest chapter SHA mismatch: $([string]$row.id)" }
    }
    foreach ($gate in @($verifiedManifest.gateEvidence)) {
        $matching = @($gateRows | Where-Object kind -eq ([string]$gate.kind))
        if ($matching.Count -ne 1 -or [string]$gate.sha256 -ne $matching[0].sha256) { throw "Temporary manifest gate mismatch: $([string]$gate.kind)" }
    }
    $verifiedEntry = [System.IO.File]::ReadAllText($temporaryEntryPath, [System.Text.Encoding]::UTF8)
    if ($verifiedEntry.IndexOf([char]0) -ge 0 -or -not $verifiedEntry.Contains('门1锁定与逐章差异') -or -not $verifiedEntry.Contains('门2独立润色候选') -or -not $verifiedEntry.Contains('门3扶正记录')) { throw 'Temporary entry failed three-gate or NUL verification.' }
    foreach ($chapterBuild in $chapterBuilds) {
        $expectedLink = "- [$($chapterBuild.id) $($chapterBuild.title)](<$($chapterBuild.file)>)"
        if (-not $verifiedEntry.Contains($expectedLink)) { throw "Temporary entry is missing a chapter link: $($chapterBuild.id)" }
    }

    # Detect source or gate drift during temporary output construction before the same-parent commit.
    if ((Get-FileHash -Algorithm SHA256 -LiteralPath $sourceProfile).Hash -ne $sourceProfileSHA256) {
        throw "Source profile changed during the build: $sourceProfile"
    }
    foreach ($chapterBuild in $chapterBuilds) {
        if ((Get-FileHash -Algorithm SHA256 -LiteralPath $chapterBuild.sourcePath).Hash -ne $chapterBuild.sourceSHA256) {
            throw "Formal source chapter changed during the build: $($chapterBuild.sourcePath)"
        }
    }
    foreach ($gate in $gateEvidence) {
        if ((Get-FileHash -Algorithm SHA256 -LiteralPath $gate.path).Hash -ne $gate.sha256) {
            throw "$($gate.kind) gate changed during the build: $($gate.path)"
        }
    }

    if (Test-Path -LiteralPath $destination) { throw "Author revision target appeared during build: $destination" }
    Move-Item -LiteralPath $temporaryDirectory -Destination $destination
    $committed = $true
} catch {
    $failure = $_
    if (-not $committed -and $temporaryCreated -and $temporaryIdentityValidated -and (Test-Path -LiteralPath $temporaryDirectory)) {
        try {
            $cleanupCandidate = Assert-TemporaryDirectoryIdentity $temporaryDirectory $authorRoot $temporaryPrefix
            if ($cleanupCandidate.Equals($destination, [System.StringComparison]::OrdinalIgnoreCase)) { throw 'Refusing to clean the destination.' }
            Remove-Item -LiteralPath $cleanupCandidate -Recurse -Force
        } catch { throw "Build failed: $($failure.Exception.Message) Temporary cleanup also failed: $($_.Exception.Message)" }
    }
    throw $failure
}

[pscustomobject]@{
    Volume=$VolumeDirectoryName; Chapters=$chapterRows.Count; BodyNonspace=$totalBodyNonspace; Destination=$destination
    Entry=(Join-Path $destination $entryName); Manifest=(Join-Path $destination ("00_第{0}卷作者修改基线清单.json" -f $number))
    VolumeEndGateSHA256=$gateRows[0].sha256; CrossVolumeGateSHA256=$gateRows[1].sha256; RelationshipGateSHA256=$gateRows[2].sha256
}


