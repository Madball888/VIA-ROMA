# VIA ROMA — Full AI Art Prompt Set (hand-painted sword & sorcery)

Generate these images with your image tool, then either **upload them in our chat** or **commit them to this repo** under `art/`. I will key out the background, wire the sprites into the engine, and push the result to the pull request.

## Rules for every image

1. **Append the global style block below to every prompt** (keeps the whole set consistent).
2. Use the **same seed / reference image** for all frames of one character so the face and outfit stay identical.
3. Square image, **768×768 or 1024×1024**. Full body head to toe, centered, small empty margin above the head and below the feet.
4. **Solid pure green (`#00FF00`) or pure black (`#000000`) background** — flat, no gradient, no shadow on the floor. I remove it in code.
5. No text, no logo, no frame, no weapons other than the one listed.

### Global style block (append to every prompt)

```
hand-painted dark fantasy concept art, gritty visible brushwork, dramatic warm rim
light from the upper left, cool deep shadows, 1990s sword-and-sorcery paperback
illustration style, full body side view facing right, feet visible, centered,
flat solid pure green background, no text, no logo, no border
```

## File naming

```
art/<character>/<animation>_<frame>.png
```

Characters: `player` (FELIX), `gladiator` (KAESO), `auxilia` (VALERIA), `bandit`, `guard`, `brute`, `boss` (Vulturix).
Example: `art/player/walk_2.png`, `art/boss/windup_1.png`.
Single-frame animations use no number: `art/player/idle.png`, `art/bandit/stunned.png`.

---

## 1. Character appearance prompts (the base of every frame)

Prepend the matching paragraph to the pose prompt and the global style block.

**player — FELIX, the Ninth's Ghost**
```
A rugged Roman legionary fugitive, early 30s, short dark hair, stubble, a scar over
one eyebrow, wearing mismatched dented segments of Roman armor over a torn dark red
tunic, one shoulder bare, a faded red cloak hanging from one shoulder, leather
straps, wrapped forearms, heavy worn boots, holding a short iron gladius in his
right hand
```

**gladiator — KAESO, the Gravedigger**
```
A huge bald bearded man in his 50s, broad shoulders, wearing a stained leather
gravedigger apron over a bare muscular torso, rope belt, rough trousers, holding a
long iron spade with both hands, calm dead-eyed expression
```

**auxilia — VALERIA, the Wolf of Campania**
```
A athletic young woman, long braided dark hair, wearing a grey wolf-pelt cloak over
a dark green leather tunic, leather bracers and boots, holding a curved knife in
each hand, focused expression
```

**bandit — CLOACA RAT**
```
A wiry hooded footpad, face half hidden in a dirty brown hood, ragged layered rags,
rope belt, wrapped shins, holding a small knife low in one hand, hunched sneaking
posture
```

**guard — VIGILES TURNCOAT**
```
A Roman vigiles soldier, bronze scale armor over a white tunic, red-crested plumed
helmet, large oval shield on the left arm, gladius in the right hand, dark cape,
stern expression
```

**brute — TIBER OX**
```
A massive bare-chested brawler, shaved head, broken nose, fur vest over one
shoulder, heavy leather belt, huge forearms, holding a long boat hook in one hand
```

**boss — VULTURIX, the Carrion King**
```
A giant warlord, almost twice normal human height, black horned helmet, matted
black fur over bare chest, tarnished gold torc, tattered dark red cape, holding a
huge double-handed axe, old battle scars, crown of small bird skulls on the belt
```

**archer — Roman auxiliary skirmisher**
```
A Roman auxiliary archer, short beard, rounded bronze helmet, quiver full of arrows
on his back, tattered light tunic over scale armor, purple cloak, leather bracers
and laced boots, holding a recurved bow in one hand and an arrow in the other
```

**spearman — Roman foot soldier**
```
A Roman spearman, bronze helmet with cheek guards, chainmail shirt over a dark red
tunic, round oval shield with a central boss on the left arm, long wooden spear
held upright in the right hand, laced military boots
```

**germanic — Germanic warrior**
```
A tall blond Germanic warrior, bare muscular chest with war paint, long blond hair
and beard, fur pelt over one shoulder, leather belt with iron buckle, holding a
heavy bearded battle axe, fierce expression
```

**celtic — Gallic / Celtic warrior**
```
A Gallic Celtic warrior, long reddish hair and mustache, green and brown checked
trousers, bare torso with spiral tattoos, oval wooden shield with bronze boss,
iron long sword, bronze torc around the neck
```

**dacian — Dacian warrior**
```
A Dacian warrior, dark hair and beard, wearing a wolf-head cap, purple tunic with
scale armor, large curved falx sword in one hand, round shield with geometric
bronze decorations on the other arm
```

**pict — Briton / Pictish warrior**
```
A Pictish warrior from the northern tribes, wild ginger hair, blue woad war paint
covering face and torso, simple dark trousers, bare feet or rough boots, holding a
long spear and a small round shield, painted spiral patterns on the shield
```

**sarmatian — Sarmatian cavalry warrior**
```
A Sarmatian heavy cavalryman riding a large dark horse, scale armor, pointed
leather cap, long lance held upright, flowing red cloak, horse wearing a simple
leather chamfron, full body including horse visible
```

**numidian — Numidian light cavalryman**
```
A Numidian light horseman riding a small agile tan horse, dark skin, short curly
hair, light linen tunic, no armor, holding two javelins, small round leather
shield on the back, full body including horse visible
```

**centurion — Roman officer**
```
A Roman centurion officer, tall red-crested bronze helmet, ornate segmented armor
with leather pteruges, long flowing red cape, rectangular scutum shield with a
golden eagle emblem, gladius in the right hand, polished greaves and sandals
```

---

## 2. Player animations (player, gladiator, auxilia)

For KAESO replace "gladius" with "spade", for VALERIA with "knives".

| File | Pose prompt (append character + style block) |
|---|---|
| `idle.png` | Standing upright, relaxed combat stance, weapon held low, weight on back foot, calm breathing pose |
| `walk_1.png` | Mid-stride, left leg forward planted, right leg lifting behind, arms swinging naturally, weapon hand steady |
| `walk_2.png` | Passing pose, body upright, one knee raised, opposite arm forward |
| `walk_3.png` | Mid-stride mirrored, right leg forward planted, left leg behind |
| `walk_4.png` | Passing pose mirrored, other knee raised |
| `light_1.png` | Light attack windup: weapon arm drawn back beside the head, torso coiled slightly, front foot planted |
| `light_2.png` | Light attack strike: arm fully extended forward, weapon thrust at chest height, torso leaning into the blow, motion streaks optional |
| `light_3.png` | Light attack follow-through: arm sweeping across to the left, torso rotated, weight shifting forward |
| `heavy_1.png` | Heavy attack windup: weapon raised high overhead with both hands if possible, back arched, knees bent, full body coiled |
| `heavy_2.png` | Heavy attack strike: weapon smashed down forward at waist height, deep lunge, back leg extended, head down, maximum effort |
| `heavy_3.png` | Heavy attack recovery: weapon low in front, body still lunging, shoulders dropping |
| `kick_1.png` | Kick windup: rear knee lifted high, arms out for balance, torso leaning back slightly |
| `kick_2.png` | Kick strike: leg fully extended forward at waist height, heel leading, torso leaning back, arms wide |
| `kick_3.png` | Kick recovery: foot returning to the ground, body regaining balance |
| `jump.png` | Airborne, both knees tucked up, weapon arm raised, cloak floating upward, toes pointed down |
| `hurt.png` | Struck in the torso: head snapped back, chest caved, arms flung outward, one foot sliding back, pained expression |
| `parry.png` | Parry: weapon held vertically in front of the face and chest, elbows tight, body turned slightly sideways, focused |
| `dash.png` | Dashing forward: body low and horizontal, legs split in a long stride, cloak streaming straight back, dust at the feet optional |
| `execute_1.png` | Execution windup: grabbing a defeated enemy by the hair or collar with the left hand, weapon raised high in the right hand, standing over them |
| `execute_2.png` | Execution strike: weapon driven downward in front, both arms extended, full body weight behind the blow |
| `execute_3.png` | Execution follow-through: weapon low, standing tall again, chest out, brutal calm expression |
| `special_1.png` | Special attack spin windup: crouched low, weapon held out to the side, body coiled like a spring |
| `special_2.png` | Special attack spin: body horizontal mid-spin, weapon extended outward, cloak flared in a full circle, motion arcs optional |
| `stunned.png` | Staggered: knees buckled, head lolling to one side, arms hanging loose, dazed expression, stars optional (no text) |
| `dead.png` | Dead: lying on the back on the ground, seen from the side, arms spread, legs bent, weapon dropped beside the hand |

## 3. Enemy animations (bandit, guard, brute, archer, spearman, germanic, celtic, dacian, pict, sarmatian, numidian, centurion, boss)

| File | Pose prompt |
|---|---|
| `idle.png` | Menacing relaxed stance, weapon ready, weight forward, watching the player |
| `walk_1.png` … `walk_4.png` | Same four walk poses as the players, but heavier and more hunched, weapon carried ready |
| `windup_1.png` | Attack telegraph early: weapon pulled back, shoulders tense, weight on the back foot, eyes fixed on the target |
| `windup_2.png` | Attack telegraph late: weapon raised high or drawn far back, body fully coiled, about to strike |
| `strike.png` | Attack released: weapon extended forward at chest height, deep lunge, mouth open in a snarl |
| `recover.png` | Recovery: weapon low, shoulders dropped, body open and briefly defenseless |
| `stunned.png` | Staggered: head snapped to the side, arms loose, knees buckled, dazed |
| `dead.png` | Dead: lying on the back on the ground, side view, arms spread, weapon dropped nearby |

The boss uses the same list; keep him noticeably larger in frame than the other characters.

---

## 4. Recommended order of work

1. **Minimum playable set (7 images):** one `idle.png` per character. The engine already accepts a single static painted image per fighter today.
2. **Core animation set:** add `walk_1..4`, `light_1..3`, `heavy_1..3`, `hurt.png`, `dead.png` for the three players and four enemies.
3. **Full set:** everything in the tables above, including kick, parry, dash, execute, special, jump, windup/strike/recover and stunned.

Send the images in batches (one character at a time works best) and I will integrate each batch into the game and push it to the pull request.

## 5. Engine support (already implemented)

- **Drop-in folder:** the game automatically tries `art/<character>/<animation>[_<frame>].png` next to the HTML file. Missing frames fall back to the procedural fighter, so partial sets work.
- **Single-file embedding:** run `python3 tools/embed_art.py` (requires `pip install pillow`) to key out green/black backgrounds, trim and re-anchor each image feet-bottom-center, and bake every frame into `VIA-ROMA.html` as data URIs — the game stays one standalone file.
- **Runtime background keying** also happens in the browser for folder-loaded images (green/black made transparent); if the browser blocks pixel access for local files, use the embed script instead.
- **Animation mapping:** idle, walk (4 frames), light/heavy/kick/execute (3), special (2), jump, hurt, parry, dash, stunned, dead for players; idle, walk, windup (2), strike, recover, stunned, dead for enemies. Frames switch with attack progress and walk phase.
- Static single images per character (the old `SPRITES` entries) still work and apply to every state.
- Cavalry characters (`sarmatian`, `numidian`) include the horse in the image; they currently use the standard melee AI. True mounted charges are not implemented yet.
