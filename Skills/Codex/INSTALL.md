# AI小说完整生产：Codex安装与验收

当前目录提供两种Codex源码，业务规则一致，安装形态不同。S13只生成可审查源码；ZIP、发行清单与SHA256SUMS由S14生成。在S14完成前，不应把 `releases/v1.0.0` 或任何ZIP视为已交付。

## PersonalPlugin

源码根为 [PersonalPlugin/src](PersonalPlugin/src/)；清单是 [plugin.json](PersonalPlugin/src/.codex-plugin/plugin.json)，技能入口是 [SKILL.md](PersonalPlugin/src/skills/ainovel-production/SKILL.md)。安装或本地测试时必须保持 `.codex-plugin`、`skills` 及其相对目录不变，插件名和技能目录均为 `ainovel-production`。

## SkillHub

导入根为 [SkillHub/src](SkillHub/src/)；根目录直接包含 [SKILL.md](SkillHub/src/SKILL.md)和 `references`，不得再包一层产品目录。S14生成的SkillHub ZIP也必须保持这一单根结构。

## 安装前机械验收

1. 全部文本可按UTF-8读取，路径采用Unicode NFC，且不存在绝对本机路径或私有证据。
2. Codex `SKILL.md` frontmatter只含 `name` 和 `description`。
3. PersonalPlugin的 `plugin.json` 通过插件清单校验，且只声明实际存在的 `skills`。
4. `references/manifests/source-map.tsv` 的源SHA、输出SHA和字节数与文件一致，Markdown链接全部可达。
5. 安装后第一次使用仍须按引用入口提交读取回执；安装成功不等于规则已读、模型已调用或项目已通过文学验收。

## 更新

本目录由 `BuildAndRelease/scripts/Render-ProductSkill.ps1` 从产品RuleLibrary重建。发现问题应修改正式源后重建；不要直接手改生成文件。正式更新必须重新执行S13校验，并在S14重建全部相关ZIP和SHA。
