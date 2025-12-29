-- تحميل مكتبة HTTPS
local https = require("ssl.https")
local json = require("dkjson") -- لو تحتاج تحليل JSON

-- ضع توكن البوت في ENV
local token = os.getenv("8289413021:AAH4jyRQTVSRWoLOIf7e1kgIJ57Z5vwKos8")
if not token then
    print("التوكن غير موجود")
    BOT
end

-- رابط API تليكرام
local telegram_api = "https://api.telegram.org/bot"..token

-- دالة لإرسال رسالة
function sendMessage(chat_id, text)
    local url = telegram_api.."/sendMessage?chat_id="..chat_id.."&text="..text
    https.request(url)
end

-- دالة للتحقق من الرسائل الجديدة (getUpdates)
function getUpdates(offset)
    local url = telegram_api.."/getUpdates?timeout=30"
    if offset then
        url = url.."&offset="..offset
    end
    local res, code = https.request(url)
    if code == 200 then
        local data = json.decode(res)
        return data
    end
end

-- الحلقة الرئيسية للبوت
local last_update = 0
while true do
    local updates = getUpdates(last_update + 1)
    if updates and updates.result then
        for _, update in ipairs(updates.result) do
            last_update = update.update_id
            local message = update.message
            if message and message.text then
                local chat_id = message.chat.id
                local text = message.text

                if text == "/start" then
                    sendMessage(chat_id, "مرحبا بك")
                end
            end
        end
    end
end
