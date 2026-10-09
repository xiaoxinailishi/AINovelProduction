# AI小说完整生产技能引用入口

本目录是 `novel-production` RuleLibrary 的最小公开执行闭包，共 208 个正式源文件。它服务于技能运行，不替代独立 RuleLibrary 发行包，也不包含逐条权重 YAML、来源语料、私有证据或构建工具。

## 固定读取顺序

1. [发行与兼容声明](rulelibrary/release.yaml)
2. [阶段图](rulelibrary/flow/phase-map.yaml)
3. [规则职责矩阵](rulelibrary/rules/governance/responsibility-matrix.yaml)、[规则关系](rulelibrary/rules/governance/relations.yaml)与[规则总索引](rulelibrary/rules/current/00_规则总索引.md)
4. 当前阶段涉及的规则正文
5. [合同索引](rulelibrary/templates/contracts/README.md)、[旧流程承接表](rulelibrary/rules/governance/legacy-workflow-replacement-map.yaml)及当前对象所需写作模板、设定模板、核验模板、Schema和项目骨架
6. [产品预设](rulelibrary/presets/README.md)与[聚合权重包](rulelibrary/weights/compiled/product-pack.jsonl)

## 身份与边界

- 产品范围：从项目真值、母纲和卷纲到W细纲、逐场正文、全卷连续性、C重组、作者交付与扶正的完整小说生产。
- RuleLibrary 版本：`1.0.0-dev`；状态：`development_snapshot`。
- RuleLibrary 源指纹：`10EB0E65AFBDE4DFDB9627D25E8A4DDF5CE27B7AE60C8BEE5D8D433CCB2847A2`。
- 本引用闭包指纹：`5B107F3A2EAEA7A1CF6C65A4ECB283FF4155918FE55FC6612AE334BFCC2A45C4`。
- 作者闸门：只在母纲、卷纲、W细纲以及卷终作者修改、候选复读和二次扶正等阶段图标记的闸门要求正式放行；任何阶段均可澄清实际需求或重大冲突，自动规则修复与复核不逐条新增审批。
- Markdown中指向未内嵌资产的链接会降级为“独立RuleLibrary路径”文字；小说运行必需的写作、设定、核验模板及旧11/17/19/20承接资产不得降级，必须随技能打包并通过闭包检查。
- [源文件与输出SHA映射](manifests/source-map.tsv)用于证明复制与链接降级，不证明真实模型调用、语义效果或作者验收。

## 沟通与执行分流

上面的固定读取顺序适用于已进入生产或核验的任务。无项目的需求探索先读[需求引导](interaction.md)，不强制建立项目或运行回执。选权读[阶段选权](stage-selection.md)，已有稿优化再读[优化与恢复](revision.md)。阶段别名与检索边界见[任务映射](stage-routing.json)，不改变正式阶段标识和放行条件。
