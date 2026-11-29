-- Proyecto final Bases de Datos I - Pokédex Regional
-- Michael Sebastian Zabala - 1000337313
-- Script 04: significado de los nombres (RQ-3)
--
-- Estos significados no vienen de PokeAPI, se redactaron para el proyecto.
-- Se escogieron los iniciales de cada generación y algunos Pokémon conocidos.
-- En vez de hacer INSERT directo se usa el procedimiento
-- sp_registrar_significado, así se prueba que la relación 1 a 1 funciona:
-- si el script se corre dos veces, la segunda vez actualiza y no duplica.
-- Parámetros: (número nacional, código de idioma, significado, origen)
USE pokedex_nacional;
SET NAMES utf8mb4;

-- Kanto
CALL sp_registrar_significado(1,'es-419','Bulbo + dinosaurio: reptil con un bulbo en la espalda.','Inglés: bulb + dinosaur');
CALL sp_registrar_significado(1,'ja','Semilla misteriosa.','Japonés: fushigi (misterioso) + tane (semilla)');
CALL sp_registrar_significado(2,'es-419','Hiedra + dinosaurio: el bulbo empieza a brotar.','Inglés: ivy + dinosaur');
CALL sp_registrar_significado(2,'ja','Hierba misteriosa.','Japonés: fushigi (misterioso) + sō (hierba)');
CALL sp_registrar_significado(3,'es-419','Venus + dinosaurio: alude a la planta atrapamoscas de Venus y a la diosa.','Inglés: Venus (flytrap) + dinosaur');
CALL sp_registrar_significado(3,'ja','Flor misteriosa.','Japonés: fushigi (misterioso) + hana/bana (flor)');
CALL sp_registrar_significado(4,'es-419','Salamandra que carboniza.','Inglés: char (carbonizar) + salamander');
CALL sp_registrar_significado(4,'ja','Lagartija de fuego.','Japonés: hi (fuego) + tokage (lagartija)');
CALL sp_registrar_significado(5,'es-419','Camaleón que carboniza.','Inglés: char (carbonizar) + chameleon');
CALL sp_registrar_significado(5,'ja','Lagarto.','Inglés adaptado al japonés: lizard');
CALL sp_registrar_significado(6,'es-419','Lagarto/mago que carboniza.','Inglés: char + lizard / wizard');
CALL sp_registrar_significado(6,'ja','Lagarto con terminación de dinosaurio.','Inglés lizard + sufijo -don (del griego odon, diente)');
CALL sp_registrar_significado(7,'es-419','Tortuga que lanza chorros de agua.','Inglés: squirt (chorro) + turtle');
CALL sp_registrar_significado(7,'ja','Cría de tortuga de estanque ("tortuga moneda").','Japonés: zenigame, nombre popular de las crías de tortuga');
CALL sp_registrar_significado(8,'es-419','Tortuga guerrera.','Inglés: war (guerra) + tortle (de tortoise/turtle)');
CALL sp_registrar_significado(8,'ja','Tortuga con cola.','Japonés kame (tortuga) + inglés tail (cola)');
CALL sp_registrar_significado(9,'es-419','Tortuga que dispara ráfagas.','Inglés: blast (ráfaga) + tortoise');
CALL sp_registrar_significado(9,'ja','Tortuga al máximo.','Japonés kame (tortuga) + inglés max');
CALL sp_registrar_significado(25,'es-419','Chispa eléctrica + chillido de ratón.','Onomatopeyas japonesas: pika (destello) + chū (chillido)');
CALL sp_registrar_significado(25,'ja','Chispa eléctrica + chillido de ratón.','Japonés: pika pika (centelleo) + chū (chillido de ratón)');
CALL sp_registrar_significado(26,'es-419','Trueno + chillido de ratón.','Japonés: rai (trueno) + chū (chillido)');
CALL sp_registrar_significado(26,'ja','Trueno + chillido de ratón.','Japonés: rai (trueno, 雷) + chū');
CALL sp_registrar_significado(94,'es-419','Doble fantasmal, la sombra que imita a una persona.','Alemán: doppelgänger (doble)');
CALL sp_registrar_significado(94,'ja','Doble fantasmal.','Alemán doppelgänger adaptado al japonés');
CALL sp_registrar_significado(133,'es-419','Las letras E-V, iniciales de evolución.','Inglés: E + V (evolution)');
CALL sp_registrar_significado(133,'ja','Las letras E-V, iniciales de evolución.','Inglés E + V escrito en katakana');
CALL sp_registrar_significado(143,'es-419','El que ronca relajado.','Inglés: snore (roncar) + lax (relajado)');
CALL sp_registrar_significado(143,'ja','Alude al moho: puede comer incluso comida mohosa.','Japonés: kabi (moho) + terminación -gon');
CALL sp_registrar_significado(150,'es-419','El segundo Mew, su clon.','Inglés: Mew + two (dos)');
CALL sp_registrar_significado(150,'ja','El segundo Mew, su clon.','Inglés Mew + two escrito en katakana');
CALL sp_registrar_significado(151,'es-419','Maullido suave; se asocia también a "mutante".','Inglés: mew (maullido) / mutant');
CALL sp_registrar_significado(151,'ja','Maullido suave.','Onomatopeya myū');

-- Johto
CALL sp_registrar_significado(152,'es-419','Achicoria pequeña.','Inglés chicory + diminutivo español -ita');
CALL sp_registrar_significado(152,'ja','Achicoria pequeña.','Mismo origen que el nombre latino, en katakana');
CALL sp_registrar_significado(155,'es-419','Púa de ceniza ardiente.','Inglés: cinder (brasa) + quill (púa)');
CALL sp_registrar_significado(155,'ja','Puercoespín de fuego.','Japonés: hi no (de fuego) + yamaarashi (puercoespín)');
CALL sp_registrar_significado(158,'es-419','Cocodrilo pequeño.','Inglés: tot (pequeñín) + crocodile');
CALL sp_registrar_significado(158,'ja','Cría de cocodrilo.','Japonés: wani (cocodrilo) + no ko (cría)');

-- Hoenn
CALL sp_registrar_significado(252,'es-419','Geco de los árboles.','Inglés: tree + gecko');
CALL sp_registrar_significado(252,'ja','Geco de los árboles.','Japonés: ki (árbol) + yamori (geco)');
CALL sp_registrar_significado(255,'es-419','Pollito antorcha.','Inglés: torch (antorcha) + chick (pollito)');
CALL sp_registrar_significado(255,'ja','Gallo de pelea "calientito".','Japonés: acchi (caliente, habla infantil) + shamo (gallo de pelea)');
CALL sp_registrar_significado(258,'es-419','Cría que salta en el barro.','Inglés: mud (barro) + kip / mudskipper');
CALL sp_registrar_significado(258,'ja','Pez del fango de agua.','Japonés: mizu (agua) + mutsugorō (pez del fango)');

-- Sinnoh
CALL sp_registrar_significado(387,'es-419','Tortuga con una ramita.','Inglés: turtle + twig (ramita)');
CALL sp_registrar_significado(387,'ja','Tortuga brote.','Japonés nae (plántula) + inglés turtle');
CALL sp_registrar_significado(390,'es-419','Chimpancé que carboniza.','Inglés: chimp + char');
CALL sp_registrar_significado(390,'ja','Monito de fuego.','Japonés: hi (fuego) + kozaru (monito)');
CALL sp_registrar_significado(393,'es-419','Pío + chapoteo de un pingüino pequeño.','Inglés: pip (pío) + plop/lup (chapoteo)');
CALL sp_registrar_significado(393,'ja','Regordete.','Japonés: pocchari (rechoncho) + terminación cariñosa');
CALL sp_registrar_significado(448,'es-419','Asociado a la luz y al aura que percibe.','Probablemente del latín lux (luz)');
CALL sp_registrar_significado(448,'ja','Asociado a la luz y al aura.','Mismo nombre en katakana');

-- Teselia
CALL sp_registrar_significado(495,'es-419','Serpiente de hiedra.','Inglés: snake + ivy');
CALL sp_registrar_significado(495,'ja','Serpiente de hiedra.','Japonés: tsuta (hiedra) + ja (serpiente)');
CALL sp_registrar_significado(498,'es-419','Cerdito tibio.','Inglés: tepid (tibio) + pig');
CALL sp_registrar_significado(498,'ja','Cerdito calientito.','Japonés: poka poka (cálido) + buta (cerdo)');
CALL sp_registrar_significado(501,'es-419','Nutria (otter) con sonido de agua.','Inglés: otter + wash/water');
CALL sp_registrar_significado(501,'ja','Pequeño redondo de agua.','Japonés: mizu (agua) + maru (redondo, sufijo de nombres)');

-- Kalos
CALL sp_registrar_significado(650,'es-419','Castaña con espinas.','Inglés: chestnut + spine/spin');
CALL sp_registrar_significado(650,'ja','Castaña con agujas.','Japonés hari (aguja) + francés marron (castaña)');
CALL sp_registrar_significado(653,'es-419','Pequeño zorro fénec.','Inglés: fennec + kin (diminutivo)');
CALL sp_registrar_significado(653,'ja','Zorrito.','Inglés fox adaptado con sonido infantil');
CALL sp_registrar_significado(656,'es-419','Rana que croa.','Inglés: frog + croak');
CALL sp_registrar_significado(656,'ja','Rana que croa.','Japonés: kero (croar) + terminación de nombre propio');

-- Alola
CALL sp_registrar_significado(722,'es-419','Cría de búho.','Inglés: owlet (búho joven)');
CALL sp_registrar_significado(722,'ja','Búho de árbol.','Japonés: moku (árbol) + fukurō (búho)');
CALL sp_registrar_significado(725,'es-419','Gatito encendido.','Inglés: lit (encendido) + kitten');
CALL sp_registrar_significado(725,'ja','Gato de fuego.','Japonés: nyā (maullido) + hi/bi (fuego)');
CALL sp_registrar_significado(728,'es-419','León marino que hace estallar burbujas.','Inglés: pop (estallar) + sufijo de pinnípedo');
CALL sp_registrar_significado(728,'ja','León marino con pelota.','Japonés: ashika (león marino) + mari (pelota)');

-- Galar
CALL sp_registrar_significado(810,'es-419','Mono con ritmo.','Inglés: groove (ritmo) + monkey');
CALL sp_registrar_significado(810,'ja','Mono con ritmo.','Japonés: saru (mono) + nori (ritmo)');
CALL sp_registrar_significado(813,'es-419','Conejo que abrasa.','Inglés: scorch (abrasar) + bunny');
CALL sp_registrar_significado(813,'ja','Conejo chispa.','Japonés hibana (chispa) + inglés bunny');
CALL sp_registrar_significado(816,'es-419','Burbuja que solloza.','Inglés: sob (sollozar) + bubble');
CALL sp_registrar_significado(816,'ja','Llorón.','Japonés: meso meso (llorar en silencio)');

-- Paldea
CALL sp_registrar_significado(906,'es-419','Gatito de ramitas.','Inglés sprig (ramita) + español gatito');
CALL sp_registrar_significado(906,'ja','Gato hoja.','Japonés: nyā (maullido) + ha (hoja)');
CALL sp_registrar_significado(909,'es-419','Cocodrilo de fuego.','Español: fuego + coco (cocodrilo)');
CALL sp_registrar_significado(909,'ja','Caimán de fuego.','Japonés con raíz en inglés gator (caimán)');
CALL sp_registrar_significado(912,'es-419','Pato que grazna.','Inglés: quack (graznido) + sufijo de nombre');
CALL sp_registrar_significado(912,'ja','Pato que grazna.','Onomatopeya japonesa del graznido + sufijo');
