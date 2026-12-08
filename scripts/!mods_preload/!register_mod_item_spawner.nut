::ModItemSpawner <- {
	ID = "mod_item_spawner",
	Version = "4.0.0", // shared with the World Editor
	DefaultKeybind = "shift+i",
	Name = "Item Spawner",
};

::ModItemSpawner.HooksMod <- ::Hooks.register(::ModItemSpawner.ID, ::ModItemSpawner.Version, ::ModItemSpawner.Name);

// mods need to run this mod
::ModItemSpawner.HooksMod.require("mod_msu >= 1.2.7");

// mods create conflict with this mod
//::ModItemSpawner.HooksMod.conflictWith();

// this queue is to load the mod
::ModItemSpawner.HooksMod.queue(">mod_msu", function() {
	// set up a mod setting page
	::ModItemSpawner.Mod <- ::MSU.Class.Mod(::ModItemSpawner.ID, ::ModItemSpawner.Version, ::ModItemSpawner.Name);
	::ModItemSpawner.Mod.Registry.addModSource(::MSU.System.Registry.ModSourceDomain.GitHub, "https://github.com/EmoUsedHM01/World-Editor");
	::ModItemSpawner.Mod.Registry.setUpdateSource(::MSU.System.Registry.ModSourceDomain.GitHub);
	//::ModItemSpawner.DuplicateHelper <- ::MSU.Class.DataArrayData("duplicate_helper");
	::ModItemSpawner.Is_Legends_Exist <- ::Hooks.hasMod("mod_legends");
	// load special scripts
	::include(::ModItemSpawner.ID + "/load.nut");
});

// this queue is for init squirrel side to handle UI
::ModItemSpawner.HooksMod.queue(function() {
	// init screens & register connection -------------------------------------------------------
	::ModItemSpawner.Screen <- ::new("scripts/ui/screens/mods/mod_world_item_spawner_screen");
	::MSU.UI.registerConnection(::ModItemSpawner.Screen);
	::ModItemSpawner.Screen.setOnClosePressedListener(function() {
		::World.State.m.MenuStack.pop();
	});
}, ::Hooks.QueueBucket.AfterHooks);

// this queue is for compiling a list of all item data
::ModItemSpawner.HooksMod.queue(function() {
	// UI data processing helper
	::ModItemSpawner.Helper <- ::new("scripts/mods/mod_item_spawner_data_helper");
	// Debug stash to assit with collecting UI data from item
	::ModItemSpawner.Stash <- ::new("scripts/items/stash_container");
	::ModItemSpawner.Stash.setID(::ModItemSpawner.ID);
	::ModItemSpawner.Stash.setResizable(true);
	// query UI data
	::ModItemSpawner.queryItemUIData();
	// clear the debug stash
	::ModItemSpawner.Stash.clear();
	// start deleting out of use variables
	delete ::ModItemSpawner.Stash;
	delete ::ModItemSpawner.ItemImages;
}, ::Hooks.QueueBucket.FirstWorldInit);