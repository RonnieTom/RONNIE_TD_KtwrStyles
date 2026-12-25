-- Animation style config: Pistol · Stealth
---@type KtwrCategory
Config.Categories[#Config.Categories + 1] = {
    key = 'pistolStealth',
    label = 'Pistol · Stealth',
    field = 'stealth',
    styles = {
        { label = 'SUL + Compressed Walk', clipset = 'ktwr_p_stealth_positionsulcompressedwalk' },
        { label = 'SUL Stance', clipset = 'ktwr_p_stealth_positionsul' },
        { label = 'Calm Down', clipset = 'ktwr_p_stealth_calmdown' },
        { label = 'Compressed + SUL Walk', clipset = 'ktwr_p_stealth_compressedsulwalk' },
        { label = 'Compressed Ready', clipset = 'ktwr_p_stealth_compressedready' },
        { label = 'High Ready', clipset = 'ktwr_p_stealth_highready' },
    },
}
