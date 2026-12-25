-- Animation style config: Rifle · Stealth
---@type KtwrCategory
Config.Categories[#Config.Categories + 1] = {
    key = 'rifleStealth',
    label = 'Rifle · Stealth',
    field = 'stealth',
    styles = {
        { label = 'Low Ready', clipset = 'ktwr_r_stealth_lowready' },
        { label = 'High Ready', clipset = 'ktwr_r_stealth_highready' },
    },
}
