--[[
    Centinela Suite 6 - Atlas del aspecto Forever
    Piezas de las hojas de Media\forever (arte de DragonUI, licencia MIT: Media\forever\LICENSE-DragonUI.txt).
    Formato: { textura, ancho, alto, izq, der, arriba, abajo }
]]
local C = Centinela
local D = C.MEDIA .. "forever\\"
local FRAME, BUTTONS, OPTIONS = D .. "chrome-frame", D .. "chrome-buttons", D .. "chrome-options"
local BASIC, DROP = D .. "controls-basic", D .. "controls-dropdown"

local A = {
    -- marco metálico de ventana
    ["!ui-frame-metal-edgeleft"] = { FRAME, 95, 128, 4/1024, 194/1024, 4/512, 260/512 },
    ["!ui-frame-metal-edgeright"] = { FRAME, 95, 128, 202/1024, 392/1024, 4/512, 260/512 },
    ["_ui-frame-metal-edgebottom"] = { FRAME, 128, 100, 400/1024, 656/1024, 4/512, 204/512 },
    ["_ui-frame-metal-edgetop"] = { FRAME, 128, 95, 202/1024, 458/1024, 268/512, 458/512 },
    ["ui-frame-metal-cornerbottomleft"] = { FRAME, 95, 100, 664/1024, 854/1024, 4/512, 204/512 },
    ["ui-frame-metal-cornerbottomright"] = { FRAME, 95, 100, 4/1024, 194/1024, 268/512, 468/512 },
    ["ui-frame-metal-cornertopleft"] = { FRAME, 95, 95, 466/1024, 656/1024, 268/512, 458/512 },
    ["ui-frame-metal-cornertopright"] = { FRAME, 95, 95, 664/1024, 854/1024, 268/512, 458/512 },

    -- opciones: cabeceras, filas de lista, pestañas, divisor, plegar
    ["options_categoryheader_1"] = { OPTIONS, 199, 32, 572/1024, 771/1024, 4/256, 36/256 },
    ["options_categoryheader_2"] = { OPTIONS, 199, 32, 780/1024, 979/1024, 4/256, 36/256 },
    ["options_horizontaldivider"] = { OPTIONS, 630, 1, 288/1024, 918/1024, 220/256, 221/256 },
    ["options_list_active"] = { OPTIONS, 187, 21, 398/1024, 585/1024, 180/256, 201/256 },
    ["options_list_hover"] = { OPTIONS, 187, 21, 594/1024, 781/1024, 180/256, 201/256 },
    ["options_tab_active_left"] = { OPTIONS, 7, 26, 304/1024, 311/1024, 180/256, 206/256 },
    ["options_tab_active_middle"] = { OPTIONS, 1, 26, 346/1024, 347/1024, 180/256, 206/256 },
    ["options_tab_active_right"] = { OPTIONS, 7, 26, 320/1024, 327/1024, 180/256, 206/256 },
    ["options_tab_left"] = { OPTIONS, 7, 23, 356/1024, 363/1024, 180/256, 203/256 },
    ["options_tab_middle"] = { OPTIONS, 1, 23, 388/1024, 389/1024, 180/256, 203/256 },
    ["options_tab_right"] = { OPTIONS, 7, 23, 372/1024, 379/1024, 180/256, 203/256 },
    ["common-button-dropdown-closed"] = { OPTIONS, 22, 22, 790/1024, 812/1024, 180/256, 202/256 },
    ["common-button-dropdown-open"] = { OPTIONS, 22, 22, 850/1024, 872/1024, 180/256, 202/256 },

    -- botón rojo de puntas recortadas y botón de cerrar
    ["128-redbutton-highlight"] = { BUTTONS, 441, 128, 4/512, 224/512, 4/512, 68/512 },
    ["128-redbutton-left"] = { BUTTONS, 114, 128, 76/512, 133/512, 220/512, 284/512 },
    ["128-redbutton-left-disabled"] = { BUTTONS, 114, 128, 142/512, 199/512, 220/512, 284/512 },
    ["128-redbutton-left-pressed"] = { BUTTONS, 114, 128, 208/512, 265/512, 220/512, 284/512 },
    ["128-redbutton-right"] = { BUTTONS, 292, 128, 232/512, 378/512, 4/512, 68/512 },
    ["128-redbutton-right-disabled"] = { BUTTONS, 292, 128, 4/512, 150/512, 76/512, 140/512 },
    ["128-redbutton-right-pressed"] = { BUTTONS, 292, 128, 158/512, 304/512, 76/512, 140/512 },
    ["_128-redbutton-center"] = { BUTTONS, 64, 128, 274/512, 306/512, 220/512, 284/512 },
    ["_128-redbutton-center-disabled"] = { BUTTONS, 64, 128, 314/512, 346/512, 220/512, 284/512 },
    ["_128-redbutton-center-pressed"] = { BUTTONS, 64, 128, 354/512, 386/512, 220/512, 284/512 },
    ["redbutton-exit"] = { BUTTONS, 32, 32, 292/512, 356/512, 148/512, 212/512 },
    ["redbutton-exit-disabled"] = { BUTTONS, 32, 32, 364/512, 428/512, 148/512, 212/512 },
    ["redbutton-exit-pressed"] = { BUTTONS, 32, 32, 436/512, 500/512, 148/512, 212/512 },
    ["redbutton-highlight"] = { BUTTONS, 32, 32, 4/512, 68/512, 220/512, 284/512 },

    -- controles básicos
    ["checkbox-minimal"] = { BASIC, 30, 29, 0.5, 0.734375, 0.015625, 0.12890625 },
    ["checkmark-minimal"] = { BASIC, 30, 29, 0.03125, 0.265625, 0.203125, 0.31640625 },
    ["checkmark-minimal-disabled"] = { BASIC, 30, 29, 0.328125, 0.5625, 0.203125, 0.31640625 },
    ["common-search-border-left"] = { BASIC, 8, 20, 0.03125, 0.15625, 0.015625, 0.171875 },
    ["common-search-border-middle"] = { BASIC, 2, 20, 0.40625, 0.4375, 0.015625, 0.171875 },
    ["common-search-border-right"] = { BASIC, 8, 20, 0.21875, 0.34375, 0.015625, 0.171875 },
    ["common-search-clearbutton"] = { BASIC, 10, 10, 0.03125, 0.1875, 0.3515625, 0.4296875 },
    ["common-search-magnifyingglass"] = { BASIC, 12, 12, 0.625, 0.8125, 0.203125, 0.296875 },
    ["minimal-scrollbar-track-top"] = { BASIC, 8, 8, 0.53125, 0.59375, 0.640625, 0.671875 },
    ["!minimal-scrollbar-track-middle"] = { BASIC, 8, 2, 0.65625, 0.71875, 0.640625, 0.6484375 },
    ["minimal-scrollbar-track-bottom"] = { BASIC, 8, 8, 0.40625, 0.46875, 0.640625, 0.671875 },
    ["minimal-scrollbar-small-thumb-middle"] = { BASIC, 8, 2, 0.78125, 0.84375, 0.640625, 0.6484375 },
    ["minimal-scrollbar-small-thumb-middle-over"] = { BASIC, 8, 2, 0.03125, 0.09375, 0.703125, 0.7109375 },
    ["minimal_sliderbar_button"] = { BASIC, 20, 19, 0.25, 0.40625, 0.3515625, 0.42578125 },
    ["minimal_sliderbar_left"] = { BASIC, 11, 17, 0.625, 0.7109375, 0.3515625, 0.41796875 },
    ["_minimal_sliderbar_middle"] = { BASIC, 1, 17, 0.171875, 0.1796875, 0.4609375, 0.52734375 },
    ["minimal_sliderbar_right"] = { BASIC, 11, 17, 0.78125, 0.8671875, 0.3515625, 0.41796875 },

    -- desplegable oscuro de retail
    ["common-dropdown-bg-b"] = { DROP, 2, 20, 0.875, 0.8828125, 0.51953125, 0.59765625 },
    ["common-dropdown-bg-bl"] = { DROP, 20, 20, 0.40625, 0.484375, 0.51953125, 0.59765625 },
    ["common-dropdown-bg-br"] = { DROP, 20, 20, 0.5, 0.578125, 0.51953125, 0.59765625 },
    ["common-dropdown-bg-c"] = { DROP, 2, 2, 0.8125, 0.8203125, 0.63671875, 0.64453125 },
    ["common-dropdown-bg-l"] = { DROP, 20, 2, 0.625, 0.703125, 0.63671875, 0.64453125 },
    ["common-dropdown-bg-r"] = { DROP, 20, 2, 0.71875, 0.796875, 0.63671875, 0.64453125 },
    ["common-dropdown-bg-t"] = { DROP, 2, 20, 0.8984375, 0.90625, 0.51953125, 0.59765625 },
    ["common-dropdown-bg-tl"] = { DROP, 20, 20, 0.59375, 0.671875, 0.51953125, 0.59765625 },
    ["common-dropdown-bg-tr"] = { DROP, 20, 20, 0.6875, 0.765625, 0.51953125, 0.59765625 },
    ["common-dropdown-c-button-slice-left"] = { DROP, 12, 39, 0.80078125, 0.84765625, 0.18359375, 0.3359375 },
    ["common-dropdown-c-button-slice-middle"] = { DROP, 2, 39, 0.0546875, 0.0625, 0.3515625, 0.50390625 },
    ["common-dropdown-c-button-slice-right"] = { DROP, 12, 39, 0.86328125, 0.91015625, 0.18359375, 0.3359375 },
    ["common-dropdown-c-button-hover-1-slice-left"] = { DROP, 12, 39, 0.30078125, 0.34765625, 0.18359375, 0.3359375 },
    ["common-dropdown-c-button-hover-1-slice-middle"] = { DROP, 2, 39, 0.94921875, 0.95703125, 0.18359375, 0.3359375 },
    ["common-dropdown-c-button-hover-1-slice-right"] = { DROP, 12, 39, 0.36328125, 0.41015625, 0.18359375, 0.3359375 },
    ["common-dropdown-c-button-pressed-1-slice-left"] = { DROP, 12, 39, 0.55078125, 0.59765625, 0.18359375, 0.3359375 },
    ["common-dropdown-c-button-pressed-1-slice-middle"] = { DROP, 2, 39, 0.0078125, 0.015625, 0.3515625, 0.50390625 },
    ["common-dropdown-c-button-pressed-1-slice-right"] = { DROP, 12, 39, 0.61328125, 0.66015625, 0.18359375, 0.3359375 },
    ["common-dropdown-c-button-disabled-slice-left"] = { DROP, 12, 39, 0.17578125, 0.22265625, 0.18359375, 0.3359375 },
    ["common-dropdown-c-button-disabled-slice-middle"] = { DROP, 2, 39, 0.92578125, 0.93359375, 0.18359375, 0.3359375 },
    ["common-dropdown-c-button-disabled-slice-right"] = { DROP, 12, 39, 0.23828125, 0.28515625, 0.18359375, 0.3359375 },
    ["common-dropdown-c-button-open-slice-left"] = { DROP, 12, 39, 0.42578125, 0.47265625, 0.18359375, 0.3359375 },
    ["common-dropdown-c-button-open-slice-middle"] = { DROP, 2, 39, 0.97265625, 0.98046875, 0.18359375, 0.3359375 },
    ["common-dropdown-c-button-open-slice-right"] = { DROP, 12, 39, 0.48828125, 0.53515625, 0.18359375, 0.3359375 },
    ["common-dropdown-c-button-hover-arrow"] = { DROP, 12, 5, 0.328125, 0.375, 0.63671875, 0.65625 },
    ["common-dropdown-icon-checkmark-yellow"] = { DROP, 15, 14, 0.25390625, 0.3125, 0.63671875, 0.69140625 },
}

C.Kit = C.Kit or {}
C.Kit.ATLAS = A
