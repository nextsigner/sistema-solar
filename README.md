# Sistema Solar 3D

Sistema solar animado en QtQuick3D para correr en [Runik](https://github.com/nextsigner/runik). Pensado para verse en pantalla grande.

## Dos modos: Astronomía y Astrología
Arriba están los botones **🔭 Astronomía** y **✨ Astrología** (en la PC, la tecla **A** cambia de modo). La escena 3D es la misma en los dos; lo que cambia es la ficha de cada cuerpo:
- **Astronomía**: tipo de cuerpo, diámetro, distancia al Sol, rotación, duración del año, lunas y un dato curioso.
- **Astrología**: mitología griega y romana, cómo lo llamaban otras culturas (Egipto, incas, vikingos, árabes, India, Babilonia, China, mayas), naturaleza de su energía, qué simboliza, signo que rige, dignidades (exaltación, exilio y caída), tiempo de retorno visto desde la Tierra (geocéntrico) y retrogradaciones. La Tierra explica por qué la astrología es geocéntrica. La Luna y Plutón también tienen su ficha en los dos modos.

Si el texto no entra en la pantalla, la ficha se desplaza con el dedo. Los botones tienen nombres para TalkBack.

## Cómo se usa
- Tocá un cuerpo en la escena 3D, o su botón en la barra de abajo, y la cámara viaja hasta él. La Luna es el segundo botón, después del Sol.
- En horizontal, los botones de abajo se achican solos para que entren todos en una fila.
- **Modos de vista** (a la derecha):
  - **Seguir**: la cámara acompaña al cuerpo desde el lado iluminado. En la vista general gira lentamente.
  - **Manual**: arrastrá con el dedo para girar alrededor del cuerpo y pellizcá para acercar o alejar. Si arrastrás en cualquier modo, pasa solo a Manual.
  - **Desde arriba** y **De costado**: vistas fijas desde arriba o desde el plano de las órbitas.
  - Botones **＋ / －** para el zoom.
- Cada cuerpo tiene una ficha con sus datos (astronómicos o astrológicos, según el modo) y un dato curioso. Incluye a **Plutón** (planeta enano), con su órbita inclinada 17°.
- **Recorrido**: visita todos los cuerpos solos, uno cada 12 segundos.
- **Pausa** y **Velocidad** (x0,5 a x8) controlan la animación.
- En la PC: flechas para cambiar de cuerpo, A para cambiar de modo, rueda del mouse o +/- para el zoom, espacio para pausar y Esc para volver.

Tamaños y distancias no están a escala real. Las velocidades orbitales sí respetan la proporción entre planetas.

## Créditos
Texturas: [Solar System Scope](https://www.solarsystemscope.com/textures) (CC BY 4.0). La textura de Plutón es propia y estilizada. Más detalles en `texturas/LICENCIA.txt`.

## Cómo correrla
En Runik ingresá `https://github.com/nextsigner/sistema-solar` y tocá **Actualizar**.
# sistema-solar
# sistema-solar
