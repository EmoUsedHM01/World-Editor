local items = [
	/*"scripts/items/ammo/legend_darts",
	"scripts/items/spawns/cart_large_item",
	"scripts/items/spawns/cart_small_item",
	"scripts/items/spawns/donkey_item",*/

	"scripts/items/legend_horse_armor/legend_horse_caparison",
	"scripts/items/legend_horse_helmets/legend_horse_bridle",
	"scripts/items/item_container",
	"scripts/items/stash_container",
	"scripts/items/item",
];

if (!("Invalid" in ::Const))
	::Const.Invalid <- {};

// items
if (!("Items" in ::Const.Invalid))
	::Const.Invalid.Items <- items;
else
	::Const.Invalid.Items.extend(items);




