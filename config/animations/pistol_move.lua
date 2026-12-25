-- Animation style config: Pistol · Movement
---@type KtwrCategory
Config.Categories[#Config.Categories + 1] = {
    key = 'pistolMove',
    label = 'Pistol · Movement',
    field = 'move',
    styles = {
        { label = 'SUL Stance', clipset = 'ktwr_p_move_positionsul' },
        { label = 'Low Ready', clipset = 'ktwr_p_move_lowready' },
        { label = 'Low Ready + High Run', clipset = 'ktwr_p_move_lowreadyhighrun' },
        { label = 'Compressed Low Ready', clipset = 'ktwr_p_move_compressedlowready' },
        { label = 'Compressed Low Ready + One-Hand Run', clipset = 'ktwr_p_move_compressedlowready1handrun' },
        { label = 'Chest Ready with Two Hands', clipset = 'ktwr_p_move_chestreadywith2hand' },
        { label = 'Chest Ready with Two Hands + Low Run', clipset = 'ktwr_p_move_chestreadywith2handlowrun' },
        { label = 'Temple Index', clipset = 'ktwr_p_move_templeindex' },
        { label = 'Temple Index + Low Run', clipset = 'ktwr_p_move_templeindexlowrun' },
        { label = 'Temple Index + High Run', clipset = 'ktwr_p_move_templeindexhighrun' },
        { label = 'Chest Ready', clipset = 'ktwr_p_move_chestready' },
        { label = 'Belt Relaxed', clipset = 'ktwr_p_move_beltrelaxed' },
    },
}
