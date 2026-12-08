this.mod_item_spawner_data_helper <- {
	m = {},
	function convertItemToUIData( _item, _owner )
	{
		local result = {};
		result.Owner <- _owner;
		result.Name <- _item.m.Name;
		result.ID <- _item.getInstanceID();
		result.ShowAmount <- _item.isAmountShown();
		result.Amount <- _item.getAmountString();
		result.AmountColor <- _item.getAmountColor();
		result.ImagePath <- "ui/items/" + _item.m.Icon;
		result.ImageOverlayPath <- ::ModItemSpawner.Is_Legends_Exist ? _item.getIconOverlay() : [""];
		result.CanChangeName <- ::ModItemSpawner.canChangeName(_item);
		result.CanChangeAmount <- _item.isItemType(::Const.Items.ItemType.Supply) || _item.isItemType(::Const.Items.ItemType.Food);
		result.CanChangeStats <- _item.isItemType(::Const.Items.ItemType.Named);
		result.ClassName <- _item.ClassNameHash;
		result.EffectIcon <- ::ModItemSpawner.getEffectIcon(_item);
		result.Attribute <- null;
		return result;
	}

	function getAdditionInfoFromItem( _item )
	{
		local result = {};

		if (::ModItemSpawner.Is_Legends_Exist)
		{
			foreach (key in ::ModItemSpawner.getRollableStats(_item))
			{
				result[key] <- ::ModItemSpawner.getStatValue(_item, key);
			}
			return result;
		}

		if (_item.isItemType(::Const.Items.ItemType.Named))
		{
			switch (true)
			{
			case _item.isItemType(::Const.Items.ItemType.Shield):
				result.MeleeDefense <- _item.m.MeleeDefense;
				result.RangedDefense <- _item.m.RangedDefense;
				result.FatigueOnSkillUse <- _item.m.FatigueOnSkillUse;
				break;

			case _item.isItemType(::Const.Items.ItemType.MeleeWeapon):
				result.RegularDamage <- _item.m.RegularDamage;
				result.RegularDamageMax <- _item.m.RegularDamageMax;
				result.ArmorDamageMult <- ::Math.round(_item.m.ArmorDamageMult * 100);
				result.DirectDamageAdd <- ::Math.round(_item.m.DirectDamageAdd * 100);
				result.ShieldDamage <- _item.m.ShieldDamage;
				result.ChanceToHitHead <- _item.m.ChanceToHitHead;
				result.FatigueOnSkillUse <- _item.m.FatigueOnSkillUse;
				break;

			case _item.isItemType(::Const.Items.ItemType.RangedWeapon):
				result.RegularDamage <- _item.m.RegularDamage;
				result.RegularDamageMax <- _item.m.RegularDamageMax;
				result.ArmorDamageMult <- ::Math.round(_item.m.ArmorDamageMult * 100);
				result.DirectDamageAdd <- ::Math.round(_item.m.DirectDamageAdd * 100);
				result.ChanceToHitHead <- _item.m.ChanceToHitHead;
				result.FatigueOnSkillUse <- _item.m.FatigueOnSkillUse;
				result.AdditionalAccuracy <- _item.m.AdditionalAccuracy;
				break;
		
			default:
				//result = {};
			}

			if (_item.isItemType(::Const.Items.ItemType.Ammo)) 
				result.AmmoMax <- _item.m.AmmoMax;

			result.ConditionMax <- _item.getConditionMax();
			result.StaminaModifier <- _item.m.StaminaModifier;
		}

		return result;
	}

	function convertPlayerStashToUIData( _sort = false )
	{
		if (_sort)
			::World.Assets.getStash().sort();

		return {
			Slots = ::World.Assets.getStash().getCapacity(),
			Stash = convertStashItemsToUIData(::World.Assets.getStash())
		};
	}

	function convertStashItemsToUIData( _stash )
	{
		local result = [], id = _stash.getID();

		foreach (i, _item in _stash.m.Items)
		{
			if (_item == null)
				continue;

			local entry = convertItemToUIData(_item, id);
			entry.Attribute = getAdditionInfoFromItem(_item);
			entry.Index <- i;
			result.push(entry);
		}

		return result;
	}

};

