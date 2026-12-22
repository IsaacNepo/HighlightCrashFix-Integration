local zh = locale == "zh" or locale == "zht" or locale == "zhr"

name = zh and "Highlight Crash Fix 高亮崩溃修复" or "Highlight Crash Fix"

description = zh and
[[修复使用模组时可能出现的一种崩溃，常在鼠标移到玩家或物品上时出现。

报错内容：componentactions.lua ... attempt to index a nil value
常见情况：鼠标移到玩家或物品上时游戏突然崩溃。

本模组的作用：
游戏查询某个模组的组件动作表时，不检查该表在本机是否存在，缺少时就会崩溃。
本模组让缺少的表按空表处理。
只在后台生效，不改变画面和玩法，不修改存档数据。
只修复这一种崩溃。

关于日志：
“Mod component actions are out of sync for mod X”中的 X 并不一定是崩溃的原因。

使用方法：只需房主在“服务器模组”中启用并重启世界。
其他玩家加入时会自动下载。可以加到已有的世界。]]
or
[[Fixes a crash that can happen when playing with mods,
often when the mouse moves over a player or an item.

Error text: componentactions.lua ... attempt to index a nil value

WHAT IT DOES
The game looks up a mod's component actions without checking that
the table exists on your side, and crashes when it is missing.
This mod makes a missing table count as empty. Background fix only:
nothing changes in looks or gameplay, and no save data is touched.
It only fixes this crash.

ABOUT THE LOG
The mod named in "Mod component actions are out of sync for mod X"
is not necessarily the cause of the crash.

HOW TO USE
Only the host needs to enable it (Server Mods) and restart the world.
Everyone who joins downloads it automatically.
Safe to add to an existing world.]]

author = "Isaac"
version = "1.0.8"

forumthread = ""

api_version = 10
api_version_dst = 10

dst_compatible = true
dont_starve_compatible = false
reign_of_giants_compatible = false
shipwrecked_compatible = false
hamlet_compatible = false

client_only_mod = false
all_clients_require_mod = true

-- Load order does not matter for the fix: it finds the game functions even
-- when another mod wrapped them first, and later wrappers keep working.
priority = -10

icon_atlas = "modicon.xml"
icon = "modicon.tex"

configuration_options = {}
