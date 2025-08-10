import os
from telegram import Update, InputFile
from telegram.ext import ApplicationBuilder, CommandHandler, MessageHandler, filters, ContextTypes
from processor import enhance_image
import tempfile

BOT_TOKEN = os.getenv('bot_token')

async def start(update: Update, context: ContextTypes.DEFAULT_TYPE):
    await update.message.reply_text("Привет! Пришли мне фото, я улучшу его качество.")

async def handle_photo(update: Update, context: ContextTypes.DEFAULT_TYPE):
    photo_file = await update.message.photo[-1].get_file()
    with tempfile.NamedTemporaryFile(suffix=".jpg") as tmp:
        await photo_file.download_to_drive(tmp.name)
        enhanced_path = enhance_image(tmp.name)
        with open(enhanced_path, 'rb') as f:
            await update.message.reply_photo(photo=InputFile(f))
        os.remove(enhanced_path)

def main():
    app = ApplicationBuilder().token(BOT_TOKEN).build()
    app.add_handler(CommandHandler("start", start))
    app.add_handler(MessageHandler(filters.PHOTO, handle_photo))
    app.run_polling()

if __name__ == '__main__':
    main()
