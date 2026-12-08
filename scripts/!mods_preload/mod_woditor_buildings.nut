::Woditor.hookBuildings <- function ()
{
	::mods_hookExactClass("entity/world/settlements/buildings/port_building", function( obj ) 
	{
		obj.isHidden = function()
		{
			return false;
		}
	});

		::mods_hookNewObject("ui/screens/world/modules/world_town_screen/town_training_dialog_module", function(obj) 
	{
		// Legends dropped the training price multiplier from its training hall, this applies it to whatever Legends offers
		local applyPriceMult = function( _entries )
		{
			local mult = ::World.Assets.m.TrainingPriceMult;

			foreach (entry in _entries)
			{
				if (!("Training" in entry)) continue;

				foreach (training in entry.Training)
				{
					training.price = ::Math.round(training.price * mult);
				}
			}
		}

		local queryRosterInformation = obj.queryRosterInformation;
		obj.queryRosterInformation = function()
		{
			local result = queryRosterInformation();
			applyPriceMult(result.Roster);
			return result;
		}

		local onTrain = obj.onTrain;
		obj.onTrain = function( _data )
		{
			local before = ::World.Assets.getMoney();
			local result = onTrain(_data);
			local spent = before - ::World.Assets.getMoney();

			// Legends charges its own price, the difference to the multiplied price is settled here
			if (spent > 0)
			{
				::World.Assets.addMoney(spent - ::Math.round(spent * ::World.Assets.m.TrainingPriceMult));
			}

			// the entity in the result already carries multiplied prices, only the money shown has to be refreshed
			if (result != null && typeof result == "table" && "Assets" in result)
			{
				result.Assets = this.m.Parent.queryAssetsInformation();
			}

			return result;
		}
	});

	delete ::Woditor.hookBuildings;
}