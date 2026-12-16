# Zasluge

## Muzika za Cvetnu Evu i Zeka Evu

Melodije i aranžmani u `audio/storybook/` napravljeni su za ovu igru.
Partiture i obrada su u [tools/story_music.py](tools/story_music.py).
Za klavir, harfu, gudače i flautu korišćeni su snimci iz biblioteke
[VS Chamber Orchestra Community Edition](https://github.com/sgossner/VSCO-2-CE/tree/440300901dfe9275fd84e0b7763af1f8443ae62e)
pod [CC0](https://github.com/sgossner/VSCO-2-CE/blob/440300901dfe9275fd84e0b7763af1f8443ae62e/LICENSE).
Snimili su ih Sam Gossner i Simon Dalzell, a isečke je pripremio Elan Hickler / Soundemote.
Isti instrumenti se čuju pri osvajanju zvezdice i srca, aktiviranju cveta i pobedi.

## Muzika za klasičan izgled

Muzičke teme po ostrvima su preuzete sa [OpenGameArt.org](https://opengameart.org)
i sve su pod licencom **CC0** (javno dobro). CC0 ne zahteva pripisivanje
autorstva — ovaj spisak postoji zato što je pošteno navesti autore.

| Ostrvo | Tema | Autor | Izvor |
|---|---|---|---|
| Zelena livada | Good Morning | Cakeflaps / You're Perfect Studio | [link](https://opengameart.org/content/good-morning) |
| Sunčana plaža | Feel Good Island Loop | Brandon Morris | [link](https://opengameart.org/content/feel-good-island-loop) |
| Divlja džungla | Jungle music | enprogames | [link](https://opengameart.org/content/jungle-music) |
| Vruća pustinja | Desert theme | yd | [link](https://opengameart.org/content/desert-theme) |
| Snežna dolina | Icy Heights | Écrivain | [link](https://opengameart.org/content/icy-heights) |
| Vulkan | Fire Level | Spring Spring | [link](https://opengameart.org/content/fire-level) |

Fajlovi su obrađeni pre ubacivanja: glasnoća je izjednačena na oko −18 dB
(originali su varirali od −15 do −33 dB, pa bi neka ostrva bila skoro
nečujna), sve je pretvoreno u stereo 44.1 kHz i kodirano u OGG Vorbis
(oko 2.7 MB ukupno umesto 75 MB kao WAV).

## Klasični zvučni efekti i pobednička tema

Sve su **sintetizovane** skriptom `tools/gen_audio.py` — čist Python,
bez eksternih biblioteka i bez preuzetih uzoraka. Nema licencnih obaveza.

## Grafika

Nema ni jedne slike u projektu. Sve — Eva, Budžumbora, životinje,
platforme, ostrva, mapa sveta — nacrtano je kao `Polygon2D` u kodu.

## Govor u igri

Evin tata je snimio čestitke za svih 43 spasavanja, imena prijatelja,
ohrabrenja i poruke za mapu, hranjenje, jaje i završnu proslavu.
Neobrađeni snimci i odbačeni pokušaji nisu deo igre.

## Priče prijatelja

Priče su originalni tekstovi za Evu. Glas je sintetizovan lokalno
modelom OmniVoice BF16 preko MLX Audio, uz uzorak tatinog čitanja priče o Čarliju.

## Zvuci prijatelja

Kratki stilizovani zvuci životinja i čarobnih prijatelja generisani su lokalno pomoću [skripte za zvukove](tools/pet_sounds.py). Svi prijatelji koriste kombinacije 16 zvukova sa različitim visinama tona.
