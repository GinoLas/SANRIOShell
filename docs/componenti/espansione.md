# L'espansione dalla barra (`components/ExpandingPill.qml`)

Il meccanismo che fa "diventare" una pill il suo pannello, come le transizioni *container transform* di Android.
È generico: qualunque pill della barra lo può usare con poche righe.

## Cosa si vede
1. Clicchi una pill (es. l'orologio).
2. La pill **cresce** in larghezza e in altezza fino alla misura del pannello, con una molla che supera di poco la
   misura finale e torna indietro; gli angoli passano da "pillola" a raggio `extraLarge`.
3. Il contenuto della pill **sfuma via subito** (primo terzo dell'animazione).
4. Il contenuto del pannello **compare in dissolvenza dalla metà** dell'animazione, rivelato dai bordi che crescono.
5. Le **altre pill si spostano** fluidamente per fargli spazio: la larghezza della pill fa parte della `Row` della barra.
6. Alla chiusura avviene il contrario e il pannello si ritrae nella pill, che per "quantità di moto" diventa per un
   attimo un po' più piccola del normale (≈ 10%) e poi torna alla sua misura; le pill vicine seguono il rimbalzo.

## Come funziona: una sola proprietà, `progress`

```
progress:   0 ──────────────────────────────▶ 1    (animata con SpatialAnim: molla)
larghezza:  pill ───── interpolazione ─────▶ pannello
altezza:    pill ───── interpolazione ─────▶ pannello
raggio:     altezza/2 ─ interpolazione ────▶ Theme.panel.radius
pill:       opaca ──▶ trasparente (entro 1/3)
pannello:              trasparente ──▶ opaco (da 0.35 a 0.85)
ombra:      assente ──▶ leggera
```
Tutto il resto è *binding* su `progress`: basta animare un numero e ogni misura lo segue fotogramma per fotogramma.
`lerp(a, b, t) = a + (b − a)·t` è l'interpolazione lineare (come in C: `a + (b - a) * t`).

**Il rimbalzo in chiusura.** La curva fa scendere `progress` un po' sotto 0. Se si usasse la stessa formula,
la pill si restringerebbe del 10% *della differenza col pannello* (decine di pixel: schiacciata). Per questo sotto 0
le misure si scalano sulla pill stessa: `misura × (1 + progress)`, cioè −0.1 → 90% della pill.

Il contenuto del pannello ha **subito la misura finale** (non si deforma); la superficie che cresce ha `clip: true`
e lo "scopre" man mano. Il pannello viene creato solo quando serve (`Loader`) e distrutto quando la pill è di nuovo chiusa.

## La finestra che rende possibile tutto questo

Una superficie Wayland non si ridimensiona in modo fluido: ogni cambio di misura è una nuova contrattazione col
compositor. Quindi la finestra della barra (`modules/bar/BarWindow.qml`) è **già grande quanto lo schermo** e
trasparente; i pannelli si animano *dentro* di essa, senza mai ridimensionarla.

| Problema | Soluzione |
|---|---|
| Le finestre di Hyprland non devono finire sotto la barra | `exclusiveZone` = solo la fascia della barra |
| I clic sulle zone trasparenti devono arrivare alle app sotto | `mask` = `Region` che copre solo i tre gruppi di pill (pannelli aperti compresi, perché ne fanno parte) |
| Cliccando fuori il pannello deve chiudersi | `HyprlandFocusGrab` attivo a pannello aperto: Hyprland avvisa (`cleared`) quando clicchi altrove |
| Esc e frecce devono arrivare al pannello | `WlrLayershell.keyboardFocus: OnDemand` solo a pannello aperto; il pannello prende il focus all'apertura; `Esc` risale fino a `Bar.qml` |
| Pannelli sul monitor giusto | `GlobalStates.openPanel` + `GlobalStates.panelScreen`: ogni barra apre solo i pannelli del proprio schermo |

## Usarla per una nuova pill

```qml
ExpandingPill {
    required property ShellScreen screen
    expanded: GlobalStates.isOpen("mio-pannello", screen)
    anchorSide: "right"            // la pill cresce verso sinistra (gruppo di destra)
    panel: Component { MioPannello {} }
    onPillClicked: GlobalStates.toggle("mio-pannello", screen)

    StyledText { text: "contenuto della pill" }
}
```
Il pannello è un `Item` con `implicitWidth`/`implicitHeight`; per convenzione inizia con un `PanelHeader`
(cliccarlo chiude il pannello, come "ricliccare la pill").

## Modi per chiudere un pannello
- clic fuori dal pannello · `Esc` · clic sull'intestazione del pannello · riclic sulla stessa icona (se visibile)
- da terminale: `qs ipc call panel close`

## File
| File | Ruolo |
|---|---|
| `components/ExpandingPill.qml` | Il meccanismo |
| `components/PanelHeader.qml`, `SectionLabel.qml` | Intestazione ed etichette dei pannelli |
| `modules/bar/BarWindow.qml` | Finestra a tutto schermo con maschera, focus grab, tastiera |
| `modules/bar/Bar.qml` | Gruppi di pill allineati in alto; `Esc` |
| `common/GlobalStates.qml` | Quale pannello è aperto e dove |

## Personalizzare
- Velocità/molla: preset dedicati `"panel"` (apertura, 700 ms, overshoot ≈ 10%) e `"panelClose"` (600 ms) di
  `SpatialAnim`, con la stessa elasticità; durate e curve in `Motion.qml` (`panelDuration`, `panelCurve`, …). Più alto il secondo valore della
  curva (es. `1.56`), più marcato il rimbalzo.
- Quando compare il contenuto: le soglie `0.35` e `0.5` nell'`opacity` del `Loader`.
- Raggio, padding, margine dal fondo: `Theme.panel`.

## Sfondo facoltativo (`backdrop`)
Il contenuto del pannello ha la misura **finale** fissa; nell'overshoot la superficie è più grande e ai bordi si vede
il suo colore (`surfaceContainer`). Per i pannelli con un'immagine a tutto campo, `ExpandingPill.backdrop` accetta un
`Component` caricato sotto il contenuto che riempie la superficie animata (rimbalzo compreso), con la stessa dissolvenza
del pannello. `surfaceRadius` dà il raggio attuale per arrotondarlo. Esempio: `ImmersiveBackdrop` della musica.
