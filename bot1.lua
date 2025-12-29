-- تحميل المكتبات
local https = require("ssl.https")
local json = require("dkjson")
local ltn12 = require("ltn12")

-- جلب التوكن من متغير البيئة
local token = os.getenv("BOT_TOKEN")
if not token then
    print("❌ BOT_TOKEN غير موجود")
    os.exit(1)
end

-- رابط Telegram API
local telegram_api = "https://api.telegram.org/bot" .. token

-- دالة ترميز النص
local function url_encode(str)
    return str:gsub("([^%w])", function(c)
        return string.format("%%%02X", string.byte(c))
    end)
end

-- إرسال رسالة
local function sendMessage(chat_id, text)
    local url = telegram_api
        .. "/sendMessage?chat_id="
        .. chat_id
        .. "&text="
        .. url_encode(text)

    https.request(url)
end

-- جلب التحديثات
local function getUpdates(offset)
    local url = telegram_api .. "/getUpdates?timeout=30"
    if offset then
        url = url .. "&offset=" .. offset
    end

    local response = {}
    local _, code = https.request{
        url = url,
        sink = ltn12.sink.table(response)
    }

    if code == 200 then
        return json.decode(table.concat(response))
    end
end

-- الحلقة الرئيسية
local last_update = 0
while true do
    local updates = getUpdates(last_update + 1)
    if updates and updates.result then
        for _, update in ipairs(updates.result) do
            last_update = update.update_id

            if update.message and update.message.text then
                local chat_id = update.message.chat.id
                local text = update.message.text

                if text == "/start" then
                    sendMessage(chat_id, "👋 أهلاً بك، البوت شغال")
                end
            end
        end
    end
end
