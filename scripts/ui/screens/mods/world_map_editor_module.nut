this.world_map_editor_module <- this.inherit("scripts/ui/screens/ui_module", {
	m = {
		PopupDialogVisible = false,
		SeletedWorldEntityID = null,
		SpawnData = null,
		Mode = 0,
	},
	function create()
	{
		this.m.Mode = 0;
		this.m.SpawnData = null;
		this.m.PopupDialogVisible = false;
		this.m.ID = "WorldMapEditorModule";
		this.ui_module.create();
	}

	function destroy()
	{
		this.ui_module.destroy();
		this.m.PopupDialogVisible = false;
		this.m.SpawnData = null;
		this.m.Mode = 0;
	}

	function isAnimating()
	{
		if (this.m.Animating != null)
		{
			return this.m.Animating == true || this.m.PopupDialogVisible == true;
		}
		else
		{
			return false;
		}
	}

	function isSelectedEntity()
	{
		return this.m.SeletedWorldEntityID != null;
	}

	function isSpawningMode()
	{
		return this.m.SpawnData != null;
	}

	function show( _withSlideAnimation = true )
	{
		if (!this.isVisible() && !this.isAnimating())
		{
			this.m.PopupDialogVisible = false;
			this.m.JSHandle.asyncCall("show", this.queryLoad());
			::World.Assets.setConsumingAssets(false);
			::World.State.getPlayer().setAttackable(false);
			::World.setFogOfWar(false);
		}
	}

	function hide( _withSlideAnimation = true )
	{
		if (this.isVisible() && !this.isAnimating())
		{
			this.m.PopupDialogVisible = false;
			this.m.JSHandle.asyncCall("hide", _withSlideAnimation);
			::World.Assets.setConsumingAssets(true);
			::World.State.getPlayer().setAttackable(true);
			::World.setFogOfWar(true);
		}
	}

	function onPopupDialogIsVisible( _data )
	{
		this.m.PopupDialogVisible = _data[0];
	}

	function queryLoad()
	{
		local result = {};
		result.Settlements <- clone ::Woditor.Settlements.All;
		result.AttachedLocations <- ::Woditor.Helper.convertAttachedLocationEntriesToUIData();
		result.Locations <- ::Woditor.Helper.convertLocationEntriesToUIData();
		result.Units <- ::Woditor.Helper.convertPartiesEntriesToUIData();
		return result;
	}

	function getSelectedEntity()
	{
		return ::World.getEntityByID(this.m.SeletedWorldEntityID);
	}

	function onRemoveSpawnSelection()
	{
		this.m.Mode = 0;
		this.m.SpawnData = null;
	}

	function onChangeSpawnSelection( _data )
	{
		this.m.Mode = 2;
		this.m.SpawnData = _data[0];
		this.m.SpawnData.EntityType <- _data[1];
		this.m.SeletedWorldEntityID = null;
	}

	function onShowWorldEntityOnMap( _id )
	{
		local world_entity = ::World.getEntityByID(_id);
		if (world_entity == null) return;
		local tile = world_entity.getTile();
		world_entity.setDiscovered(true);
		::World.uncoverFogOfWar(tile.Pos, 500.0);
		::World.getCamera().Zoom = 1.0;
		::World.getCamera().setPos(tile.Pos);
	}

	function select( _worldEntity )
	{
		if (_worldEntity.getID() == ::World.State.getPlayer().getID()) return;

		this.onRemoveSpawnSelection();
		this.m.SeletedWorldEntityID = _worldEntity.getID();
		this.m.JSHandle.asyncCall("selectWorldEntity", {
			ID = _worldEntity.getID(),
			Name = _worldEntity.getName(),
			ImagePath = _worldEntity.getUIImagePath()
		});
	}

	function discard()
	{
		local world_entity = ::World.getEntityByID(this.m.SeletedWorldEntityID);
		if (world_entity == null) return;

		if (world_entity.isLocation())
		{
			if (world_entity.isLocationType(::Const.World.LocationType.Settlement))
			{
				foreach (i, h in world_entity.m.HousesTiles)
				{
					local tile = ::World.getTileSquare(h.X, h.Y);
					tile.clear(::Const.World.DetailType.Houses);
					tile.IsOccupied = false;
				}

				foreach( loc in world_entity.m.AttachedLocations )
				{
					loc.setSettlement(null);
					loc.die();
				}

				world_entity.m.HousesTiles = [];
				world_entity.m.AttachedLocations = [];
			}

			world_entity.die();
		}
		else if (world_entity.isParty())
		{
			world_entity.onCombatLost();
		}

		this.m.SeletedWorldEntityID = null;
		this.m.JSHandle.asyncCall("deselectWorldEntity", null);
	}

	function move( _tile )
	{
		local world_entity = ::World.getEntityByID(this.m.SeletedWorldEntityID);
		if (world_entity == null) return;

		world_entity.setPos(_tile.Pos);
	}

	function spawn( _tile )
	{
		if (this.m.SpawnData == null) return;

		if (_tile.IsOccupied) return;

		if (_tile.Type == ::Const.World.TerrainType.Impassable) return;

		if (_tile.Type == ::Const.World.TerrainType.Ocean) return;

		switch (this.m.SpawnData.EntityType)
		{
		case 0:
			this.spawnSettlement(_tile, this.m.SpawnData);
			break;
	
		case 1:
			this.spawnAttachedLocation(_tile, this.m.SpawnData);
			break;

		case 2:
			this.spawnLocation(_tile, this.m.SpawnData);
			break;

		case 3:
			this.spawnUnit(_tile, this.m.SpawnData);
			break;
		}
	}

	function spawnUnit(_tile, _data)
	{
		local factions = ::World.FactionManager.getFactionsOfType(::MSU.Array.rand(_data.FactionType));
		local faction = ::MSU.Array.rand(factions);
		local party = faction.spawnEntity(_tile, _data.Name, false, ::Const.World.Spawn[_data.Key], ::Math.rand(80, 120) * this.getScaledDifficultyMult() * this.getReputationToDifficultyLightMult());
		local roam = ::new("scripts/ai/world/orders/roam_order");
		roam.setAllTerrainAvailable();
		party.getController().addOrder(roam);
	}

	function spawnLocation(_tile, _data)
	{
		local location = ::World.spawnLocation("scripts/entity/world/locations/" + _data.Script, _tile.Coords);
		location.onSpawned();
		location.setDiscovered(true);
		::World.uncoverFogOfWar(_tile.Pos, 2100);

		if (_data.FactionType != null)
		{
			::World.FactionManager.getFactionOfType(_data.FactionType).addSettlement(location, false);
		}
	}

	function spawnAttachedLocation(_tile, _data)
	{
		local best = 9999;
		local bestSettlement;
		local attachment = ::World.spawnLocation(_data.Script, _tile.Coords);

		foreach (s in ::World.EntityManager.getSettlements())
		{
			local d = s.getTile().getDistanceTo(_tile);

			if (d < best)
			{
				best = d;
				bestSettlement = s;
			}
		}

		attachment.setSettlement(bestSettlement);

		if (attachment.onBuild())
		{
			attachment.setDiscovered(true);
			::World.uncoverFogOfWar(_tile.Pos, 2100);
			bestSettlement.m.AttachedLocations.push(attachment);
			return;
		}
		
		attachment.die();
	}

	function spawnSettlement(_tile, _data)
	{
		local script;

		if (_data.IsSouthern)
		{
			script = ::MSU.Array.rand(::Woditor.Settlements.CityState);
		}
		else if (!_data.IsVillage)
		{
			script = ::MSU.Array.rand(::Woditor.Settlements.Fort[_data.Size]);
		}
		else
		{
			script = ::MSU.Array.rand(::Woditor.Settlements.Village[_data.Size]);
		}

		local best = 9999;
		local bestFaction;
		local factions = _data.IsSouthern ? [] : ::World.FactionManager.getFactionsOfType(::Const.FactionType.NobleHouse);
		local settlement = ::World.spawnLocation(script, _tile.Coords);

		// the Legends northern settlements get their size, name and sprites from this
		if (!_data.IsSouthern)
			settlement.setSize(_data.Size + 1);

		settlement.setDiscovered(true);
		::World.uncoverFogOfWar(_tile.Pos, 2100);

		foreach (f in factions)
		{
			foreach( s in f.m.Settlements )
			{
				local d = s.getTile().getDistanceTo(_tile);

				if (d < best)
				{
					best = d;
					bestFaction = f;
				}
			}
		}

		if (_data.IsSouthern)
		{
			local used = ::World.EntityManager.getSettlements().map(@(_s) _s.getName());
			local names = ::Const.Strings.CityStateNames.filter(@(_, _n) used.find(_n) == null);
			if (names.len() != 0)
				settlement.setName(::MSU.Array.rand(names));

			bestFaction = this.createCityStateFaction(settlement.getName());
		}
		else if (bestFaction == null)
		{
			bestFaction = ::MSU.Array.rand(::World.FactionManager.getFactionsOfType(::Const.FactionType.NobleHouse));	
		}

		// every village is its own faction too, and it has to be added before the noble house like the map generator does
		if (!_data.IsSouthern && _data.IsVillage)
			this.createSettlementFaction(settlement);

		bestFaction.addSettlement(settlement);

		this.buildSettlement(settlement);

		// in case the settlement script didn't add them itself
		if (_data.IsSouthern)
		{
			if (!settlement.hasBuilding("building.crowd")) settlement.addBuilding(::new("scripts/entity/world/settlements/buildings/crowd_oriental_building"), 5);
			if (!settlement.hasBuilding("building.marketplace")) settlement.addBuilding(::new("scripts/entity/world/settlements/buildings/marketplace_oriental_building"), 2);
			return;
		}

		if (!settlement.hasBuilding("building.crowd")) settlement.addBuilding(::new("scripts/entity/world/settlements/buildings/crowd_building"), 5);
		if (!settlement.hasBuilding("building.marketplace")) settlement.addBuilding(::new("scripts/entity/world/settlements/buildings/marketplace_building"), 2);
	}

	function createCityStateFaction( _name )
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
		this.addAlliances(f);
		return f;
	}

	function createSettlementFaction( _settlement )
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
		this.addAlliances(f);
		return f;
	}

	function addAlliances( _faction )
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

	// builds the settlement the way the map generator does (port, its usual buildings, houses and resources)
	function buildSettlement( _settlement )
	{
		_settlement.updateProperties(); // works out if it is coastal, for the port

		local shoreBrushes = ::Const.World.ShoreBrushes;
		local getShoreBrush = shoreBrushes.get;
		shoreBrushes.get = function( _d )
		{
			if ("b" + _d in this)
				return this.rawget("b" + _d);

			local countBits = function( _n )
			{
				local c = 0;
				for (; _n != 0; _n = _n >> 1) c += _n & 1;
				return c;
			};
			local best = null;
			local bestScore = -9999;

			foreach (key, brush in this)
			{
				if (typeof brush != "string")
					continue;

				local mask = key.slice(1).tointeger();
				local score = countBits(mask & _d) * 2 - countBits(mask ^ _d);

				if (score > bestScore)
				{
					bestScore = score;
					best = brush;
				}
			}

			return best != null ? best : "shore_n";
		};

		local myTile = _settlement.getTile();
		local roads = [];
		local reserved = [];

		for (local x = myTile.SquareCoords.X - 4; x <= myTile.SquareCoords.X + 4; ++x)
		{
			for (local y = myTile.SquareCoords.Y - 4; y <= myTile.SquareCoords.Y + 4; ++y)
			{
				if (!::World.isValidTileSquare(x, y))
					continue;

				local tile = ::World.getTileSquare(x, y);

				if (tile.RoadDirections != 0)
					roads.push({Tile = tile, Directions = tile.RoadDirections});
			}
		}

		for (local i = 0; i < 6; ++i)
		{
			if (!myTile.hasNextTile(i))
				continue;

			local tile = myTile.getNextTile(i);

			if (tile.HasRoad && !tile.IsOccupied)
			{
				tile.IsOccupied = true;
				reserved.push(tile);
			}
		}

		_settlement.buildAttachedLocation <- function( ... ) { return null; };
		try
		{
			_settlement.build();
		}
		catch (error)
		{
			::logError("World Editor: failed to build the buildings of " + _settlement.getName() + ": " + error);
		}
		delete _settlement.buildAttachedLocation;
		shoreBrushes.get = getShoreBrush;

		foreach (tile in reserved)
		{
			tile.IsOccupied = false;
		}

		foreach (road in roads)
		{
			local tile = road.Tile;
			tile.RoadDirections = road.Directions;
			::Woditor.drawRoadTile(tile);
		}

		if (_settlement.hasBuilding("building.port"))
		{
			foreach (location in _settlement.getAttachedLocations())
			{
				if (location.getID() == "attached_location.harbor")
					return;
			}

			local max = _settlement.m.AttachedLocationsMax;
			local harbor = _settlement.buildAttachedLocation(1, "scripts/entity/world/attached_location/harbor_location", [
				::Const.World.TerrainType.Shore
			], [
				::Const.World.TerrainType.Ocean,
				::Const.World.TerrainType.Shore
			], -1, false, false, true);
			// a forced build leaves the limit at the current number of attached locations
			_settlement.m.AttachedLocationsMax = ::Math.max(max, _settlement.getAttachedLocations().len());

			// the faction was assigned before the harbor existed
			if (harbor != null)
				harbor.setFaction(_settlement.getFaction());
		}
	}

	function getScaledDifficultyMult()
	{
		local s = ::Math.maxf(0.5, 0.6 * ::Math.pow(0.01 * ::World.State.getPlayer().getStrength(), 0.9));
		local d = ::Math.minf(4.0, s + ::Math.minf(1.0, ::World.getTime().Days * 0.01));
		return d * ::Const.Difficulty.EnemyMult[::World.Assets.getCombatDifficulty()];
	}

	function getReputationToDifficultyLightMult()
	{
		local d = 1.0 + ::Math.minf(2.0, ::World.getTime().Days * 0.014) - 0.1;
		return d * ::Const.Difficulty.EnemyMult[::World.Assets.getCombatDifficulty()];
	}

});

