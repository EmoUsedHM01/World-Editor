::ModItemSpawner.HooksMod.hook("scripts/items/supplies/money_item", function(q) {
	q.create = @(__original) function()
	{
		__original();
		m.Amount = ::Math.rand(100, 200);
	}
});