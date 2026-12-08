// prevent the mod from letting player without Fangshire DLC to spawn one
if (!::Const.DLC.Fangshire)
	::Const.Invalid.Items.push("scripts/items/helmets/legendary/fangshire");


::ModItemSpawner.queryItemUIData <- function( _reset = false )
{
	if (!_reset && ::ModItemSpawner.Items.len() > 0) 
		return;

	if (!_reset)
		::logInfo("Mod Item Spawner - Processing item UI data...");
	else {
		::ModItemSpawner.Items.clear();
		::logInfo("Mod Item Spawner - Recompiling item UI data...");
	}

	for (local i = 0; i < ::ModItemSpawner.ItemFilterMax; ++i)
	{
		::ModItemSpawner.Items.push([]);
	}

	local prefix = "scripts/items/";
	local items = ::IO.enumerateFiles(prefix);

	foreach ( script in items )
	{
		::ModItemSpawner.ItemScripts.push(script);
		::ModItemSpawner.ItemScriptsShorten.push(script.slice(prefix.len()));

		if (::Const.Invalid.Items.find(script) != null) continue;

		if (::ModItemSpawner.Is_Legends_Exist && 
			(::MSU.String.startsWith(script, "scripts/items/armor/")
				|| ::MSU.String.startsWith(script, "scripts/items/helmets/")
				|| ::MSU.String.startsWith(script, "scripts/items/armor_upgrades/")
			)
		)
			continue; // to remove non-layered armor if legends mod exists

		local _item = ::new(script);

		if (_item.getID().len() == 0) continue; // items with a blank ID are usually an extended or root class of item (such as accessory.nut, weapon.nut, etc)

		if (_item.getIcon() == null || _item.getIcon() == "") continue; // items without an inventory icon are usually for non-player only (such as golbin armors, orc armors)

		if (::ModItemSpawner.ItemImages.find(_item.getIcon()) == null) continue; // check whether the inventory icon of the item indeed exists or not

		if (_item.m.Name.len() == 0) { // item without a name by default can be a named item or something only for non-player
			if (!_item.isItemType(::Const.Items.ItemType.Named))
				continue;
			
			_item.setName(_item.createRandomName()); // if the item is a named item, generate it a name. Unfortunately, named items don't have a "default name". So it either has no name or only the random generated name
		}

		// add the item into a debug stash
		::ModItemSpawner.Stash.add(_item);
	}

	::ModItemSpawner.Stash.sort(); // easy way to sort all items

	foreach (_item in ::ModItemSpawner.Stash.m.Items)
	{
		// start convert all valid items into data
		local exclude = [], isNamed = _item.isItemType(::Const.Items.ItemType.Named);
		local layer = ::ModItemSpawner.Is_Legends_Exist ? ::ModItemSpawner.getLayerImage(_item) : "";

		local data = {
			Index = null,
			ID = _item.m.ID,
			Name = _item.m.Name,
			Description = _item.m.Description,
			ShowAmount = _item.isAmountShown(),
			Amount = _item.getAmountString(),
			AmountColor = _item.getAmountColor(),
			ImagePath = "ui/items/" + _item.m.Icon,
			LayerImagePath = layer,
			ImageOverlayPath = [layer],
			CanChangeName = ::ModItemSpawner.canChangeName(_item),
			CanChangeAmount = _item.isItemType(::Const.Items.ItemType.Supply) || _item.isItemType(::Const.Items.ItemType.Food),
			CanChangeStats = isNamed,
			ClassName = _item.ClassNameHash,
			Script = ::IO.scriptFilenameByHash(_item.ClassNameHash),
			EffectIcon = ::ModItemSpawner.getEffectIcon(_item),
			Owner = ::ModItemSpawner.Stash.getID(),
		};

		if (isNamed && ::ModItemSpawner.Is_Legends_Exist) {
			data.Attribute <- {};
			foreach (key in ::ModItemSpawner.getRollableStats(_item))
			{
				data.Attribute[key] <- "-";
			}
		}
		else if (isNamed) {
			local isShield = _item.isItemType(::Const.Items.ItemType.Shield);
			local isMelee = _item.isItemType(::Const.Items.ItemType.MeleeWeapon);
			local isRanged = _item.isItemType(::Const.Items.ItemType.RangedWeapon);

			switch (true)
			{
			case isShield:
				data.Attribute <- {
					MeleeDefense = "-",
					RangedDefense = "-",
					FatigueOnSkillUse = "-",
				};
				break;

			case isMelee:
				data.Attribute <- {
					RegularDamage = "-",
					RegularDamageMax = "-",
					ArmorDamageMult = "-",
					DirectDamageAdd = "-",
					ShieldDamage = "-",
					ChanceToHitHead = "-",
					FatigueOnSkillUse = "-",
				};
				break;

			case isRanged:
				data.Attribute <- {
					RegularDamage = "-",
					RegularDamageMax = "-",
					ArmorDamageMult = "-",
					DirectDamageAdd = "-",
					ChanceToHitHead = "-",
					FatigueOnSkillUse = "-",
					AdditionalAccuracy = "-",
				};

				if (_item.isItemType(::Const.Items.ItemType.Ammo))
					data.Attribute.AmmoMax <- "-";
				
				break;
		
			default:
				data.Attribute <- {};
			}

			data.Attribute.ConditionMax <- "-";
			data.Attribute.StaminaModifier <- "-";
		}
		else {
			data.Attribute <- null;
		}

		foreach (key in ::ModItemSpawner.ItemFilterKey) // distribute data to premade filter slots
		{
			local filter = ::ModItemSpawner.ItemFilter[key];

			if (key == "All")
				::ModItemSpawner.Items[filter].push(data);
			else if (key == "Misc") {
				if (!((_item.m.ItemType & ::Const.Items.ItemType.Misc) == _item.m.ItemType))
					continue;

				::ModItemSpawner.Items[filter].push(data);
			}
			else if (_item.isItemType(::Const.Items.ItemType[key]) && exclude.find(filter) == null) {
				::ModItemSpawner.Items[filter].push(data);
				exclude.push(filter);
			}
		}
	}

	::logInfo("Mod Item Spawner - Finished processing item UI data...");
};