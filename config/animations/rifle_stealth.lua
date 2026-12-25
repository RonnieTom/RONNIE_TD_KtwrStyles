-- 动画风格配置：步枪 · 潜行
---@type KtwrCategory
Config.Categories[#Config.Categories + 1] = {
    key = 'rifleStealth',
    label = '步枪 · 潜行',
    field = 'stealth',
    styles = {
        { label = '低警戒', clipset = 'ktwr_r_stealth_lowready' },
        { label = '高警戒', clipset = 'ktwr_r_stealth_highready' },
    },
}
