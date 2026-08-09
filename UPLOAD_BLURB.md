# Mide High Cross Legitimacy Fix

A small legitimacy-only fix for Mide in **Total War Saga: THRONES OF BRITANNIA**.

As an Irish player, one of my biggest frustrations with Thrones has always been that if I want to play a native Irish faction, Mide is effectively the only option. Dyflin is playable in Ireland, but it is a Norse/Viking kingdom rather than a native Irish Gaelic faction.

The problem is that Mide's Legitimacy mechanic becomes increasingly awkward once you have unified Ireland and actually try to continue the campaign beyond Irish shores. Legitimacy can keep falling while your reliable ways of generating it become much more limited. A successful campaign can therefore end up sliding towards political instability and civil war unless you start deliberately farming/abusing raiding or other mechanics simply to prop the Legitimacy system up.

While investigating this, I found an important difference between the two playable Gaelic factions. Circenn's vanilla campaign script explicitly scans its Souterrain buildings every turn and gives them renewable Legitimacy value: 5 at level I, 10 at level II and 15 at level III. Mide's equivalent script has no building-Legitimacy calculation at all, despite having its own unique High Cross chain.

This mod adds the equivalent system to Mide's **existing vanilla High Crosses**:

- High Cross I: +5 Legitimacy
- High Cross II: +10 Legitimacy

It uses the same delta-style logic as Circenn: building or upgrading a Cross increases Legitimacy, losing one removes its contribution, and unchanged buildings do **not** generate free Legitimacy every turn.

That is the only intended balance change. There are **no extra income, food, research, public-order, replenishment or unit bonuses**, and no third High Cross level. The idea is not to make Mide overpowered; it is simply to give the native Irish campaign a renewable building-based Legitimacy source comparable to the one Circenn already has, so that playing beyond Ireland does not require gimmicks just to stop the faction imploding.

### Existing saves
Compatible with existing Mide saves. The script checks buildings at the start of Mide's turn, so after enabling the mod you may need to end the current turn once before existing High Crosses are recognised.

### Compatibility
This mod edits Mide's Gaelic campaign-mechanics Lua file, so it may conflict with other mods that replace the same script.

This is best described as a **vanilla implementation asymmetry / balance fix** rather than a confirmed developer bug: Circenn has explicit scripted building Legitimacy; Mide does not.
