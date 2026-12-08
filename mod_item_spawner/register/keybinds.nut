::ModItemSpawner.Mod.Keybinds.addSQKeybind("open_item_spawn_screen", ::ModItemSpawner.DefaultKeybind, ::MSU.Key.State.World, function()
{
	if (::World.State.getMenuStack().hasBacksteps() || 
		::World.State.m.EventScreen.isAnimating() || 
		::World.State.m.EventScreen.isVisible() ||
		(::LoadingScreen != null && ::LoadingScreen.isAnimating() || ::LoadingScreen.isVisible()))
		return;

	if (::ModItemSpawner.Screen.isVisible()) {
		::World.State.m.MenuStack.pop();
		return;
	}
	
	if (::ModItemSpawner.Screen.isAnimating())
		return;
			
	::World.State.m.CustomZoom = ::World.getCamera().Zoom;
	::World.getCamera().zoomTo(1.0, 4.0);
	::World.State.setAutoPause(true);
	::ModItemSpawner.Screen.show(::ModItemSpawner.Screen.convertToUIData());
	::World.State.m.WorldScreen.hide();
	::Cursor.setCursor(::Const.UI.Cursor.Hand);
	::World.State.m.MenuStack.push(function()
	{
		::World.getCamera().zoomTo(this.m.CustomZoom, 4.0);
		::ModItemSpawner.Screen.hide();
		m.WorldScreen.show();
		setAutoPause(false);
	}, function()
	{
		return !::ModItemSpawner.Screen.isAnimating();
	});
			
}, "Open Item Spawner Screen", null, "To open the item spawner screen");

::ModItemSpawner.Mod.Keybinds.addSQKeybind("item_spawner_previous_page", "left/a", ::MSU.Key.State.World, function() 
{
	if (::ModItemSpawner.Screen.isVisible())
		::ModItemSpawner.Screen.getJSHandle().asyncCall("onPressingPreviousResultPage", null);
}, "Previous Page", ::MSU.Key.KeyState.Press, "To let you move to the PREVIOUS page of the item list in item spawner screen");

::ModItemSpawner.Mod.Keybinds.addSQKeybind("item_spawner_next_page", "right/d", ::MSU.Key.State.World, function() 
{
	if (::ModItemSpawner.Screen.isVisible())
		::ModItemSpawner.Screen.getJSHandle().asyncCall("onPressingNextResultPage", null);
}, "Next Page", ::MSU.Key.KeyState.Press, "To let you move to the NEXT page of the item list in item spawner screen");