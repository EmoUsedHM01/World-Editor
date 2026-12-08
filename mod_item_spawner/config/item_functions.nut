::ModItemSpawner.canChangeName <- function( _item )
{
	if (_item.isItemType(::Const.Items.ItemType.Named))
		return true;

	if (::isKindOf(_item, "wardog_item"))
		return true;

	if (::isKindOf(_item, "warhound_item"))
		return true;

	if (::isKindOf(_item, "wolf_item"))
		return true;

	return ::isKindOf(_item, "accessory_dog");
};

::ModItemSpawner.getLayerImage <- function( _item )
{
	if (::isKindOf(_item, "legend_armor_upgrade"))
	{
		switch(_item.m.Type)
		{
		case ::Const.Items.ArmorUpgrades.Chain:
			return "layers/layer_1.png";
	
		case ::Const.Items.ArmorUpgrades.Plate:
			return "layers/layer_2.png";

		case ::Const.Items.ArmorUpgrades.Tabard:
			return "layers/layer_3.png";

		case ::Const.Items.ArmorUpgrades.Cloak:
			return "layers/layer_4.png";

		case ::Const.Items.ArmorUpgrades.Attachment:
			return "layers/layer_5.png";
		}
	}
	else if (::isKindOf(_item, "legend_helmet_upgrade"))
	{
		switch(_item.m.Type)
		{
		case ::Const.Items.HelmetUpgrades.Helm:
			return "layers/layer_1.png";

		case ::Const.Items.HelmetUpgrades.Top:
			return "layers/layer_2.png";

		case ::Const.Items.HelmetUpgrades.Vanity:
			return "layers/layer_3.png";
		}
	}

	return "";
};

::ModItemSpawner.sortItemSearch <- function( _item1, _item2 )
{
	if (_item1.SearchByName && !_item2.SearchByName)
		return -1;
	else if (!_item1.SearchByName && _item2.SearchByName)
		return 1;

	if (_item1.E < _item2.E)
		return -1;
	else if (_item1.E > _item2.E)
		return 1;
	
	if (_item1.SearchByName) {
		//if (_item1.Name < _item2.Name)
		//	return -1;
		//else if (_item1.Name > _item2.Name)
		//	return 1;
		return _item1.Name <=> _item2.Name;
	}
	else
		return _item1.ID <=> _item2.ID;
};

::ModItemSpawner.SearchItems <- function( _text, _filter = 0 )
{
	_text = _text.tolower();
	local result = [];

	foreach (item in ::ModItemSpawner.Items[_filter])
	{
		local string = item.Name.tolower();
		local find = string.find(_text);

		if (find != null) {
			local entry = clone item;
			entry.E <- find;
			entry.SearchByName <- true;
			result.push(entry);
			continue;
		}

		string = item.ID.tolower();
		find = string.find(_text);

		if (find == null)
			continue;

		local entry = clone item;
		entry.E <- find;
		entry.SearchByName <- false;
		result.push(entry);
	}

	result.sort(::ModItemSpawner.sortItemSearch);
	return result;
};

// reads a field of the item, "in" misses the fields an item gets from its parent classes
::ModItemSpawner.getField <- function( _item, _key, _default )
{
	try
	{
		return _item.m[_key];
	}
	catch (error)
	{
		return _default;
	}
};

// the stats Legends can roll on this named item, following the randomizeValues of Legends 19.5
::ModItemSpawner.getRollableStats <- function( _item )
{
	if (!_item.isItemType(::Const.Items.ItemType.Named))
		return [];

	// named armor, helmets and their layers roll what their Potential allows, a range with min == max never changes
	local potential = ::ModItemSpawner.getField(_item, "Potential", null);
	if (typeof potential == "table")
	{
		local result = [];
		foreach (pair in [["Condition", "ConditionMax"], ["StaminaModifier", "StaminaModifier"], ["Vision", "Vision"], ["DirectDamageModifier", "DirectDamageModifier"], ["BraveryMult", "BraveryMult"]])
		{
			if (pair[0] in potential && potential[pair[0]].min != potential[pair[0]].max)
				result.push(pair[1]);
		}
		return result;
	}

	// a stat can be edited whenever the item has it
	local get = @(_key) ::ModItemSpawner.getField(_item, _key, 0);

	if (_item.isItemType(::Const.Items.ItemType.Shield))
	{
		local result = ["ConditionMax", "MeleeDefense", "RangedDefense", "FatigueOnSkillUse"];
		if (get("StaminaModifier") < -1)
			result.push("StaminaModifier");
		if (get("RegularDamageMax") > 0)
			result.extend(["RegularDamage", "RegularDamageMax"]);
		if (get("Block") > 0)
			result.push("Block");
		return result;
	}

	if (_item.isItemType(::Const.Items.ItemType.MeleeWeapon) || _item.isItemType(::Const.Items.ItemType.RangedWeapon))
	{
		local result = ["RegularDamage", "RegularDamageMax", "ArmorDamageMult", "DirectDamageAdd", "FatigueOnSkillUse"];
		if (get("ConditionMax") > 1)
			result.push("ConditionMax");
		if (get("ChanceToHitHead") > 0)
			result.push("ChanceToHitHead");
		if (get("StaminaModifier") < 0)
			result.push("StaminaModifier");
		if (get("ShieldDamage") > 0)
			result.push("ShieldDamage");
		if (get("AmmoMax") > 0 && _item.isItemType(::Const.Items.ItemType.Ammo))
			result.push("AmmoMax");
		if (get("AdditionalAccuracy") != 0 || _item.isItemType(::Const.Items.ItemType.RangedWeapon))
			result.push("AdditionalAccuracy");
		local effects = ::ModItemSpawner.getField(_item, "PossibleEffects", null);
		if (typeof effects == "array" && effects.len() != 0)
			result.push("EffectBonus");
		return result;
	}

	return ["ConditionMax", "StaminaModifier"];
};

// how a stat is shown in the box
::ModItemSpawner.getStatValue <- function( _item, _key )
{
	switch (_key)
	{
	case "ConditionMax":
		return _item.getConditionMax();

	case "ArmorDamageMult":
	case "DirectDamageAdd":
	case "BraveryMult":
		return ::Math.round(_item.m[_key] * 100);

	case "DirectDamageModifier":
		return ::Math.round(-_item.m.DirectDamageModifier);

	case "EffectBonus":
		return _item.m.PossibleEffectIdx >= 0 ? _item.m.EffectChanceOrBonus : 0;
	}

	return _item.m[_key];
};

// the icon of a named weapon's special effect, such as the Initiative of a fencing sword
::ModItemSpawner.getEffectIcon <- function( _item )
{
	local tooltip = ::ModItemSpawner.getField(_item, "EffectTooltip", null);
	if (typeof tooltip == "table" && "Icon" in tooltip)
		return tooltip.Icon;

	return "ui/icons/special.png";
};
