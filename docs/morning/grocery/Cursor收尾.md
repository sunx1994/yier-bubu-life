# 阶段 L「周三，今天一起去买菜」收尾任务

只收尾「早安，布布」阶段 L。先看根目录《3D玩法规划与开发分工.md》的阶段 L、docs/morning/grocery/grocery.mp4 和同目录 validation.log。沿用现有 2D 预渲染素材、配色和镜头，限改 scripts/morning/grocery/counter.gd 的 controls() 中的短句和排版，允许新建 tests/morning_grocery_wrap.gd 和 docs/morning/grocery/wrap/。重点检查改选时说话人、各付各的金额、余额不足后的提示、布布接袋、切菜和盛汤的前后衔接。用隔离测试档复用现有脚本，优先补测三部门下班、无预约、同事或配送占用、打断回家路线再继续、F1 离开再回来、买菜后改吃普通晚饭，以及 1120×630 和 1280×720 的按钮热区和遮挡。保留原测试全部断言，确认经典 2D、双熊周二、骑车和河边仍能进入。遇到核心问题只留最短复现和截图给 Codex，不动入口、按钮 ID、键位、角色动作、路线、计时、钱包、存读档和记忆，不改其他阶段。交付精简改动清单、测试结果和两种尺寸的关键截图到 wrap/，复用现有长录像，避免重复录制。停在 L 等 Codex 复核，不提交、不推送，不启动 M。

[实机](grocery.mp4) · [验证记录](validation.log) · [专项测试](../../../tests/morning_grocery.gd) · [点击走查](../../../tests/morning_grocery_play.gd)
