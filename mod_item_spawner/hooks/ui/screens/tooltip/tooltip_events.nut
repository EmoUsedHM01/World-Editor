::ModItemSpawner.HooksMod.hook("scripts/ui/screens/tooltip/tooltip_events", function(q) {
	q.onQueryUIItemTooltipData = @(__original) function( _entityId, _itemId, _itemOwner )
	{
		if (_itemOwner == "itemspawner")
		{
			local result = ::World.Assets.getStash().getItemByInstanceID(_itemId);

			if (result != null)
			{
				local tooltip = result.item.getTooltip();
				tooltip.extend([
					{
						id = 11,
						type = "hint",
						icon = "ui/icons/mouse_left_button.png",
						text = "Select item"
					},
					{
						id = 11,
						type = "hint",
						icon = "ui/icons/mouse_left_button_ctrl.png",
						text = "Discard item"
					}
				]);
				return tooltip;
			}

			return null;
		}

		return __original(_entityId, _itemId, _itemOwner);
	};

 	q.general_queryUIElementTooltipData = @(__original) function(_entityId, _elementId, _elementOwner)
 	{
 		if (_elementOwner != null && _elementId != null)
 		{
			if (_elementOwner == "searchfilterbutton")
			{
				switch (_elementId)
				{
				case ::ModItemSpawner.ItemFilter.Legendary:
					return [{
						id = 1,
						type = "title",
						text = "Filter Legendary & Misc"
					}];

				case ::ModItemSpawner.ItemFilter.Named:
					return [{
						id = 1,
						type = "title",
						text = "Filter Named"
					}];

				case ::ModItemSpawner.ItemFilter.Usable:
					return [{
						id = 1,
						type = "title",
						text = "Filter Consumable"
					}];

				case ::ModItemSpawner.ItemFilter.Crafting:
					return [{
						id = 1,
						type = "title",
						text = "Filter Crafting & Trading"
					}];

				case ::ModItemSpawner.ItemFilter.Supply:
					return [{
						id = 1,
						type = "title",
						text = "Filter Supply"
					}];

				case ::ModItemSpawner.ItemFilter.Armor:
					return [{
						id = 1,
						type = "title",
						text = "Filter Armor"
					}];

				case ::ModItemSpawner.ItemFilter.Helmet:
					return [{
						id = 1,
						type = "title",
						text = "Filter Helmet"
					}];

				case ::ModItemSpawner.ItemFilter.MeleeWeapon:
					return [{
						id = 1,
						type = "title",
						text = "Filter Melee Weapon"
					}];

				case ::ModItemSpawner.ItemFilter.RangedWeapon:
					return [{
						id = 1,
						type = "title",
						text = "Filter Ranged Weapon & Ammo"
					}];

				case ::ModItemSpawner.ItemFilter.Shield:
					return [{
						id = 1,
						type = "title",
						text = "Filter Shield"
					}];

				case ::ModItemSpawner.ItemFilter.Accessory:
					return [{
						id = 1,
						type = "title",
						text = "Filter Accessory & Tool"
					}];
			
				default:
					return [{
						id = 1,
						type = "title",
						text = "Filter All"
					}];
				}
				return null;
			}

			if (_elementOwner == "searchresult")
			{
				foreach (item in ::ModItemSpawner.Items[::ModItemSpawner.ItemFilter.All])
				{
					if (item.ID == _elementId)
					{
						return [
							{
								id = 1,
								type = "title",
								text = item.Name
							},
							{
								id = 10,
								type = "description",
								text = item.Description
							},
							{
								id = 6,
								type = "text",
								text = "ID: [color=#8f1e1e]" + item.ID + "[/color]"
							},
							{
								id = 11,
								type = "hint",
								icon = "ui/icons/mouse_left_button.png",
								text = "Select"
							}
							{
								id = 11,
								type = "hint",
								icon = "ui/icons/mouse_left_button_ctrl.png",
								text = "Add"
							}
						];
					}
				}

				return null;
			}

			if (_elementOwner == "itemspawner")
			{
				switch (_elementId) 
				{
				case "ConditionMax":
					return [{
						id = 1,
						type = "title",
						text = "Maximum Durability"
					}];

				case "StaminaModifier":
					return [{
						id = 1,
						type = "title",
						text = "Fatigue Penalty"
					}];

				case "MeleeDefense":
					return [{
						id = 1,
						type = "title",
						text = "Melee Defense"
					}];

				case "RangedDefense":
					return [{
						id = 1,
						type = "title",
						text = "Ranged Defense"
					}];

				case "RegularDamage":
					return [{
						id = 1,
						type = "title",
						text = "Minimum Damage"
					}];

				case "RegularDamageMax":
					return [{
						id = 1,
						type = "title",
						text = "Maximum Damage"
					}];

				case "ArmorDamageMult":
					return [{
						id = 1,
						type = "title",
						text = "Effectiveness against Armor"
					}];

				case "DirectDamageAdd":
					return [{
						id = 1,
						type = "title",
						text = "Additional Armor Penetration"
					}];

				case "ShieldDamage":
					return [{
						id = 1,
						type = "title",
						text = "Shield Damage"
					}];

				case "ChanceToHitHead":
					return [{
						id = 1,
						type = "title",
						text = "Chance to Hit Head"
					}];

				case "FatigueOnSkillUse":
					return [{
						id = 1,
						type = "title",
						text = "Fatigue Modifier on Skill Use"
					}];

				case "AdditionalAccuracy":
					return [{
						id = 1,
						type = "title",
						text = "Additional Chance to Hit"
					}];

				case "AmmoMax":
					return [{
						id = 1,
						type = "title",
						text = "Maximum Amount of Ammo"
					}];

				case "Block":
					return [{
						id = 1,
						type = "title",
						text = "Block"
					}];

				case "Vision":
					return [{
						id = 1,
						type = "title",
						text = "Vision"
					}];

				case "DirectDamageModifier":
					return [{
						id = 1,
						type = "title",
						text = "Reduction of Damage Ignoring Armor"
					}];

				case "BraveryMult":
					return [{
						id = 1,
						type = "title",
						text = "Resolve Multiplier"
					}];

				case "EffectBonus":
					return [
						{
							id = 1,
							type = "title",
							text = "Special Effect"
						},
						{
							id = 2,
							type = "description",
							text = "The bonus of the weapon\'s special effect, such as the Initiative of a named fencing sword. Set it to 0 to remove the effect."
						}
					];

				case "deletestashitems":
					return [
						{
							id = 1,
							type = "title",
							text = "Discard All Items"
						},
						{
							id = 2,
							type = "description",
							text = "Clear all items in your stash, make it clean"
						},
					];

				case "repairallitems":
					return [
						{
							id = 1,
							type = "title",
							text = "Repair All Items"
						},
						{
							id = 2,
							type = "description",
							text = "Restore the condition of all stash items back to its peak condition"
						},
					];

				case "restockallitems":
					return [
						{
							id = 1,
							type = "title",
							text = "Restock All Items"
						},
						{
							id = 2,
							type = "description",
							text = "Restock all the food back to 25 units and reset their expiration date"
						},
					];

				case "itemspawneraddbyscript":
					return [
						{
							id = 1,
							type = "title",
							text = "Add Item Via Script"
						},
						{
							id = 2,
							type = "description",
							text = "Open a popup where you can enter an item script that you want to add. The script may not need \'script/items/\'"
						},
					];

				case "itemspawneramount":
					return [
						{
							id = 1,
							type = "title",
							text = "Number/Amount"
						},
						{
							id = 2,
							type = "description",
							text = "Shows the number of item you are about to add or duplicate. or just to show the amount of unit of a supply item"
						},
					];

				case "itemspawnerrerollstats":
					return [
						{
							id = 1,
							type = "title",
							text = "Reroll Stats"
						},
						{
							id = 2,
							type = "description",
							text = "Let you reroll the stats of your named item. Let the RNG god give you another chance"
						},
					];

				case "searchbutton":
					return [
						{
							id = 1,
							type = "title",
							text = "Search"
						},
						{
							id = 2,
							type = "description",
							text = "Start the search process with the given text input. Remember, the text input must has at least 2 words or it will clear the search result"
						},
					];

				case "clearsearchbutton":
					return [
						{
							id = 1,
							type = "title",
							text = "Reset Search"
						},
						{
							id = 2,
							type = "description",
							text = "Clear the search result, return it to the blank page."
						},
					];
				}
			}
 		}

		return __original(_entityId, _elementId, _elementOwner);
	}
});