::Woditor.hookParty <- function ()
{
	::mods_hookExactClass("entity/world/party", function ( obj )
	{
		obj.setBanner <- function( _banner )
		{
			if (this.hasSprite("banner"))
			{
				this.getSprite("banner").setBrush(_banner);
			}
		};
		obj.getUIImagePath <- function()
		{
			local sprite = this.getSprite("body");

			// only brushes the mod ships an image for, anything else shows the placeholder below
			if (sprite.HasBrush && ::Woditor.ValidPartySprites.find(sprite.getBrush().Name) != null)
			{
				return "ui/parties/" + sprite.getBrush().Name + ".png";
			}
			
			return "ui/images/undiscovered_opponent.png";
		};
		obj.getTerrainImage <- function()
		{
			return "ui/" + this.Const.World.TerrainTacticalImage[this.getTile().TacticalType] + (!this.World.getTime().IsDaytime ? "_night.png" : ".png");
		};
		obj.getTooltipId <- function()
		{
			return this.getID();
		};
		obj.getUIBanner <- function()
		{
			local sprite = this.getSprite("banner");

			if (sprite.HasBrush)
			{
				return "ui/banners/" + sprite.getBrush().Name + ".png";
			}
			
			return null;
		};
	});

	::mods_hookExactClass("entity/world/player_party", function ( obj )
	{
		local ws_getStrength = obj.getStrength;
		obj.getStrength = function()
		{
			return ws_getStrength() * (this.World.Flags.has("DifficultyMult") ? this.World.Flags.getAsInt("DifficultyMult") * 0.01 : 1.0);
		}
		obj.forceRecalculateStashModifier <- function()
		{
			::Legends.Stash.resize();
			return ::Legends.Stash.getSize();
		}
	});

	// the stash size edited in the World Editor is kept as a world flag and added to the size Legends calculates
	local getSize = ::Legends.Stash.getSize;
	::Legends.Stash.getSize = function()
	{
		return getSize() + ::World.Flags.getAsInt("StashModifier");
	}

	delete ::Woditor.hookParty;
}