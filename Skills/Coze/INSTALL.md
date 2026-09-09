# AI小说完整生产：Coze安装与调用合同

当前源码根为 [Skill/src](Skill/src/)，包含 [SKILL.md](Skill/src/SKILL.md)与 `references`。S13只生成源码；可上传ZIP、发行清单与SHA256SUMS由S14生成。在S14完成前，不应声称Coze发行包已经构建或验证。

## 导入

1. 在Coze技能导入位置选择S14产生的单根ZIP；调试源码时，保持 `SKILL.md` 位于导入根，`references` 与它同级。
2. frontmatter必须且只包含 `name`、`description`、`required_skills`；当前 `required_skills` 为空数组。
3. 导入后检查引用入口、阶段图、规则索引与合同索引均可读取，不能只看“导入成功”。

## 调用方责任

- 调用方必须按SKILL中的“必需输入合同”提供完整文本或无损分段、授权状态、对象身份以及外部计算的计数/SHA等证据。
- Coze没有可核验本地能力时，只返回候选、判断与 `required_external_actions`；本地保存、原子替换、Schema、SHA和网关调用由外部编排器执行并回传结果。
- 缺少安全关键输入时必须返回 `status: blocked`，不能猜测后继续。
- 候选生成不等于覆盖原稿、正式扶正、作者采用或真实运行验收。

## 更新与验收

源码由 `BuildAndRelease/scripts/Render-ProductSkill.ps1` 确定性重建，禁止直接手改。S14打包后还须做干净解压、UTF-8/NFC、路径安全、隐私、链接、文件清单和SHA核验；这些机械结果不替代主AI语义复读和作者确认。
