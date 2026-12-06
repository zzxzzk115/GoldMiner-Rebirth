-- Minimal i18n layer. Switch with LANG in conf.lua ('en' default, 'zh' for Chinese).
LANG = LANG or 'en'

local STR = {
    en = {
        menu_start = 'Start Game',
        menu_score = 'High Score',
        menu_lang = 'Language: ',
        lang_name = 'English',
        hs_title = 'High Score:',
        hs_new = 'New High Score:',
        hs_at_level = ' at Level',
        goal_first = 'Your First Goal is',
        goal_next = 'Your Next Goal is',
        goal_made = 'You made it to\nthe next Level!',
        goal_sep = '\n\n',
        over = "You didn't reach the goal!",
        shop_hint = 'Press Left and Right to select.\nPress A/Start to buy.\nPress Select when you are ready.',
        shop_thanks = 'Thank you for your patronage!\nGood luck!',
        shop_sad = '  :(',
        shop_poor = "You don't seem to have any money\n:(",
        shop_next = 'Next: ',
        hud_money = 'Money',
        hud_goal = 'Goal',
        hud_time = 'Time: ',
        hud_level = 'Level: ',
        hud_skip = 'Press Select to Skip',
        desc_Dynamite = 'After you grabed onto something with your\nclaw, press UP to throw a piece of dynamite\nat it and blow it up.',
        desc_StrengthDrink = 'Strength drink. The Miner will reel up objects\na little faster on the next level.\nThe drink only lasts for one level.',
        desc_LuckyClover = 'Lucky Clover. This will increase the chances\nof getting something good out of the\ngrab bags onthe next level.\nThis is only good for one level.',
        desc_RockCollectorsBook = 'Rock Collectors book. Rocks will be worth\nthree times as much money on the next level.\nThis is only good for one level.',
        desc_GemPolish = 'Gem Polish. During the next level gems and\ndiamonds will be worth more money.\nOnly good for one level.',
    },
    zh = {
        menu_start = '开始游戏',
        menu_score = '最高分',
        menu_lang = '语言：',
        lang_name = '中文',
        hs_title = '最高分：',
        hs_new = '新的最高分：',
        hs_at_level = '　第',
        goal_first = '你的第一个目标是',
        goal_next = '你的下一个目标是',
        goal_made = '过关了！\n进入下一关',
        goal_sep = '\n',
        over = '你没有达到目标！',
        shop_hint = '左右键选择，A 键购买\n准备好后按 Select',
        shop_thanks = '谢谢惠顾！\n祝你好运！',
        shop_sad = '  :(',
        shop_poor = '你的钱不够\n:(',
        shop_next = '下关 ',
        hud_money = '金钱',
        hud_goal = '目标',
        hud_time = '时间 ',
        hud_level = '关卡 ',
        hud_skip = '按 Select 跳过',
        desc_Dynamite = '炸弹\n钩住东西时按上键引爆',
        desc_StrengthDrink = '力量饮料\n下一关收绳更快（一关）',
        desc_LuckyClover = '四叶草\n下一关袋子更值钱（一关）',
        desc_RockCollectorsBook = '石头书\n下一关石头价值 ×3（一关）',
        desc_GemPolish = '钻石抛光\n下一关钻石更值钱（一关）',
    },
}

function L(key)
    local t = STR[LANG] or STR.en
    return t[key] or STR.en[key] or key
end

-- Chinese uses a pixel CJK font; other languages keep the original fonts.
function uiFontFor(latinFont)
    if LANG == 'zh' and zhFont then return zhFont end
    return latinFont
end

function titleFontFor(latinFont)
    if LANG == 'zh' and zhFont then return zhFont end
    return latinFont
end
