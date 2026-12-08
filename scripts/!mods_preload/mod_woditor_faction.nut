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