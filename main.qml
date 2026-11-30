import QtQuick
import QtQuick.Controls
import QtQuick3D

// Sistema Solar 3D para Runik (QtQuick3D).
// Tocá un cuerpo (o su botón) para viajar hasta él. Arrastrá para girar la
// vista y pellizcá para acercar/alejar. Tamaños y distancias NO están a escala.
// Texturas: Solar System Scope (CC BY 4.0), salvo Plutón (textura propia).

Window {
    id: app
    visible: true
    width: Qt.platform.os === 'android' ? Screen.width : 1280
    height: Qt.platform.os === 'android' ? Screen.height : 720
    color: "black"
    title: "Sistema Solar 3D"

    property real fs: Math.max(12, Math.min(width, height) * 0.032)
    property real t: 0                 // tiempo de simulación (s)
    property real velocidad: 1
    property bool pausa: false
    property int sel: -1               // -1 vista general · 0 Sol · 1..9 cuerpos
    property bool recorrido: false

    // Cámara: gira alrededor del objetivo (yaw/pitch en grados, distancia)
    property string modo: "seguir"     // seguir · manual · arriba · costado
    property real camYaw: 0
    property real camPitch: 32
    property real camDist: 1400
    property real zoom: 1
    property vector3d mirando: Qt.vector3d(0, 0, 0)

    onSelChanged: zoom = 1

    // Modo de información: false = Astronomía · true = Astrología
    property bool astrologia: false

    // r: radio visual · d: distancia visual · per: período orbital (años) · inc: inclinación de la órbita
    // dato/curio: ficha astronómica · astro/astroCurio: ficha astrológica (vista desde la Tierra)
    // glifo: símbolo astrológico (︎ fuerza la versión de texto, no emoji)
    // La Luna no orbita al Sol en la escena: gira alrededor de la Tierra (ver Repeater3D).
    readonly property var cuerpos: [
        { n: "Sol", r: 60, d: 0, per: 1, inc: 0, col: "#ffcc33", tex: "sol.jpg", glifo: "☉",
          dato: [["Tipo", "Estrella enana amarilla (G2V)"], ["Diámetro", "1.392.700 km"], ["Edad", "Unos 4.600 millones de años"], ["Masa", "El 99,8 % de todo el sistema solar"], ["Temperatura", "5.500 °C en la superficie"]],
          curio: "Su luz tarda unos 8 minutos y 20 segundos en llegar a la Tierra.",
          astro: [["Mitología", "Grecia: Helios · Roma: Sol. Recorría el cielo en su carro de fuego; luego se lo asoció con Apolo"],
                  ["Otras culturas", "Egipto: Ra\nIncas: Inti\nVikingos: Sól (Sunna)\nÁrabes: Shams\nIndia: Surya\nBabilonia: Shamash\nMexicas: Tonatiuh"],
                  ["Naturaleza", "Luminaria diurna, masculina, caliente y seca"],
                  ["Simboliza", "Identidad, voluntad, vitalidad, propósito y la figura paterna"],
                  ["Regente de", "Leo ♌︎"],
                  ["Dignidades", "Exaltado en Aries · Exilio en Acuario · Caída en Libra"],
                  ["Retorno", "1 año: recorre todo el zodíaco y pasa unos 30 días en cada signo"],
                  ["Retrógrado", "Nunca: siempre avanza, cerca de 1° por día"]],
          astroCurio: "Cada cumpleaños el Sol vuelve al grado exacto que ocupaba al nacer: eso se llama «retorno solar»." },
        { n: "Luna", r: 3, d: 0, per: 0.0748, inc: 0, col: "#d8d8d0", tex: "luna.jpg", glifo: "☽︎",
          dato: [["Tipo", "Satélite natural de la Tierra"], ["Diámetro", "3.474 km"], ["Distancia a la Tierra", "384.400 km (media)"], ["Rotación", "27,3 días: siempre nos muestra la misma cara"], ["Órbita", "27,3 días (29,5 de luna nueva a luna nueva)"], ["Gravedad", "Un sexto de la terrestre"]],
          curio: "Se aleja de la Tierra unos 3,8 cm por año. En 1969 el Apolo 11 llevó a los primeros humanos a caminar sobre ella.",
          astro: [["Mitología", "Grecia: Selene · Roma: Luna. También se la asocia con Artemisa (Diana), diosa de la noche y la caza"],
                  ["Otras culturas", "Egipto: Iah, y los dioses Jonsu y Thot\nIncas: Mama Killa\nVikingos: Máni\nÁrabes: Qamar\nIndia: Chandra o Soma\nBabilonia: Sin (Nanna)"],
                  ["Naturaleza", "Luminaria nocturna, femenina, fría y húmeda"],
                  ["Simboliza", "Emociones, hogar, madre, memoria, hábitos y el cuerpo"],
                  ["Regente de", "Cáncer ♋︎"],
                  ["Dignidades", "Exaltada en Tauro · Exilio en Capricornio · Caída en Escorpio"],
                  ["Retorno", "27,3 días: unos 2 días y medio en cada signo. De luna nueva a luna nueva: 29,5 días"],
                  ["Retrógrada", "Nunca"]],
          astroCurio: "Los nodos lunares, los puntos donde su órbita cruza el camino del Sol, marcan dónde ocurren los eclipses. En astrología se leen como el camino evolutivo (Nodo Norte y Nodo Sur)." },
        { n: "Mercurio", r: 6, d: 110, per: 0.241, inc: 0, col: "#a8a39d", tex: "mercurio.jpg", glifo: "☿︎",
          dato: [["Tipo", "Planeta rocoso"], ["Diámetro", "4.879 km"], ["Distancia al Sol", "57,9 millones de km"], ["Rotación", "59 días terrestres"], ["Año", "88 días"], ["Lunas", "0"]],
          curio: "Es el planeta más chico y el más cercano al Sol, pero no el más caliente.",
          astro: [["Mitología", "Grecia: Hermes · Roma: Mercurio. Mensajero de los dioses, guía de las almas y patrono de viajeros y comerciantes"],
                  ["Otras culturas", "Egipto: Sebegu; los griegos identificaron a Hermes con Thot\nVikingos: Odín (Wōden), de ahí «Wednesday», el miércoles\nÁrabes: Utarid\nIndia: Budha\nBabilonia: Nabu, dios de los escribas\nChina: Shuixing, la estrella del agua"],
                  ["Naturaleza", "Neutro y cambiante: toma el carácter de los astros con que se junta; frío y seco"],
                  ["Simboliza", "Mente, palabra, aprendizaje, comercio, viajes cortos y hermanos"],
                  ["Regente de", "Géminis ♊︎ y Virgo ♍︎"],
                  ["Dignidades", "Exaltado en Virgo · Exilio en Sagitario y Piscis · Caída en Piscis"],
                  ["Retorno", "Alrededor de 1 año, porque acompaña al Sol. Pasa de 2 semanas a 2 meses en cada signo"],
                  ["Retrógrado", "3 o 4 veces por año, unas 3 semanas cada vez"]],
          astroCurio: "Visto desde la Tierra nunca se aleja más de unos 28° del Sol. Sus retrogradaciones son las más famosas: se las asocia con malentendidos y demoras." },
        { n: "Venus", r: 10, d: 150, per: 0.615, inc: 0, col: "#e8c27a", tex: "venus.jpg", glifo: "♀︎",
          dato: [["Tipo", "Planeta rocoso"], ["Diámetro", "12.104 km"], ["Distancia al Sol", "108,2 millones de km"], ["Rotación", "243 días (al revés)"], ["Año", "225 días"], ["Lunas", "0"]],
          curio: "Es el más caliente por su atmósfera densa, y su día dura más que su año.",
          astro: [["Mitología", "Grecia: Afrodita · Roma: Venus. Diosa del amor y la belleza, nacida de la espuma del mar"],
                  ["Otras culturas", "Mayas: Chak Ek', la gran estrella, clave en su calendario\nMexicas: Quetzalcóatl\nIncas: Ch'aska Quyllur, el lucero\nVikingos: Frigg o Freyja, de ahí «Friday», el viernes\nÁrabes: Zuhra\nIndia: Shukra\nBabilonia: Ishtar\nChina: Jinxing, la estrella del metal"],
                  ["Naturaleza", "Femenina, benéfica menor; templada, fría y húmeda"],
                  ["Simboliza", "Amor, placer, belleza, arte, armonía, valores y dinero"],
                  ["Regente de", "Tauro ♉︎ y Libra ♎︎"],
                  ["Dignidades", "Exaltada en Piscis · Exilio en Aries y Escorpio · Caída en Virgo"],
                  ["Retorno", "Alrededor de 1 año, porque acompaña al Sol. Unas 4 o 5 semanas por signo"],
                  ["Retrógrada", "Cada 19 meses, durante unos 40 días"]],
          astroCurio: "Es la estrella de la mañana o de la tarde: nunca se aleja más de 47° del Sol. Cada 8 años dibuja en el cielo un pentagrama casi perfecto." },
        { n: "Tierra", r: 11, d: 200, per: 1, inc: 0, col: "#3b7ddd", tex: "tierra.jpg", glifo: "♁︎",
          dato: [["Tipo", "Planeta rocoso"], ["Diámetro", "12.742 km"], ["Distancia al Sol", "149,6 millones de km"], ["Rotación", "24 horas"], ["Año", "365,25 días"], ["Lunas", "1 (la Luna)"]],
          curio: "El único lugar conocido con vida. El 71 % de su superficie es agua.",
          astro: [["Mitología", "Grecia: Gea · Roma: Tellus o Terra. La Madre Tierra, origen de los dioses"],
                  ["Otras culturas", "Egipto: Geb, dios de la tierra\nIncas: Pachamama\nVikingos: Jörð, madre de Thor\nÁrabes: al-Ard\nIndia: Bhumi o Prithvi\nChina: Diqiu"],
                  ["Papel", "Es el punto de observación: la carta natal se levanta desde la Tierra, por eso no aparece como planeta"],
                  ["Regente de", "Ningún signo en la tradición"],
                  ["Ejes", "De la rotación de la Tierra nacen el Ascendente, el Medio Cielo y las 12 casas"],
                  ["Estaciones", "Los equinoccios y solsticios abren los signos cardinales: Aries, Cáncer, Libra y Capricornio (zodíaco tropical)"]],
          astroCurio: "El zodíaco es la franja del cielo por donde vemos pasar al Sol a lo largo del año, mirado desde aquí. Por eso la astrología es geocéntrica." },
        { n: "Marte", r: 8, d: 250, per: 1.881, inc: 0, col: "#c1440e", tex: "marte.jpg", glifo: "♂︎",
          dato: [["Tipo", "Planeta rocoso"], ["Diámetro", "6.779 km"], ["Distancia al Sol", "227,9 millones de km"], ["Rotación", "24 h 37 min"], ["Año", "687 días"], ["Lunas", "2 (Fobos y Deimos)"]],
          curio: "Tiene el Monte Olimpo, el volcán más grande del sistema solar.",
          astro: [["Mitología", "Grecia: Ares · Roma: Marte. Dios de la guerra. Sus lunas llevan el nombre de sus hijos, Fobos (el miedo) y Deimos (el terror)"],
                  ["Otras culturas", "Egipto: Har Decher, «Horus el Rojo»\nVikingos: Tyr, de ahí «Tuesday», el martes\nÁrabes: al-Mirrikh\nIndia: Mangala\nBabilonia: Nergal, dios de la guerra y la peste\nChina: Huoxing, la estrella del fuego"],
                  ["Naturaleza", "Masculino, maléfico menor; caliente y seco"],
                  ["Simboliza", "Acción, deseo, coraje, energía, competencia y conflicto"],
                  ["Regente de", "Aries ♈︎ (y Escorpio ♏︎ en la tradición)"],
                  ["Dignidades", "Exaltado en Capricornio · Exilio en Libra y Tauro · Caída en Cáncer"],
                  ["Retorno", "Cerca de 2 años (1 año y 10 meses en promedio). Unas 6 semanas por signo, hasta 7 meses si retrograda"],
                  ["Retrógrado", "Cada 26 meses, durante unos 2 meses y medio"]],
          astroCurio: "Cuando retrograda está en oposición al Sol: es cuando más cerca está de la Tierra y más rojo y brillante se lo ve de noche." },
        { n: "Júpiter", r: 30, d: 360, per: 11.86, inc: 0, col: "#d2a679", tex: "jupiter.jpg", glifo: "♃︎",
          dato: [["Tipo", "Gigante gaseoso"], ["Diámetro", "139.820 km"], ["Distancia al Sol", "778,5 millones de km"], ["Rotación", "9 h 56 min"], ["Año", "11,9 años"], ["Lunas", "Más de 90"]],
          curio: "La Gran Mancha Roja es una tormenta más grande que la Tierra.",
          astro: [["Mitología", "Grecia: Zeus · Roma: Júpiter. Rey de los dioses del Olimpo y señor del rayo"],
                  ["Otras culturas", "Egipto: una de las formas de Horus\nVikingos: Thor, de ahí «Thursday», el jueves\nÁrabes: al-Mushtari\nIndia: Brihaspati o Guru, maestro de los dioses\nBabilonia: Marduk, rey de los dioses\nChina: Muxing, la estrella de la madera"],
                  ["Naturaleza", "Masculino, benéfico mayor; caliente y húmedo"],
                  ["Simboliza", "Expansión, abundancia, suerte, fe, sabiduría y viajes largos"],
                  ["Regente de", "Sagitario ♐︎ (y Piscis ♓︎ en la tradición)"],
                  ["Dignidades", "Exaltado en Cáncer · Exilio en Géminis y Virgo · Caída en Capricornio"],
                  ["Retorno", "Unos 12 años: más o menos un año en cada signo"],
                  ["Retrógrado", "Todos los años, durante unos 4 meses"]],
          astroCurio: "Su retorno coincide con los 12, 24, 36, 48... años de vida, y se asocia con nuevos ciclos de crecimiento." },
        { n: "Saturno", r: 25, d: 470, per: 29.46, inc: 0, col: "#e3cf96", tex: "saturno.jpg", glifo: "♄︎",
          dato: [["Tipo", "Gigante gaseoso"], ["Diámetro", "116.460 km"], ["Distancia al Sol", "1.434 millones de km"], ["Rotación", "10 h 33 min"], ["Año", "29,5 años"], ["Lunas", "Más de 140"]],
          curio: "Es tan poco denso que, en una pileta gigante, flotaría.",
          astro: [["Mitología", "Grecia: Cronos · Roma: Saturno. Titán que gobernaba la cosecha y fue padre de Zeus; se lo asocia con el tiempo"],
                  ["Otras culturas", "Egipto: otra forma de Horus, «Horus, toro del cielo»\nÁrabes: Zuhal\nIndia: Shani, «el que avanza lento»\nBabilonia: Ninurta\nChina: Tuxing, la estrella de la tierra\nEn inglés su día es el sábado: «Saturday»"],
                  ["Naturaleza", "Masculino, maléfico mayor; frío y seco"],
                  ["Simboliza", "Límites, responsabilidad, estructura, disciplina, tiempo y madurez"],
                  ["Regente de", "Capricornio ♑︎ (y Acuario ♒︎ en la tradición)"],
                  ["Dignidades", "Exaltado en Libra · Exilio en Cáncer y Leo · Caída en Aries"],
                  ["Retorno", "Unos 29,5 años: cerca de 2 años y medio en cada signo"],
                  ["Retrógrado", "Todos los años, durante unos 4 meses y medio"]],
          astroCurio: "El famoso «retorno de Saturno», alrededor de los 29 y los 58 años, se asocia con la entrada en la madurez y los grandes balances de la vida." },
        { n: "Urano", r: 17, d: 560, per: 84.01, inc: 0, col: "#9fe3e8", tex: "urano.jpg", glifo: "♅︎",
          dato: [["Tipo", "Gigante helado"], ["Diámetro", "50.724 km"], ["Distancia al Sol", "2.871 millones de km"], ["Rotación", "17 h 14 min"], ["Año", "84 años"], ["Lunas", "Más de 25"]],
          curio: "Gira acostado: su eje está inclinado casi 98 grados.",
          astro: [["Mitología", "Grecia: Urano (Ouranos) · Roma: Caelus. El Cielo primordial, padre de los titanes y abuelo de Zeus"],
                  ["Otras culturas", "Apenas se ve a simple vista: las culturas antiguas no lo distinguían de las estrellas\nHerschel quiso llamarlo «Georgium Sidus», la estrella de Jorge (por el rey Jorge III)\nIndia (hindi): Arun\nChina: Tianwangxing, la estrella del rey del cielo"],
                  ["Naturaleza", "Planeta transpersonal y generacional; eléctrico, repentino e imprevisible"],
                  ["Simboliza", "Cambios bruscos, rebeldía, originalidad, libertad y tecnología"],
                  ["Regente de", "Acuario ♒︎ (regencia moderna)"],
                  ["Dignidades", "Exaltado en Escorpio · Exilio en Leo (según autores modernos)"],
                  ["Retorno", "84 años: unos 7 años en cada signo"],
                  ["Retrógrado", "Todos los años, durante unos 5 meses"]],
          astroCurio: "Fue el primer planeta descubierto con telescopio (Herschel, 1781). Su oposición, hacia los 42 años, se vincula con la crisis de la mitad de la vida." },
        { n: "Neptuno", r: 16, d: 640, per: 164.8, inc: 0, col: "#3f5fe0", tex: "neptuno.jpg", glifo: "♆︎",
          dato: [["Tipo", "Gigante helado"], ["Diámetro", "49.244 km"], ["Distancia al Sol", "4.495 millones de km"], ["Rotación", "16 h 6 min"], ["Año", "165 años"], ["Lunas", "Más de 14"]],
          curio: "Tiene los vientos más rápidos del sistema solar: más de 2.000 km/h.",
          astro: [["Mitología", "Grecia: Poseidón · Roma: Neptuno. Dios del mar, de los terremotos y de los caballos"],
                  ["Otras culturas", "Invisible a simple vista: las culturas antiguas no lo conocieron\nLe Verrier, que calculó dónde estaba, propuso su nombre\nIndia (hindi): Varun, dios de las aguas\nChina: Haiwangxing, la estrella del rey del mar"],
                  ["Naturaleza", "Planeta transpersonal y generacional; sutil, difuso y receptivo"],
                  ["Simboliza", "Sueños, intuición, compasión, espiritualidad, arte e ilusiones"],
                  ["Regente de", "Piscis ♓︎ (regencia moderna)"],
                  ["Dignidades", "Exaltación discutida (Cáncer o Leo) · Exilio en Virgo"],
                  ["Retorno", "165 años: unos 14 años en cada signo"],
                  ["Retrógrado", "Todos los años, durante unos 5 meses"]],
          astroCurio: "Se descubrió en 1846 por cálculo matemático antes de verlo con el telescopio. Nadie llega a vivir un retorno completo de Neptuno." },
        { n: "Plutón", r: 5, d: 730, per: 248, inc: 17, col: "#d9bfa0", tex: "pluton.jpg", glifo: "♇︎",
          dato: [["Tipo", "Planeta enano (desde 2006)"], ["Diámetro", "2.377 km"], ["Distancia al Sol", "5.906 millones de km (media)"], ["Rotación", "6,4 días (al revés)"], ["Año", "248 años"], ["Lunas", "5 (la mayor es Caronte)"]],
          curio: "Su órbita está inclinada 17° y es tan alargada que a veces queda más cerca del Sol que Neptuno. En 2015 la sonda New Horizons fotografió su gran «corazón» de hielo.",
          astro: [["Mitología", "Grecia: Hades · Roma: Plutón. Señor del inframundo y de las riquezas ocultas bajo la tierra"],
                  ["Otras culturas", "Descubierto en 1930: las culturas antiguas no lo conocieron\nSu nombre lo sugirió Venetia Burney, una niña inglesa de 11 años\nIndia (hindi): Yama, dios de la muerte\nChina: Mingwangxing, la estrella del rey del inframundo"],
                  ["Naturaleza", "Planeta transpersonal y generacional; intenso, profundo y transformador"],
                  ["Simboliza", "Transformación, muerte y renacimiento, poder, lo oculto y lo inconsciente"],
                  ["Regente de", "Escorpio ♏︎ (regencia moderna, compartida con Marte)"],
                  ["Dignidades", "Exaltación discutida (Aries, Leo o Escorpio) · Exilio en Tauro"],
                  ["Retorno", "248 años. Por su órbita alargada pasa entre 12 y 32 años en cada signo"],
                  ["Retrógrado", "Todos los años, durante unos 5 o 6 meses"]],
          astroCurio: "Aunque la astronomía lo pasó a planeta enano en 2006, la astrología lo sigue usando. Fue descubierto en 1930 por Clyde Tombaugh." }
    ]

    // Índices útiles: la Luna se dibuja junto a la Tierra; el resto orbita al Sol
    readonly property int iLuna: cuerpos.findIndex(c => c.n === "Luna")
    readonly property int iTierra: cuerpos.findIndex(c => c.n === "Tierra")
    readonly property var idxPlanetas: cuerpos.map((c, i) => i).filter(i => i > 0 && i !== iLuna)

    function posDe(i) {
        if (i <= 0) return Qt.vector3d(0, 0, 0)
        if (i === iLuna) {
            let t = planetas.objectAt(idxPlanetas.indexOf(iTierra))
            return t ? t.luna.scenePosition : Qt.vector3d(0, 0, 0)
        }
        let o = planetas.objectAt(idxPlanetas.indexOf(i))
        return o ? o.planeta.scenePosition : Qt.vector3d(0, 0, 0)
    }

    function distBase() {
        if (sel < 0) return 1450 * (height > width ? 1.5 : 1)
        let c = cuerpos[sel]
        let d = c.r * (sel === 0 ? 4.5 : 5.5) + 20
        if (c.n === "Saturno") d *= 1.4          // que entren los anillos
        if (c.n === "Plutón") d += 15
        return d
    }

    function siguiente(paso) {
        let n = cuerpos.length
        sel = sel < 0 ? (paso > 0 ? 0 : n - 1) : (sel + paso + n) % n
    }

    function difAng(a) { return ((a % 360) + 540) % 360 - 180 }

    function ponerModo(m) {
        modo = m
        zoom = 1
    }

    // Animación: órbitas + cámara
    Timer {
        interval: 16
        running: true
        repeat: true
        onTriggered: {
            if (!app.pausa) app.t += 0.016 * app.velocidad

            let objetivo = app.posDe(app.sel)
            app.mirando = app.mirando.plus(objetivo.minus(app.mirando).times(0.12))

            // Ángulo "del lado iluminado": desde el planeta mirando hacia el Sol
            let yawSol = app.sel > 0 ? Math.atan2(-objetivo.x, -objetivo.z) * 180 / Math.PI : 17
            let tDist = app.distBase() * app.zoom

            if (app.modo === "manual") {
                app.camDist += (tDist - app.camDist) * 0.15
            } else {
                let tYaw, tPitch
                if (app.modo === "seguir") {
                    tYaw = app.sel < 0 ? app.t * 3 : yawSol
                    tPitch = app.sel < 0 ? 32 : 19
                } else if (app.modo === "arriba") {
                    tYaw = app.camYaw
                    tPitch = 85
                    tDist *= 1.3
                } else {   // costado
                    tYaw = app.sel < 0 ? app.camYaw : yawSol
                    tPitch = 4
                    tDist *= 1.2
                }
                app.camYaw += app.difAng(tYaw - app.camYaw) * 0.06
                app.camPitch += (tPitch - app.camPitch) * 0.06
                app.camDist += (tDist - app.camDist) * 0.06
            }

            let ry = app.camYaw * Math.PI / 180
            let rp = app.camPitch * Math.PI / 180
            let off = Qt.vector3d(Math.cos(rp) * Math.sin(ry), Math.sin(rp), Math.cos(rp) * Math.cos(ry)).times(app.camDist)
            camara.position = app.mirando.plus(off)
            camara.lookAt(app.mirando)
        }
    }

    // Recorrido automático: cambia de cuerpo cada 12 s
    Timer {
        interval: 12000
        repeat: true
        running: app.recorrido
        onTriggered: app.siguiente(1)
    }

    View3D {
        id: vista
        anchors.fill: parent
        environment: SceneEnvironment {
            clearColor: "black"
            backgroundMode: SceneEnvironment.Color
            antialiasingMode: SceneEnvironment.MSAA
            antialiasingQuality: SceneEnvironment.Medium
        }

        PerspectiveCamera {
            id: camara
            position: Qt.vector3d(0, 750, 1200)
            clipNear: 1
            clipFar: 30000
            fieldOfView: 50
        }

        // Cielo de estrellas: esfera gigante vista desde adentro
        Model {
            source: "#Sphere"
            scale: Qt.vector3d(200, 200, 200)
            position: camara.position
            materials: PrincipledMaterial {
                baseColorMap: Texture { source: "texturas/estrellas.jpg" }
                lighting: PrincipledMaterial.NoLighting
                cullMode: Material.FrontFaceCulling
            }
        }

        // La luz sale del Sol
        PointLight {
            position: Qt.vector3d(0, 0, 0)
            brightness: 3
            constantFade: 1
            linearFade: 0
            quadraticFade: 0
            ambientColor: Qt.rgba(0.07, 0.07, 0.09, 1)
        }

        // Sol
        Model {
            property int idx: 0
            source: "#Sphere"
            pickable: true
            scale: Qt.vector3d(1.2, 1.2, 1.2)
            eulerRotation.y: app.t * 5
            materials: PrincipledMaterial {
                baseColorMap: Texture { source: "texturas/sol.jpg" }
                lighting: PrincipledMaterial.NoLighting
            }
        }
        // Halo del Sol
        Model {
            source: "#Sphere"
            scale: Qt.vector3d(1.42, 1.42, 1.42)
            materials: PrincipledMaterial {
                baseColor: Qt.rgba(1, 0.6, 0.1, 0.16)
                lighting: PrincipledMaterial.NoLighting
                alphaMode: PrincipledMaterial.Blend
            }
        }

        Repeater3D {
            id: planetas
            model: app.idxPlanetas
            delegate: Node {
                id: plano
                property int ci: modelData            // índice en app.cuerpos
                property var c: app.cuerpos[ci]
                property alias planeta: p
                property alias luna: lunaM
                eulerRotation.x: c.inc          // inclinación de la órbita

                Node {
                    id: orbita
                    // Fase inicial distinta para cada cuerpo
                    eulerRotation.y: (index * 47) + app.t * 18 / plano.c.per

                    Node {
                        id: p
                        x: plano.c.d
                        eulerRotation.x: -plano.c.inc   // el planeta queda derecho

                        Model {
                            property int idx: plano.ci
                            source: "#Sphere"
                            pickable: true
                            scale: Qt.vector3d(plano.c.r / 50, plano.c.r / 50, plano.c.r / 50)
                            eulerRotation.z: plano.c.n === "Urano" ? 98 : 0
                            eulerRotation.y: app.t * 40
                            materials: PrincipledMaterial {
                                baseColorMap: Texture { source: "texturas/" + plano.c.tex }
                                roughness: 0.85
                                metalness: 0
                            }
                        }

                        // Anillos de Saturno
                        Node {
                            visible: plano.c.n === "Saturno"
                            eulerRotation.z: 22
                            Model {
                                property int idx: plano.ci
                                pickable: parent.visible
                                source: "#Rectangle"
                                eulerRotation.x: -90
                                scale: Qt.vector3d(plano.c.r * 4.7 / 100, plano.c.r * 4.7 / 100, 1)
                                materials: PrincipledMaterial {
                                    baseColorMap: Texture { source: "texturas/anillos.png" }
                                    alphaMode: PrincipledMaterial.Blend
                                    cullMode: Material.NoCulling
                                    roughness: 1
                                }
                            }
                        }

                        // La Luna
                        Node {
                            visible: plano.c.n === "Tierra"
                            eulerRotation.y: app.t * 120
                            Model {
                                id: lunaM
                                property int idx: app.iLuna
                                pickable: parent.visible
                                x: 22
                                source: "#Sphere"
                                scale: Qt.vector3d(0.06, 0.06, 0.06)
                                materials: PrincipledMaterial {
                                    baseColorMap: Texture { source: "texturas/luna.jpg" }
                                    roughness: 1
                                }
                            }
                        }
                    }
                }
            }
        }

        // Gestos: tocar = visitar · arrastrar = girar · pellizcar/rueda = zoom
        PinchArea {
            anchors.fill: parent
            property real zoomInicial: 1
            onPinchStarted: zoomInicial = app.zoom
            onPinchUpdated: (pinch) => {
                app.zoom = Math.max(0.25, Math.min(4, zoomInicial / pinch.scale))
            }

            MouseArea {
                anchors.fill: parent
                property real ux: 0
                property real uy: 0
                property real total: 0
                onPressed: (m) => { ux = m.x; uy = m.y; total = 0 }
                onPositionChanged: (m) => {
                    let dx = m.x - ux
                    let dy = m.y - uy
                    ux = m.x; uy = m.y
                    total += Math.abs(dx) + Math.abs(dy)
                    if (total < 12) return
                    if (app.modo !== "manual") app.modo = "manual"
                    app.camYaw -= dx * 0.3
                    app.camPitch = Math.max(-85, Math.min(85, app.camPitch + dy * 0.3))
                }
                onClicked: (m) => {
                    if (total >= 12) return
                    let r = vista.pick(m.x, m.y)
                    if (r.objectHit && r.objectHit.idx !== undefined) {
                        app.recorrido = false
                        app.sel = r.objectHit.idx
                    }
                }
                onWheel: (w) => {
                    app.zoom = Math.max(0.25, Math.min(4, app.zoom * (w.angleDelta.y > 0 ? 0.9 : 1.1)))
                }
            }
        }
    }

    // Teclado (PC)
    Item {
        anchors.fill: parent
        focus: true
        Keys.onPressed: (ev) => {
            if (ev.key === Qt.Key_Right) app.siguiente(1)
            else if (ev.key === Qt.Key_Left) app.siguiente(-1)
            else if (ev.key === Qt.Key_Space) app.pausa = !app.pausa
            else if (ev.key === Qt.Key_A) app.astrologia = !app.astrologia
            else if (ev.key === Qt.Key_Plus) app.zoom = Math.max(0.25, app.zoom * 0.9)
            else if (ev.key === Qt.Key_Minus) app.zoom = Math.min(4, app.zoom * 1.1)
            else if (ev.key === Qt.Key_Escape) { if (app.sel >= 0) app.sel = -1; else Qt.quit() }
        }
    }

    // ===== Interfaz 2D =====
    // Respeta las barras del sistema (SafeArea, Qt 6.9+) y se reacomoda en vertical.
    property bool retrato: height > width
    property real fsB: retrato ? Math.max(fs, width * 0.04) : fs    // botones más grandes en vertical
    property bool fichaAbierta: true

    Item {
        id: ui
        anchors.fill: parent
        property real mTop: SafeArea.margins.top + app.fs * 0.6
        // En vertical deja lugar extra por si la barra de navegación no se informa
        property real mBot: Math.max(SafeArea.margins.bottom, app.retrato ? app.height * 0.05 : 0) + app.fs * 0.6
        property real mIzq: SafeArea.margins.left + app.fs
        property real mDer: SafeArea.margins.right + app.fs

        // --- Título ---
        Column {
            id: titulo
            x: ui.mIzq
            y: ui.mTop
            width: app.retrato ? ui.width - ui.mIzq - ui.mDer : ui.width * 0.38
            Text {
                text: app.sel < 0 ? "Sistema Solar"
                                  : (app.astrologia ? app.cuerpos[app.sel].glifo + " " : "") + app.cuerpos[app.sel].n
                color: "white"
                font.pixelSize: app.fs * 2
                font.bold: true
                style: Text.Outline
                styleColor: "#000"
            }
            Text {
                text: (app.astrologia ? "✨ Modo Astrología · " : "🔭 Modo Astronomía · ")
                      + (app.sel < 0 ? (app.astrologia ? "Tocá un astro para conocer su simbolismo" : "Tocá un planeta para visitarlo")
                                     : (app.sel + 1) + " de " + app.cuerpos.length)
                width: parent.width
                wrapMode: Text.WordWrap
                color: "#aab4cc"
                font.pixelSize: app.fs * 0.9
            }
            Text {
                width: parent.width
                wrapMode: Text.WordWrap
                text: (app.astrologia ? "Astrología: tradición simbólica, vista desde la Tierra · " : "")
                      + "Tamaños y distancias no están a escala · Texturas: Solar System Scope (CC BY 4.0)"
                color: "#556080"
                font.pixelSize: app.fs * 0.55
            }
        }

        // --- Controles generales ---
        Flow {
            id: controles
            x: app.retrato ? ui.mIzq : ui.width - ui.mDer - width
            y: app.retrato ? titulo.y + titulo.height + app.fs * 0.5 : ui.mTop
            width: app.retrato ? ui.width - ui.mIzq - ui.mDer : ui.width * 0.55
            layoutDirection: app.retrato ? Qt.LeftToRight : Qt.RightToLeft
            spacing: app.fs * 0.5
            Chip { fs: app.fsB; texto: "Salir"; onClick: Qt.quit() }
            // Cambio de modo de información (los planetas 3D no cambian)
            Row {
                spacing: app.fs * 0.2
                Chip { fs: app.fsB; texto: "🔭 Astronomía"; nombreAcc: "Modo Astronomía"; marcable: true; activo: !app.astrologia; onClick: app.astrologia = false }
                Chip { fs: app.fsB; texto: "✨ Astrología"; nombreAcc: "Modo Astrología"; marcable: true; activo: app.astrologia; colorActivo: "#6a3ea8"; onClick: app.astrologia = true }
            }
            Chip { fs: app.fsB; texto: "General"; activo: app.sel < 0; onClick: { app.sel = -1; app.recorrido = false } }
            Chip { fs: app.fsB; texto: "Recorrido"; activo: app.recorrido; onClick: { app.recorrido = !app.recorrido; if (app.recorrido && app.sel < 0) app.sel = 0 } }
            Chip { fs: app.fsB; texto: "x" + app.velocidad; nombreAcc: "Velocidad por " + app.velocidad; onClick: app.velocidad = app.velocidad >= 8 ? 0.5 : app.velocidad * 2 }
            Chip { fs: app.fsB; texto: app.pausa ? "▶" : "⏸"; nombreAcc: app.pausa ? "Reanudar" : "Pausa"; onClick: app.pausa = !app.pausa }
        }

        // --- Modos de vista (derecha) ---
        Column {
            anchors.right: parent.right
            anchors.rightMargin: ui.mDer
            y: app.retrato ? controles.y + controles.height + app.fs
                           : Math.max(controles.y + controles.height + app.fs, (ui.height - height) / 2)
            spacing: app.fs * 0.4
            Text {
                text: "VISTA"
                color: "#8fa0c8"
                font.pixelSize: app.fs * 0.7
                font.bold: true
                anchors.right: parent.right
            }
            Chip { fs: app.fsB; anchors.right: parent.right; texto: "🎥 Seguir"; activo: app.modo === "seguir"; onClick: app.ponerModo("seguir") }
            Chip { fs: app.fsB; anchors.right: parent.right; texto: "✋ Manual"; activo: app.modo === "manual"; onClick: app.ponerModo("manual") }
            Chip { fs: app.fsB; anchors.right: parent.right; texto: "⬇ Arriba"; activo: app.modo === "arriba"; onClick: app.ponerModo("arriba") }
            Chip { fs: app.fsB; anchors.right: parent.right; texto: "➡ Costado"; activo: app.modo === "costado"; onClick: app.ponerModo("costado") }
            Row {
                anchors.right: parent.right
                spacing: app.fs * 0.4
                Chip { fs: app.fsB; texto: "－"; nombreAcc: "Alejar"; onClick: app.zoom = Math.min(4, app.zoom * 1.25) }
                Chip { fs: app.fsB; texto: "＋"; nombreAcc: "Acercar"; onClick: app.zoom = Math.max(0.25, app.zoom * 0.8) }
            }
            Text {
                text: "Arrastrá para girar\nPellizcá para zoom"
                color: "#6f7ca0"
                font.pixelSize: app.fs * 0.6
                horizontalAlignment: Text.AlignRight
                anchors.right: parent.right
            }
        }

        // --- Barra / grilla de cuerpos ---
        // Mide los nombres (en negrita, a 100 px) para calcular qué tamaño entra a lo ancho
        Item {
            visible: false
            Repeater {
                id: medidor
                model: app.cuerpos.length
                delegate: Text { text: app.cuerpos[index].n; font.pixelSize: 100; font.bold: true }
            }
        }
        // En horizontal todos los botones van en una fila: botones compactos y,
        // si aun así no entran, se achican hasta ocupar justo el ancho disponible.
        property real anchoNombres100: {
            let suma = 0
            for (let i = 0; i < medidor.count; i++) {
                let it = medidor.itemAt(i)
                if (it) suma += it.implicitWidth
            }
            return suma
        }
        property real fsBarra: {
            if (app.retrato) return app.fsB
            let n = app.cuerpos.length
            // ancho total por unidad de fs: textos + (relleno + punto + separación) + espacios
            let k = anchoNombres100 * 0.0085 + n * (0.8 + 0.55 + 0.25) + (n - 1) * 0.15
            let disponible = ui.width - ui.mIzq - ui.mDer
            return k > 0 ? Math.max(8, Math.min(app.fsB, disponible / k * 0.97)) : app.fsB
        }

        Flickable {
            id: barra
            anchors.bottom: parent.bottom
            anchors.bottomMargin: ui.mBot
            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.min(ui.width - ui.mIzq - ui.mDer, grilla.width)
            height: grilla.height
            contentWidth: grilla.width
            clip: true
            Grid {
                id: grilla
                // En vertical: 4 columnas de botones grandes y parejos
                columns: app.retrato ? 4 : app.cuerpos.length
                spacing: app.retrato ? app.fs * 0.4 : ui.fsBarra * 0.15
                property real anchoCelda: app.retrato ? (ui.width - ui.mIzq - ui.mDer - spacing * (columns - 1)) / columns : 0
                Repeater {
                    model: app.cuerpos.length
                    delegate: Chip {
                        fs: ui.fsBarra
                        pad: app.retrato ? 1.4 : 0.8
                        escPunto: app.retrato ? 0.8 : 0.55
                        sepPunto: app.retrato ? 0.4 : 0.25
                        ancho: grilla.anchoCelda
                        texto: app.cuerpos[index].n
                        punto: app.cuerpos[index].col
                        conPunto: true
                        activo: app.sel === index
                        onClick: { app.recorrido = false; app.sel = index }
                    }
                }
            }
        }

        // --- Ficha del cuerpo elegido (Astronomía o Astrología) ---
        Rectangle {
            id: ficha
            visible: app.sel >= 0
            // Espacio disponible: si el texto no entra, la ficha se desplaza con el dedo
            property real yTope: app.retrato ? controles.y + controles.height + app.fs * 0.6
                                             : titulo.y + titulo.height + app.fs * 0.6
            property real altoMax: Math.max(app.fs * 6, barra.y - app.fs * 0.6 - yTope)
            property var c: app.sel >= 0 ? app.cuerpos[app.sel] : null
            property string clave: app.sel + "-" + app.astrologia
            onClaveChanged: flFicha.contentY = 0
            x: ui.mIzq
            y: app.retrato ? barra.y - height - app.fs * 0.6 : yTope
            width: app.retrato ? ui.width - ui.mIzq - ui.mDer : Math.min(ui.width * 0.38, app.fs * 20)
            height: Math.min(colFicha.height + app.fs * 1.6, altoMax)
            radius: app.fs * 0.6
            color: app.astrologia ? "#c01a1030" : "#c0101626"
            border.color: c ? c.col : "white"
            border.width: 2
            Flickable {
                id: flFicha
                anchors.fill: parent
                anchors.margins: app.fs * 0.8
                contentWidth: width
                contentHeight: colFicha.height
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                ScrollIndicator.vertical: ScrollIndicator { }
                MouseArea {
                    width: colFicha.width
                    height: colFicha.height
                    onClicked: app.fichaAbierta = !app.fichaAbierta
                }
                Column {
                    id: colFicha
                    width: flFicha.width
                    spacing: app.fs * 0.35
                    Text {
                        width: parent.width
                        text: (app.astrologia ? "✨ Astrología" : "🔭 Astronomía") + (app.fichaAbierta ? "  ▾" : "  ▸")
                        color: app.astrologia ? "#c9a8ff" : "#8fa0c8"
                        font.pixelSize: app.fs * 0.75
                        font.bold: true
                    }
                    Repeater {
                        model: ficha.c && app.fichaAbierta ? (app.astrologia ? ficha.c.astro : ficha.c.dato) : []
                        delegate: Row {
                            width: colFicha.width
                            Text {
                                width: parent.width * (app.astrologia ? 0.32 : 0.42)
                                text: modelData[0]
                                color: app.astrologia ? "#c9a8ff" : "#8fa0c8"
                                font.pixelSize: app.fs * 0.85
                                wrapMode: Text.WordWrap
                            }
                            Text {
                                width: parent.width * (app.astrologia ? 0.68 : 0.58)
                                text: modelData[1]
                                color: "white"
                                font.pixelSize: app.fs * 0.85
                                font.bold: true
                                wrapMode: Text.WordWrap
                            }
                        }
                    }
                    Rectangle { visible: app.fichaAbierta; width: parent.width; height: 1; color: "#33405f" }
                    Text {
                        visible: app.fichaAbierta
                        width: parent.width
                        wrapMode: Text.WordWrap
                        text: ficha.c ? (app.astrologia ? ficha.c.astroCurio : ficha.c.curio) : ""
                        color: "#ffe8a3"
                        font.pixelSize: app.fs * 0.85
                    }
                }
            }
        }
    }

    // Botón tipo "chip" (recibe todo por propiedades)
    component Chip: Rectangle {
        id: ch
        property string texto: ""
        property color punto: "white"
        property bool conPunto: false
        property bool activo: false
        property real fs: 14
        property real ancho: 0
        property string nombreAcc: ""          // nombre para TalkBack si el texto es un símbolo
        property color colorActivo: "#3355aa"
        property real pad: 1.4                 // relleno horizontal (en unidades de fs)
        property real escPunto: 0.8            // tamaño del punto de color
        property real sepPunto: 0.4            // separación punto-texto
        signal click()
        Accessible.role: Accessible.Button
        Accessible.name: nombreAcc !== "" ? nombreAcc : texto
        property bool marcable: false          // TalkBack anuncia "marcado" solo en los selectores
        Accessible.checkable: marcable
        Accessible.checked: activo
        Accessible.onPressAction: ch.click()
        width: ancho > 0 ? ancho : filaChip.width + fs * pad
        height: fs * 2.4
        radius: height / 2
        color: activo ? colorActivo : (maCh.pressed ? "#2a3350" : "#c0182036")
        border.color: activo ? "#7fa2ff" : "#33405f"
        border.width: 2
        Row {
            id: filaChip
            anchors.centerIn: parent
            spacing: ch.conPunto ? ch.fs * ch.sepPunto : 0
            Rectangle {
                visible: ch.conPunto
                width: ch.fs * ch.escPunto; height: width; radius: width / 2
                color: ch.punto
                anchors.verticalCenter: parent.verticalCenter
            }
            Text {
                text: ch.texto
                color: "white"
                font.pixelSize: ch.fs * 0.85
                font.bold: ch.activo
                anchors.verticalCenter: parent.verticalCenter
            }
        }
        MouseArea {
            id: maCh
            anchors.fill: parent
            onClicked: ch.click()
        }
    }
}
