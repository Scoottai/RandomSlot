#Requires AutoHotkey v2.0
#SingleInstance Force
SetKeyDelay 0, 30

FOND := "121212", SURFACE := "262626", CARTE := "3A3A3A"
ACCENT := "FFFFFF", CLAIR := "EDEDED", SOMBRE := "111111"

actif := false, courant := 1, seulMC := false
choisies := [1, 1, 1, 1, 0, 0, 0, 0, 0]
tuiles := []

app := Gui("+AlwaysOnTop -MaximizeBox", "RandomSlot")
app.BackColor := FOND
; barre de titre sombre
try DllCall("dwmapi\DwmSetWindowAttribute", "ptr", app.Hwnd, "int", 20, "int*", 1, "int", 4)

; GDI+ : dessine des coins arrondis lissés
DllCall("LoadLibrary", "str", "gdiplus")
si := Buffer(24, 0), NumPut("uint", 1, si)
DllCall("gdiplus\GdiplusStartup", "ptr*", &jeton := 0, "ptr", si, "ptr", 0)

picCarte := app.AddPicture("x16 y16 w408 h100")
Image(picCarte, 408, 100, 24, CARTE, [["RandomSlot", 20, 14, 46, 29], ["Activer / Désactiver : F8", 20, 62, 24, 13]], CLAIR, 0)

app.SetFont("s12 bold c" CLAIR, "Segoe UI")
app.AddText("x16 y132 w200", "Cases")
Loop 9
    tuiles.Push(NouveauBouton(16 + (A_Index - 1) * 46, 158, 40, 48, Cocher.Bind(A_Index)))
btnMC := NouveauBouton(16, 226, 408, 40, BasculerMC)
bouton := NouveauBouton(16, 282, 408, 52, Basculer)

Peindre()
PeindreMC()
PeindreBouton()
app.OnEvent("Close", (*) => ExitApp())
app.Show("w440 h350")

NouveauBouton(x, y, w, h, action) {
    c := app.AddPicture(Format("x{} y{} w{} h{}", x, y, w, h))
    c.OnEvent("Click", action)
    c.OnEvent("DoubleClick", action)
    return c
}

; lignes : [texte, x, y, hauteur, taille] ; centre = 1 pour centrer
Image(ctl, w, h, rayon, couleur, lignes, encre, centre := 1) {
    k := A_ScreenDPI / 96
    pw := Round(w * k), ph := Round(h * k), d := rayon * 2 * k
    DllCall("gdiplus\GdipCreateBitmapFromScan0", "int", pw, "int", ph, "int", 0, "int", 0x26200A, "ptr", 0, "ptr*", &bmp := 0)
    DllCall("gdiplus\GdipGetImageGraphicsContext", "ptr", bmp, "ptr*", &g := 0)
    DllCall("gdiplus\GdipSetSmoothingMode", "ptr", g, "int", 4)
    DllCall("gdiplus\GdipSetTextRenderingHint", "ptr", g, "int", 5)
    DllCall("gdiplus\GdipGraphicsClear", "ptr", g, "uint", "0xFF" FOND)
    DllCall("gdiplus\GdipCreatePath", "int", 0, "ptr*", &chemin := 0)
    for coin in [[0, 0, 180], [pw - d - 1, 0, 270], [pw - d - 1, ph - d - 1, 0], [0, ph - d - 1, 90]]
        DllCall("gdiplus\GdipAddPathArc", "ptr", chemin, "float", coin[1], "float", coin[2], "float", d, "float", d, "float", coin[3], "float", 90)
    DllCall("gdiplus\GdipClosePathFigure", "ptr", chemin)
    DllCall("gdiplus\GdipCreateSolidFill", "uint", "0xFF" couleur, "ptr*", &fond_ := 0)
    DllCall("gdiplus\GdipFillPath", "ptr", g, "ptr", fond_, "ptr", chemin)
    DllCall("gdiplus\GdipCreateSolidFill", "uint", "0xFF" encre, "ptr*", &plume := 0)
    DllCall("gdiplus\GdipCreateFontFamilyFromName", "wstr", "Segoe UI Symbol", "ptr", 0, "ptr*", &famille := 0)
    DllCall("gdiplus\GdipCreateStringFormat", "int", 0, "int", 0, "ptr*", &format_ := 0)
    DllCall("gdiplus\GdipSetStringFormatAlign", "ptr", format_, "int", centre)
    DllCall("gdiplus\GdipSetStringFormatLineAlign", "ptr", format_, "int", 1)
    for l in lignes {
        DllCall("gdiplus\GdipCreateFont", "ptr", famille, "float", l[5] * k, "int", 1, "int", 2, "ptr*", &police := 0)
        zone := Buffer(16)
        NumPut("float", l[2] * k, "float", l[3] * k, "float", pw - 2 * l[2] * k, "float", l[4] * k, zone)
        DllCall("gdiplus\GdipDrawString", "ptr", g, "wstr", l[1], "int", -1, "ptr", police, "ptr", zone, "ptr", format_, "ptr", plume)
        DllCall("gdiplus\GdipDeleteFont", "ptr", police)
    }
    DllCall("gdiplus\GdipCreateHBITMAPFromBitmap", "ptr", bmp, "ptr*", &hbm := 0, "uint", 0xFF000000)
    ctl.Value := "*w0 *h0 HBITMAP:" hbm
    DllCall("gdiplus\GdipDeleteStringFormat", "ptr", format_)
    DllCall("gdiplus\GdipDeleteFontFamily", "ptr", famille)
    DllCall("gdiplus\GdipDeleteBrush", "ptr", plume)
    DllCall("gdiplus\GdipDeleteBrush", "ptr", fond_)
    DllCall("gdiplus\GdipDeletePath", "ptr", chemin)
    DllCall("gdiplus\GdipDeleteGraphics", "ptr", g)
    DllCall("gdiplus\GdipDisposeImage", "ptr", bmp)
}

Dessiner(c, w, h, rayon, texte, taille, on) {
    Image(c, w, h, rayon, on ? ACCENT : SURFACE, [[texte, 0, 0, h, taille]], on ? SOMBRE : CLAIR)
}

PeindreTuile(i) {
    Dessiner(tuiles[i], 40, 48, 12, String(i), 16, choisies[i])
}

Peindre() {
    Loop 9
        PeindreTuile(A_Index)
}

PeindreMC() {
    Dessiner(btnMC, 408, 40, 14, (seulMC ? "●" : "○") "   Seulement dans Minecraft", 15, seulMC)
}

PeindreBouton() {
    Dessiner(bouton, 408, 52, 26, actif ? "■   Désactiver" : "▶   Activer", 17, actif)
}

Cocher(i, *) {
    choisies[i] := !choisies[i]
    PeindreTuile(i)
}

BasculerMC(*) {
    global seulMC := !seulMC
    PeindreMC()
}

Basculer(*) {
    global actif := !actif
    PeindreBouton()
}

F8:: Basculer()

; suit la case en main : touches 1 à 9 et molette
Loop 9
    Hotkey Format("~*sc{:03X}", A_Index + 1), Retenir.Bind(A_Index)

Retenir(n, *) {
    global courant := n
}

~*WheelUp:: {
    global courant := Mod(courant + 7, 9) + 1
}

~*WheelDown:: {
    global courant := Mod(courant, 9) + 1
}

~*RButton Up:: {
    if !actif || WinActive("ahk_id " app.Hwnd)
        return
    if seulMC && !WinActive("Minecraft")
        return
    if !choisies[courant]
        return
    choix := []
    for i, on in choisies
        if on
            choix.Push(i)
    if choix.Length
    {
        global courant := choix[Random(1, choix.Length)]
        SendEvent "{Blind}" Format("{{}sc{:03X}{}}", courant + 1)
    }
}
