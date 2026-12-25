-- 动画风格配置：手枪 · 移动
---@type KtwrCategory
Config.Categories[#Config.Categories + 1] = {
    key = 'pistolMove',
    label = '手枪 · 移动',
    field = 'move',
    styles = {
        { label = 'SUL姿势', clipset = 'ktwr_p_move_positionsul' },
        { label = '低警戒', clipset = 'ktwr_p_move_lowready' },
        { label = '低警戒+高位奔跑', clipset = 'ktwr_p_move_lowreadyhighrun' },
        { label = '压缩低警戒', clipset = 'ktwr_p_move_compressedlowready' },
        { label = '压缩低警戒+单手奔跑', clipset = 'ktwr_p_move_compressedlowready1handrun' },
        { label = '双手胸前预备', clipset = 'ktwr_p_move_chestreadywith2hand' },
        { label = '双手胸前预备+低位奔跑', clipset = 'ktwr_p_move_chestreadywith2handlowrun' },
        { label = '太阳穴贴枪', clipset = 'ktwr_p_move_templeindex' },
        { label = '太阳穴贴枪+低位奔跑', clipset = 'ktwr_p_move_templeindexlowrun' },
        { label = '太阳穴贴枪+高位奔跑', clipset = 'ktwr_p_move_templeindexhighrun' },
        { label = '胸前预备', clipset = 'ktwr_p_move_chestready' },
        { label = '腰际放松', clipset = 'ktwr_p_move_beltrelaxed' },
    },
}
