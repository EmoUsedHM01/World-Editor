this.mod_world_item_spawner_screen <- ::inherit("scripts/mods/msu/ui_screen", {
	m = {
		ID = "ModItemSpawnerScreen",
	},
	function getJSHandle()
	{
		return m.JSHandle;
	}

	function onCloseButtonPressed()
	{
		if (m.OnClosePressedListener != null)
			m.OnClosePressedListener();
	}

	function convertToUIData()
	{
		return ::ModItemSpawner.Helper.convertPlayerStashToUIData();
	}

	function onSeachItemBy( _data )
	{
		return ::ModItemSpawner.SearchItems(_data[0], _data[1]);
	}

	function onShowAllItems( _filter )
	{
		return ::ModItemSpawner.Items[_filter];
	}

	function onDeleteAllStashItems()
	{
		::World.Assets.getStash().clear();	
	}

	function onSortStashItems( _idk )
	{
		return ::ModItemSpawner.Helper.convertPlayerStashToUIData(true);
	}

	function onRepairAllStashItems( _idk )
	{
		foreach (_item in ::World.Assets.getStash().m.Items)
		{
			if (_item == null) continue;

			if (isEquippableArmor(_item)) {
				_item.setArmor(_item.getArmorMax());
				continue;
			}
			
			_item.setCondition(_item.getConditionMax());
		}

		return ::ModItemSpawner.Helper.convertPlayerStashToUIData();
	}

	function onRestockAllStashItems( _idk )
	{
		foreach (i, _item in ::World.Assets.getStash().m.Items)
		{
			if (_item == null) 
				continue;

			if (!_item.isItemType(::Const.Items.ItemType.Supply) && !_item.isItemType(::Const.Items.ItemType.Food))
				continue;

			if (_item.m.Amount >= ::ModItemSpawner.MaxItemCountRestock)
				continue;

			_item.setAmount(::ModItemSpawner.MaxItemCountRestock);

			if (_item.isItemType(::Const.Items.ItemType.Food))
				_item.m.BestBefore = ::Time.getVirtualTimeF() + _item.m.GoodForDays * ::World.getTime().SecondsPerDay;
		}

		return ::ModItemSpawner.Helper.convertPlayerStashToUIData();
	}

	function onAddItemToStash( _data )
	{
		local itemScript = ::IO.scriptFilenameByHash(_data[0].ClassName), isDuplicate = _data[0].Index != null, stash = ::World.Assets.getStash();
		local sourceItem = isDuplicate ? stash.getItemAtIndex(_data[0].Index).item : null;
		local metaData = isDuplicate ? getItemSerMetaData(sourceItem) : null;
		local item = ::new(itemScript), items = [], result = [];

		// add the default item
		items.push(item);

		if (_data[1] > 1) {
			if (!_data[0].CanChangeAmount) {
				for (local i = 1; i < _data[1]; ++i)
				{
					items.push(::new(itemScript));
				}
			}
			else if (_data[4]) {
				item.setAmount(_data[1]);
			}
		}

		foreach (_item in items)
		{
			local add = stash.add(_item);

			if (add == null) // only happen when stash is full
				break;

			if (isDuplicate)
				duplicateItem(_item, sourceItem, metaData);
			else {
				if (_data[0].CanChangeName && _data[2].len() > 0 && _data[5].len() > 0 && _data[5] != _data[2])
					_item.setName(_data[2]);

				if (_data[3].len() > 0) {
					foreach (key, v in _data[3])
					{
						assignNewStatsToItem(key, v, _item);
					}
				}
			}

			onAfterAddedItemToStash(_item, _data[0]);
			local entry = ::ModItemSpawner.Helper.convertItemToUIData(_item, stash.getID());
			entry.Attribute = ::ModItemSpawner.Helper.getAdditionInfoFromItem(_item);
			entry.Index <- add;
			result.push(entry);
		}

		return result;
	}

	// unuse but i think this one would be useful for other modders if they want to hook into this screen
	function onAfterAddedItemToStash( _item, _data )
	{
	}

	function onCheckScriptInputThenAddItem( _script )
	{
		local isValidShorten = ::ModItemSpawner.ItemScriptsShorten.find(_script) != null;
		local isValid = isValidShorten || ::ModItemSpawner.ItemScripts.find(_script) != null;

		if (!isValid) return false;
		
		local item = ::new((isValidShorten ? "scripts/items/" : "") + _script);
		local add = ::World.Assets.getStash().add(item);

		if (add == null) return true;

		local result = ::ModItemSpawner.Helper.convertItemToUIData(item, ::World.Assets.getStash().getID());
		result.Attribute = ::ModItemSpawner.Helper.getAdditionInfoFromItem(item);
		result.Index <- add;
		return result;
	}

	function onRemoveItemFromStash( _index )
	{
		::World.Assets.getStash().removeByIndex(_index);
	}

	function onChangeAmountOfItem( _data )
	{
		::World.Assets.getStash().getItemAtIndex(_data[0]).item.setAmount(_data[1]);
	}

	function onChangeNameOfItem( _data )
	{
		::World.Assets.getStash().getItemAtIndex(_data[0]).item.setName(_data[1]);
	}

	function onChangeAttributeOfItem( _data )
	{
		local _item = ::World.Assets.getStash().getItemAtIndex(_data[0]).item;

		if (!assignNewStatsToItem(_data[1], _data[2], _item))
			return;

		local result = ::ModItemSpawner.Helper.convertItemToUIData(_item, ::World.Assets.getStash().getID());
		result.Attribute = ::ModItemSpawner.Helper.getAdditionInfoFromItem(_item);
		result.Index <- _data[0];
		m.JSHandle.asyncCall("updateStashItem", result);
	}

	function onRerollStats( _index )
	{
		local item = ::World.Assets.getStash().removeByIndex(_index);
		local metaData = getItemSerMetaData(item), newItem = ::new(::IO.scriptFilenameByHash(item.ClassNameHash));
		local newStats = ::ModItemSpawner.Helper.getAdditionInfoFromItem(newItem);
		local newEffectIdx = ::ModItemSpawner.getField(newItem, "PossibleEffectIdx", null);

		duplicateItem(newItem, item, metaData, true); // clone the item

		foreach (key, value in newStats) // apply the new reroll stats
		{
			assignNewStatsToItem(key, value, newItem);
		}

		if (newEffectIdx != null) // which special effect was rolled
			newItem.m.PossibleEffectIdx = newEffectIdx;

		::World.Assets.getStash().insert(newItem, _index); // basically a switcheroo
		local result = ::ModItemSpawner.Helper.convertItemToUIData(newItem, ::World.Assets.getStash().getID());
		result.Attribute = newStats;
		result.Index <- _index;
		return result;
	}

	function assignNewStatsToItem( _key, _v, _item )
	{
		switch (_key)
		{
		case "ConditionMax":
			_item.m.ConditionMax = _v;
			_item.setCondition(_v);
			break;

		case "AmmoMax":
			_item.m.AmmoMax = _v;
			_item.m.Ammo = _v;
			break;
	
		case "DirectDamageAdd":
		case "ArmorDamageMult":
		case "BraveryMult":
			_item.m[_key] = _v * 0.01;
			break;

		case "DirectDamageModifier":
			_item.m.DirectDamageModifier = -_v * 1.0;
			break;

		// a named weapon's special effect, 0 removes it
		case "EffectBonus":
			local effects = ::ModItemSpawner.getField(_item, "PossibleEffects", null);
			if (typeof effects != "array" || effects.len() == 0)
				return false;

			_item.m.EffectChanceOrBonus = _v;
			if (_v <= 0)
				_item.m.PossibleEffectIdx = -1;
			else if (_item.m.PossibleEffectIdx < 0)
				_item.m.PossibleEffectIdx = 0;
			break;

		/*
		case "StaminaModifier":
		case "MeleeDefense":
		case "RangedDefense":
		case "FatigueOnSkillUse":
		case "RegularDamage":
		case "RegularDamageMax":
		case "ShieldDamage":
		case "ChanceToHitHead":
		case "AdditionalAccuracy":
		*/

		default:
			_item.m[_key] = _v;
		}

		return true;
	}

	function getItemSerMetaData( _item )
	{
		if (_item == null) return null;

		local data = ::MSU.Class.SerializationData();
		_item.onSerialize(data.getSerializationEmulator());
		return data;
	}
	
	function duplicateItem( _cloneItem, _sourceItem, _metaData, _keepMagicNumber = false, _isUpdateAppearance = false )
	{
		if (_metaData == null) return;

		local magicNumber = _cloneItem.m.MagicNumber;
		_cloneItem.onDeserialize(_metaData.getDeserializationEmulator()); // most of the time at the end of onDeserialize, "updateVariant" should be called already
		
		if (!_keepMagicNumber)
			_cloneItem.m.MagicNumber = magicNumber; // don't clone this value lol

		if (_isUpdateAppearance)
			_cloneItem.updateVariant();

		/* outdated part of this function, will switch to utilize the serialization function when MSU fully supports it
		local properties = _sourceItem.m;
		local exclude = ["OldID", "MagicNumber"];
		do
		{
			foreach (key, _v in properties)
			{
				if (exclude.find(key) != null) continue;

				switch (typeof _v)
				{
				case "instance":
				case "object":
					break;

				case "table":
					if (key == "Upgrade")
					{
						_cloneItem.m.Upgrade = ::new(::IO.scriptFilenameByHash(_v.ClassNameHash));
						_cloneItem.m.Upgrade.setArmor(_cloneItem);
						exclude.push(key);
					}
					break;

				case "array":
					if (key == "Upgrades")
					{
						foreach (i, u in _v)
						{
							if (u != null) 
							{
								local item = ::new(::IO.scriptFilenameByHash(u.ClassNameHash));
								duplicateItem(item, u, false);
								_cloneItem.m.Upgrades[i] = item;
								_cloneItem.m.Upgrades[i].setArmor(_cloneItem);
							}
						}
						exclude.push(key);
					}
					break;
			
				default:
					_cloneItem.m[key] = _v;
					exclude.push(key);
				}
			}

			properties = properties.getdelegate();
		}
		while(properties != null)*/
	}

	function isEquippableArmor( _item )
	{
		if (::isKindOf(_item, "armor")) return true;
		else if (::isKindOf(_item, "helmet")) return true;
		else return false;
	}

});

