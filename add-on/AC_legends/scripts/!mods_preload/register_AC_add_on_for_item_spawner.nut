// register the addon
::ModItemSpawnerAddonAC <- ::Hooks.register("mod_AC_add_on_item_spawner", "1.1.5-addon", "Item Spawner Addon: Accessory Companions");
// mods need to run this mod
::ModItemSpawnerAddonAC.require(["mod_item_spawner", "mod_ACU"]);

// this queue is to load the mod
::ModItemSpawnerAddonAC.queue([">mod_msu", ">mod_item_spawner"], function() {
	local isLegendExist = ::Hooks.hasMod("mod_legends");
	// hook this
	local queryItemUIData = ::ModItemSpawner.queryItemUIData;
	::ModItemSpawner.queryItemUIData = function()
	{
		if (::ModItemSpawner.Items.len() > 0) return;

		queryItemUIData();

		foreach ( _array in ::ModItemSpawner.Items)
		{
			foreach ( entry in _array )
			{
				entry.AC_Type <- -1;
			}
		}

		local excluded = [
			"accessory.wardog",
			"accessory.armored_wardog",
			"accessory.heavily_armored_wardog",
			"accessory.warhound",
			"accessory.armored_warhound",
			"accessory.heavily_armored_warhound",
			"accessory.warwolf",
		];

		if (isLegendExist) {
			excluded.extend([
				"accessory.legend_warbear",
				"accessory.legend_white_warwolf"
			]);
		}

		foreach (i, pet in ::Const.Companions.Library)
		{
			if (excluded.find(pet.ID) != null) continue;

			local e = ::new("scripts/items/accessory/wardog_item");
			e.setType(pet.Type);
			::ModItemSpawner.Stash.add(e);

			local data = {
				Index = null,
				ID = pet.ID,
				Name = pet.Name(),
				Description = pet.Description,
				ShowAmount = e.isAmountShown(),
				Amount = e.getAmountString(),
				AmountColor = e.getAmountColor(),
				ImagePath = "ui/items/" + pet.IconLeashed(pet.Variant()),
				LayerImagePath = "",
				ImageOverlayPath = [""],
				CanChangeName = true,
				CanChangeAmount = false,
				CanChangeStats = false,
				ClassName = e.ClassNameHash,
				Script = "scripts/items/accessory/wardog_item",
				Owner = ::ModItemSpawner.Stash.getID(),
				AC_Type = pet.Type,
				Attribute = null
			};

			::ModItemSpawner.Items[::ModItemSpawner.ItemFilter.All].push(data);
			::ModItemSpawner.Items[::ModItemSpawner.ItemFilter.Accessory].push(data);
		}

		::ModItemSpawner.Stash.sort();
	};

	::ModItemSpawnerAddonAC.hook("scripts/mods/mod_item_spawner_data_helper", function(q) {
		q.convertItemToUIData = @(__original) function( _item, _owner )
		{
			local result = __original(_item, _owner);
			result.AC_Type <- -1;
			return result;
		}
	});

	::ModItemSpawnerAddonAC.hook("scripts/ui/screens/mods/mod_world_item_spawner_screen", function(q) {
		q.onAfterAddedItemToStash = @(__original) function( _item, _data )
		{
			__original(_item, _data);

			if (_data.AC_Type > -1) {
				_item.setType(_data.AC_Type);

				if (isLegendExist) {
					_item.giverandXP();
					_item.updateCompanion();
				}
			}
		}
	});
});
