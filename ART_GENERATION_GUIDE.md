# VIA ROMA Frame-by-Frame Art Generation Guide

Generate original artwork, not ripped game sprites. Use the same reference image, seed, costume, and proportions for every frame of a character; change only the pose.

## 1. Master art direction

> Original dark sword-and-sorcery warrior for a 1990s arcade beat-’em-up. Hand-painted fantasy comic-book artwork, heroic realistic anatomy, heavy readable silhouette, layered leather, fur, bronze and steel, sculpted muscles, flowing hair and cape, warm orange rim light from upper left, deep cool brown and purple shadows, bright metal edge highlights, subtle painted texture, clean dark contours. Full-body three-quarter side view, facing right, head and feet visible, neutral arcade game pose. Consistent face, costume, proportions and equipment. No background, no floor, no rocks, no shadow, no text, no logo, no watermark, no border.

Use broad visual traits only. Do not copy existing Conan, Cadillacs and Dinosaurs, or other game characters and sprites.

## 2. Technical requirements

- Format: individual transparent PNG frames, RGBA.
- Preferred canvas: 1536×1024; minimum 1024×1024.
- Character height: approximately 900 px, including hair and helmet.
- Feet baseline: y=960 on a 1536×1024 canvas.
- Horizontal center: x=768.
- Keep hair, weapons, capes, and hooves inside the canvas.
- Face right; Godot will flip the frames for left movement.
- Keep height, face, armor, color palette, and weapon design identical throughout each sequence.
- No rock bases, ground shadows, scenery, badges, or captions.
- If transparency is unavailable, use an even #00FF00 green screen.
- Keep platform badges outside the central artwork safe area so cropping excludes them.
- Export individual frames, not differently sized sprite sheets.
- Generate one neutral reference per character first. Use that reference and the same seed for all subsequent poses.

## 3. Folder and filename structure

```text
player/
  idle_00.png ... idle_03.png
  walk_00.png ... walk_07.png
  light_00.png ... light_04.png
gladiator/
auxilia/
bandit/
guard/
brute/
boss/
archer/
spearman/
germanic/
celtic/
dacian/
pict/
sarmatian/
numidian/
centurion/
```

Frame numbers start at `00`.

## 4. Exact animation manifest

### Playable characters: 71 frames each

Generate these for `player`, `gladiator`, and `auxilia`:

| Animation | Frames | Required poses |
| --- | ---: | --- |
| `idle` | 4 | Subtle breathing loop; weapon and cape settle |
| `walk` | 8 | Contact, passing pose, opposite contact, passing pose; seamless loop |
| `light` | 5 | Guard, windup, strike, follow-through, recovery |
| `heavy` | 7 | Guard, deep windup, held windup, strike, impact, follow-through, recovery |
| `kick` | 6 | Guard, knee chamber, extension, impact, retraction, guard |
| `jump` | 4 | Takeoff, rising, tucked apex, falling preparation |
| `dash` | 4 | Anticipation, launch, forward lean, recovery |
| `parry` | 4 | Guard, raise defense, deflect, recovery |
| `hurt` | 3 | Impact, recoil, recovery |
| `stunned` | 4 | Wobble left, lowered, wobble right, lowered; loop |
| `dead` | 6 | Hit, knees buckle, falling, ground impact, settle, motionless |
| `special` | 8 | Crouch, four spinning attack poses, extended finish, recovery |
| `execute` | 8 | Grab, raise, weapon windup, impact, hold, push, stand, recovery |

Total: 213 frames for the three playable characters.

### Enemy characters: 38 frames each

Generate these for the thirteen enemy folders:

| Animation | Frames | Required poses |
| --- | ---: | --- |
| `idle` | 4 | Subtle breathing loop |
| `walk` | 8 | Seamless movement cycle |
| `windup` | 5 | Guard, weapon back, maximum windup, hold, release preparation |
| `strike` | 4 | Lunge, impact, extension, begin recovery |
| `recover` | 4 | Extended, withdraw, guard, neutral |
| `hurt` | 3 | Impact, recoil, recovery |
| `stunned` | 4 | Wobble left, lowered, wobble right, lowered; loop |
| `dead` | 6 | Hit, knees buckle, falling, ground impact, settle, motionless |

Total: 494 enemy frames, or 707 frames across the complete game.

## 5. Universal suffix for every character prompt

> Full-body three-quarter side view facing right, entire body and weapon visible, feet visible, consistent heroic proportions, original 1990s fantasy arcade beat-’em-up artwork, hand-painted comic-book style, textured leather and metal, warm orange rim light from upper left, deep cool brown and purple shadows, strong readable silhouette, subtle canvas texture. Transparent background, no floor, no rocks, no cast shadow, no scenery, no text, no logo, no watermark, no border. Character centered with feet on the same baseline in every frame. Do not change the face, costume, colors, body proportions, or weapon design between frames.

For mounted characters, use the wide 1536×1024 canvas and include the entire horse, all four legs, rider, and weapon.

## 6. Character prompts

### `player` — FELIX, The Ninth’s Ghost

> Original male Roman legionary fugitive, late thirties, athletic and weathered, short dark hair, stubble, scar through one eyebrow, tired determined expression. Bronze Roman helmet with a dark red horsehair crest, segmented steel lorica armor with worn leather straps, crimson tunic, tattered dark-red cape, leather bracers and sandals. Carry a short steel gladius in the right hand and a large curved rectangular Roman shield in the left. Shield has a simple original gold eagle emblem, scratches and dented bronze edging. Steel gray, crimson, bronze and dark leather palette. Balanced fighter silhouette, neither bulky nor thin.

Animation emphasis: shield stays protective during idle and walk; gladius cuts horizontally for light attacks, overhead for heavy attacks, and spins outward for the special.

### `gladiator` — KAESO, The Gravedigger

> Original massive male gravedigger-gladiator, forties, heavy muscular build, shaved head, dark beard, thick neck, scarred arms, dark leather band around the forehead. Wear a worn charcoal leather harness, one asymmetric iron shoulder guard, heavy belts, fur around the waist, wrapped forearms and tall reinforced boots. Carry a long wooden gravedigger’s spade with a broad worn steel blade. No shield. Charcoal, dark brown, dirty bronze and muted gold palette. Extremely broad shoulders and heavy grounded stance.

Animation emphasis: slow weighty movement, deep knee bends, two-handed spade swings, forceful kicking poses, and a full-body spinning special.

### `auxilia` — VALERIA, The Wolf of Campania

> Use the uploaded red-haired warrior image as the exact visual reference. Original adult woman warrior with long windblown copper-red hair, tan skin, focused expression, scale-and-chainmail top, layered fur skirt, leather bracers and tall brown leather boots. Carry two curved steel swords, one in each hand. No shield. Preserve the uploaded image’s face, hairstyle, costume colors, equipment and heroic proportions exactly. Copper, bronze, warm brown and dark leather palette. Agile balanced stance.

Animation emphasis: alternating dual-sword slashes, light quick steps, low dashing posture, crossed-blade parry, and wide spinning dual-blade special.

### `bandit` — Cloaca Rat

> Original lean male sewer thief, young adult, narrow face, dark hood and half-mask, visible tired eyes, tattered charcoal cloak, patched brown leather armor, rope belt, wrapped forearms and soft boots. Carry a short curved knife. Hunched suspicious posture, dark brown, moss green and dirty gray palette. Small quick silhouette compared with the armored enemies.

Animation emphasis: quick slashing windups, crouched walking, recoiling hurt poses, and an uneven staggered loop.

### `guard` — Vigiles Turncoat

> Original male Roman Vigiles turncoat, adult, disciplined build, bronze helmet with a dark purple plume, cream-colored tunic, bronze scale armor, purple cloth panels, leather greaves and sandals. Carry a gladius and a sturdy oval shield with a worn bronze boss. Purple, cream, bronze and dark leather palette. Professional protective stance with the shield slightly forward.

Animation emphasis: shield-led movement, gladius thrusts, deliberate windups, and recovery behind the shield.

### `brute` — Tiber Ox

> Original enormous male dock brawler, thick neck, bald head, heavy beard, broad scarred shoulders, worn brown leather apron over a heavy shirt, wide belt, reinforced trousers and large boots. Carry a long iron boat hook with a curved pointed head. No shield. Brown, rust, dark gray and dirty skin-tone palette. Massive upper body and short powerful legs.

Animation emphasis: wide hook swings, shoulder-led charge, heavy footfalls, long recovery poses, and powerful ground-shaking attacks.

### `boss` — VULTURIX, The Carrion King

> Original towering male warlord, black-iron helmet with large curved horns, pale stern face, long dark beard, layered blackened scale armor, heavy fur mantle, bone ornaments and a tattered blood-red cape. Carry an enormous double-handed battle axe with a dark wooden haft and jagged steel head. No shield. Black iron, bone, blood red and charcoal palette. Broad terrifying silhouette, slightly larger than every other human character.

Animation emphasis: slow overhead axe windups, long holds before striking, lunging blows, heavy recovery, and a dramatic multi-stage death fall.

### `archer` — Roman Deserter Archer

> Original lean male archer, dark hood, short beard, worn purple-brown cloak, leather chest guard, bracers, quiver full of arrows, soft boots and trousers tucked into wraps. Carry a recurved wooden bow with dark metal tips. No shield. Purple, brown, dull gold and forest-green palette. Light alert stance.

Animation emphasis: bow drawn backward during windup, forward release during strike, quick walking and uneven recoil.

### `spearman` — Roman Auxiliary Spearman

> Original adult male auxiliary soldier, bronze helmet without a tall crest, dark-red tunic, worn bronze scale armor, leather belt and greaves. Carry a long wooden spear with a narrow steel head in the right hand and an oval shield in the left. Red, bronze, brown and steel palette. Long weapon must remain fully inside the frame.

Animation emphasis: spear pulls backward during windup, thrusts forward during strike, and remains level during walking.

### `germanic` — Fur-Cloaked Club Warrior

> Original massive male tribal warrior, long blond hair and braided beard, blue eyes, fur-covered shoulders and cloak, leather chest straps, simple trousers and tall boots. Dark geometric tattoos on the arms. Carry a heavy wooden club reinforced with iron studs. No shield. Blond, fur brown, dark red and charcoal palette. Wide powerful stance.

Animation emphasis: club raised high during windup, diagonal smashing strike, heavy walking and staggering recovery.

### `celtic` — Green-Cloaked Swordsman

> Original adult male Celtic warrior, long red hair and moustache, green woad patterns on the face and arms, dark-green cloak, brown leather tunic, bronze belt and worn trousers. Carry a straight iron sword and a round wooden shield with a bronze boss and simple spiral carving. Green, copper, brown and bronze palette. Agile but armored stance.

Animation emphasis: sword cuts around the shield, quick lateral steps, shield-led recovery, and looping stunned wobble.

### `dacian` — Falx Warrior

> Original male Dacian warrior, dark shoulder-length hair, short beard, purple trousers and tunic, dark leather vest, bronze arm guard and soft boots. Carry a curved falx blade with the cutting edge on the inside and an oval patterned shield. Purple, dark brown, bronze and steel palette. Slightly crouched fighting stance.

Animation emphasis: falx hooks backward during windup, curves through a wide diagonal strike, then pulls back during recovery.

### `pict` — Blue-Woad Spear Warrior

> Original lean male Pictish warrior, wild orange hair, short beard, extensive blue woad patterns across the face, shoulders and arms, simple dark trousers, leather vest and wrapped boots. Carry a long fire-hardened wooden spear with a small stone or bronze tip. No shield. Blue, orange, charcoal and natural leather palette. Fast predatory stance.

Animation emphasis: low running poses, long spear thrusts, rapid recovery, and exaggerated recoil.

### `sarmatian` — Mounted Lancer

> Original male Sarmatian lancer riding a large dark-brown horse, both facing right. Rider wears a bronze helmet with a plume, scale armor, red cape and leather boots. Carry an extremely long lance with a steel tip. Horse has a leather bridle, bronze chest ornaments and a dark-red saddle cloth. No rider shield. Entire horse, all four legs, rider and lance fully visible. Bronze, dark red, brown and black palette.

Animation emphasis: horse legs alternate during walking; rider and horse lean together during windup and strike; lance lowers into a charging thrust.

### `numidian` — Mounted Desert Skirmisher

> Original lean male Numidian skirmisher riding a light tan horse, both facing right. Rider wears a simple cloth head wrap, loose cream shirt, brown leather vest, sandals and a small red sash. Carry a lightweight throwing spear. No shield. Horse has a simple rope bridle and patterned saddle blanket. Entire horse, rider and spear visible. Sand, cream, turquoise, red and light-brown palette. Faster narrower silhouette than the Sarmatian.

Animation emphasis: quick collected horse walk, rider leaning forward, spear cocked backward and released into a forward thrust.

### `centurion` — Roman Officer

> Original male Roman centurion, forties, stern scarred face, short dark hair, bronze helmet with a transverse red crest, polished segmented steel armor, crimson tunic and short cape, leather greaves and sandals. Carry a gladius and a large rectangular shield with a bronze eagle emblem and worn edges. Steel, crimson, bronze and black palette. Upright authoritative stance and slightly larger build than ordinary guards.

Animation emphasis: disciplined shield advancement, precise gladius strikes, short aggressive windups, and controlled recovery.

## 7. Universal negative prompt

> Extra fingers, extra limbs, changing face, changing hair, changing armor, inconsistent weapon, different body proportions between frames, cropped feet, cropped hair, cropped weapon, front view, left-facing character, background scenery, rocks, floor, cast shadow, text, letters, logo, watermark, border, duplicate character, blurry low-detail clothing, flat stick-figure anatomy.

## 8. Current references

Valeria’s approved dual-sword reference is installed at `art/auxilia/idle.png`. The green screen, rock base, platform badges, and watermark have been removed. Use this cleaned image as the visual reference for every Valeria animation frame; do not redesign her face, hair, costume, or weapons.

An additional full-body reference is stored unchanged at `art/auxilia/reference.png`. The playable puppet uses the cleaned idle image and the segmented textures in `art/puppets/auxilia/`; the additional reference does not replace the working rig.

## 9. Required pilot before mass production

Before generating all 707 frames, upload a ZIP containing only:

```text
player/idle_00.png through player/idle_03.png
player/walk_00.png through player/walk_07.png
player/light_00.png through player/light_04.png
```

The pilot will be checked for transparency, scale, alignment, visual consistency, and actual animation in Godot. Once those 17 frames are correct, use the identical setup for the remaining sequences.
