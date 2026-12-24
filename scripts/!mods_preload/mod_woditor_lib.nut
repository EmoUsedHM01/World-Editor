::Woditor.createLib <- function ()
{
	// list of attached location really need to be spawned near road
	::Const.NearRoadAttachedLocations <- [
		"scripts/entity/world/attached_location/stone_watchtower_oriental_location",
		"scripts/entity/world/attached_location/wooden_watchtower_location",
		"scripts/entity/world/attached_location/militia_trainingcamp_oriental_location",
		"scripts/entity/world/attached_location/militia_trainingcamp_location",
		"scripts/entity/world/attached_location/stone_watchtower_location",
		"scripts/entity/world/attached_location/fortified_outpost_location",
		"scripts/entity/world/attached_location/wool_spinner_location",
	];

	::Const.RandomTreasure <- [
		"trade/incense_item",
		"trade/dies_item",
		"trade/silk_item",
		"trade/spices_item",
		"trade/furs_item",
		"trade/copper_ingots_item",
		"trade/cloth_rolls_item",
		"trade/salt_item",
		"trade/amber_shards_item",
		"trade/iron_ingots_item",
		"trade/tin_ingots_item",
		"trade/gold_ingots_item",
		"trade/uncut_gems_item",
		"loot/white_pearls_item"
		"loot/silverware_item",
		"loot/silver_bowl_item",
		"loot/signet_ring_item"
		"loot/bone_figurines_item",
		"loot/valuable_furs_item",
		"loot/bead_necklace_item",
		"loot/looted_valuables_item",
		"loot/ancient_gold_coins_item",
		"loot/golden_chalice_item",
		"loot/gemstones_item",
		"loot/jeweled_crown_item",
		"loot/ornate_tome_item",
		"loot/goblin_carved_ivory_iconographs_item",
		"loot/goblin_minted_coins_item",
		"loot/goblin_rank_insignia_item",
	];

	// something to add to the tooltips
	::Const.PercentageNoteString <- " The value is calculated in percentage. The default value is 100 which means 100%."
	::Const.AddContractHints <- function( _tooltips )
	{
		_tooltips.extend([
			{
				id = 10,
				type = "hint",
				icon = "ui/icons/mouse_left_button.png",
				text = "Open in \'Contracts\' tab"
			},
			{
				id = 11,
				type = "hint",
				icon = "ui/icons/mouse_left_button_ctrl.png",
				text = "Discard contract"
			}
		]);
	};
	::Const.AddAttachedLocationHints <- function( _tooltips )
	{
		_tooltips.extend([
			{
				id = 11,
				type = "hint",
				icon = "ui/icons/mouse_left_button_ctrl.png",
				text = "Discard attachment"
			}
		]);
	};
	::Const.AddBuildingHints <- function( _tooltips )
	{
		_tooltips.extend([
			{
				id = 11,
				type = "hint",
				icon = "ui/icons/mouse_left_button.png",
				text = "Change building"
			},
			{
				id = 11,
				type = "hint",
				icon = "ui/icons/mouse_left_button_ctrl.png",
				text = "Discard building"
			}
		]);
	};
	::Const.AddSituationHints <- function( _tooltips )
	{
		_tooltips.extend([
			{
				id = 11,
				type = "hint",
				icon = "ui/icons/mouse_left_button_ctrl.png",
				text = "Discard situation"
			}
		]);
	};


	// faction banner lib
	::Const.NobleBanners <- [];
	::Const.OtherBanner <- [];
	for (local i = 0; i < 15; ++i)
	{
		if (i < 11)
		{
			::Const.NobleBanners.push("ui/banners/factions/banner_" + (i < 10 ? "0" + i : i) + ".png");
		}

		::Const.OtherBanner.push("ui/banners/factions/banner_" + (i < 10 ? "0" + i : i) + ".png");
	}


	// lib for avatar changer
	::Const.WorldSockets <- [
		"world_base_01",
		"world_base_02",
		"world_base_03",
		"world_base_05",
		"world_base_07",
		"world_base_08",
		"world_base_09",
		"world_base_10",
		"world_base_11",
		"world_base_12",
		"world_base_13",
		"world_base_14",
	];
	::Const.WorldSpritesNames <- [
		"Player",
		"Civilian",
		"Noble",
		"Raider",
		"Southern",
		"Undead",
		"Greenskin",
		"Misc"
	];
	::Const.WorldSprites <- [];
	::Const.WorldSprites.push([
		"figure_player_01",
		"figure_player_02",
		"figure_player_03",
		"figure_player_04",
		"figure_player_05",
		"figure_player_06",
		"figure_player_07",
		"figure_player_08",
		"figure_player_09",
		"figure_player_10",
		"figure_player_11",
		"figure_player_12",
		"figure_player_13",
		"figure_player_14",
		"figure_player_15",
		"figure_player_16",
		"figure_player_17",
		"figure_player_18",
		"figure_player_legends_crusader",
		"figure_player_legends_rangers",
		"figure_player_legends_beggar",
		"figure_player_legends_risen_legion",
		"figure_player_legends_noble",
		"figure_player_legends_seer",
		"figure_player_legends_necromancer",
		"figure_player_trader",
		"figure_player_legends_party",
		"figure_player_legends_berserker",
		"figure_player_legends_assassin",
		"figure_player_legends_inquisition",
		"figure_player_druid",
		"figure_player_legends_troupe",
		"figure_player_legends_escaped_slaves",
	]);
	if (::mods_getRegisteredMod("mod_nggh_magic_concept") != null)
	{
		::Const.WorldSprites[0].extend([
			"figure_player_9991",
			"figure_player_9992",
			"figure_player_9993",
			"figure_player_9994",
			"figure_player_9995",
			"figure_player_9996",
			"figure_player_9997",
			"figure_player_9998",
			"figure_player_9999",
		]);
	}
	::Const.WorldSprites.push([
		"figure_civilian_01",
		"figure_civilian_02",
		"figure_civilian_03",
		"figure_civilian_04",
		"figure_civilian_05",
		"figure_civilian_06",
		"figure_mercenary_01",
		"figure_mercenary_02",
		"figure_militia_01",
		"figure_militia_02",
	]);
	::Const.WorldSprites.push([
		"figure_noble_01",
		"figure_noble_02",
		"figure_noble_03",
		"figure_noble_01_01",
		"figure_noble_01_02",
		"figure_noble_01_03",
		"figure_noble_01_04",
		"figure_noble_01_05",
		"figure_noble_01_06",
		"figure_noble_01_07",
		"figure_noble_01_08",
		"figure_noble_01_09",
		"figure_noble_01_10",
		"figure_noble_02_01",
		"figure_noble_02_02",
		"figure_noble_02_03",
		"figure_noble_02_04",
		"figure_noble_02_05",
		"figure_noble_02_06",
		"figure_noble_02_07",
		"figure_noble_02_08",
		"figure_noble_02_09",
		"figure_noble_02_10",
		"figure_noble_03_01",
		"figure_noble_03_02",
		"figure_noble_03_03",
		"figure_noble_03_04",
		"figure_noble_03_05",
		"figure_noble_03_06",
		"figure_noble_03_07",
		"figure_noble_03_08",
		"figure_noble_03_09",
		"figure_noble_03_10",
	]);
	::Const.WorldSprites.push([
		"figure_bandit_01",
		"figure_bandit_02",
		"figure_bandit_03",
		"figure_bandit_04",
		"figure_wildman_01",
		"figure_wildman_02",
		"figure_wildman_03",
		"figure_wildman_04",
	]);
	::Const.WorldSprites.push([
		"figure_refugee_01",
		"figure_refugee_02",
		"figure_slave_01",
		"figure_southern_01",
		"figure_southern_01_12",
		"figure_southern_01_13",
		"figure_southern_01_14",
		"figure_southern_02",
		"figure_nomad_01",
		"figure_nomad_02",
		"figure_nomad_03",
		"figure_nomad_04",
		"figure_nomad_05",
	]);
	::Const.WorldSprites.push([
		"figure_necromancer_01",
		"figure_necromancer_02",
		"figure_ghost_01",
		"figure_zombie_01",
		"figure_zombie_02",
		"figure_zombie_03",
		"figure_zombie_04",
		"figure_vampire_01",
		"figure_vampire_02",
		"figure_skeleton_01",
		"figure_skeleton_02",
		"figure_skeleton_03",
		"figure_skeleton_04",
		"figure_mummy_01",
	]);
	::Const.WorldSprites.push([
		"figure_goblin_01",
		"figure_goblin_02",
		"figure_goblin_03",
		"figure_goblin_04",
		"figure_goblin_05",
		"figure_orc_01",
		"figure_orc_02",
		"figure_orc_03",
		"figure_orc_04",
		"figure_orc_05",
		"figure_orc_06",
	]);
	::Const.WorldSprites.push([
		"figure_hexe_01",
		"figure_hexe_leader_01",
		"figure_alp_01",
		"figure_demonalp_01",
		"figure_ghoul_01",
		"figure_ghoul_02",
		"figure_skin_ghoul_01",
		"figure_skin_ghoul_02",
		"figure_golem_01",
		"figure_golem_02",
		"figure_hyena_01",
		"figure_kraken_01",
		"figure_lindwurm_01",
		"figure_stollwurm_01",
		"figure_schrat_01",
		"figure_greenwood_schrat_01",
		"figure_serpent_01",
		"figure_spider_01",
		"figure_redback_spider_01",
		"figure_unhold_01",
		"figure_unhold_02",
		"figure_unhold_03",
		"figure_rock_unhold_01",
		"figure_werewolf_01",
		"figure_white_direwolf_01",
	]);

	
	// the orc group type
	::Const.IsOrcs <- [
		this.Const.EntityType.OrcYoung,
		this.Const.EntityType.OrcBerserker,
		this.Const.EntityType.OrcWarrior,
		this.Const.EntityType.OrcWarlord,
		this.Const.EntityType.LegendOrcElite,
		this.Const.EntityType.LegendOrcBehemoth,
	];

	delete ::Woditor.createLib;
}

::Woditor.drawRoadTile <- function ( _tile )
{
	if (_tile.RoadDirections == 0 || !::Const.World.RoadBrushes.has(_tile.RoadDirections))
		return;

	if (_tile.Type == ::Const.World.TerrainType.Ocean)
		return;

	local rect = {
		X = _tile.SquareCoords.X,
		Y = _tile.SquareCoords.Y,
		W = 1,
		H = 1,
		IsEmpty = false
	};

	if (_tile.Type == ::Const.World.TerrainType.Hills && !_tile.IsOccupied)
	{
		local terrain = [];
		terrain.resize(::Const.World.TerrainType.COUNT, 0);

		for (local i = 0; i < 6; ++i)
		{
			if (!_tile.hasNextTile(i))
				continue;

			local type = _tile.getNextTile(i).Type;

			if (type != ::Const.World.TerrainType.Ocean && type != ::Const.World.TerrainType.Shore && type != ::Const.World.TerrainType.Hills && type != ::Const.World.TerrainType.Mountains)
				++terrain[type];
		}

		local best = ::Const.World.TerrainType.Plains;
		local bestNum = 0;

		foreach (i, n in terrain)
		{
			if (n > bestNum && i < ::Const.World.TerrainScript.len() && ::Const.World.TerrainScript[i] != "")
			{
				best = i;
				bestNum = n;
			}
		}

		_tile.Type = 0;
		_tile.clearAllBut(::Const.World.DetailType.Houses);
		::MapGen.get(::Const.World.TerrainScript[best]).fill(rect, null, 1);
		::MapGen.get(::Const.World.TerrainScript[best]).fill(rect, null, 2);
	}

	_tile.clear(::Const.World.DetailType.Road | ::Const.World.DetailType.Swamp | ::Const.World.DetailType.NotCompatibleWithRoad);

	if (::Const.World.TerrainScript[_tile.Type] != "")
	{
		local template = ::MapGen.get(::Const.World.TerrainScript[_tile.Type]);

		if ("onRoadPass" in template)
			template.onRoadPass(rect);
	}

	_tile.spawnDetail(::Const.World.RoadBrushes.get(_tile.RoadDirections), ::Const.World.ZLevel.Road, ::Const.World.DetailType.Road, false);
}

::Woditor.addAlliances <- function ( _faction )
{
	local allied = [::Const.FactionType.OrientalCityState, ::Const.FactionType.NobleHouse, ::Const.FactionType.Settlement];

	foreach (i, other in ::World.FactionManager.m.Factions)
	{
		if (other == null || allied.find(other.getType()) == null)
			continue;

		_faction.addAlly(i);
		other.addAlly(_faction.getID());
	}

	_faction.updatePlayerRelation();
}

::Woditor.createCityStateFaction <- function ( _name )
{
	local manager = ::World.FactionManager;
	local cityStates = manager.getFactionsOfType(::Const.FactionType.OrientalCityState);
	local banners = [12, 13, 14].filter(@(_, _b) cityStates.filter(@(_, _f) _f.getBanner() == _b).len() == 0);
	local archetype = ::MSU.Array.rand(::Const.CityStateArchetypes);
	local f = ::new("scripts/factions/city_state_faction");
	f.setID(manager.m.Factions.len());
	f.setName(_name);
	f.setTitle(::MSU.Array.rand(::Const.Strings.CityStateTitles));
	f.setMotto("\"" + ::MSU.Array.rand(archetype.Mottos) + "\"");
	f.setDescription(::buildTextFromTemplate(archetype.Description, [["citystatename", _name], ["regionname", ""]]));
	f.setBanner(banners.len() != 0 ? ::MSU.Array.rand(banners) : ::Math.rand(12, 14));
	f.addTrait(::Const.FactionTrait.OrientalCityState);
	f.setDiscovered(true);
	manager.m.Factions.push(f);
	::Woditor.addAlliances(f);
	return f;
}

::Woditor.createSettlementFaction <- function ( _settlement )
{
	local manager = ::World.FactionManager;
	local f = ::new("scripts/factions/settlement_faction");
	f.setID(manager.m.Factions.len());
	f.setName(_settlement.getName());
	f.setDescription(_settlement.getDescription());
	f.setBanner(11);
	f.setDiscovered(true);
	manager.m.Factions.push(f);
	f.addTrait(::Const.FactionTrait.Settlement);
	f.addSettlement(_settlement, false);
	f.addAlly(1);
	f.addAlly(2);
	::Woditor.addAlliances(f);
	return f;
}

::Woditor.getNearestNobleHouse <- function ( _tile )
{
	local houses = ::World.FactionManager.getFactionsOfType(::Const.FactionType.NobleHouse);
	local best = 9999;
	local nearest = null;

	foreach (house in houses)
	{
		foreach (s in house.m.Settlements)
		{
			local d = s.getTile().getDistanceTo(_tile);

			if (d < best)
			{
				best = d;
				nearest = house;
			}
		}
	}

	return nearest != null ? nearest : ::MSU.Array.rand(houses);
}

::Woditor.assignFactions <- function ( _settlement )
{
	local manager = ::World.FactionManager;
	local factions = _settlement.getFactions();

	for (local i = factions.len() - 1; i >= 0; --i)
	{
		if (factions[i] >= manager.m.Factions.len() || manager.getFaction(factions[i]) == null)
			factions.remove(i);
	}

	if (::isKindOf(_settlement, "city_state"))
	{
		if (::MSU.isNull(_settlement.getOwner()))
			::Woditor.createCityStateFaction(_settlement.getName()).addSettlement(_settlement);

		return;
	}

	// the village's own faction has to be added before the noble house, like the map generator does
	if (!_settlement.isMilitary() && _settlement.getFactionOfType(::Const.FactionType.Settlement) == null)
		::Woditor.createSettlementFaction(_settlement);

	if (::MSU.isNull(_settlement.getOwner()))
		::Woditor.getNearestNobleHouse(_settlement.getTile()).addSettlement(_settlement);
}

::Woditor.repairSettlements <- function ()
{
	foreach (settlement in ::World.EntityManager.getSettlements())
	{
		if (settlement.getFlags().get("IsMainBase") || ::isKindOf(settlement, "stronghold_player_base"))
			continue;

		::Woditor.assignFactions(settlement);
	}
}
