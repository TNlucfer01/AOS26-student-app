// AOS26: an academy's phone number, which the server keeps as 10 digits.

/// "98765 43210", as people write it.
String formatPhone(String digits) =>
    digits.length == 10 ? '${digits.substring(0, 5)} ${digits.substring(5)}' : digits;

Uri callLink(String digits) => Uri(scheme: 'tel', path: '+91$digits');

/// Opens a WhatsApp chat. wa.me wants the country code without the +.
Uri whatsappLink(String digits) => Uri.parse('https://wa.me/91$digits');
