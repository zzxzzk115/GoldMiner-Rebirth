local i18n = { languages = {'en', 'zh'} }
local fontSets = {}
local preferenceFile = 'language.txt'

local STR = {
    en = {
        coop_outfit = 'Miner Outfit',
        coop_shirt = 'Shirt',
        coop_pants = 'Trousers',
        coop_color_hint = 'Left / Right to change colour',
        coop_save_error = 'Could not save your outfit.',
        color_original = 'Original',
        color_blue = 'Blue',
        color_teal = 'Teal',
        color_red = 'Red',
        color_violet = 'Violet',
        color_cream = 'Cream',
        coop_skip_pad = 'Finish early\nPress Select',
        coop_skip_key = 'Finish early\nPress Space',
        menu_coop = 'LAN Co-op',
        coop_create = 'Create Room',
        coop_nearby = 'Find Rooms',
        coop_ip = 'Join by IP',
        coop_hint = 'Two miners, one goal. Play on the same LAN.',
        coop_wait = 'Waiting for a miner',
        coop_find_hint = 'On the other device, choose Find Rooms.',
        coop_search = 'Searching for nearby rooms...',
        coop_connecting = 'Joining room...',
        coop_ip_hint = 'Type the host IPv4 address and press Enter.',
        coop_invalid_ip = 'Enter a valid IPv4 address.',
        coop_host_error = 'Could not open the room. The port may be in use.',
        coop_search_error = 'Discovery unavailable. Try Join by IP.',
        coop_connect_error = 'Could not join. Check the room and address.',
        coop_unavailable = 'LAN networking is unavailable on this device.',
        coop_disconnected = 'The other miner disconnected.',
        coop_back_key = 'Esc to go back',
        coop_back_pad = 'Select to go back',
        coop_won = 'Team goal reached!',
        coop_lost = 'Time is up!',
        coop_wait_host = 'Waiting for the host...',
        coop_next = 'Enter / A: next level',
        coop_retry = 'Enter / A: try again',
        language_name = 'English',
        menu_language = 'Language',
        menu_back = 'Back',
        save_error = 'Could not save language',
        menu_start = 'Start Game',
        menu_score = 'High Score',
        hs_title = 'High Score:',
        hs_new = 'New High Score:',
        hs_at_level = ' at Level %d',
        goal_first = 'Your First Goal is',
        goal_next = 'Your Next Goal is',
        goal_made = 'You made it to\nthe next Level!',
        over = "You didn't reach the goal!",
        shop_hint_pad = 'Use Left/Right to select an item.\nPress A/B/Start to buy it.\nPress Select to leave the shop.',
        shop_hint_key = 'Use Left/Right to select an item.\nPress Enter to buy it.\nPress Space to leave the shop.',
        shop_thanks = 'Thank you for your patronage!\nGood luck!',
        shop_sad = '  :(',
        shop_poor = 'You need more money\nfor this item. :(',
        hud_money = 'Money',
        hud_goal = 'Goal',
        hud_time = 'Time: ',
        hud_level = 'Level: ',
        hud_skip_pad = 'Select to finish early',
        hud_skip_key = 'Space to finish early',
        hud_strength = 'Strength!',
        desc_Dynamite = 'Dynamite\nPress Up to blow up the item on the hook.\nThe empty hook reels back at normal speed.',
        desc_StrengthDrink = 'Strength Drink\nReel in hooked items faster next level.',
        desc_LuckyClover = 'Lucky Clover\nNext level, the chance of finding dynamite\nor strength in a bag rises from 20% to 40%.',
        desc_RockCollectorsBook = "Rock Collector's Book\nTriple the value of rocks next level.",
        desc_GemPolish = 'Gem Polish\nDiamonds are worth 50% more next level.',
    },
    zh = {
        coop_outfit = '矿工服装',
        coop_shirt = '上衣',
        coop_pants = '裤子',
        coop_color_hint = '按左右键更换颜色',
        coop_save_error = '无法保存服装配色',
        color_original = '原色',
        color_blue = '蓝色',
        color_teal = '青色',
        color_red = '红色',
        color_violet = '紫色',
        color_cream = '米色',
        coop_skip_pad = '提前过关\n按 Select 键',
        coop_skip_key = '提前过关\n按空格键',
        menu_coop = '局域网合作',
        coop_create = '创建房间',
        coop_nearby = '查找房间',
        coop_ip = '输入 IP 加入',
        coop_hint = '两名矿工共享过关目标。请连接同一局域网。',
        coop_wait = '等待另一名矿工',
        coop_find_hint = '在另一台设备上选择“查找房间”。',
        coop_search = '正在查找局域网内的房间……',
        coop_connecting = '正在加入房间……',
        coop_ip_hint = '输入房主的 IPv4 地址，按回车键加入。',
        coop_invalid_ip = '请输入有效的 IPv4 地址。',
        coop_host_error = '无法创建房间，端口可能已被占用。',
        coop_search_error = '无法查找房间，请尝试输入 IP 加入。',
        coop_connect_error = '加入失败，请检查房间是否开放、地址是否正确。',
        coop_unavailable = '这台设备不支持局域网联机。',
        coop_disconnected = '另一名矿工已断开连接。',
        coop_back_key = '按 Esc 键返回',
        coop_back_pad = '按 Select 键返回',
        coop_won = '合作过关！',
        coop_lost = '时间到了！',
        coop_wait_host = '等待房主继续……',
        coop_next = '按回车键或 A 键进入下一关',
        coop_retry = '按回车键或 A 键重新开始',
        language_name = '简体中文',
        menu_language = '语言设置',
        menu_back = '返回',
        save_error = '无法保存语言',
        menu_start = '开始游戏',
        menu_score = '最高分',
        hs_title = '最高分：',
        hs_new = '新的最高分：',
        hs_at_level = '  第%d关',
        goal_first = '你的第一个目标是',
        goal_next = '你的下一个目标是',
        goal_made = '过关了！\n进入下一关',
        over = '你没有达到目标！',
        shop_hint_pad = '按左右键选择商品，按 A、B 或\nStart 购买。按 Select 离开商店。',
        shop_hint_key = '按左右键选择商品，按回车键购买。\n按空格键离开商店。',
        shop_thanks = '谢谢惠顾！\n祝你好运！',
        shop_sad = '  :(',
        shop_poor = '钱不够，买不了这件商品。\n:(',
        hud_money = '金钱',
        hud_goal = '目标',
        hud_time = '时间 ',
        hud_level = '关卡 ',
        hud_skip_pad = '按 Select 键提前过关',
        hud_skip_key = '按空格键提前过关',
        hud_strength = '力量提升！',
        desc_Dynamite = '炸药\n按上键炸毁钩上的物品，\n空钩以正常速度收回。',
        desc_StrengthDrink = '力量饮料\n下一关拉回物品的速度更快。',
        desc_LuckyClover = '幸运四叶草\n下一关，福袋开出炸药或力量奖励的概率\n从 20% 提高到 40%。',
        desc_RockCollectorsBook = '岩石收藏指南\n下一关石头的价值变为原来的三倍。',
        desc_GemPolish = '宝石抛光剂\n下一关钻石价值提高 50%。',
    },
}

function i18n.text(key, language)
    local strings = STR[language or i18n.current] or STR.en
    return strings[key] or STR.en[key] or key
end

local function apply(language)
    i18n.current = language
    i18n.fonts = fontSets[language] or fontSets.en
end

function i18n.load(title, game, info, defaultLanguage)
    -- The language picker always shows each name in its native script.
    title:setFallbacks(love.graphics.newFont('fonts/han-title-16.ttf', 16))
    local shop = love.graphics.newFont('fonts/han-shop-12.ttf', 12)
    shop:setLineHeight(13 / shop:getHeight())
    i18n.coopHud = love.graphics.newFont('fonts/han-small-10.ttf', 10)
    i18n.coopBody = shop
    fontSets.en = {hud = game, dialogue = game, description = info}
    fontSets.zh = {
        hud = i18n.coopHud,
        dialogue = shop, description = shop
    }
    local saved
    if love.filesystem.getInfo(preferenceFile, 'file') then
        saved = (love.filesystem.read(preferenceFile) or ''):match('^%s*(%S+)%s*$')
    end
    apply(STR[saved] and saved or (STR[defaultLanguage] and defaultLanguage or 'en'))
end

function i18n.select(language)
    if not STR[language] or not love.filesystem.write(preferenceFile, language) then return false end
    apply(language)
    return true
end

return i18n
