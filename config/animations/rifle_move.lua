-- Animation style config: Rifle · Movement
---@type KtwrCategory
Config.Categories[#Config.Categories + 1] = {
    key = 'rifleMove',
    label = 'Rifle · Movement',
    field = 'move',
    styles = {
        { label = 'SUL Stance', clipset = 'ktwr_r_move_positionsul' },
        { label = 'SUL Stance + Sling Sprint', clipset = 'ktwr_r_move_positionsulslingsprint' },
        { label = 'SUL Stance + High Port Sprint', clipset = 'ktwr_r_move_positionsulhighportsprint' },
        { label = 'Low Ready', clipset = 'ktwr_r_move_lowready' },
        { label = 'Low Ready + Sling Sprint', clipset = 'ktwr_r_move_lowreadyslingsprint' },
        { label = 'Low Ready + High Port Sprint', clipset = 'ktwr_r_move_lowreadyhighportsprint' },
        { label = 'Relaxed Cradle', clipset = 'ktwr_r_move_relaxedcradle' },
        { label = 'Relaxed Cradle + Sling Sprint', clipset = 'ktwr_r_move_relaxedcradleslingsprint' },
        { label = 'Relaxed Cradle + High Port Sprint', clipset = 'ktwr_r_move_relaxedcradlehighportsprint' },
        { label = 'Sling Down', clipset = 'ktwr_r_move_slingdown' },
        { label = 'Sling Relaxed', clipset = 'ktwr_r_move_slingrelaxed' },
        { label = 'Sling Relaxed + Sling Sprint', clipset = 'ktwr_r_move_slingrelaxedslingsprint' },
        { label = 'Sling Relaxed + High Port Sprint', clipset = 'ktwr_r_move_slingrelaxedhighportsprint' },
        { label = 'Sling High', clipset = 'ktwr_r_move_slinghigh' },
        { label = 'Standard Low Ready', clipset = 'ktwr_r_move_standardlowready' },
        { label = 'Standard Low Ready + Sling Sprint', clipset = 'ktwr_r_move_standardlowreadyslingsprint' },
        { label = 'Standard Low Ready + High Port Sprint', clipset = 'ktwr_r_move_standardlowreadyhighportsprint' },
        { label = 'High Port', clipset = 'ktwr_r_move_highport' },
    },
}
