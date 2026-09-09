# NovelProduction RuleLibrary

版本：1.0.0-dev  
产品：完整小说生产  
编辑策略：`GENERATED_READ_ONLY`；发现问题请修改AINovelWeights或SharedCore正式源并重建，禁止手改本目录。

## 唯一读取顺序

1. [发行与兼容声明](release.yaml)
2. [全阶段路由](flow/README.md)与[阶段图](flow/phase-map.yaml)
3. [规则治理](rules/governance/responsibility-matrix.yaml)和[rules/current](rules/current/)
4. [产品权重](weights/README.md)与[presets](presets/README.md)
5. [T03—T17合同](templates/contracts/README.md)、[项目骨架](templates/project-skeleton/)和模板索引
6. [逐资产选择清单](selection-manifest.yaml)及[输出SHA清单](manifests/file-manifest.tsv)

## 产品范围

本快照服务母纲、年表、跨卷台账、卷纲、W细纲、逐场生成、W写后核验、全卷连续性、PZ3、C重组和作者交付。作者只在母纲、卷纲、细纲与卷终修改／候选复读／二次扶正等业务闸门介入；自动规则不逐条询问作者。

当前包含55条accepted/stable公开权重快照、15条活动硬规则以及T03—T17合同族。08/15/14写后顺序为：08实际修改，15独立复核并退回08，预检后14执行PZ2；全卷连续性后14独立执行PZ3。

## 证据边界

源指纹：`10EB0E65AFBDE4DFDB9627D25E8A4DDF5CE27B7AE60C8BEE5D8D433CCB2847A2`。本目录只证明可追溯、脱敏和确定性产品快照；不单独证明模型真实调用、完整小说运行、作者文学效果确认或formal发行。
