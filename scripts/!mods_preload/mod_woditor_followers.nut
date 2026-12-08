::Woditor.hookFollowers <- function ()
{
	// Legends sets these assets to fixed values, which would wipe what was edited in the World Editor,
	// so the same bonuses are applied on top of the current value instead
	::mods_hookExactClass("retinue/followers/bounty_hunter_follower", function( obj )
	{
		obj.onUpdate = function()
		{
			this.World.Assets.m.ChampionChanceAdditional += this.World.Assets.getOrigin().getID() == "scenario.legends_party" ? 8 : 3;
		};
	});

	::mods_hookExactClass("retinue/followers/quartermaster_follower", function( obj )
	{
		obj.onUpdate = function()
		{
			this.World.Assets.m.AmmoMaxAdditional += 100;
			this.World.Assets.m.MedicineMaxAdditional  += 50;
			this.World.Assets.m.ArmorPartsMaxAdditional += 50;
			::Legends.Stash.resize();
		};
	});

	::mods_hookExactClass("retinue/followers/cook_follower", function( obj )
	{
		obj.onUpdate = function()
		{
			this.World.Assets.m.FoodAdditionalDays += 4;
		};
	});


	::mods_hookExactClass("retinue/followers/lookout_follower", function( obj )
	{
		obj.onUpdate = function()
		{
			this.World.Assets.m.VisionRadiusMult *= 1.25;
			this.World.Assets.m.IsShowingExtendedFootprints = true;
		};
	});

	::mods_hookExactClass("retinue/followers/negotiator_follower", function( obj )
	{
		obj.onUpdate = function()
		{
			this.World.Assets.m.NegotiationAnnoyanceMult *= 0.5;
			this.World.Assets.m.AdvancePaymentCap = this.Math.min(0.95, this.World.Assets.m.AdvancePaymentCap + 0.25);

			if (this.World.Assets.getOrigin().getID() == "scenario.legends_escaped_slaves") 
			{
				this.World.Assets.m.RelationDecayGoodMult *= 1.075;
				this.World.Assets.m.RelationDecayBadMult *= 0.925;
			} 
			else 
			{
				this.World.Assets.m.RelationDecayGoodMult *= 0.85;
				this.World.Assets.m.RelationDecayBadMult *= 1.15;
			}
		};

		obj.onNewDay = function() {};
	});

	delete ::Woditor.hookFollowers;
}