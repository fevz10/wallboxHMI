.pragma library

// To add a language: add it to "languages" and give every text below its translation.
// A text without a translation is shown in English.
var languages = [
    { code: "tr", name: "Türkçe", locale: "tr_TR" },
    { code: "en", name: "English", locale: "en_GB" },
    { code: "de", name: "Deutsch", locale: "de_DE" },
    { code: "ru", name: "Русский", locale: "ru_RU" }
];

var texts = {
    "boot": { tr: "Sistem başlatılıyor", en: "System is starting", de: "System wird gestartet", ru: "Система запускается" },

    "step.1": { tr: "Kabloyu tak", en: "Plug in", de: "Einstecken", ru: "Подключите" },
    "step.2": { tr: "Kimlik doğrula", en: "Identify", de: "Anmelden", ru: "Авторизация" },
    "step.3": { tr: "Şarj", en: "Charge", de: "Laden", ru: "Зарядка" },
    "step.4": { tr: "Kabloyu çıkar", en: "Unplug", de: "Abziehen", ru: "Отключите" },
    "done": { tr: "Şarj tamamlandı", en: "Charging complete", de: "Ladevorgang beendet", ru: "Зарядка завершена" },
    "display.motion": { tr: "Animasyonlar", en: "Animations", de: "Animationen", ru: "Анимация" },
    "display.on": { tr: "Açık", en: "On", de: "Ein", ru: "Вкл." },
    "display.off": { tr: "Kapalı", en: "Off", de: "Aus", ru: "Выкл." },

    "status.available": { tr: "Kullanıma hazır", en: "Ready", de: "Bereit", ru: "Готова к работе" },
    "status.unavailable": { tr: "Hizmet dışı", en: "Out of service", de: "Außer Betrieb", ru: "Не работает" },
    "status.reserved": { tr: "Rezerve", en: "Reserved", de: "Reserviert", ru: "Зарезервирована" },
    "network": { tr: "Ağ", en: "Network", de: "Netz", ru: "Сеть" },
    "online": { tr: "Çevrimiçi", en: "Online", de: "Online", ru: "В сети" },
    "offline": { tr: "Çevrimdışı", en: "Offline", de: "Offline", ru: "Не в сети" },

    "home.plug": {
        tr: "Şarjı başlatmak için şarj kablosunu aracınıza takınız.",
        en: "Plug the charging cable into your EV to start charging.",
        de: "Stecken Sie das Ladekabel in Ihr Fahrzeug, um den Ladevorgang zu starten.",
        ru: "Подключите зарядный кабель к автомобилю, чтобы начать зарядку."
    },
    "home.next": {
        tr: "Ardından üyelik kartınızı okutun veya QR kodu tarayın.",
        en: "Then scan your membership card or the QR code.",
        de: "Halten Sie danach Ihre Mitgliedskarte vor oder scannen Sie den QR-Code.",
        ru: "Затем приложите карту участника или отсканируйте QR-код."
    },
    "home.unavailable": {
        tr: "İstasyon şu anda hizmet dışıdır.",
        en: "The station is out of service.",
        de: "Die Station ist außer Betrieb.",
        ru: "Станция сейчас не работает."
    },
    "home.reserved": {
        tr: "İstasyon rezerve edilmiştir.",
        en: "The station is reserved.",
        de: "Die Station ist reserviert.",
        ru: "Станция зарезервирована."
    },

    "plug.connect": {
        tr: "Şarj kablosunu aracınıza takınız.",
        en: "Plug the charging cable into your EV.",
        de: "Stecken Sie das Ladekabel in Ihr Fahrzeug.",
        ru: "Подключите зарядный кабель к автомобилю."
    },
    "plug.disconnect": {
        tr: "Şarj kablosunu araçtan çıkarınız.",
        en: "Unplug the charging cable from the EV.",
        de: "Ziehen Sie das Ladekabel vom Fahrzeug ab.",
        ru: "Отключите зарядный кабель от автомобиля."
    },

    "auth.start": { tr: "Şarjı başlatmak için", en: "To start charging", de: "Zum Starten des Ladevorgangs", ru: "Чтобы начать зарядку" },
    "auth.stop": { tr: "Şarjı sonlandırmak için", en: "To stop charging", de: "Zum Beenden des Ladevorgangs", ru: "Чтобы завершить зарядку" },
    "auth.qr": { tr: "QR kodu okutunuz.", en: "Scan the QR code.", de: "Scannen Sie den QR-Code.", ru: "Отсканируйте QR-код." },
    "auth.card": {
        tr: "Üyelik kartınızı okutunuz.",
        en: "Scan your membership card.",
        de: "Halten Sie Ihre Mitgliedskarte vor.",
        ru: "Приложите карту участника."
    },
    "auth.or": { tr: "veya", en: "or", de: "oder", ru: "или" },

    "preparing": { tr: "Şarj başlatılıyor", en: "Charging is starting", de: "Ladevorgang wird gestartet", ru: "Зарядка запускается" },
    "stopping": { tr: "Şarj durduruluyor", en: "Charging is stopping", de: "Ladevorgang wird beendet", ru: "Зарядка останавливается" },
    "wait": { tr: "Lütfen bekleyiniz.", en: "Please wait.", de: "Bitte warten.", ru: "Пожалуйста, подождите." },
    "charging": { tr: "Şarj oluyor", en: "Charging", de: "Ladevorgang läuft", ru: "Идёт зарядка" },

    "metric.battery": { tr: "Batarya", en: "Battery", de: "Batterie", ru: "Батарея" },
    "metric.power": { tr: "Güç", en: "Power", de: "Leistung", ru: "Мощность" },
    "metric.energy": { tr: "Enerji", en: "Energy", de: "Energie", ru: "Энергия" },
    "metric.time": { tr: "Süre", en: "Time", de: "Dauer", ru: "Время" },
    "metric.voltage": { tr: "Gerilim", en: "Voltage", de: "Spannung", ru: "Напряжение" },
    "metric.current": { tr: "Akım", en: "Current", de: "Strom", ru: "Ток" },

    "action.cancel": { tr: "İptal", en: "Cancel", de: "Abbrechen", ru: "Отмена" },
    "action.stop": { tr: "Şarjı durdur", en: "Stop charging", de: "Laden beenden", ru: "Остановить" },
    "action.back": { tr: "Geri", en: "Back", de: "Zurück", ru: "Назад" },
    "action.close": { tr: "Kapat", en: "Close", de: "Schließen", ru: "Закрыть" },
    "action.home": { tr: "Ana sayfa", en: "Home", de: "Startseite", ru: "Главная" },
    "action.save": { tr: "Kaydet", en: "Save", de: "Speichern", ru: "Сохранить" },
    "action.add": { tr: "Kartı ekle", en: "Add card", de: "Karte hinzufügen", ru: "Добавить карту" },
    "action.remove": { tr: "Kartı sil", en: "Remove card", de: "Karte entfernen", ru: "Удалить карту" },

    "language.title": { tr: "Dil seçin", en: "Choose a language", de: "Sprache wählen", ru: "Выберите язык" },
    "help.title": { tr: "Nasıl şarj edilir?", en: "How to charge", de: "So laden Sie", ru: "Как зарядить автомобиль" },
    "help.1": {
        tr: "Şarj kablosunu aracınıza takın.",
        en: "Plug the charging cable into your EV.",
        de: "Stecken Sie das Ladekabel in Ihr Fahrzeug.",
        ru: "Подключите зарядный кабель к автомобилю."
    },
    "help.2": {
        tr: "Üyelik kartınızı okutun veya QR kodu tarayın.",
        en: "Scan your membership card or the QR code.",
        de: "Halten Sie Ihre Mitgliedskarte vor oder scannen Sie den QR-Code.",
        ru: "Приложите карту участника или отсканируйте QR-код."
    },
    "help.3": {
        tr: "Şarj başlar. Durumu ekrandan izleyebilirsiniz.",
        en: "Charging starts. You can follow it on the screen.",
        de: "Der Ladevorgang startet. Sie können ihn auf dem Bildschirm verfolgen.",
        ru: "Зарядка начнётся. Следите за ней на экране."
    },
    "help.4": {
        tr: "Bitirmek için şarjı durdurun ve kabloyu çıkarın.",
        en: "To finish, stop charging and unplug the cable.",
        de: "Zum Beenden stoppen Sie den Ladevorgang und ziehen das Kabel ab.",
        ru: "Чтобы закончить, остановите зарядку и отключите кабель."
    },

    "admin.password": {
        tr: "Yönetici şifresini giriniz.",
        en: "Enter the admin password.",
        de: "Geben Sie das Administratorpasswort ein.",
        ru: "Введите пароль администратора."
    },
    "admin.wrongPassword": { tr: "Şifre hatalı.", en: "Wrong password.", de: "Falsches Passwort.", ru: "Неверный пароль." },
    "admin.information": { tr: "Bilgi", en: "Information", de: "Info", ru: "Сведения" },
    "admin.server": { tr: "Sunucu", en: "Server", de: "Server", ru: "Сервер" },
    "admin.cards": { tr: "Kartlar", en: "Cards", de: "Karten", ru: "Карты" },
    "admin.display": { tr: "Ekran", en: "Display", de: "Anzeige", ru: "Экран" },
    "admin.about": { tr: "Hakkında", en: "About", de: "Über", ru: "О станции" },

    "info.id": { tr: "İstasyon kimliği", en: "Charge point ID", de: "Ladepunkt-ID", ru: "ID станции" },
    "info.ip": { tr: "IP adresi", en: "IP address", de: "IP-Adresse", ru: "IP-адрес" },
    "info.mac": { tr: "MAC adresi", en: "MAC address", de: "MAC-Adresse", ru: "MAC-адрес" },
    "info.server": { tr: "OCPP sunucusu", en: "OCPP server", de: "OCPP-Server", ru: "Сервер OCPP" },
    "info.connection": { tr: "Sunucu bağlantısı", en: "Server connection", de: "Serververbindung", ru: "Связь с сервером" },
    "info.status": { tr: "İstasyon durumu", en: "Station status", de: "Stationsstatus", ru: "Состояние станции" },

    "config.host": { tr: "Sunucu adresi", en: "Host", de: "Host", ru: "Адрес сервера" },
    "config.port": { tr: "Port", en: "Port", de: "Port", ru: "Порт" },
    "config.path": { tr: "Yol", en: "Path", de: "Pfad", ru: "Путь" },
    "config.qr": { tr: "QR metni", en: "QR text", de: "QR-Text", ru: "Текст QR" },
    "config.saved": {
        tr: "Kaydedildi. Yeni değerler için istasyonu yeniden başlatın.",
        en: "Saved. Restart the station to use the new values.",
        de: "Gespeichert. Starten Sie die Station neu, um die neuen Werte zu verwenden.",
        ru: "Сохранено. Перезапустите станцию, чтобы применить новые значения."
    },
    "config.failed": {
        tr: "Kaydedilemedi. Lütfen değerleri kontrol edin.",
        en: "Not saved. Please check the values.",
        de: "Nicht gespeichert. Bitte prüfen Sie die Werte.",
        ru: "Не сохранено. Проверьте значения."
    },

    "display.language": { tr: "Varsayılan dil", en: "Default language", de: "Standardsprache", ru: "Язык по умолчанию" },
    "display.theme": { tr: "Tema", en: "Theme", de: "Design", ru: "Тема" },
    "display.dark": { tr: "Koyu", en: "Dark", de: "Dunkel", ru: "Тёмная" },
    "display.light": { tr: "Açık", en: "Light", de: "Hell", ru: "Светлая" },
    "display.saved": { tr: "Kaydedildi.", en: "Saved.", de: "Gespeichert.", ru: "Сохранено." },
    "display.failed": { tr: "Kaydedilemedi.", en: "Not saved.", de: "Nicht gespeichert.", ru: "Не сохранено." },

    "cards.present": { tr: "Bir kart okutun.", en: "Present a card.", de: "Halten Sie eine Karte vor.", ru: "Приложите карту." },
    "cards.registered": { tr: "Kayıtlı kart", en: "Registered card", de: "Registrierte Karte", ru: "Карта зарегистрирована" },
    "cards.unknown": { tr: "Kayıtlı olmayan kart", en: "Card not registered", de: "Karte nicht registriert", ru: "Карта не зарегистрирована" },
    "cards.list": { tr: "Kayıtlı kartlar", en: "Registered cards", de: "Registrierte Karten", ru: "Зарегистрированные карты" },
    "cards.empty": { tr: "Kayıtlı kart yok.", en: "No registered cards.", de: "Keine registrierten Karten.", ru: "Нет зарегистрированных карт." },
    "cards.added": { tr: "Kart eklendi.", en: "Card added.", de: "Karte hinzugefügt.", ru: "Карта добавлена." },
    "cards.notAdded": {
        tr: "Kart eklenemedi. Lütfen tekrar deneyin.",
        en: "Card not added. Please try again.",
        de: "Karte nicht hinzugefügt. Bitte versuchen Sie es erneut.",
        ru: "Карта не добавлена. Повторите попытку."
    },
    "cards.removed": { tr: "Kart silindi.", en: "Card removed.", de: "Karte entfernt.", ru: "Карта удалена." },
    "cards.notRemoved": {
        tr: "Kart silinemedi. Lütfen tekrar deneyin.",
        en: "Card not removed. Please try again.",
        de: "Karte nicht entfernt. Bitte versuchen Sie es erneut.",
        ru: "Карта не удалена. Повторите попытку."
    }
};

function isKnown(code) {
    for (var i = 0; i < languages.length; i++) {
        if (languages[i].code === code) {
            return true;
        }
    }
    return false;
}

function localeName(code) {
    for (var i = 0; i < languages.length; i++) {
        if (languages[i].code === code) {
            return languages[i].locale;
        }
    }
    return "en_GB";
}

function text(key, code) {
    var entry = texts[key];
    if (!entry) {
        return key;
    }
    return entry[code] || entry.en || key;
}
