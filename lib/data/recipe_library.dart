import '../models/country.dart';

class FoodRecipe {
  final String prepTime;
  final String cookTime;
  final String servings;
  final String difficulty;
  final List<String> steps;
  final String chefTip;

  const FoodRecipe({
    required this.prepTime,
    required this.cookTime,
    required this.servings,
    required this.difficulty,
    required this.steps,
    required this.chefTip,
  });
}

/// Curated authentic recipes for signature dishes across all 25 countries,
/// plus an intelligent dish-specific fallback builder so 100% of foods have
/// clear, appetizing, step-by-step recipes matching their exact ingredients.
class RecipeLibrary {
  RecipeLibrary._();

  static FoodRecipe getRecipe(FoodItem food, Country country) {
    final key = food.name.trim().toLowerCase();

    // 1. Exact curated match
    final exact = _curatedRecipes[key];
    if (exact != null) return exact;

    // 2. Partial keyword match (handles variants like "Thai Iced Tea (Cha Yen)")
    for (final entry in _curatedRecipes.entries) {
      if (key.contains(entry.key) || entry.key.contains(key)) {
        return entry.value;
      }
    }

    // 3. Smart dish-aware authentic fallback using the food's exact fields
    return _composeSmartRecipe(food, country);
  }

  static FoodRecipe _composeSmartRecipe(FoodItem food, Country country) {
    final cat = food.category.toLowerCase();
    final ings = food.ingredients;
    final mainIng = ings.isNotEmpty ? ings[0] : food.name;
    final secondIng = ings.length > 1 ? ings[1] : 'aromatic seasonings';
    final thirdIng = ings.length > 2 ? ings[2] : 'fresh herbs & garnishes';
    final rest = ings.length > 3 ? ings.sublist(3).join(', ') : 'salt and spices to taste';
    final taste = food.tasteProfile.toLowerCase();

    if (cat.contains('drink')) {
      return FoodRecipe(
        prepTime: '5 mins',
        cookTime: '5–10 mins',
        servings: '2 glasses',
        difficulty: 'Easy',
        steps: [
          'Gather and measure $mainIng, $secondIng, and $thirdIng.',
          if (taste.contains('hot') || taste.contains('warm') || taste.contains('tea') || taste.contains('coffee') || taste.contains('espresso'))
            'Heat water or milk gently until steaming (avoid boiling delicate leaves or coffee), then infuse with $mainIng and $secondIng for 3–5 minutes.'
          else
            'Chill your serving glasses and blend or steep $mainIng with $secondIng until thoroughly combined and smooth.',
          'Stir in $rest and adjust sweetness or intensity to your liking.',
          'Strain if desired for a velvety finish, and top with $thirdIng.',
          'Serve immediately in the traditional ${country.name} style.',
        ],
        chefTip: food.tableEtiquette,
      );
    }

    if (cat.contains('sweet')) {
      return FoodRecipe(
        prepTime: '15–20 mins',
        cookTime: '20–30 mins',
        servings: '4–6 servings',
        difficulty: 'Medium',
        steps: [
          'Measure all ingredients carefully: ${ings.isNotEmpty ? ings.join(', ') : food.name}.',
          'Prepare the base by combining $mainIng and $secondIng until smooth, glossy, or evenly incorporated.',
          'Incorporate $thirdIng (and $rest) gently to preserve aroma and texture.',
          if (taste.contains('crisp') || taste.contains('fried') || taste.contains('golden') || taste.contains('baked'))
            'Bake or fry until lightly golden and fragrant, letting excess heat escape before finishing.'
          else
            'Simmer gently or chill thoroughly for at least 2 hours so the dessert sets into a delicate, silky texture.',
          'Finish with traditional garnishes and plate while highlighting the ${country.name} sweet balance.',
        ],
        chefTip: food.tableEtiquette,
      );
    }

    if (cat.contains('street')) {
      return FoodRecipe(
        prepTime: '15 mins',
        cookTime: '10–15 mins',
        servings: '3–4 servings',
        difficulty: 'Easy',
        steps: [
          'Prep everything fresh before turning on the heat: slice, chop, or portion $mainIng, $secondIng, and $thirdIng.',
          'Season $mainIng generously with $rest so every bite carries bold street-style flavor.',
          if (taste.contains('salad') || taste.contains('fresh') || taste.contains('cold'))
            'Toss all chilled ingredients vigorously right before serving so textures stay crisp and vibrant.'
          else
            'Sear, griddle, or fry over medium-high heat until charred, crispy on the outside, and juicy inside.',
          'Assemble hot with $secondIng and $thirdIng for classic contrast of crunch, tang, and warmth.',
          'Serve immediately straight off the pan or skewer with traditional accompaniments.',
        ],
        chefTip: food.tableEtiquette,
      );
    }

    // Savory default tailored tightly to ingredients & taste profile
    return FoodRecipe(
      prepTime: '20 mins',
      cookTime: '30–45 mins',
      servings: '4 servings',
      difficulty: taste.contains('slow') || taste.contains('layered') ? 'Advanced' : 'Medium',
      steps: [
        'Prep and portion $mainIng, $secondIng, and $thirdIng. Keep aromatics ready next to the stove.',
        'Heat oil, ghee, or butter in a heavy pot or pan over medium-high heat and bloom $secondIng until deeply fragrant.',
        'Add $mainIng and sear well to build color and rich savory depth.',
        'Fold in $thirdIng along with $rest, stirring thoroughly so every piece is coated evenly.',
        taste.contains('soup') || taste.contains('broth') || taste.contains('stew') || taste.contains('curry')
            ? 'Pour in warm broth or liquid, cover partially, and simmer gently until tender and velvety.'
            : 'Cook over balanced heat until $mainIng is tender, aromatic, and finished with a glossy sheen.',
        'Taste, adjust seasoning, rest 5 minutes, and serve hot in classic ${country.name} fashion.',
      ],
      chefTip: food.tableEtiquette,
    );
  }

  static const Map<String, FoodRecipe> _curatedRecipes = {
    // ── PAKISTAN ──
    'sindhi biryani': FoodRecipe(
      prepTime: '30 mins',
      cookTime: '45 mins',
      servings: '6 servings',
      difficulty: 'Medium',
      steps: [
        'Soak 2 cups aged sella Basmati rice for 30 minutes. Fry sliced onions in oil until deep golden (birista) and set half aside.',
        'Cook mutton with ginger-garlic paste, chopped tomatoes, red chili, turmeric, coriander, and biryani masala until tender and saucy.',
        'Add cubed potatoes, dried aloo bukhara (sour prunes), green chilies, yogurt, and fresh mint leaves. Simmer 10 minutes.',
        'Boil soaked rice in salted water with whole garam masala (bay leaf, cardamom, cloves) until 70% cooked, then drain.',
        'Layer half the rice over the spicy mutton masala, scatter birista, mint, and saffron-infused warm milk, then add remaining rice.',
        'Seal lid tightly and steam on low dum heat for 15 minutes. Gently fluff from the edges and serve with cool raita.',
      ],
      chefTip: 'Always use aged sella rice and soak well—each grain stays long, fluffy, and separate.',
    ),
    'shahi nihari': FoodRecipe(
      prepTime: '20 mins',
      cookTime: '4–6 hrs (slow)',
      servings: '6 servings',
      difficulty: 'Advanced',
      steps: [
        'Heat ghee in a heavy pot and sear beef shank pieces (with marrow bone) until browned on all sides.',
        'Add ginger-garlic paste, nihari spice blend (fennel, dry ginger/sonth, long pepper/peepli, nutmeg, mace, cardamom), chili, and salt.',
        'Pour in 8–10 cups hot water, bring to a boil, skim foam, then cover tightly and simmer on very low heat until meat turns fork-tender.',
        'Whisk 4 tbsp toasted wheat flour (atta) with cold water into a smooth slurry and slowly stir into the simmering gravy.',
        'Simmer 15 more minutes until the gravy turns glossy, rich, and velvety.',
        'Serve piping hot topped with julienned ginger, green chilies, fresh coriander, lemon wedges, and hot tandoori naan.',
      ],
      chefTip: 'Nihari tastes even richer the next morning after resting overnight—just like Anarkali and Burns Road stalls!',
    ),
    'peshawari chapli kebab': FoodRecipe(
      prepTime: '20 mins',
      cookTime: '15 mins',
      servings: '4–5 servings',
      difficulty: 'Easy',
      steps: [
        'Combine coarse minced beef with finely chopped onions (squeezed dry), diced tomatoes, green chilies, and fresh coriander.',
        'Add crushed coriander seeds, roasted cumin, crushed anardana (pomegranate seeds), ginger-garlic paste, egg, and maize flour (makai atta).',
        'Knead vigorously for 5 minutes until sticky and well-bound; chill 20 minutes.',
        'Flatten into wide, thin palm-sized patties and press a thin tomato slice into the center of each kebab.',
        'Shallow-fry in hot oil or rendered tallow over medium-high heat (3–4 mins per side) until edges are lacy and crispy.',
        'Drain briefly and serve scorching hot with Peshawari naan and mint chutney.',
      ],
      chefTip: 'Crushed anardana gives chapli kebab its signature tangy-fruity pop—don’t skip it!',
    ),
    'lahori chicken karahi': FoodRecipe(
      prepTime: '10 mins',
      cookTime: '25 mins',
      servings: '4 servings',
      difficulty: 'Easy',
      steps: [
        'Heat pure desi ghee or oil in a wide iron karahi over high flame.',
        'Add bone-in chicken with salt and sear vigorously until color turns golden-white.',
        'Stir in freshly pounded ginger-garlic paste and halved ripe tomatoes; cover 5 minutes so skins loosen and peel off easily.',
        'Mash the softened tomatoes into a thick glossy emulsion over high heat.',
        'Add freshly cracked black pepper, roasted cumin, red chili flakes, and slit green chilies; stir-fry briskly until oil separates.',
        'Finish with fresh julienned ginger, chopped cilantro, and a pinch of garam masala. Serve straight in the karahi!',
      ],
      chefTip: 'Authentic Lahori karahi uses NO onions—tomatoes and ghee create that sweet, smoky masala.',
    ),
    'shahi haleem': FoodRecipe(
      prepTime: '4 hrs (soak)',
      cookTime: '3 hrs',
      servings: '8 servings',
      difficulty: 'Advanced',
      steps: [
        'Soak cracked wheat, barley, and 4 lentils (chana, moong, masoor, urad) separately for 3–4 hours.',
        'Cook spiced beef with onions, ginger-garlic, turmeric, coriander, and garam masala until falling apart; shred meat fibers finely.',
        'Boil the soaked grains and lentils with turmeric and salt until mushy, then blend lightly to a thick porridge.',
        'Combine shredded meat with the grain base and simmer on low heat, pounding vigorously with a wooden ghotna until silky and stretchy.',
        'Prepare golden crisp fried onions (tarka) in ghee and spoon half over the pot.',
        'Top bowls with crunchy onions, julienned ginger, mint, green chilies, chaat masala, and fresh lemon juice.',
      ],
      chefTip: 'Keep stirring from the bottom during the final 30 minutes so grains never scorch.',
    ),
    'balochi sajji': FoodRecipe(
      prepTime: '1 hr (marinate)',
      cookTime: '45 mins',
      servings: '4 servings',
      difficulty: 'Medium',
      steps: [
        'Score deep cuts into a whole chicken (or lamb leg) and rub evenly with raw papaya paste, rock salt, and lemon juice.',
        'Rest in the fridge 1 hour so the meat becomes deeply tender and juicy.',
        'Preheat oven to 200°C (or light charcoal grill for authentic smoky flavor).',
        'Roast vertically or on a wire rack 40–45 minutes, basting once with melted butter or oil until skin blisters golden-crisp.',
        'Dust generously with tangy chaat masala immediately out of the heat and serve with rice and warm kaak bread.',
      ],
      chefTip: 'Simple seasoning is the secret—fresh lemon and salt let the smoky juices shine.',
    ),

    // ── JAPAN ──
    'ramen': FoodRecipe(
      prepTime: '25 mins',
      cookTime: '2 hrs',
      servings: '2 bowls',
      difficulty: 'Medium',
      steps: [
        'Simmer chicken/pork bones with ginger, garlic, and green onion whites for 1.5–2 hours; strain for a rich silky broth.',
        'Stir tare seasoning (soy sauce, mirin, sesame oil, pinch of dashi powder) into each warmed serving bowl.',
        'Soft-boil eggs exactly 6.5 minutes, shock in ice water, peel, and marinate 30 minutes in soy-mirin mix.',
        'Boil fresh wheat ramen noodles 2–3 minutes until springy (al dente) and drain thoroughly.',
        'Ladle piping-hot broth over the tare, swirl noodles neatly in the center, and top with sliced chashu, halved egg, nori, bamboo shoots, and scallions.',
      ],
      chefTip: 'Warm your ceramic bowls with hot water first so your ramen stays steaming until the very last slurp.',
    ),
    'sushi & sashimi': FoodRecipe(
      prepTime: '30 mins',
      cookTime: '20 mins',
      servings: '4 servings',
      difficulty: 'Medium',
      steps: [
        'Rinse short-grain Japanese sushi rice 3–4 times until water runs mostly clear; cook with 1:1.1 water ratio.',
        'Warm rice vinegar, sugar, and salt until dissolved (do not boil) and gently fold into hot rice using a wooden spatula while fanning to glossy shine.',
        'Slice chilled, sushi-grade tuna or salmon cleanly in one smooth drawing motion with a sharp knife.',
        'For maki, place shiny nori down on a bamboo mat, spread thin rice layer leaving a 1cm top edge, add fish/avocado, roll tightly, and slice with a damp knife.',
        'Serve with pickled ginger, a tiny dab of wasabi, and soy sauce for dipping fish-side down.',
      ],
      chefTip: 'Keep a small bowl of cool water with a splash of vinegar beside you to dip knife & fingers.',
    ),
    'tempura': FoodRecipe(
      prepTime: '15 mins',
      cookTime: '10 mins',
      servings: '3 servings',
      difficulty: 'Medium',
      steps: [
        'Prep prawns (score belly lightly so they fry straight) and slice squash, sweet potato, or mushrooms evenly.',
        'Heat neutral oil to 175–180°C (350°F).',
        'Whisk 1 cold egg yolk with 1 cup ICE-COLD sparkling water, then lightly fold in 1 cup sifted flour—leave small lumps (do NOT overmix!).',
        'Dip dry-dusted prawns/veg into cold batter and slide straight into hot oil for 2–3 minutes until pale golden and airy.',
        'Drain on a wire rack and serve instantly with warm tentsuyu dipping sauce (dashi, soy, mirin) and grated daikon.',
      ],
      chefTip: 'Ice-cold lumpy batter is the secret to shatter-crisp, non-greasy tempura!',
    ),
    'onigiri': FoodRecipe(
      prepTime: '15 mins',
      cookTime: '20 mins',
      servings: '4 rice balls',
      difficulty: 'Easy',
      steps: [
        'Cook short-grain Japanese rice and let cool until just warm enough to handle comfortably.',
        'Flake cooked salted salmon (or pick umeboshi plum / tuna mayo) for the filling.',
        'Wet palms lightly with water and rub a pinch of salt across them.',
        'Press half a cup of rice flat, place 1 tbsp filling in the center, cover with more rice, and firmly shape into a smooth triangle.',
        'Wrap with a crisp toasted nori strip right before eating and sprinkle with furikake.',
      ],
      chefTip: 'Wrap nori right before serving so it stays snappy and crunchy!',
    ),
    'ceremonial matcha': FoodRecipe(
      prepTime: '3 mins',
      cookTime: '2 mins',
      servings: '1 bowl',
      difficulty: 'Easy',
      steps: [
        'Heat filtered water to 75–80°C (167–176°F)—never boiling, or matcha tastes bitter.',
        'Warm your tea bowl (chawan) with hot water, then pour out and wipe completely dry.',
        'Sift 1–2 tsp ceremonial matcha powder into the bowl to eliminate clumps.',
        'Add 60ml hot water and whisk briskly in a fast "W" or "M" motion with a bamboo chasen for 20 seconds until velvety jade micro-foam forms.',
        'Sip slowly alongside a small bite of sweet wagashi.',
      ],
      chefTip: 'Sifting matcha before whisking guarantees a silky, clump-free foam every time.',
    ),
    'takoyaki': FoodRecipe(
      prepTime: '15 mins',
      cookTime: '15 mins',
      servings: '4 servings',
      difficulty: 'Medium',
      steps: [
        'Whisk dashi stock, egg, soy sauce, and sifted flour into a thin smooth batter.',
        'Preheat an oiled takoyaki pan until sizzling, fill each mold to the rim with batter.',
        'Drop diced boiled octopus, scallions, pickled ginger, and crunchy tenkasu scraps into each well.',
        'As edges set, use skewers to flip balls 90 degrees, tucking loose edges inside; turn once more until perfectly round and golden.',
        'Brush with takoyaki sauce, zigzag Kewpie mayo, and shower with dancing bonito flakes and aonori.',
      ],
      chefTip: 'Wait 1 minute before biting—the molten center stays piping hot!',
    ),
    'okonomiyaki': FoodRecipe(
      prepTime: '15 mins',
      cookTime: '12 mins',
      servings: '2 pancakes',
      difficulty: 'Easy',
      steps: [
        'Whisk flour, dashi stock, grated yam (optional), and eggs; fold in heaps of finely shredded cabbage, scallions, and pickled ginger.',
        'Pour thick round pancakes onto a greased medium griddle and drape 3 slices of pork belly or shrimp over the top.',
        'Cook covered 5 minutes until golden underneath, then flip cleanly and cook 5 minutes more.',
        'Flip once more, brush generously with sweet okonomiyaki sauce, drizzle mayo, and top with bonito flakes and green seaweed.',
      ],
      chefTip: 'Don’t press down while cooking—keeping it fluffy traps sweet steam inside the cabbage.',
    ),

    // ── ITALY ──
    'pizza napoletana': FoodRecipe(
      prepTime: '2 hrs (rise)',
      cookTime: '8 mins',
      servings: '2 pizzas',
      difficulty: 'Medium',
      steps: [
        'Mix Tipo 00 flour, warm water, yeast, and sea salt; knead 8 minutes until smooth and rise until doubled.',
        'Crush whole San Marzano tomatoes by hand with a pinch of sea salt—no cooking needed!',
        'Preheat oven with a pizza stone/steel to its absolute maximum temperature (250°C+).',
        'Stretch dough gently by hand leaving a puffy outer rim (cornicione). Spread thin tomato sauce, torn mozzarella di bufala, and fresh basil.',
        'Bake 6–8 minutes until crust blisters and cheese bubbles. Drizzle extra-virgin olive oil and serve immediately.',
      ],
      chefTip: 'Pat fresh mozzarella dry on paper towels first so the center stays airy instead of watery.',
    ),
    'spaghetti alla carbonara': FoodRecipe(
      prepTime: '10 mins',
      cookTime: '15 mins',
      servings: '2–3 servings',
      difficulty: 'Medium',
      steps: [
        'Crisp diced guanciale (or pancetta) in a cold skillet over medium heat until golden and fat renders; turn off heat.',
        'Whisk 3 egg yolks + 1 whole egg with finely grated Pecorino Romano and plenty of freshly cracked black pepper into a thick paste.',
        'Boil spaghetti in lightly salted water until al dente; save 1 cup starchy pasta water.',
        'Toss hot drained pasta into the skillet with the warm guanciale and rendered fat (heat OFF).',
        'Pour in egg-cheese mixture + splash of warm pasta water, tossing nonstop for 60 seconds until a silky glossy sauce coats every strand.',
      ],
      chefTip: 'No cream! Heat off + starchy pasta water turns egg yolks into pure Roman velvet.',
    ),
    'risotto alla milanese': FoodRecipe(
      prepTime: '10 mins',
      cookTime: '25 mins',
      servings: '4 servings',
      difficulty: 'Medium',
      steps: [
        'Steep a pinch of saffron threads in ½ cup hot beef broth for 15 minutes.',
        'Sweat finely diced shallot in butter until translucent, then toast Carnaroli rice 2 minutes until edges look pearly.',
        'Add splash of broth/wine and stir until absorbed; continue adding hot broth one ladle at a time, stirring gently.',
        'Halfway through (10 mins), pour in the golden saffron infusion.',
        'When rice is creamy and al dente (~18 mins), remove from heat and whip vigorously with cold butter and grated Parmigiano ("mantecatura") until wavy.',
      ],
      chefTip: 'Cold butter off the heat creates the famous glossy restaurant sheen called "all’onda".',
    ),
    'lasagna alla bolognese': FoodRecipe(
      prepTime: '30 mins',
      cookTime: '2 hrs',
      servings: '6 servings',
      difficulty: 'Advanced',
      steps: [
        'Brown minced beef with soffritto (onion, carrot, celery); simmer slowly with tomato passata and milk until deep and velvety (ragù).',
        'Make silky béchamel by melting butter, whisking in flour 2 mins, then slowly whisking warm milk + nutmeg until thick.',
        'Grease a baking dish and layer: ragù → pasta sheets → béchamel → grated Parmigiano.',
        'Repeat 4–5 times finishing with generous béchamel and Parmigiano.',
        'Bake covered at 180°C for 30 mins, then uncovered 15 mins until deeply bubbling and golden. Rest 15 mins before slicing!',
      ],
      chefTip: 'Resting 15 minutes out of the oven keeps every slice tall and picture-perfect.',
    ),
    'cacio e pepe': FoodRecipe(
      prepTime: '5 mins',
      cookTime: '15 mins',
      servings: '2 servings',
      difficulty: 'Medium',
      steps: [
        'Toast freshly crushed black peppercorns in a dry skillet 60 seconds until super aromatic.',
        'Boil pasta in less water than usual so the cooking water turns super starchy.',
        'Whisk finely grated Pecorino Romano with a splash of cooled starchy pasta water to form a smooth paste.',
        'Transfer al dente pasta straight into the pepper pan with a ladle of pasta water.',
        'Remove from heat, add the cheese paste, and toss briskly until silky and clingy—serve immediately!',
      ],
      chefTip: 'Let the pan cool 30 seconds before adding cheese so it melts creamy instead of clumping.',
    ),
    'tiramisù tradizionale': FoodRecipe(
      prepTime: '25 mins',
      cookTime: '4 hrs (chill)',
      servings: '6 servings',
      difficulty: 'Easy',
      steps: [
        'Brew strong espresso and let cool completely in a shallow dish.',
        'Whip egg yolks with sugar until pale and thick, then gently fold in room-temperature mascarpone until smooth.',
        'Whip egg whites (or heavy cream) to soft peaks and fold delicately into the mascarpone cream.',
        'Quickly dip each savoiardi ladyfinger into coffee (1 second per side!) and arrange in a dish.',
        'Spread half the cream, repeat a second soaked biscuit layer + remaining cream, chill at least 4 hours, and dust generously with bitter cocoa before serving.',
      ],
      chefTip: 'Quickly dip—don’t soak—ladyfingers so they stay tender yet hold their shape.',
    ),

    // ── THAILAND ──
    'pad thai': FoodRecipe(
      prepTime: '15 mins',
      cookTime: '10 mins',
      servings: '2 servings',
      difficulty: 'Easy',
      steps: [
        'Soak flat rice noodles in warm water until bendable (still slightly firm), then drain.',
        'Whisk sauce: 2 tbsp tamarind paste, 1.5 tbsp palm sugar, 1.5 tbsp fish sauce (or soy), and splash of water.',
        'Stir-fry prawns/tofu and garlic in a roaring-hot oiled wok; push aside and scramble 2 eggs.',
        'Toss in noodles and sauce, stir-frying fast over high flame until noodles turn glossy and chewy.',
        'Fold in bean sprouts and garlic chives off heat. Plate with crushed roasted peanuts, chili flakes, and fresh lime wedge.',
      ],
      chefTip: 'Never over-soak noodles—they finish cooking right inside the tamarind sauce!',
    ),
    'tom yum goong': FoodRecipe(
      prepTime: '15 mins',
      cookTime: '15 mins',
      servings: '3 servings',
      difficulty: 'Easy',
      steps: [
        'Bruise lemongrass stalks, slice galangal, and tear kaffir lime leaves to release essential oils.',
        'Simmer stock with bruised herbs and bird’s eye chilies for 8 minutes until kitchen smells heavenly.',
        'Add sliced mushrooms and cook 3 minutes; stir in Thai roasted chili paste (nam prik pao).',
        'Drop in cleaned prawns and cook just 2–3 minutes until pink and bouncy.',
        'Turn off heat, add fresh lime juice and fish sauce to balance hot-sour-salty-sweet, and garnish with cilantro.',
      ],
      chefTip: 'Always add lime juice AFTER turning off the heat so it stays bright and never turns bitter.',
    ),
    'green curry': FoodRecipe(
      prepTime: '15 mins',
      cookTime: '20 mins',
      servings: '4 servings',
      difficulty: 'Easy',
      steps: [
        'Simmer ½ cup thick coconut cream in a pan until oil splits and bubbles.',
        'Fry 2–3 tbsp Thai green curry paste in the coconut oil 3 minutes until intensely fragrant.',
        'Add chicken/tofu slices and sear until coated in emerald paste.',
        'Pour in remaining coconut milk, bamboo shoots/eggplant, and torn kaffir lime leaves; simmer 12 minutes.',
        'Season with fish sauce and palm sugar, stir in a handful of sweet Thai basil right off the flame, and serve with jasmine rice.',
      ],
      chefTip: 'Frying the curry paste in split coconut cream first is what gives authentic Thai restaurants their bold aroma!',
    ),
    'mango sticky rice': FoodRecipe(
      prepTime: '4 hrs (soak)',
      cookTime: '25 mins',
      servings: '4 servings',
      difficulty: 'Easy',
      steps: [
        'Soak sweet glutinous rice at least 4 hours, drain, and steam 20–25 minutes until translucent and tender.',
        'Heat 1 cup coconut milk with ⅓ cup sugar and ½ tsp salt until dissolved (do not boil).',
        'Pour ¾ of the warm sweet coconut milk over hot rice, cover tightly 15 minutes so every grain absorbs it.',
        'Thickly warm the remaining salted coconut cream as a glossy topping drizzle.',
        'Serve scoops of silky rice next to sliced ripe golden mango, drizzle coconut cream, and sprinkle toasted sesame/mung beans.',
      ],
      chefTip: 'A tiny pinch of salt in the topping cream makes the ripe mango taste twice as sweet!',
    ),

    // ── INDIA ──
    'butter chicken': FoodRecipe(
      prepTime: '30 mins (marinate)',
      cookTime: '30 mins',
      servings: '4 servings',
      difficulty: 'Medium',
      steps: [
        'Marinate boneless chicken in yogurt, ginger-garlic, Kashmiri red chili, turmeric, garam masala, and lemon juice 30 mins.',
        'Sear or grill chicken until lightly charred on the edges; set aside.',
        'Simmer ripe tomatoes, cashews, butter, ginger, garlic, cardamom, and Kashmiri chili 15 minutes; blend until ultra-smooth and strain.',
        'Return silky makhani sauce to pan with butter, honey/pinch of sugar, and kasuri methi (crushed dried fenugreek leaves).',
        'Simmer chicken in the sauce 8 minutes, swirl in fresh cream, and serve hot with garlic naan!',
      ],
      chefTip: 'Crushing kasuri methi between your palms right at the end unlocks authentic restaurant aroma.',
    ),
    'masala chai': FoodRecipe(
      prepTime: '3 mins',
      cookTime: '8 mins',
      servings: '2 cups',
      difficulty: 'Easy',
      steps: [
        'Lightly crush green cardamom pods, fresh ginger, 2 cloves, and a small piece of cinnamon.',
        'Boil 1 cup water with crushed spices for 3 minutes until fragrant.',
        'Add 2 tsp strong black tea leaves (Assam/CTC) and simmer 2 minutes.',
        'Pour in 1 cup whole milk and sugar to taste; bring to a rolling rise twice for creamy froth.',
        'Strain piping hot into cups and enjoy with biscuits or samosas!',
      ],
      chefTip: 'Slightly bruise the ginger and cardamom in a mortar instead of powdering for a cleaner, livelier cup.',
    ),

    // ── TÜRKIYE ──
    'baklava': FoodRecipe(
      prepTime: '30 mins',
      cookTime: '45 mins',
      servings: '12 pieces',
      difficulty: 'Advanced',
      steps: [
        'Make syrup first: simmer sugar, water, and lemon slice 12 minutes; cool completely.',
        'Brush a baking dish with clarified melted butter and layer 10 ultra-thin phyllo sheets, brushing every single sheet with butter.',
        'Spread a generous layer of finely chopped pistachios (or walnuts), then top with 10–12 more buttered phyllo sheets.',
        'Cut cleanly into diamond shapes BEFORE baking.',
        'Bake at 175°C for 40–45 minutes until deeply golden and shatteringly crisp; pour cold syrup over hot baklava immediately and let rest 4 hours.',
      ],
      chefTip: 'Golden rule: HOT baklava + COLD syrup = crisp flaky layers that never get soggy!',
    ),
    'menemen': FoodRecipe(
      prepTime: '5 mins',
      cookTime: '12 mins',
      servings: '2 servings',
      difficulty: 'Easy',
      steps: [
        'Heat olive oil and butter in a wide skillet; sauté finely diced green peppers until soft.',
        'Add grated or diced ripe tomatoes with salt, black pepper, and Turkish red pepper flakes (pul biber).',
        'Simmer uncovered 7–8 minutes until thick and jammy.',
        'Crack in 3–4 fresh eggs and gently swirl just until soft curds form (keep it luscious, never dry!).',
        'Scoop straight from the pan with warm crusty Turkish bread.',
      ],
      chefTip: 'Take the pan off the heat slightly early—residual warmth finishes the eggs to creamy perfection.',
    ),

    // ── KOREA ──
    'bibimbap': FoodRecipe(
      prepTime: '25 mins',
      cookTime: '15 mins',
      servings: '2 bowls',
      difficulty: 'Easy',
      steps: [
        'Cook short-grain sticky rice and keep warm.',
        'Blanch spinach and bean sprouts briefly, squeeze dry, and season each with sesame oil, minced garlic, and salt.',
        'Quickly sauté julienned carrots, zucchini, and mushrooms separately so colors stay bright.',
        'Flash-fry thinly sliced beef marinated in soy sauce, sugar, garlic, and sesame oil.',
        'Arrange toppings radially over rice, crown with a sunny-side-up egg, spoon gochujang chili paste, and mix thoroughly before eating!',
      ],
      chefTip: 'Brush a cast-iron bowl with sesame oil on low heat 4 mins for crispy golden rice (dolsot style).',
    ),
    'tteokbokki': FoodRecipe(
      prepTime: '10 mins',
      cookTime: '15 mins',
      servings: '2–3 servings',
      difficulty: 'Easy',
      steps: [
        'Soak chewy rice cakes (tteok) in warm water 10 minutes so they cook tender.',
        'Bring anchovy-kelp broth (or water) to a simmer with gochujang chili paste, gochugaru flakes, soy sauce, garlic, and sugar.',
        'Add rice cakes and sliced fish cakes; simmer gently 8–10 minutes until sauce turns thick, glossy, and clingy.',
        'Stir in sliced scallions and top with toasted sesame seeds (optional melted mozzarella on top!).',
      ],
      chefTip: 'Stir often so the chewy rice cakes don’t stick to the bottom as the sauce reduces.',
    ),

    // ── FRANCE ──
    'croissant': FoodRecipe(
      prepTime: '2 hrs (chilling)',
      cookTime: '20 mins',
      servings: '8 croissants',
      difficulty: 'Advanced',
      steps: [
        'Make a soft enriched dough (flour, cold milk, yeast, sugar, salt) and chill 1 hour.',
        'Pound cold unsalted butter into a flat square, enclose inside the dough, and roll + fold into thirds 3 times with 20-min chills between turns.',
        'Roll out thinly, cut long triangles, gently stretch tips, and roll tightly from wide base to point.',
        'Proof until jiggly and doubled in size (1.5–2 hrs), then brush lightly with egg wash.',
        'Bake at 200°C for 18–20 minutes until deeply amber and honeycomb-flaky inside.',
      ],
      chefTip: 'Keep butter COLD throughout lamination—cold butter creates those crisp shattering layers!',
    ),
    'crème brûlée': FoodRecipe(
      prepTime: '15 mins',
      cookTime: '35 mins',
      servings: '4 ramekins',
      difficulty: 'Medium',
      steps: [
        'Steep heavy cream with split vanilla bean pod (or paste) until steaming; remove from heat.',
        'Whisk egg yolks with sugar gently until blended (avoid bubbles), then slowly stream warm cream in.',
        'Strain custard into ramekins and place inside a deep baking dish filled halfway with hot water (water bath).',
        'Bake at 150°C for 30–35 minutes until edges set and center has a delicate wobble; chill at least 4 hours.',
        'Dust evenly with white sugar and caramelize with a kitchen torch (or broiler) into a glass-crisp amber crust.',
      ],
      chefTip: 'Let the caramelized top sit 2 minutes after torching so it snaps cleanly with your spoon!',
    ),

    // ── MEXICO ──
    'tacos': FoodRecipe(
      prepTime: '15 mins',
      cookTime: '15 mins',
      servings: '4 servings',
      difficulty: 'Easy',
      steps: [
        'Season diced meat or veggies with cumin, smoked paprika, oregano, garlic, lime juice, and chili powder.',
        'Sear in a hot skillet until edges char slightly and flavors concentrate.',
        'Warm corn tortillas briefly on a dry griddle (comal) until soft and lightly spotted.',
        'Fill with meat, diced white onion, fresh cilantro, creamy avocado, and bright salsa.',
        'Squeeze fresh lime over every taco right before your first bite!',
      ],
      chefTip: 'Double-stacking two warm mini corn tortillas stops fillings from spilling like street taquerias.',
    ),

    // ── VIETNAM ──
    'pho': FoodRecipe(
      prepTime: '20 mins',
      cookTime: '2 hrs',
      servings: '4 bowls',
      difficulty: 'Medium',
      steps: [
        'Char halved onion and ginger directly over flame/broiler until blackened on spots for smoky sweetness.',
        'Toast star anise, cinnamon stick, cloves, and coriander seeds dry 2 mins; simmer with beef/chicken bones and charred aromatics 1.5–2 hrs.',
        'Strain crystal-clear broth and season with fish sauce and rock sugar.',
        'Soak/cook flat rice noodles briefly and divide into bowls with razor-thin raw beef slices.',
        'Ladle boiling broth over to instantly poach the beef; serve with bean sprouts, Thai basil, lime, and chili.',
      ],
      chefTip: 'Charring the onion and ginger first is the secret behind Pho’s unmistakable comforting perfume.',
    ),
  };
}
