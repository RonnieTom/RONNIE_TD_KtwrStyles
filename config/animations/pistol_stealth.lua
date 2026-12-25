-- 动画风格配置：手枪 · 潜行
---@type KtwrCategory
Config.Categories[#Config.Categories + 1] = {
    key = 'pistolStealth',
    label = '手枪 · 潜行',
    field = 'stealth',
    styles = {
        { label = 'SUL+压缩行走', clipset = 'ktwr_p_stealth_positionsulcompressedwalk' },
        { label = 'SUL姿势', clipset = 'ktwr_p_stealth_positionsul' },
        { label = '冷静下压', clipset = 'ktwr_p_stealth_calmdown' },
        { label = '压缩+SUL行走', clipset = 'ktwr_p_stealth_compressedsulwalk' },
        { label = '压缩预备', clipset = 'ktwr_p_stealth_compressedready' },
        { label = '高警戒', clipset = 'ktwr_p_stealth_highready' },
    },
}
