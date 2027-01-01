.pragma library

// Drawings of the charging scene as SVG. They are painted once, so their gradients cost nothing later.
// "c" has the colours: body, bodyDark, bodyLight, glass, glassLight, rubber, shell, shellDark, rim, status.

function uri(svg) {
    return "data:image/svg+xml;utf8," + encodeURIComponent(svg)
}

// 390 x 150, the front is on the right. The wheels (see rim) turn at 98,116 and 296,116.
function car(c) {
    return uri('<svg xmlns="http://www.w3.org/2000/svg" width="390" height="150" viewBox="0 0 390 150">' +
        '<defs>' +
        '<linearGradient id="b" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="' + c.bodyLight + '"/><stop offset="0.45" stop-color="' + c.body + '"/><stop offset="1" stop-color="' + c.bodyDark + '"/></linearGradient>' +
        '<linearGradient id="g" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="' + c.glassLight + '"/><stop offset="1" stop-color="' + c.glass + '"/></linearGradient>' +
        '</defs>' +
        '<ellipse cx="197" cy="143" rx="182" ry="6" fill="#000000" opacity="' + c.shadow + '"/>' +
        '<path fill="url(#b)" d="M18 108 L16 92 Q16 80 28 74 L46 66 Q98 26 170 22 L214 22 Q262 24 300 56 L352 66 Q376 72 378 92 L378 104 Q378 114 366 114 L329 114 A33 33 0 0 0 263 114 L131 114 A33 33 0 0 0 65 114 L28 114 Q18 114 18 108 Z"/>' +
        '<path fill="' + c.bodyDark + '" d="M133 104 L261 104 Q262 109 263 114 L131 114 Q132 109 133 104 Z"/>' +
        '<path fill="' + c.bodyDark + '" d="M18 100 L60 100 Q62 107 65 114 L28 114 Q18 114 18 108 Z M378 98 L334 98 Q332 106 329 114 L366 114 Q378 114 378 104 Z" opacity="0.7"/>' +
        '<path fill="url(#g)" d="M82 62 Q120 35 170 32 L194 32 Q198 32 198 36 L198 62 Z"/>' +
        '<path fill="url(#g)" d="M208 36 Q208 32 212 32 L218 32 Q254 34 286 62 L208 62 Z"/>' +
        '<path fill="#FFFFFF" opacity="0.10" d="M120 62 L156 33 L170 32 L134 62 Z M226 62 L218 32 L228 33 L246 62 Z"/>' +
        '<path fill="none" stroke="' + c.bodyLight + '" stroke-width="1.5" opacity="0.55" d="M34 73 L352 69"/>' +
        '<path fill="none" stroke="' + c.bodyDark + '" stroke-width="1.5" opacity="0.8" d="M203 64 L203 104 M124 66 Q118 86 132 102 M288 64 Q296 84 266 100"/>' +
        '<rect x="160" y="74" width="18" height="4" rx="2" fill="' + c.bodyDark + '"/><rect x="238" y="74" width="18" height="4" rx="2" fill="' + c.bodyDark + '"/>' +
        '<path fill="' + c.body + '" d="M282 56 Q296 52 300 60 L286 62 Z"/>' +
        '<path fill="#F6FAFF" d="M350 70 L375 78 Q377 82 376 86 L348 76 Z"/>' +
        '<path fill="#FF5B5B" d="M18 81 L33 73 L35 77 L19 86 Z"/>' +
        '<circle cx="98" cy="116" r="27" fill="' + c.tyre + '"/><circle cx="296" cy="116" r="27" fill="' + c.tyre + '"/>' +
        '</svg>')
}

// 40 x 40, turns around its middle.
function rim(c) {
    var spokes = ''
    for (var i = 0; i < 5; i++) {
        spokes += '<path transform="rotate(' + (i * 72) + ' 20 20)" fill="' + c.rim + '" d="M17.5 20 L18.5 3.5 L21.5 3.5 L22.5 20 Z"/>'
    }
    return uri('<svg xmlns="http://www.w3.org/2000/svg" width="40" height="40" viewBox="0 0 40 40">' +
        '<circle cx="20" cy="20" r="17.5" fill="none" stroke="' + c.rim + '" stroke-width="3"/>' + spokes +
        '<circle cx="20" cy="20" r="5" fill="' + c.rim + '"/><circle cx="20" cy="20" r="2" fill="' + c.tyre + '"/></svg>')
}

// 92 x 170. The cable leaves at 78,98; the lamp and the lightning of the screen are drawn by the scene.
function station(c) {
    return uri('<svg xmlns="http://www.w3.org/2000/svg" width="92" height="170" viewBox="0 0 92 170">' +
        '<defs><linearGradient id="s" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="' + c.bodyLight + '"/><stop offset="0.5" stop-color="' + c.body + '"/><stop offset="1" stop-color="' + c.bodyDark + '"/></linearGradient></defs>' +
        '<ellipse cx="46" cy="164" rx="44" ry="5" fill="#000000" opacity="' + c.shadow + '"/>' +
        '<rect x="6" y="152" width="80" height="10" rx="4" fill="' + c.bodyDark + '"/>' +
        '<rect x="14" y="4" width="64" height="152" rx="13" fill="url(#s)"/>' +
        '<rect x="21" y="13" width="50" height="86" rx="8" fill="' + c.glass + '"/>' +
        '<rect x="26" y="19" width="40" height="34" rx="4" fill="' + c.screen + '"/>' +
        '<circle cx="46" cy="82" r="9" fill="none" stroke="' + c.body + '" stroke-width="3"/><circle cx="46" cy="82" r="3" fill="' + c.body + '"/>' +
        '<path stroke="' + c.bodyDark + '" stroke-width="3" stroke-linecap="round" d="M30 120 L62 120 M30 129 L62 129 M30 138 L62 138"/>' +
        '<rect x="72" y="88" width="12" height="20" rx="4" fill="' + c.rubber + '"/>' +
        '</svg>')
}

// Drawn 96 x 86 and shown smaller: CCS-2 plug seen from the side. Its tip is at 96,30, the cable leaves at 13,82.
function plug(c) {
    return uri('<svg xmlns="http://www.w3.org/2000/svg" width="96" height="86" viewBox="0 0 96 86">' +
        '<defs><linearGradient id="p" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="' + c.shell + '"/><stop offset="1" stop-color="' + c.shellDark + '"/></linearGradient></defs>' +
        '<path fill="' + c.rubber + '" d="M7 58 L25 63 L20 84 Q13 86 6 82 Z"/>' +
        '<path stroke="' + c.shellDark + '" stroke-width="1.5" opacity="0.6" d="M8 69 L22 72 M7 76 L21 79"/>' +
        '<rect x="30" y="5" width="24" height="9" rx="3" fill="' + c.rubber + '"/>' +
        '<rect x="70" y="12" width="26" height="36" rx="5" fill="' + c.rubber + '"/>' +
        '<path stroke="' + c.shellDark + '" stroke-width="1.5" opacity="0.7" d="M74 33 L96 33"/>' +
        '<path fill="url(#p)" fill-rule="evenodd" d="M8 26 Q8 11 23 11 L66 11 L66 49 L53 49 Q47 49 45 55 L41 66 Q39 72 32 72 L14 72 Q5 72 8 63 L12 46 Q8 42 8 34 Z M23 51 L37 51 L33 63 L19 63 Z"/>' +
        '<path stroke="#FFFFFF" stroke-width="2" stroke-linecap="round" opacity="0.55" d="M20 16 L58 16"/>' +
        '<rect x="60" y="9" width="11" height="42" rx="4" fill="' + c.status + '"/>' +
        '</svg>')
}
