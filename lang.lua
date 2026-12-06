local i18n = { languages = {'en', 'zh'} }
local fontSets = {}
local preferenceFile = 'language.txt'

local STR = {
    en = {
        language_name = 'English',
        menu_language = 'Language',
        menu_back = 'Back',
        save_error = 'Could not save language',
        menu_start = 'Start Game',
        menu_score = 'High Score',
        hs_title = 'High Score:',
        hs_new = 'New High Score:',
        hs_at_level = ' at Level%d',
        goal_first = 'Your First Goal is',
        goal_next = 'Your Next Goal is',
        goal_made = 'You made it to\nthe next Level!',
        over = "You didn't reach the goal!",
        shop_hint_pad = 'Press Left and Right to select.\nPress A/Start to buy.\nPress Select when you are ready.',
        shop_hint_key = 'Press Left and Right to select.\nPress Enter to buy.\nPress Space when you are ready.',
        shop_thanks = 'Thank you for your patronage!\nGood luck!',
        shop_sad = '  :(',
        shop_poor = "You don't seem to have any money\n:(",
        hud_money = 'Money',
        hud_goal = 'Goal',
        hud_time = 'Time: ',
        hud_level = 'Level: ',
        hud_skip_pad = 'Press Select to Skip',
        hud_skip_key = 'Press Space to Skip',
        hud_strength = 'Strength!',
        desc_Dynamite = 'After you grabed onto something with your\nclaw, press UP to throw a piece of dynamite\nat it and blow it up.',
        desc_StrengthDrink = 'Strength drink. The Miner will reel up objects\na little faster on the next level.\nThe drink only lasts for one level.',
        desc_LuckyClover = 'Lucky Clover. This will increase the chances\nof getting something good out of the\ngrab bags onthe next level.\nThis is only good for one level.',
        desc_RockCollectorsBook = 'Rock Collectors book. Rocks will be worth\nthree times as much money on the next level.\nThis is only good for one level.',
        desc_GemPolish = 'Gem Polish. During the next level gems and\ndiamonds will be worth more money.\nOnly good for one level.',
    },
    zh = {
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
        shop_hint_pad = '左右键选择，A 键购买\n准备好后按 Select',
        shop_hint_key = '左右键选择，Enter 购买\n准备好后按 Space',
        shop_thanks = '谢谢惠顾！\n祝你好运！',
        shop_sad = '  :(',
        shop_poor = '你的钱不够\n:(',
        hud_money = '金钱',
        hud_goal = '目标',
        hud_time = '时间 ',
        hud_level = '关卡 ',
        hud_skip_pad = '按 Select 跳过',
        hud_skip_key = '按空格跳过',
        hud_strength = '力量提升！',
        desc_Dynamite = '炸弹\n钩住东西时按上键引爆\n钩爪立刻空手收回',
        desc_StrengthDrink = '力量饮料\n下一关收绳速度更快\n只持续一关',
        desc_LuckyClover = '四叶草\n下一关袋子更容易\n开出好东西',
        desc_RockCollectorsBook = '石头书\n下一关石头价值 ×3\n只持续一关',
        desc_GemPolish = '钻石抛光\n下一关宝石和钻石\n价值更高',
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
    local shop = love.graphics.newFont('fonts/ark12.ttf', 12)
    shop:setLineHeight(13 / shop:getHeight())
    fontSets.en = {hud = game, dialogue = game, description = info}
    fontSets.zh = {
        hud = love.graphics.newFont('fonts/han-small-10.ttf', 10),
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
