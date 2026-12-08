local items_directory = "gfx/ui/items/";
foreach (i, directory in ::IO.enumerateFiles(items_directory) )
{
	::ModItemSpawner.ItemImages.push(directory.slice(items_directory.len()) + ".png");
}