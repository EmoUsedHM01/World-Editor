::Woditor.hookFaction <- function ()
{
	::mods_hookExactClass("factions/faction", function( obj ) 
	{
		obj.isPlayerRelationPermanent <- function()
		{
			if (this.getFlags().has("RelationDeterioration"))
			{
				return !this.getFlags().get("RelationDeterioration");
			}

			return !this.m.IsRelationDecaying;
		};

		local update = obj.update;
		obj.update = function( _ignoreDelay = false, _isNewCampaign = false )
		{
			if ((this.getType() == ::Const.FactionType.Settlement || this.getType() == ::Const.FactionType.OrientalCityState) && this.getSettlements().len() == 0)
			{
				return;
			}

			update(_ignoreDelay, _isNewCampaign);
		}

		local normalizeRelation = obj.normalizeRelation;
		obj.normalizeRelation = function()
		{
			if (this.isPlayerRelationPermanent())
			{
				return;
			}

			// the Legends version only checks IsRelationDecaying, the World Editor flag has the final say
			local decaying = this.m.IsRelationDecaying;
			this.m.IsRelationDecaying = true;
			normalizeRelation();
			this.m.IsRelationDecaying = decaying;
		}
	});

	delete ::Woditor.hookFaction;
}