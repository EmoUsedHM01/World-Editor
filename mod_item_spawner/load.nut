// load config folder
foreach (file in ::IO.enumerateFiles("mod_item_spawner/config"))
{
	::include(file);
}

// load query folder
foreach (file in ::IO.enumerateFiles("mod_item_spawner/query"))
{
	::include(file);
}

// load register folder
foreach (file in ::IO.enumerateFiles("mod_item_spawner/register"))
{
	::include(file);
}

// load hooks folder
foreach (file in ::IO.enumerateFiles("mod_item_spawner/hooks"))
{
	::include(file);
}