"use strict";
var ModItemsSpawner = {
    InputCategory: [
        ['ConditionMax'      , 'StaminaModifier' , 'FatigueOnSkillUse'],
        ['RegularDamage'     , 'ArmorDamageMult' , 'DirectDamageAdd'  ],
        ['RegularDamageMax'  , 'ShieldDamage'    , 'ChanceToHitHead'  ],
        ['AdditionalAccuracy', 'AmmoMax'        ],
        ['MeleeDefense'      , 'RangedDefense'  ],
    ],
    // a named item shows only the stats it can roll, in this order
    AttributeOrder: [
        'ConditionMax', 'StaminaModifier', 'FatigueOnSkillUse',
        'RegularDamage', 'RegularDamageMax', 'ArmorDamageMult', 'DirectDamageAdd', 'ShieldDamage', 'ChanceToHitHead',
        'AdditionalAccuracy', 'AmmoMax', 'EffectBonus',
        'MeleeDefense', 'RangedDefense', 'Block',
        'Vision', 'DirectDamageModifier', 'BraveryMult'
    ],
    // inputs per column, the reroll button sits under the last two
    ColumnCapacity: [3, 3, 3, 2, 2],
};

var ModItemSpawnerScreen = function(_parent)
{
    MSUUIScreen.call(this);
    this.mID = "ModItemSpawnerScreen";
	this.mSQHandle = null;

	// generic containers
    this.mDialogContainer = null;

    // 
    this.mStash = {
        Data               : null,
        Slot               : null,
        Label              : null,
        ListContainer      : null,
        ListScrollContainer: null,
    };

    //
    this.mSelected = {
        Data              : null,
        Layout            : null,
        Name              : null,
        Amount            : null,
        AttributeContainer: null,
        InputColumns      : [],
        InputPool         : null,
        Attribute: {
            ConditionMax      : {Input: null, ValueMin:   1, ValueMax: 999, Min: 0, Max: 3, IsPercentage: false, Postfix:  '', IconPath: Path.GFX + Asset.ICON_REPAIR_ITEM         , TooltipId: 'ConditionMax'},
            StaminaModifier   : {Input: null, ValueMin: -99, ValueMax:   0, Min: 0, Max: 3, IsPercentage: false, Postfix:  '', IconPath: Path.GFX + Asset.ICON_FATIGUE             , TooltipId: 'StaminaModifier'},
            MeleeDefense      : {Input: null, ValueMin:   0, ValueMax: 999, Min: 0, Max: 3, IsPercentage: false, Postfix:  '', IconPath: Path.GFX + Asset.ICON_MELEE_DEFENCE       , TooltipId: 'MeleeDefense'},
            RangedDefense     : {Input: null, ValueMin:   0, ValueMax: 999, Min: 0, Max: 3, IsPercentage: false, Postfix:  '', IconPath: Path.GFX + Asset.ICON_RANGE_DEFENCE       , TooltipId: 'RangedDefense'}, 
            RegularDamage     : {Input: null, ValueMin:   0, ValueMax: 999, Min: 0, Max: 3, IsPercentage: false, Postfix:  '', IconPath: Path.GFX + 'ui/icons/damage_dealt_min.png', TooltipId: 'RegularDamage'},
            RegularDamageMax  : {Input: null, ValueMin:   0, ValueMax: 999, Min: 0, Max: 3, IsPercentage: false, Postfix:  '', IconPath: Path.GFX + 'ui/icons/damage_dealt_max.png', TooltipId: 'RegularDamageMax'},
            ArmorDamageMult   : {Input: null, ValueMin:   0, ValueMax: 999, Min: 0, Max: 3, IsPercentage:  true, Postfix: '%', IconPath: Path.GFX + Asset.ICON_CRUSHING_DAMAGE     , TooltipId: 'ArmorDamageMult'},
            DirectDamageAdd   : {Input: null, ValueMin:   0, ValueMax: 100, Min: 0, Max: 3, IsPercentage:  true, Postfix: '%', IconPath: Path.GFX + 'ui/icons/direct_damage.png'   , TooltipId: 'DirectDamageAdd'},
            ShieldDamage      : {Input: null, ValueMin:   0, ValueMax: 999, Min: 0, Max: 3, IsPercentage: false, Postfix:  '', IconPath: Path.GFX + 'ui/icons/shield_damage.png'   , TooltipId: 'ShieldDamage'},
            ChanceToHitHead   : {Input: null, ValueMin:   0, ValueMax: 100, Min: 0, Max: 3, IsPercentage:  true, Postfix: '%', IconPath: Path.GFX + Asset.ICON_CHANCE_TO_HIT_HEAD  , TooltipId: 'ChanceToHitHead'},
            FatigueOnSkillUse : {Input: null, ValueMin: -99, ValueMax:  99, Min: 0, Max: 3, IsPercentage: false, Postfix:  '', IconPath: Path.GFX + 'ui/icons/special.png'         , TooltipId: 'FatigueOnSkillUse'},
            AdditionalAccuracy: {Input: null, ValueMin:   0, ValueMax: 999, Min: 0, Max: 3, IsPercentage:  true, Postfix: '%', IconPath: Path.GFX + 'ui/icons/hitchance.png'       , TooltipId: 'AdditionalAccuracy'},
            AmmoMax           : {Input: null, ValueMin:   1, ValueMax: 999, Min: 0, Max: 3, IsPercentage: false, Postfix:  '', IconPath: Path.GFX + Asset.ICON_ASSET_AMMO          , TooltipId: 'AmmoMax'},
            Block             : {Input: null, ValueMin:   0, ValueMax: 999, Min: 0, Max: 3, IsPercentage: false, Postfix:  '', IconPath: Path.GFX + 'ui/icons/block.png'          , TooltipId: 'Block'},
            Vision            : {Input: null, ValueMin:  -9, ValueMax:   9, Min: 0, Max: 2, IsPercentage: false, Postfix:  '', IconPath: Path.GFX + 'ui/icons/vision.png'         , TooltipId: 'Vision'},
            DirectDamageModifier: {Input: null, ValueMin: 0, ValueMax: 100, Min: 0, Max: 3, IsPercentage:  true, Postfix: '%', IconPath: Path.GFX + 'ui/icons/direct_damage.png'   , TooltipId: 'DirectDamageModifier'},
            BraveryMult       : {Input: null, ValueMin:   0, ValueMax: 999, Min: 0, Max: 3, IsPercentage:  true, Postfix: '%', IconPath: Path.GFX + 'ui/icons/bravery.png'        , TooltipId: 'BraveryMult'},
            EffectBonus       : {Input: null, ValueMin:   0, ValueMax: 127, Min: 0, Max: 3, IsPercentage: false, Postfix:  '', IconPath: Path.GFX + 'ui/icons/special.png'        , TooltipId: 'EffectBonus'},
        },
    };

    //
    this.mSearch = {
        Filter             : 0,
        SelectedPage       : 0,
        Result             : [],
        ResultButtons      : [],
        FilterButtons      : [],
        Input              : null,
        Found              : null,
        ListContainer      : null,
        ListScrollContainer: null,
        ResultPageList     : null,
    };

    // buttons
    this.mLeaveButton  = null;
    this.mNameButton   = null;
    this.mRerollButton = null;
    this.mAddButton    = null;

    // generics
    this.mIsVisible      = false;
    this.mAmount         = 1;

    // pagination system
    this.mCanClickNext   = false;
    this.mPageMap        = null;
    this.mItemPerPage    = 75;
    this.mMaxVisiblePage = 7;
    this.mCurrentMaxPage = 0;
};

ModItemSpawnerScreen.prototype = Object.create(MSUUIScreen.prototype);
Object.defineProperty(ModItemSpawnerScreen.prototype, 'constructor', {
    value: ModItemSpawnerScreen,
    enumerable: false,
    writable: true
});

ModItemSpawnerScreen.prototype.createDIV = function(_parentDiv)
{
    var self = this;

	// create: containers (init hidden!)
     this.mContainer = $('<div class="mod-world-items-spawner-screen display-none opacity-none"/>');
     _parentDiv.append(this.mContainer);

    // create: containers (init hidden!)
    var dialogLayout = $('<div class="l-items-spanwer-dialog-container"/>');
    this.mContainer.append(dialogLayout);
    this.mDialogContainer = dialogLayout.createDialog('Item Spawner', null, '', true, 'dialog-1024-768');

    // create tabs
    var tabButtonsContainer = $('<div class="l-tab-container"/>');
    this.mDialogContainer.findDialogTabContainer().append(tabButtonsContainer);

    // create content
    var content = this.mDialogContainer.findDialogContentContainer();
    {
        var leftColumn = $('<div class="column with-dialog-background"/>');
        content.append(leftColumn);
        var stashHeader = $('<div class="stash-header-container with-small-dialog-background"/>');
        leftColumn.append(stashHeader);
        {
            var buttonLayout = $('<div class="l-flex-button-45-41"/>');
            stashHeader.append(buttonLayout);
            var button = buttonLayout.createImageButton(Path.GFX + 'ui/buttons/delete.png', function(_button) {
                self.createDeleteAllItemsWarningPopupDialog();
            }, '', 6);
            button.bindTooltip({ contentType: 'ui-element', elementId: 'deletestashitems', elementOwner: 'itemspawner' });

            var buttonLayout = $('<div class="l-flex-button-174-43"/>');
            stashHeader.append(buttonLayout);
            this.mStash.Label = buttonLayout.createTextButton('Stash', null, '', 7);
            this.mStash.Label.findButtonText().css('top', '0.3rem');
            this.mStash.Label.enableButton(false);

            var buttonLayout = $('<div class="l-flex-button-45-41"/>');
            stashHeader.append(buttonLayout);
            var button = buttonLayout.createImageButton(Path.GFX + Asset.BUTTON_SORT, function(_button) {
                self.notifyBackendSortStashItems();
            }, '', 6);
            button.bindTooltip({ contentType: 'ui-element', elementId: TooltipIdentifier.CharacterScreen.RightPanelHeaderModule.SortButton, elementOwner: 'itemspawner' });

            var buttonLayout = $('<div class="l-flex-button-45-41"/>');
            stashHeader.append(buttonLayout);
            var button = buttonLayout.createImageButton(Path.GFX + Asset.ICON_REPAIR_ITEM, function(_button) {
                self.notifyBackendRepairAllStashItems();
            }, '', 6);
            button.bindTooltip({ contentType: 'ui-element', elementId: 'repairallitems', elementOwner: 'itemspawner' });

            var buttonLayout = $('<div class="l-flex-button-45-41"/>');
            stashHeader.append(buttonLayout);
            var button = buttonLayout.createImageButton(Path.GFX + Asset.BUTTON_DELAY_TURN, function(_button) {
                self.notifyBackendRestockAllStashItems();
            }, '', 6);
            button.bindTooltip({ contentType: 'ui-element', elementId: 'restockallitems', elementOwner: 'itemspawner' });

            var buttonLayout = $('<div class="l-flex-button-45-41"/>');
            stashHeader.append(buttonLayout);
            var button = buttonLayout.createImageButton(Path.GFX + 'ui/icons/plus.png', function(_button) {
                self.createAddItemViaScriptPopupDialog();
            }, '', 6);
            button.bindTooltip({ contentType: 'ui-element', elementId: 'itemspawneraddbyscript', elementOwner: 'itemspawner' });
        }

        var stashContent = $('<div class="stash-content-container"/>');
        leftColumn.append(stashContent);
        var listContainerLayout = $('<div class="l-list-container"/>');
        stashContent.append(listContainerLayout);
        this.mStash.ListContainer = listContainerLayout.createList(2);
        this.mStash.ListScrollContainer = this.mStash.ListContainer.findListScrollContainer();

        var rightColumn = $('<div class="column"/>');
        content.append(rightColumn);
        {
            var upperRow = $('<div class="row-upper with-large-dialog-background"/>');
            rightColumn.append(upperRow);
            var itemContainer = $('<div class="column-is-portrait"/>');
            upperRow.append(itemContainer);
            this.mSelected.Layout = $('<div class="item-layout"/>');
            itemContainer.append(this.mSelected.Layout);
            var image = this.mSelected.Layout.createImage(Path.GFX + 'ui/items/slots/inventory_slot_bag.png', null, null, '');

            var nameContainer = $('<div class="column-is-name"/>');
            upperRow.append(nameContainer);
            var row = $('<div class="row"/>');
            nameContainer.append(row);
            var title = $('<div class="title title-font-big font-color-title">Item Name</div>');
            row.append(title);
            var inputLayout = $('<div class="l-input"/>');
            row.append(inputLayout);
            this.mSelected.Name = inputLayout.createInput('', 0, 50, 1, null, 'title-font-big font-bold font-color-brother-name', function(_input) {
                self.notifyBackendChangeNameOfItem(self.mSelected.Data);
            });
            var buttonLayout = $('<div class="l-change-name-button"/>');
            nameContainer.append(buttonLayout);
            this.mNameButton = buttonLayout.createTextButton('Change', function(_button) {
                self.notifyBackendChangeNameOfItem(self.mSelected.Data);
            }, '', 2);
            this.mNameButton.findButtonText().css('top', '0.2rem');

            
            var column = $('<div class="column-is-option"/>');
            upperRow.append(column);
            var buttonLayout = $('<div class="l-add-button"/>');
            column.append(buttonLayout);
            this.mAddButton = buttonLayout.createTextButton('Add', function(_button) {
                self.notifyBackendAddItemToStash(self.mSelected.Data, false);
            }, '', 2);
            this.mAddButton.findButtonText().css('top', '0.2rem');
            var amountContainer = $('<div class="input-amount-container"/>');
            column.append(amountContainer);
            var title = $('<div class="amount title-font-big font-align-center font-color-title">Num</div>');
            title.css('font-size', '2.0rem');
            title.bindTooltip({ contentType: 'ui-element', elementId: 'itemspawneramount', elementOwner: 'itemspawner' });
            amountContainer.append(title);
            var amountInputLayout = $('<div class="amount-input"/>');
            amountContainer.append(amountInputLayout);
            this.createAmountInputDIV(amountInputLayout);

            this.mSelected.AttributeContainer = $('<div class="column-is-input with-scroll-tooltip-background"/>');
            upperRow.append(this.mSelected.AttributeContainer);
            for (var i = 0; i < ModItemsSpawner.InputCategory.length; i++) {
                var inputColumn = $('<div class="l-input-column"/>');
                this.mSelected.AttributeContainer.append(inputColumn);
                this.mSelected.InputColumns.push(inputColumn);
                ModItemsSpawner.InputCategory[i].forEach(function(_key) {
                    self.createInputDIV(_key, self.mSelected.Attribute[_key], inputColumn);
                });
            }
            // inputs that are not shown wait here
            this.mSelected.InputPool = $('<div/>');
            this.mSelected.InputPool.css('display', 'none');
            this.mSelected.AttributeContainer.append(this.mSelected.InputPool);
            $.each(this.mSelected.Attribute, function(_key, _definition) {
                if (_definition.Input === null)
                    self.createInputDIV(_key, _definition, self.mSelected.InputPool);
            });
            var buttonLayout = $('<div class="l-reroll-button"/>');
            this.mSelected.AttributeContainer.append(buttonLayout);
            this.mRerollButton = buttonLayout.createTextButton('Reroll', function(_image) {
                self.notifyBackendRerollStats(self.mSelected.Data);
            }, '', 2);
            this.mRerollButton.findButtonText().css('top', '0.2rem');
            //this.mRerollButton.bindTooltip({ contentType: 'ui-element', elementId: 'woditor.itemspawnerrerollstats', elementOwner: 'itemspawner' });

            var lowerRow = $('<div class="row-lower with-dialog-background"/>');
            rightColumn.append(lowerRow);
            {
                var foundContainer = $('<div class="search-found"/>');
                lowerRow.append(foundContainer);
                this.mSearch.Found = $('<div class="search-found-label text-font-medium font-color-title font-align-center"/>');
                foundContainer.append(this.mSearch.Found);

                var searchBarRow = $('<div class="search-bar-row"/>');
                lowerRow.append(searchBarRow);
                var row = $('<div class="row"/>');
                searchBarRow.append(row);
                var title = $('<div class="title title-font-big font-color-title">Search Item</div>');
                row.append(title);
                var inputLayout = $('<div class="l-input"/>');
                row.append(inputLayout);
                this.mSearch.Input = inputLayout.createInput('', 0, 60, 1, function(_input) {
                    var length = _input.getInputTextLength();
                    if (length >= 3) {
                        self.notifyBackendSeachItemBy(_input.getInputText());
                    }
                    else if (length == 0) {
                        self.notifyBackendShowAllItems();
                    }
                }, 'title-font-big font-bold font-color-brother-name', function(_input) {
                    self.notifyBackendSeachItemBy(_input.getInputText());
                });
                var buttonLayout = $('<div class="l-search-button"/>');
                searchBarRow.append(buttonLayout);
                var button = buttonLayout.createImageButton(Path.GFX + 'ui/buttons/search_icon.png', function() {
                    self.notifyBackendSeachItemBy(self.mSearch.Input.getInputText());
                }, '', 6);
                button.bindTooltip({ contentType: 'ui-element', elementId: 'searchbutton', elementOwner: 'itemspawner' });

                var buttonLayout = $('<div class="l-reset-search-button"/>');
                searchBarRow.append(buttonLayout);
                var button = buttonLayout.createImageButton(Path.GFX + Asset.BUTTON_DELAY_TURN, function() {
                    self.mSearch.Input.val('');
                    self.notifyBackendShowAllItems();
                }, '', 6);
                button.bindTooltip({ contentType: 'ui-element', elementId: 'clearsearchbutton', elementOwner: 'itemspawner' });

                var searchResultRow = $('<div class="search-result-row"/>');
                lowerRow.append(searchResultRow);
                var searchFilterContainer = $('<div class="search-filter-container"/>');
                searchResultRow.append(searchFilterContainer);

                var filterColumn =  $('<div class="search-filter-column"/>');
                searchFilterContainer.append(filterColumn);
                for (var i = 0; i < 6; i++) {
                    var buttonLayout = $('<div class="l-flex-button-45-41"/>');
                    filterColumn.append(buttonLayout);
                    var imageButton = buttonLayout.createImageButton(Path.GFX + 'ui/buttons/add_entry.png', function(_button) {
                        self.changeSearchItemFilter(_button);
                        if (self.mSearch.Input.getInputTextLength() >= 3) {
                            self.notifyBackendSeachItemBy(self.mSearch.Input.getInputText());
                        }
                        else {
                            self.notifyBackendShowAllItems();
                        }
                    }, '', 6);
                    this.changeSearchItemFilter(imageButton, i);
                }

                var filterColumn =  $('<div class="search-filter-column"/>');
                searchFilterContainer.append(filterColumn);
                for (var j = 6; j < 12; j++) {
                    var buttonLayout = $('<div class="l-flex-button-45-41"/>');
                    filterColumn.append(buttonLayout);
                    var imageButton = buttonLayout.createImageButton(Path.GFX + 'ui/buttons/add_entry.png', function(_button) {
                        self.changeSearchItemFilter(_button);
                        if (self.mSearch.Input.getInputTextLength() >= 3) {
                            self.notifyBackendSeachItemBy(self.mSearch.Input.getInputText());
                        }
                        else {
                            self.notifyBackendShowAllItems();
                        }
                    }, '', 6);
                    this.changeSearchItemFilter(imageButton, j);
                }

                var searchResultContainer = $('<div class="search-result-container with-scroll-tooltip-background"/>');
                searchResultRow.append(searchResultContainer);
                var listContainerLayout = $('<div class="l-list-container"/>');
                searchResultContainer.append(listContainerLayout);
                this.mSearch.ListContainer = listContainerLayout.createList(1);
                this.mSearch.ListScrollContainer = this.mSearch.ListContainer.findListScrollContainer();
                this.mSearch.FilterButtons[this.mSearch.Filter].enableButton(false);
            }
        }
    }

    // create footer content
    var footerColumnWithLeaveButton = $('<div class="column"/>');
    this.mDialogContainer.findDialogFooterContainer().append(footerColumnWithLeaveButton);

    // create: leave button
    var footerButtonBar = $('<div class="l-button-bar"/>');
    footerColumnWithLeaveButton.append(footerButtonBar);
    var layout = $('<div class="l-leave-button"/>');
    footerButtonBar.append(layout);
    this.mLeaveButton = layout.createTextButton("Close", function() {
        self.notifyBackendCloseButtonPressed();
    }, '', 1);

    // create: search result page list
    var footerColumnWithSearchResultPageList = $('<div class="column"/>');
    this.mDialogContainer.findDialogFooterContainer().append(footerColumnWithSearchResultPageList);
    this.mSearch.ResultPageList = $('<div class="l-search-result-page-bar"/>');
    footerColumnWithSearchResultPageList.append(this.mSearch.ResultPageList);

    this.mIsVisible = false;
};

ModItemSpawnerScreen.prototype.changeSearchItemFilter = function(_button, _i)
{   
    if (_i === undefined || _i === null) {
        this.mSearch.Filter = _button.data('filter');
        this.mSearch.FilterButtons.forEach(function(_buttonDiv) {
            _buttonDiv.enableButton(true);
        });
        _button.enableButton(false);
        return;
    }

    var image;
    switch(_i)
    {
    case 1:
        image = 'icons/perks';
        break;

    case 2:
        image = 'icons/special';
        break;

    case 3:
        image = 'icons/consumable';
        break;

    case 4:
        image = 'icons/crafting';
        break;

    case 5:
        image = 'icons/tools';
        break;

    case 6:
        image = 'icons/armor_body';
        break;

    case 7:
        image = 'icons/armor_head';
        break;

    case 8:
        image = 'icons/melee_skill';
        break;

    case 9:
        image = 'icons/ranged_skill';
        break;

    case 10:
        image = 'icons/sturdiness';
        break;

    case 11:
        image = 'icons/accessory';
        break;

    default:
        image = 'buttons/filter_all';
    }

    _button.data('filter', _i);
    _button.changeButtonImage(Path.GFX + 'ui/' + image + '.png');
    _button.bindTooltip({ contentType: 'ui-element', elementId: _i, elementOwner: 'searchfilterbutton' });
    this.mSearch.FilterButtons.push(_button);
};

ModItemSpawnerScreen.prototype.createAmountInputDIV = function(_layout)
{
    var self = this;
    this.mSelected.Amount = _layout.createInput('', 0, 3, null, null, 'title-font-medium font-bold font-color-brother-name font-align-center', function(_input) {
        self.confirmAmountChanges(_input);
    });
    this.mSelected.Amount.assignInputEventListener('focusout', function(_input, _event) {
        self.confirmAmountChanges(_input);
    });
    this.mSelected.Amount.assignInputEventListener('click', function(_input, _event) {
        _input.data('IsUpdated', false);
        _input.data('Default', _input.val());
    });
    this.mSelected.Amount.assignInputEventListener('mouseover', function(_input, _event) {
        _input.css('background-image', 'url("coui://gfx/ui/skin/button_03_default.png")');
    });
    this.mSelected.Amount.assignInputEventListener('mouseout', function(_input, _event) {
        _input.css('background-image', 'url("coui://gfx/ui/skin/button_03_default.png")');
    });
    this.mSelected.Amount.css('background-image', 'url("coui://gfx/ui/skin/button_03_default.png")');
    this.mSelected.Amount.css('background-size', '5.2rem 4.1rem');
}

ModItemSpawnerScreen.prototype.createInputDIV = function(_key, _definition, _parentDiv)
{
    var self = this;
    var isPercentage = _definition.IsPercentage;
    var inputRow = $('<div class="input-row"/>');
    _parentDiv.append(inputRow);

    var inputRowIconLayout = $('<div class="input-row-icon"/>');
    inputRow.append(inputRowIconLayout);
    var inputRowIcon = inputRowIconLayout.createImage(_definition.IconPath, null, null, '');
    inputRowIcon.bindTooltip({ contentType: 'ui-element', elementId: _definition.TooltipId, elementOwner: 'itemspawner' });
    _definition.Row = inputRow;
    _definition.Icon = inputRowIcon;

    var inputRowLayout = $('<div class="l-input-small"/>');
    inputRow.append(inputRowLayout);
    _definition.Input = inputRowLayout.createInput(_definition.Value, _definition.Min, _definition.Max, null, null, 'title-font-medium font-bold font-color-brother-name font-align-center', function(_input) {
        self.confirmAttributeChanges(_input, _key);
        if (isPercentage === true)
            _input.addPercentageToInput();

        _input.addDashToInput();
    });
    _definition.Input.assignInputEventListener('focusout', function(_input, _event) {
        self.confirmAttributeChanges(_input, _key);
        if (isPercentage === true)
            _input.addPercentageToInput();
    });
    _definition.Input.assignInputEventListener('click', function(_input, _event) {
        if (isPercentage === true)
            _input.removePercentageFromInput();

        _input.removeDashFromInput();
        _input.data('IsUpdated', false);
        _input.data('Default', _input.val());
    });
    _definition.Input.assignInputEventListener('mouseover', function(_input, _event) {
        _input.css('background-image', 'url("coui://gfx/ui/skin/button_03_default.png")');
    });
    _definition.Input.assignInputEventListener('mouseout', function(_input, _event) {
        _input.css('background-image', 'url("coui://gfx/ui/skin/button_03_default.png")');
    });
    _definition.Input.css('background-image', 'url("coui://gfx/ui/skin/button_03_default.png")');
    _definition.Input.css('background-size', '5.2rem 4.1rem');
};

ModItemSpawnerScreen.prototype.createDeleteAllItemsWarningPopupDialog = function()
{
    var self = this;
    this.setPopupDialog($('.mod-world-items-spawner-screen').createPopupDialog('Discard All', null, null, 'add-item-via-script-dialog'));
    this.mPopupDialog.addPopupDialogOkButton(function (_dialog) {
        self.notifyBackendDeleteAllStashItems();
        self.destroyPopupDialog();
    });
    this.mPopupDialog.addPopupDialogCancelButton(function (_dialog) {
        self.destroyPopupDialog();
    });
    this.mPopupDialog.addPopupDialogContent(this.createDeleteAllItemsWarningPopupDialogContent(this.mPopupDialog));
};

ModItemSpawnerScreen.prototype.createDeleteAllItemsWarningPopupDialogContent = function (_dialog)
{
    var result = $('<div class="delete-all-items-warning-container"/>');
    var row = $('<div class="row"/>');
    result.append(row);
    var label = $('<div class="text-font-normal font-color-label">Permanently discard all items in your stash?</div>');
    row.append(label);
    return result;
};

ModItemSpawnerScreen.prototype.createAddItemViaScriptPopupDialog = function()
{
    var self = this;
    this.setPopupDialog($('.mod-world-items-spawner-screen').createPopupDialog('Enter Script', null, null, 'add-item-via-script-dialog'));
    this.mPopupDialog.addPopupDialogOkButton(function(_dialog) {
        var contentContainer = _dialog.findPopupDialogContentContainer();
        var inputFields = contentContainer.find('input');
        self.notifyBackendCheckScriptInputThenAddItem($(inputFields[0]), _dialog);
    });
    this.mPopupDialog.addPopupDialogCancelButton(function(_dialog) {
        self.destroyPopupDialog();
    });
    this.mPopupDialog.addPopupDialogContent(this.createAddItemViaScriptPopupDialogContent(this.mPopupDialog));

    var okButton = this.mPopupDialog.findPopupDialogOkButton();
    var cancelButton = this.mPopupDialog.findPopupDialogCancelButton();
    okButton.enableButton(false);
    okButton.changeButtonText('Add');
    cancelButton.changeButtonText('Return');

    // focus!
    var inputFields = this.mPopupDialog.findPopupDialogContentContainer().find('input');
    $(inputFields[0]).focus();
};

ModItemSpawnerScreen.prototype.createAddItemViaScriptPopupDialogContent = function (_dialog)
{
    var result = $('<div class="add-item-via-script-container"/>');

    // create
    var row = $('<div class="row"/>');
    result.append(row);
    var label = $('<div class="label text-font-normal font-color-label font-bottom-shadow">Script:</div>');
    row.append(label);

    var inputLayout = $('<div class="l-input"/>');
    row.append(inputLayout);
    var inputField = inputLayout.createInput('', 0, 100, 1, function (_input) {
        _dialog.findPopupDialogOkButton().enableButton(_input.getInputTextLength() >= 1);
    }, 'title-font-normal font-color-brother-name', function (_input) {
        var button = _dialog.findPopupDialogOkButton();
        if(button.isEnabled())
            button.click();
    });
   
    return result;
};

ModItemSpawnerScreen.prototype.confirmAmountChanges = function(_input)
{
    if (_input.data('IsUpdated') === true)
        return;

    var self = this;
    var value = 0;
    var isValid = true;

    if (_input.getInputTextLength() <= 0) {
        isValid = false;
    }
    else {
        value = _input.isValidInputNumber(1, 99);
        if (value === null)
            isValid = false;
    }

    if (isValid === true) {
        _input.val('' + value + '');
        _input.data('IsUpdated', true);
        _input.data('Default', value);
        if (typeof this.mSelected.Data.Amount !== 'string')
            self.notifyBackendChangeAmountOfItem(this.mSelected.Data.Index, value);
        else
            this.mAmount = value;
    }
    else {
        _input.val('' + _input.data('Default') + '');
    }
};

ModItemSpawnerScreen.prototype.confirmAttributeChanges = function(_input, _keyName)
{
    if (_input.data('IsUpdated') === true)
        return;

    var definition = this.mSelected.Attribute[_keyName];
    var value = 0;
    var isValid = true;

    if (_input.getInputTextLength() <= 0 || definition === null) {
        isValid = false;
    }
    else {
        value = _input.isValidInputNumber(definition.ValueMin, definition.ValueMax);
        if (value === null)
            isValid = false;
    }

    if (isValid === true) {
        _input.val('' + value + '');
        _input.data('IsUpdated', true);
        _input.data('Default', value);
        this.notifyBackendChangeAttributeOfItem(this.mSelected.Data.Index, _keyName, value);
    }
    else {
        _input.val('' + _input.data('Default') + '');
    }
};

ModItemSpawnerScreen.prototype.loadFromData = function(_data)
{
    if (_data === undefined || _data === null) {
        return;
    }

    this.revertToDefault();
    this.createItemContainer(_data.Slots);
    this.addStashData(_data.Stash);
    this.mStash.Label.changeButtonText('Stash: ' + _data.Stash.length + '/' + _data.Slots);
    this.notifyBackendShowAllItems();
};

ModItemSpawnerScreen.prototype.updateStashLabel = function()
{
    this.mStash.Label.changeButtonText('Stash: ' + this.mStash.Data.length + '/' + this.mStash.Slot.length);
};

ModItemSpawnerScreen.prototype.updateStashItem = function( _data )
{
    var result = this.getStashItem(_data.Index);
    this.mStash.Data[result.Index] = _data;
    this.createItemEntry(_data, this.mStash.Slot[_data.Index], true);
};

ModItemSpawnerScreen.prototype.createItemContainer = function(_slotNum)
{
    this.mStash.Slot = [];
    this.mStash.ListScrollContainer.empty();
    for (var i = 0; i < _slotNum; i++) {
        var itemContainer = $('<div class="item-container"/>');
        this.mStash.ListScrollContainer.append(itemContainer);
        this.mStash.Slot.push(itemContainer);
    }
};

ModItemSpawnerScreen.prototype.addStashData = function(_data, _reset)
{
    this.mStash.Data = _data;

    if (_reset === true) {
        for (var i = 0; i < this.mStash.Slot.length; i++) {
            this.mStash.Slot[i].empty();
        }
    }

    for (var i = 0; i < _data.length; i++) {
        this.createItemEntry(_data[i], this.mStash.Slot[_data[i].Index]);
    }
};

ModItemSpawnerScreen.prototype.createItemEntry = function(_data, _slot, _isSelected)
{
    var self = this;
    var itemContainer = _slot;
    itemContainer.empty();
    var imageLayout = $('<div class="item-layout"/>');
    itemContainer.append(imageLayout);
    var image = imageLayout.createImage(Path.GFX + _data.ImagePath, null, null, '');
    image.data('item', _data);

    var overlays = _data.ImageOverlayPath;
    if (overlays !== undefined && overlays !== '' && overlays.length > 0) {
        overlays.forEach(function (_imagePath) {
            if (_imagePath === '') return;

            imageLayout.createImage(Path.ITEMS + _imagePath, null, null, 'no-pointer-events');
        });
    }

    var selectedOverLay = imageLayout.createImage(Path.GFX + 'ui/skin/metal_edge_selection_70x70.png', null, null, 'is-selected opacity-none');

    if (_isSelected === true) {
        this.mSelected.Data =_data;
        this.updateSelectedItemDetailPanel(_data);
        selectedOverLay.showThisImg(true);
    }

    if (_data.ShowAmount === true) {
        var amountLabel = $('<div class="label text-font-very-small font-shadow-outline"/>'); //font-size-13
        imageLayout.append(amountLabel);
        amountLabel.html('' + _data.Amount + '');
        amountLabel.css('color', _data.AmountColor);
    }

    // set up event listeners
    image.click(this, function(_event) {
        var element = $(this);
        if (KeyModiferConstants.CtrlKey in _event && _event[KeyModiferConstants.CtrlKey] === true) {
            image.unbindTooltip();
            self.notifyBackendRemoveItemFromStash(_data);
        }
        else if (selectedOverLay.hasClass('display-block') === false) {
            selectedOverLay.showThisImg(true);
            self.selectItem(element);
        }
    });
    image.bindTooltip({ contentType: 'ui-item', entityId: _data.Owner, itemId: _data.ID, itemOwner: 'itemspawner'});
};

ModItemSpawnerScreen.prototype.showBlankSearchResult = function(_text)
{
    var foundNothingLabel = $('<div class="find-no-result-container text-font-normal font-bold font-color-negative-value font-align-center"/>');
    this.mSearch.ResultButtons = [];
    this.mSearch.ResultPageList.empty();
    this.mSearch.ListScrollContainer.empty();
    this.mSearch.ListScrollContainer.append(foundNothingLabel);
    this.mCanClickNext = false;
    this.mSearch.Found.html('');
    foundNothingLabel.html(_text);
}

ModItemSpawnerScreen.prototype.fillSearchItemResult = function(_data)
{
    var num = _data.length;
    this.mSearch.Result = [];

    if (num === 0) {
        this.showBlankSearchResult('No Item Matches');
        return;
    }

    this.mSearch.ResultButtons = [];
    this.mSearch.ResultPageList.empty();
    this.mSearch.ListScrollContainer.empty();
    this.mCanClickNext = false;
    // annouce the search result
    this.mSearch.Found.html('Found ' + _data.length + ' item' + (_data.length > 1 ? 's' : ''));

    if (num <= this.mItemPerPage) {
        this.mSearch.Result.push(_data);
        this.createResultPageButton(1);
    }
    else {
        var pageNum = 0;

        while(_data.length >= this.mItemPerPage) {
            this.mSearch.Result.push(_data.splice(0, this.mItemPerPage));
        }

        if (_data.length > 0)
            this.mSearch.Result.push(_data);

        this.createResultPageButton(this.mSearch.Result.length);
    }

    // create result page content
    this.loadSearchItemResultByPage(0);
};

ModItemSpawnerScreen.prototype.loadSearchItemResultByPage = function(_index)
{
    this.mSearch.SelectedPage = _index;
    this.mSearch.ListScrollContainer.empty();
    var data = this.mSearch.Result[_index];
    var self = this;

    for (var i = 0; i < data.length; i++) {
        var itemContainer = $('<div class="item-container"/>');
        this.mSearch.ListScrollContainer.append(itemContainer);
        
        var imageLayout = $('<div class="item-layout"/>');
        itemContainer.append(imageLayout);
        var image = imageLayout.createImage(Path.GFX + data[i].ImagePath, null, null, '');
        image.data('item', data[i]);

        if (data[i].LayerImagePath.length > 0) {
            imageLayout.createImage(Path.ITEMS + data[i].LayerImagePath, null, null, 'no-pointer-events');
        }

        // set up event listeners
        image.click(this, function(_event) {
            var element = $(this);
            var elementData = element.data('item');
            if (KeyModiferConstants.CtrlKey in _event && _event[KeyModiferConstants.CtrlKey] === true)
                self.notifyBackendAddItemToStash(elementData, true);
            else
                self.selectItem(element);
        });

        image.bindTooltip({ contentType: 'ui-element', elementId: data[i].ID, elementOwner: 'searchresult' });
    }

    this.mSearch.ResultButtons.forEach(function (_b) {
        _b.enableButton(_b.data('index') != _index);
    });
}

ModItemSpawnerScreen.prototype.createResultPageButton = function(_num)
{
    var self = this;
    this.mPageMap = [];
    this.mCurrentMaxPage = _num - 1;
    this.mCanClickNext = _num > 1;

    if (_num > this.mMaxVisiblePage) {
        var previousButtonLayout = $('<div class="l-flex-button-39-39"/>');
        this.mSearch.ResultPageList.append(previousButtonLayout);
        var previousButton = previousButtonLayout.createImageButton(Path.GFX + 'ui/skin/arrow_left.png', function(_button) {
           self.moveToPreviousResultPage();
        }, '', 10);
        previousButton.enableButton(this.mCanClickNext);
    }

    var visiblePage = Math.min(this.mMaxVisiblePage, _num);
    for (var i = 0; i < visiblePage; i++) {
        var buttonLayout = $('<div class="l-flex-button-39-39"/>');
        this.mSearch.ResultPageList.append(buttonLayout);
        var button = buttonLayout.createTextButton('' + (i + 1) + '', function(_button) {
            self.loadSearchItemResultByPage(_button.data('index'));
        }, '', 10);
        button.data('index', i);
        this.mPageMap.push(i);
        this.mSearch.ResultButtons.push(button);
    }
    
    if (_num > this.mMaxVisiblePage) {
        var nextButtonLayout = $('<div class="l-flex-button-39-39"/>');
        this.mSearch.ResultPageList.append(nextButtonLayout);
        var nextButton = nextButtonLayout.createImageButton(Path.GFX + 'ui/skin/arrow_right.png', function(_button) {
            self.moveToNextResultPage();
        }, '', 10);
        nextButton.enableButton(this.mCanClickNext);
    }
}

ModItemSpawnerScreen.prototype.updatePageNumButtons = function()
{
    var self = this;
    this.mSearch.ResultButtons.forEach(function (_button, _index) {
        var pageIndex = self.mPageMap[_index];
        _button.changeButtonText('' + (pageIndex + 1) + '');
        _button.data('index', pageIndex);
    });
}

ModItemSpawnerScreen.prototype.onPressingPreviousResultPage = function( _idk )
{
    if (this.mCanClickNext === true)
        this.moveToPreviousResultPage();
}
ModItemSpawnerScreen.prototype.moveToPreviousResultPage = function()
{
    if (--this.mSearch.SelectedPage < 0)
        this.mSearch.SelectedPage = this.mCurrentMaxPage;

    if (this.mSearch.Result.length > this.mMaxVisiblePage // only when there is more pages than you can see
        && this.mPageMap.indexOf(this.mSearch.SelectedPage) < 0) { // when the page num is outside of those you can see
        this.mPageMap.splice(0, 0, this.mSearch.SelectedPage); // add to the first slot
        this.mPageMap.pop(); // remove the last slot

        // update
        this.updatePageNumButtons();
    }

    this.loadSearchItemResultByPage(this.mSearch.SelectedPage);
}

ModItemSpawnerScreen.prototype.onPressingNextResultPage = function( _idk )
{
    if (this.mCanClickNext === true)
        this.moveToNextResultPage();
}
ModItemSpawnerScreen.prototype.moveToNextResultPage = function()
{
    if (++this.mSearch.SelectedPage > this.mCurrentMaxPage)
        this.mSearch.SelectedPage = 0;

    if (this.mSearch.Result.length > this.mMaxVisiblePage // only when there is more pages than you can see
        && this.mPageMap.indexOf(this.mSearch.SelectedPage) < 0) { // when the page num is outside of those you can see
        this.mPageMap.splice(0, 1); //  remove the first slot
        this.mPageMap.push(this.mSearch.SelectedPage); // add to the last slot

        // update
        this.updatePageNumButtons();
    }

    this.loadSearchItemResultByPage(this.mSearch.SelectedPage);
}

ModItemSpawnerScreen.prototype.selectItem = function(_element)
{
    var hasData = this.mSelected.Data !== null && this.mSelected.Data !== undefined;
    var index = hasData ? this.mSelected.Data.Index : null;

    if (_element !== null && _element.length > 0) {
        this.mSelected.Data = _element.data('item');
        this.updateSelectedItemDetailPanel(this.mSelected.Data);
    }
    else {
        this.mSelected.Data = null;
        this.updateSelectedItemDetailPanel(null);
    }

    if (hasData && index !== null) {
        var selectedOverlay = this.mStash.Slot[index].find('.is-selected:first');
        selectedOverlay.showThisImg(false);
    }
};

ModItemSpawnerScreen.prototype.deselectStashItem = function(_index)
{
    var hasData = this.mSelected.Data !== null && this.mSelected.Data !== undefined;
    var index = hasData ? this.mSelected.Data.Index : null;

    if (hasData && index !== null && (_index === undefined || _index === null || index === _index)) {
        this.mSelected.Data = null;
        var selectedOverLay = this.mStash.Slot[index].find('.is-selected:first');
        selectedOverLay.showThisImg(false);
        this.updateSelectedItemDetailPanel(null);
    }
};

ModItemSpawnerScreen.prototype.isFromStash = function(_element)
{
    if (_element === null || _element === undefined || _element.length === 0) return false;
    if (_element.data('item') === null || _element.data('item') === undefined) return false;
    return _element.data('item').Index !== null;
};

ModItemSpawnerScreen.prototype.updateSelectedItemDetailPanel = function(_data)
{
    if (_data === null || _data === undefined) {
        this.revertToDefault();
        return;
    }

    var self = this;
    var fromStash = _data.Index !== null;
    this.updateDisplayItem(_data);
    this.mAddButton.enableButton(true);
    this.mAddButton.changeButtonText(fromStash ? 'Duplicate' : 'Add');
    this.mSelected.Amount.removeClass('no-pointer-events');

    if (_data.ShowAmount === true && typeof _data.Amount != 'string') {
        this.mSelected.Amount.val('' + _data.Amount + '');
    }
    else { //if (this.mSelected.Amount.getInputText() === '-x-') {
        this.mSelected.Amount.val('' + this.mAmount + '');
    }

    this.mSelected.Name.val(_data.Name);
    this.mNameButton.enableButton(_data.CanChangeName);
    if (_data.CanChangeName === true)
        this.mSelected.Name.removeClass('no-pointer-events');
    else
        this.mSelected.Name.addClass('no-pointer-events');

    this.mRerollButton.enableButton(_data.CanChangeStats && fromStash);
    if (_data.CanChangeStats === true) {
        var attribute = _data.Attribute;
        this.layoutAttributeInputs(attribute);
        this.mSelected.Attribute.EffectBonus.Icon.attr('src', Path.GFX + (_data.EffectIcon !== undefined ? _data.EffectIcon : 'ui/icons/special.png'));
        this.mSelected.AttributeContainer.removeClass('is-grayscale');
        $.each(this.mSelected.Attribute, function(_key, _definition) {
            var attr = self.mSelected.Attribute[_key];
            if (_key in attribute) {
                attr.Input.val('' + attribute[_key] + attr.Postfix);
                attr.Input.removeClass('no-pointer-events');
            }
            else {
                attr.Input.val('-x-');
                attr.Input.addClass('no-pointer-events');
            }
        }); 
    }
    else {
        this.layoutAttributeInputs(null);
        this.mSelected.AttributeContainer.addClass('is-grayscale');
        $.each(this.mSelected.Attribute, function(_key, _definition) {
            _definition.Input.val('-x-');
            _definition.Input.addClass('no-pointer-events');
        });
    }
};

// shows only the stats in _attribute, or the default grid when it is null
ModItemSpawnerScreen.prototype.layoutAttributeInputs = function(_attribute)
{
    var self = this;
    var definitions = this.mSelected.Attribute;
    var columns = this.mSelected.InputColumns;
    $.each(definitions, function(_key, _definition) {
        self.mSelected.InputPool.append(_definition.Row);
    });

    if (_attribute === null || _attribute === undefined) {
        for (var i = 0; i < ModItemsSpawner.InputCategory.length; i++) {
            ModItemsSpawner.InputCategory[i].forEach(function(_key) {
                columns[i].append(definitions[_key].Row);
            });
        }
        return;
    }

    var column = 0, count = 0;
    ModItemsSpawner.AttributeOrder.forEach(function(_key) {
        if (!(_key in _attribute) || !(_key in definitions))
            return;

        while (column < columns.length && count >= ModItemsSpawner.ColumnCapacity[column]) {
            column++;
            count = 0;
        }

        if (column >= columns.length)
            return;

        columns[column].append(definitions[_key].Row);
        count++;
    });
};

ModItemSpawnerScreen.prototype.updateDisplayItem = function(_data)
{
    var self = this;
    this.mSelected.Layout.empty();
    var image = this.mSelected.Layout.createImage(Path.GFX + _data.ImagePath, null, null, '');

    var overlays = _data.ImageOverlayPath;
    if (overlays !== undefined && overlays !== '' && overlays.length > 0) {
        overlays.forEach(function (_imagePath) {
            if (_imagePath === '') return;
            var overlayImage = self.mSelected.Layout.createImage(Path.ITEMS + _imagePath, null, null, 'no-pointer-events');
        });
    }

    if (_data.Index !== null)
        image.bindTooltip({ contentType: 'ui-item', entityId: _data.Owner, itemId: _data.ID, itemOwner: 'itemspawner'});
    else
        image.bindTooltip({ contentType: 'ui-element', elementId: _data.ID, elementOwner: 'searchresult' });
};

ModItemSpawnerScreen.prototype.revertToDefault = function()
{
    this.mAddButton.enableButton(false);
    this.mRerollButton.enableButton(false);
    this.mSelected.Name.val('');
    this.mSelected.Name.addClass('no-pointer-events');
    this.mSelected.Amount.val('-x-');
    this.mSelected.Amount.addClass('no-pointer-events');
    this.layoutAttributeInputs(null);
    this.mSelected.AttributeContainer.addClass('is-grayscale');
    $.each(this.mSelected.Attribute, function(_key, _definition) {
        _definition.Input.val('-x-');
        _definition.Input.addClass('no-pointer-events');
    }); 
    this.mSelected.Layout.find('img').each(function(index, element) {
        var image = $(element);
        image.unbindTooltip();

        if (index === 0)
            image.attr('src', Path.GFX + 'ui/items/slots/inventory_slot_bag.png');
        else
            image.remove();
    });
};

ModItemSpawnerScreen.prototype.gatherAttributes = function()
{
    var result = {};
    var attr = this.mSelected.Attribute;
    $.each(attr, function(_key, _definition) {
        var v = parseInt(attr[_key].Input.getInputText());
        if (isNaN(v) === false) {
            result[_key] = v;
        } 
    });
    return result;
};

ModItemSpawnerScreen.prototype.getStashItem = function(_index)
{
    for (var i = 0; i < this.mStash.Data.length; i++) {
        if (this.mStash.Data[i].Index === _index) {
            return {
                Index: i,
                Item: this.mStash.Data[i],
            };
        }
    }
    return null;
};

ModItemSpawnerScreen.prototype.notifyBackendOnConnected = function()
{
	SQ.call(this.mSQHandle, 'onScreenConnected');
};

ModItemSpawnerScreen.prototype.notifyBackendOnDisconnected = function()
{
	SQ.call(this.mSQHandle, 'onScreenDisconnected');
};

ModItemSpawnerScreen.prototype.notifyBackendOnShown = function()
{
    SQ.call(this.mSQHandle, 'onScreenShown');
};

ModItemSpawnerScreen.prototype.notifyBackendOnHidden = function()
{
    SQ.call(this.mSQHandle, 'onScreenHidden');
};

ModItemSpawnerScreen.prototype.notifyBackendOnAnimating = function()
{
    SQ.call(this.mSQHandle, 'onScreenAnimating');
};

ModItemSpawnerScreen.prototype.notifyBackendCloseButtonPressed = function()
{
    SQ.call(this.mSQHandle, 'onCloseButtonPressed');
};

ModItemSpawnerScreen.prototype.notifyBackendSeachItemBy = function( _text )
{
    var self = this;
    var filter = this.mSearch.Filter;

    if (_text.length <= 1) {
        this.mSearch.ListScrollContainer.empty();
        this.mSearch.Found.html('');
        return;
    }

    SQ.call(this.mSQHandle, 'onSeachItemBy', [ _text, filter ], function(_data) {
        if (_data === undefined || _data === null || !jQuery.isArray(_data)) {
            console.error('ERROR: Failed to search for item. Invalid data result.');
            self.showBlankSearchResult('Error!!! Can not process input')
            return;
        }

        self.fillSearchItemResult(_data);
    });
};

ModItemSpawnerScreen.prototype.notifyBackendShowAllItems = function()
{
    var self = this;
    var filter = this.mSearch.Filter;
    SQ.call(this.mSQHandle, 'onShowAllItems', filter , function(_data) {
        if (_data === undefined || _data === null || !jQuery.isArray(_data)) {
            console.error('ERROR: Failed to search for item. Invalid data result.');
            self.showBlankSearchResult('Error!!! Can not process input');
            return;
        }

        self.fillSearchItemResult(_data);
    });
};

ModItemSpawnerScreen.prototype.notifyBackendDeleteAllStashItems = function()
{
    this.mStash.Data = [];
    this.deselectStashItem();
    this.createItemContainer(this.mStash.Slot.length);
    this.updateStashLabel();
    SQ.call(this.mSQHandle, 'onDeleteAllStashItems');
}

ModItemSpawnerScreen.prototype.notifyBackendSortStashItems = function()
{
    var self = this;
    SQ.call(this.mSQHandle, 'onSortStashItems', [] , function(_data) {
        if (_data === undefined || _data === null || typeof _data !== 'object') {
            console.error('ERROR: Failed to retrieve sorted stash data. Invalid data result.');
            return;
        }
        self.addStashData(_data.Stash, true);
    });
}

ModItemSpawnerScreen.prototype.notifyBackendRepairAllStashItems = function()
{
    var self = this;
    SQ.call(this.mSQHandle, 'onRepairAllStashItems', [] , function(_data) {
        if (_data === undefined || _data === null || typeof _data !== 'object') {
            console.error('ERROR: Failed to retrieve repaired stash data. Invalid data result.');
            return;
        }
        self.addStashData(_data.Stash, true);
    });
}

ModItemSpawnerScreen.prototype.notifyBackendRestockAllStashItems = function()
{
    var self = this;
    SQ.call(this.mSQHandle, 'onRestockAllStashItems', [] , function(_data) {
        if (_data === undefined || _data === null || typeof _data !== 'object') {
            console.error('ERROR: Failed to retrieve restocked stash data. Invalid data result.');
            return;
        }
        self.addStashData(_data.Stash, true);
    });
}

ModItemSpawnerScreen.prototype.notifyBackendCheckScriptInputThenAddItem = function( _input , _dialog )
{
    var self = this;
    var script = _input.getInputText();
    _dialog.findPopupDialogOkButton().enableButton(false);
    SQ.call(this.mSQHandle, 'onCheckScriptInputThenAddItem', script , function(_data) {
        if (_data === undefined || _data === null || typeof _data !== 'object') {
            if (_data === true) {
                _input.val('Stash is Full!!!');
                _input.shakeLeftRight(5);
                return;
            }
            if (_data === false) {
                _input.val('Invalid Script!!!');
                _input.shakeLeftRight(5);
                return;
            }
            console.error('ERROR: Failed to retrieve processed data. Invalid data result.');
            return;
        }

        self.mStash.Data.push(_data);
        self.createItemEntry(_data, self.mStash.Slot[_data.Index]);
        self.updateStashLabel();
        _input.val('Item is Added!!!');
        _input.shakeLeftRight(5);
    });
}

ModItemSpawnerScreen.prototype.notifyBackendAddItemToStash = function( _itemData, isQuickAdd )
{
    var self = this;

    if (_itemData === null || _itemData === undefined) {
        console.error('ERROR: Failed to add item to stash. Undefined selected data.');
        return;
    }

    var num = isQuickAdd === true ? 1 : parseInt(this.mSelected.Amount.getInputText());
    var name = isQuickAdd === true ? '' : this.mSelected.Name.getInputText();
    var attr = isQuickAdd === true ? {} : this.gatherAttributes();
    var original_name = _itemData.Index === null ? _itemData.Name : '';
    SQ.call(this.mSQHandle, 'onAddItemToStash', [ _itemData, num, name, attr, isQuickAdd, original_name ] , function(_data) {
        if (_data === undefined || _data === null || !jQuery.isArray(_data)) {
            console.error('ERROR: Failed to add item to stash. Invalid data result.');
            return;
        }

        for (var i = 0; i < _data.length; i++) {
            self.mStash.Data.push(_data[i]);
            self.createItemEntry(_data[i], self.mStash.Slot[_data[i].Index]);
        }

        self.updateStashLabel();
    });
};

ModItemSpawnerScreen.prototype.notifyBackendRerollStats = function( _itemData )
{
    var self = this;
    var result = this.getStashItem(_itemData.Index);

    if (_itemData === null || _itemData === undefined) {
        console.error('ERROR: Failed to reroll named item stats. Undefined selected data.');
        return;
    }

    SQ.call(this.mSQHandle, 'onRerollStats', _itemData.Index , function(_data) {
        if (_data === undefined || _data === null || typeof _data !== 'object') {
            console.error('ERROR: Failed to reroll named item stats. Invalid data result.');
            return;
        }
        self.mStash.Data[result.Index] = _data;
        self.createItemEntry(_data, self.mStash.Slot[_data.Index], true);
    });
};

ModItemSpawnerScreen.prototype.notifyBackendRemoveItemFromStash = function( _data )
{
    var result = this.getStashItem(_data.Index);
    this.mStash.Slot[result.Item.Index].empty();
    if (result !== null) {
        this.mStash.Data.splice(result.Index, 1);
    }
    this.deselectStashItem(result.Item.Index);
    this.updateStashLabel();
    SQ.call(this.mSQHandle, 'onRemoveItemFromStash', result.Item.Index);
};


ModItemSpawnerScreen.prototype.notifyBackendChangeAmountOfItem = function( _index, _amount )
{
    if (_index === null || _index === undefined) return;

    var result = this.getStashItem(_index);
    this.mStash.Data[result.Index].Amount = _amount;
    this.createItemEntry(this.mStash.Data[result.Index], this.mStash.Slot[result.Item.Index]);
    var label = this.mStash.Slot[result.Item.Index].find('.label:first');
    if (label.length > 0) {
        label.html('' + _amount + '');
    }
    SQ.call(this.mSQHandle, 'onChangeAmountOfItem', [ result.Item.Index, _amount ]);
};

ModItemSpawnerScreen.prototype.notifyBackendChangeAttributeOfItem = function( _index, _key, _value )
{
    if (_index === null || _index === undefined)  return;

    var result = this.getStashItem(_index);
    this.mStash.Data[result.Index].Attribute[_key] = _value;
    this.createItemEntry(this.mStash.Data[result.Index], this.mStash.Slot[result.Item.Index]);
    SQ.call(this.mSQHandle, 'onChangeAttributeOfItem', [ result.Item.Index, _key, _value ]);
};

ModItemSpawnerScreen.prototype.notifyBackendChangeNameOfItem = function( _data )
{
    if (_data.Index === null || _data.CanChangeName === false) return;
    var result = this.getStashItem(_data.Index);
    var name = this.mSelected.Name.getInputText();
    this.mStash.Data[result.Index].Name = name;
    this.createItemEntry(this.mStash.Data[result.Index], this.mStash.Slot[result.Item.Index]);
    SQ.call(this.mSQHandle, 'onChangeNameOfItem', [ result.Item.Index, name ]);
};

ModItemSpawnerScreen.prototype.show = function (_data)
{
    this.mSelected.Data = null;
    this.loadFromData(_data);
    MSUUIScreen.prototype.show.call(this, true, false);
}


registerScreen("ModItemSpawnerScreen", new ModItemSpawnerScreen());