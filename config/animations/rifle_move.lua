-- 动画风格配置：步枪 · 移动
---@type KtwrCategory
Config.Categories[#Config.Categories + 1] = {
    key = 'rifleMove',
    label = '步枪 · 移动',
    field = 'move',
    styles = {
        { label = 'SUL姿势', clipset = 'ktwr_r_move_positionsul' },
        { label = 'SUL姿势+枪带冲刺', clipset = 'ktwr_r_move_positionsulslingsprint' },
        { label = 'SUL姿势+高位持枪冲刺', clipset = 'ktwr_r_move_positionsulhighportsprint' },
        { label = '低警戒', clipset = 'ktwr_r_move_lowready' },
        { label = '低警戒+枪带冲刺', clipset = 'ktwr_r_move_lowreadyslingsprint' },
        { label = '低警戒+高位持枪冲刺', clipset = 'ktwr_r_move_lowreadyhighportsprint' },
        { label = '放松抱枪', clipset = 'ktwr_r_move_relaxedcradle' },
        { label = '放松抱枪+枪带冲刺', clipset = 'ktwr_r_move_relaxedcradleslingsprint' },
        { label = '放松抱枪+高位持枪冲刺', clipset = 'ktwr_r_move_relaxedcradlehighportsprint' },
        { label = '枪带下垂', clipset = 'ktwr_r_move_slingdown' },
        { label = '枪带放松', clipset = 'ktwr_r_move_slingrelaxed' },
        { label = '枪带放松+枪带冲刺', clipset = 'ktwr_r_move_slingrelaxedslingsprint' },
        { label = '枪带放松+高位持枪冲刺', clipset = 'ktwr_r_move_slingrelaxedhighportsprint' },
        { label = '枪带高位', clipset = 'ktwr_r_move_slinghigh' },
        { label = '标准低警戒', clipset = 'ktwr_r_move_standardlowready' },
        { label = '标准低警戒+枪带冲刺', clipset = 'ktwr_r_move_standardlowreadyslingsprint' },
        { label = '标准低警戒+高位持枪冲刺', clipset = 'ktwr_r_move_standardlowreadyhighportsprint' },
        { label = '高位持枪', clipset = 'ktwr_r_move_highport' },
    },
}
