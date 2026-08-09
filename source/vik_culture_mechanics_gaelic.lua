-------------------------------------------------------------------------------
--------------------------- GAELIC CULTURE MECHANICS --------------------------
-------------------------------------------------------------------------------
-- Original Creative Assembly script
-- Created by Joy: 05/09/2017
-- Last vanilla update: 10/08/2018 Craig
--
-- Community modification: Mide High Cross Legitimacy Fix
-- Repository: daddydooley1993/Mide-High-Cross-Legitimacy-Fix
-- Modified: 09/08/2026
-- Purpose: adds High Cross I/II building legitimacy to Mide (+5/+10), using
-- the same start-of-turn delta method used by vanilla Circenn Souterrains.
-------------------------------------------------------------------------------

-- Unique culture mechanics for Gaelic

G_LEGITIMACY = 9
G_LEGITIMACY_LAST_TURN = 9
G_LEGITIMACY_LEVEL = 3
G_LAND = 0
G_LAND_BONUS_1 = false
G_LAND_BONUS_2 = false
G_LAND_BONUS_3 = false
G_FIRST_BOOT = false
G_LEGITIMACY_ALLY = 5
G_LEGITIMACY_SETTLEMENTS = 4
G_LEGITIMACY_CONFEDERATION = 0
G_LEGITIMACY_FAIR = 0
G_LEGITIMACY_TECH = 0
G_LEGITIMACY_EVENT = 0
G_LEGITIMACY_DECAY = 0
G_LEGITIMACY_RAID = 0
G_LEGITIMACY_BUILDING = 0
M_HIGH_CROSS_LEGITIMACY = 0

M_TECH_LEADER = false
M_TECH_TRADE = false
	
-- Listeners
function Add_Gaelic_Mechanics_Listeners()
output("#### Adding Gaelic Mechanics Listeners ####")
	cm:add_listener( -- Start of the turn - player is Midhe
		"FactionTurnStart_GaelicMechanics_Midhe",
		"FactionTurnStart",
		function(context) return context:faction():name() == "vik_fact_mide" and cm:model():world():faction_by_key("vik_fact_mide"):is_human() == true end,
		function(context) GaelicStartMechanicsChecks(context, "vik_fact_mide") end,
		true
	);
	cm:add_listener( -- End of the turn
		"FactionTurnEnd_Mide",
		"FactionTurnEnd",
		function(context) return context:faction():name() == "vik_fact_mide" and cm:model():world():faction_by_key("vik_fact_mide"):is_human() == true end,
		function(context) GaelicEndMechanicsChecks(context) end,
		true
	);
	cm:add_listener( -- Used as reinforcement during a battle - player is Midhe
		"CharacterCompletedBattle_Midhe",
		"CharacterCompletedBattle",
		function(context) return context:character():faction():name() == "vik_fact_mide" and cm:model():world():faction_by_key("vik_fact_mide"):is_human() == true end,
		function(context) GaelicDefendAlly(context, "vik_fact_mide") end,
		true
	);
	cm:add_listener( -- Become allies with another faction - player is Midhe and offering
		"PositiveDiplomaticEvent_GaelicMechanics_Midhe",
		"PositiveDiplomaticEvent",
		function(context) return context:proposer():name() == "vik_fact_mide" and cm:model():world():faction_by_key("vik_fact_mide"):is_human() == true end,
		function(context) GaelicBecomeAllies(context, "vik_fact_mide") end,
		true
	);
	cm:add_listener( -- Become allies with another faction - player is Midhe and accepting
		"PositiveDiplomaticEvent_GaelicMechanics_Midhe",
		"PositiveDiplomaticEvent",
		function(context) return context:recipient():name() == "vik_fact_mide" and cm:model():world():faction_by_key("vik_fact_mide"):is_human() == true end,
		function(context) GaelicBecomeAlliesAccept(context, "vik_fact_mide") end,
		true
	);
	cm:add_listener( -- Confederate with an Irish faction - player is Midhe
		"PositiveDiplomaticEvent_Confederate_Midhe",
		"PositiveDiplomaticEvent",
		function(context) return context:proposer():name() == "vik_fact_mide" and cm:model():world():faction_by_key("vik_fact_mide"):is_human() == true end,
		function(context) MideConfederateCheck(context, "vik_fact_mide") end,
		true
	);
	cm:add_listener( -- Player is occupying a settlement - player is Midhe
		"CharacterPerformsOccupationDecisionOccupy_GaelicMechanics_Midhe",
		"CharacterPerformsOccupationDecisionOccupy",
		function(context) return context:character():faction():name() == "vik_fact_mide" and cm:model():world():faction_by_key("vik_fact_mide"):is_human() == true end,
		function(context) GaelicOccupy(context, "vik_fact_mide") end,
		true
	);
	cm:add_listener( -- Player lost a settlement - Midhe
		"RegionChangesOwnership_GaelicMechanics_Circenn",
		"RegionChangesOwnership",
		function(context) return cm:model():world():faction_by_key("vik_fact_mide"):is_human() == true end,
		function(context) GaelicLostSettlement(context, "vik_fact_mide") end,
		true
	);
	cm:add_listener( -- Making a vassal - Midhe
		"FactionSubjugatesOtherFaction_Midhe",
		"FactionSubjugatesOtherFaction",
		function(context) return cm:model():world():faction_by_key("vik_fact_mide"):is_human() == true end,
		function(context) MidheBecomeVassal(context, "vik_fact_mide") end,
		true
	);
	cm:add_listener( -- When liberating - Mide
		"CharacterPerformsOccupationDecisionLiberate_Mide",
		"CharacterPerformsOccupationDecisionLiberate",
		function(context) return context:character():faction():name() == "vik_fact_mide" and cm:model():world():faction_by_key("vik_fact_mide"):is_human() == true end,
		function(context) MideLiberate(context, "vik_fact_mide") end,
		true
	);
	cm:add_listener( -- Become allies with another faction - player is Midhe and accepting
		"NegativeDiplomaticEvent_Recipient_Midhe",
		"NegativeDiplomaticEvent",
		function(context) return context:recipient():name() == "vik_fact_mide" and cm:model():world():faction_by_key("vik_fact_mide"):is_human() == true end,
		function(context) GaelicLostAlly(context, "vik_fact_mide") end,
		true
	);
	cm:add_listener( -- Confederate with an Irish faction - player is Midhe
		"NegativeDiplomaticEvent_Proposer_Midhe",
		"NegativeDiplomaticEvent",
		function(context) return context:proposer():name() == "vik_fact_mide" and cm:model():world():faction_by_key("vik_fact_mide"):is_human() == true end,
		function(context) GaelicLostAlly(context, "vik_fact_mide") end,
		true
	);
	cm:add_listener( -- Mide sacked a settlement
		"CharacterPerformsOccupationDecisionSack_Mide",
		"CharacterPerformsOccupationDecisionSack",
		function(context) return context:character():faction():name() == "vik_fact_mide" and cm:model():world():faction_by_key("vik_fact_mide"):is_human() == true end,
		function(context) GaelicSackedSettlement(context, "vik_fact_mide") end,
		true
	);
	
	if cm:model():world():faction_by_key("vik_fact_mide"):is_human() == true then
		GaelicLegitimacyCheck("vik_fact_mide");
		GaelicWorldCreated("vik_fact_mide");
	end
end


--------------------------------------------------------------------------------
----------------------------------Functions-------------------------------------
--------------------------------------------------------------------------------
function GaelicWorldCreated(faction)
	-- Set the welsh land variable. The amount of welsh land the player starts with.
	if G_FIRST_BOOT == false then
		G_LAND = GaelicLandCheck(faction);
		G_FIRST_BOOT = true;
	end
end

-- At the start of the turn 
function GaelicStartMechanicsChecks(context, faction)
	local turn_number = cm:model():turn_number();

	if context:faction():has_technology("vik_irish_civ_leader_6") == true and M_TECH_LEADER == false then 
		M_TECH_LEADER = true;
		G_LEGITIMACY = G_LEGITIMACY + 20;
		G_LEGITIMACY_TECH = G_LEGITIMACY_TECH + 20;
	elseif context:faction():has_technology("vik_irish_civ_market_5") == true and M_TECH_TRADE == false then
		M_TECH_TRADE = true;
		G_LEGITIMACY = G_LEGITIMACY + 20;
		G_LEGITIMACY_TECH = G_LEGITIMACY_TECH + 20;		
	end

	-- Gain/lose legitimacy if we have gained or lost High Crosses
	-- Mirrors Circenn's Souterrain legitimacy calculation.
	local high_cross_new = 0;
	for i = 1, #REGIONS_MAJOR_SETTLEMENTS do
		local current_region = cm:model():world():region_manager():region_by_key(REGIONS_MAJOR_SETTLEMENTS[i]);
		local current_faction = current_region:owning_faction():name();
		if current_faction == faction then
			if current_region:building_exists("vik_high_cross_1") == true then
				high_cross_new = high_cross_new + 5;
			elseif current_region:building_exists("vik_high_cross_2") == true then
				high_cross_new = high_cross_new + 10;
			end
		end
	end

	G_LEGITIMACY_BUILDING = high_cross_new - M_HIGH_CROSS_LEGITIMACY;
	G_LEGITIMACY = G_LEGITIMACY + G_LEGITIMACY_BUILDING;
	M_HIGH_CROSS_LEGITIMACY = high_cross_new;

	GaelicLegitimacyCheck(faction);
	
end

function GaelicEndMechanicsChecks(context)
	G_LEGITIMACY_ALLY = 0
	G_LEGITIMACY_SETTLEMENTS = 0
	G_LEGITIMACY_CONFEDERATION = 0
	G_LEGITIMACY_FAIR = 0
	G_LEGITIMACY_TECH = 0
	G_LEGITIMACY_EVENT = 0
	G_LEGITIMACY_DECAY = 0
	G_LEGITIMACY_RAID = 0
	G_LEGITIMACY_BUILDING = 0

	--Adjust legitimacy up/down by 1 for every 10 units raiding, based on if at war or not
	local military_list = context:faction():military_force_list();
	local raiding_units = 0
	for i = 0, military_list:num_items() - 1 do
		if military_list:item_at(i):upkeep() > 0 then
			if military_list:item_at(i):active_stance() == "MILITARY_FORCE_ACTIVE_STANCE_TYPE_LAND_RAID" or military_stance == "MILITARY_FORCE_ACTIVE_STANCE_TYPE_SEA_RAID" then
				local region = military_list:item_at(i):general_character():region();
				if region ~= nil and region:owning_faction():is_null_interface() == false and region:owning_faction():at_war_with(context:faction()) == false then
					raiding_units = raiding_units - military_list:item_at(i):unit_list():num_items()
				else
					raiding_units = raiding_units + military_list:item_at(i):unit_list():num_items()
				end
			end
		end
	end
	if raiding_units > 0 then
		raiding_units = math.ceil(raiding_units/10)
	elseif raiding_units < 0 then
		raiding_units = math.floor(raiding_units/10)
	end
	G_LEGITIMACY = G_LEGITIMACY + raiding_units;
	G_LEGITIMACY_RAID = G_LEGITIMACY_RAID + raiding_units;

		--Chance to reduce Legitimacy by 1 if the player is at war and nothing has changed it
	local faction_list = cm:model():world():faction_list();
	local war = false;
	for i = 0, faction_list:num_items() - 1 do
		local current_faction = faction_list:item_at(i);
		
		if context:faction():name() ~= current_faction:name() then
			if context:faction():at_war_with(current_faction) then
				war = true;
				break;
			end
		end
	end
	if war == true and G_LEGITIMACY_LAST_TURN == G_LEGITIMACY then
		G_LEGITIMACY = G_LEGITIMACY - 1;
		G_LEGITIMACY_DECAY = G_LEGITIMACY_DECAY - 1;
	end
	
	G_LEGITIMACY_LAST_TURN = G_LEGITIMACY

end

function GaelicDefendAlly(context, faction)
	
	local num_attackers = cm:pending_battle_cache_num_attackers()
	local num_defenders = cm:pending_battle_cache_num_defenders()
	if num_attackers > 1 then
		local main_attacker_faction = cm:pending_battle_cache_get_attacker_faction_name(1);
		local check_ally = get_faction(main_attacker_faction)
		if cm:model():world():faction_by_key("vik_fact_mide"):allied_with(check_ally) == true then
			G_LEGITIMACY = G_LEGITIMACY + 10;
			G_LEGITIMACY_ALLY = G_LEGITIMACY_ALLY + 10;
			if cm:model():world():whose_turn_is_it():name() == faction then
				GaelicLegitimacyCheck(faction);
			end
		end
	end
	
	if num_defenders > 1 then
		local main_defender_faction = cm:pending_battle_cache_get_defender_faction_name(1);
		local check_ally = get_faction(main_defender_faction)
		if cm:model():world():faction_by_key("vik_fact_mide"):allied_with(check_ally) == true then
			G_LEGITIMACY = G_LEGITIMACY + 10;
			G_LEGITIMACY_ALLY = G_LEGITIMACY_ALLY + 10;
			if cm:model():world():whose_turn_is_it():name() == faction then
				GaelicLegitimacyCheck(faction);
			end
		end
	end
	
end

function GaelicBecomeAllies(context, faction)
	-- Check if player became allied with another gaelic faction
	local other_faction;
		
	if context:character():faction():name() == faction then	
		if context:is_alliance() then
			other_faction = context:recipient();
			GaelicCheckAllied(faction, other_faction)
		end
	end
end

function GaelicBecomeAlliesAccept(context, faction)
	local other_faction;
		
	if context:character():faction():name() == faction then	
		if context:is_alliance() then
			other_faction = context:proposer();
			GaelicCheckAllied(faction, other_faction)
		end
	end
end

function GaelicLostAlly(context, faction)
	if context:character():faction():name() == faction and context:was_alliance() == true then
		output("Broke alliance")
		if faction == "vik_fact_mide" then
			G_LEGITIMACY = G_LEGITIMACY - 3;
			G_LEGITIMACY_ALLY = G_LEGITIMACY_ALLY - 3;
			GaelicLegitimacyCheck(faction);
		elseif faction == "vik_fact_circenn" then
			SCOT_LEGITIMACY = SCOT_LEGITIMACY - 3;
			SCOT_LEGITIMACY_ALLY = SCOT_LEGITIMACY_ALLY - 3;
			ScotsLegitimacyCheck(faction);
		end
	end
end

function MidheBecomeVassal(context, faction)
	-- Midhe made another faction their vassal
	output("became vassal")
	
	if context:other_faction():state_religion() == "vik_religion_irish" and context:other_faction():is_vassal_of(cm:model():world():faction_by_key("vik_fact_mide")) == true then
		local settlements = context:other_faction():region_list():num_items();
			
		G_LEGITIMACY = G_LEGITIMACY + (settlements * 2);
		G_LEGITIMACY_SETTLEMENTS = G_LEGITIMACY_SETTLEMENTS + (settlements * 2);
	end
	if cm:model():world():whose_turn_is_it():name() == faction then
		GaelicLegitimacyCheck(faction);
	end
end

function GaelicCheckAllied(faction, other_faction)
	if other_faction:state_religion() == "vik_religion_scots" and faction == "vik_fact_circenn" then
		SCOT_LEGITIMACY = SCOT_LEGITIMACY + 5;
		SCOT_LEGITIMACY_ALLY = SCOT_LEGITIMACY_ALLY + 5;
		output("Became allies with a gaelic faction");
		ScotsLegitimacyCheck(faction);
	elseif other_faction:state_religion() == "vik_religion_irish" and faction == "vik_fact_mide" then
		G_LEGITIMACY = G_LEGITIMACY + 5;
		G_LEGITIMACY_ALLY = G_LEGITIMACY_ALLY + 5;
		output("Became allies with a gaelic faction");
		GaelicLegitimacyCheck(faction);
	end
end

function GaelicOccupy(context, faction)
	--Check how many irish and scottish settlements the player own
	local regions = context:character():region():name();
	if CMSettlementIsInArea(regions, REGIONS_IRELAND) == true then
		local settlements = GaelicLandCheck(faction);
		if IsHighKing() == true then 
			if settlements > G_LAND then
				if settlements > 9 and G_LAND_BONUS_1 == false then
					G_LEGITIMACY = G_LEGITIMACY + 5;
					G_LEGITIMACY_SETTLEMENTS = G_LEGITIMACY_SETTLEMENTS + 5;
					G_LAND_BONUS_1 = true;
					if faction == "vik_fact_circenn" then
						cm:trigger_incident(faction, "vik_circenn_legitimacy_land_1", true);
					elseif faction == "vik_fact_mide" then
						cm:trigger_incident(faction, "vik_mide_legitimacy_land_1", true);
					end
				elseif settlements == 15 and G_LAND_BONUS_2 == false then
					G_LEGITIMACY = G_LEGITIMACY + 5;
					G_LEGITIMACY_SETTLEMENTS = G_LEGITIMACY_SETTLEMENTS + 5;
					G_LAND_BONUS_2 = true;
					if faction == "vik_fact_circenn" then
						cm:trigger_incident(faction, "vik_circenn_legitimacy_land_2", true);
					elseif faction == "vik_fact_mide" then
						cm:trigger_incident(faction, "vik_mide_legitimacy_land_2", true);
					end
				elseif settlements == 20 and G_LAND_BONUS_3 == false then
					G_LEGITIMACY = G_LEGITIMACY + 5;
					G_LEGITIMACY_SETTLEMENTS = G_LEGITIMACY_SETTLEMENTS + 5;
					G_LAND_BONUS_3 = true;
					if faction == "vik_fact_circenn" then
						cm:trigger_incident(faction, "vik_circenn_legitimacy_land_3", true);
					elseif faction == "vik_fact_mide" then
						cm:trigger_incident(faction, "vik_mide_legitimacy_land_3", true);
					end
				else
					G_LEGITIMACY = G_LEGITIMACY + 1;
					G_LEGITIMACY_SETTLEMENTS = G_LEGITIMACY_SETTLEMENTS + 1;
				end
				G_LAND = settlements;
			end
			output("Legitimacy is: "..G_LEGITIMACY.." and G LAND is: "..G_LAND);
			GaelicLegitimacyCheck(faction);
		end
	end
end

function GaelicLandCheck(faction)
	if faction == "vik_fact_mide" then
		local irish_settlements = CMAreaCovered(REGIONS_IRELAND, faction);
		return irish_settlements;
	elseif faction == "vik_fact_circenn" then
		local scottish_settlements = CMAreaCovered(REGIONS_SCOTLAND, faction);
		return scottish_settlements;
	end
end

function MideLiberate(context, faction)
	G_LEGITIMACY = G_LEGITIMACY + 5;
	G_LEGITIMACY_ALLY = G_LEGITIMACY_ALLY + 5;
	
	GaelicLegitimacyCheck(faction);
end

function GaelicLostSettlement(context, faction)
	
	if context:prev_faction():name() == faction then
		G_LEGITIMACY = G_LEGITIMACY - 1;
		G_LEGITIMACY_SETTLEMENTS = G_LEGITIMACY_SETTLEMENTS - 1;
		G_LAND = GaelicLandCheck(faction);
		
		if cm:model():world():whose_turn_is_it():name() == faction then
			GaelicLegitimacyCheck(faction);
		end
	end
end	

function GaelicSackedSettlement(context, faction)
	if SackExploitCheck(GetClosestSettlement(context)) then
		local settlement = context:character():region():name();
		if faction == "vik_fact_mide" then
			if CMSettlementIsInArea(settlement, REGIONS_IRELAND) == true then
				G_LEGITIMACY = G_LEGITIMACY - 5;
				G_LEGITIMACY_SETTLEMENTS = G_LEGITIMACY_SETTLEMENTS - 5;
				GaelicLegitimacyCheck(faction);
			end
		elseif faction == "vik_fact_circenn" then
			if CMSettlementIsInArea(settlement, REGIONS_SCOTLAND) == true then
				SCOT_LEGITIMACY = SCOT_LEGITIMACY - 5;
				SCOT_LEGITIMACY_SETTLEMENTS = SCOT_LEGITIMACY_SETTLEMENTS - 5;
				GaelicLegitimacyCheck(faction);
			end
		end
	end
end

function GaelicLegitimacyCheck(faction)
	-- Check the Legitimacy and apply effect

	GaelicMaximumLegitimacy();
	
	local culture_mechanics_panel_mide = find_uicomponent(cm:ui_root(), "culture_mechanics");
	
	culture_mechanics_panel_mide:InterfaceFunction("add_culture_mechanics_breakdown_factor", "culture_war_fervour_turn", 100000, "vik_legitimacy", faction);
	culture_mechanics_panel_mide:InterfaceFunction("add_culture_mechanics_breakdown_factor", "culture_ally", G_LEGITIMACY_ALLY, "vik_legitimacy", faction);
	culture_mechanics_panel_mide:InterfaceFunction("add_culture_mechanics_breakdown_factor", "culture_settlements", G_LEGITIMACY_SETTLEMENTS, "vik_legitimacy", faction);
	culture_mechanics_panel_mide:InterfaceFunction("add_culture_mechanics_breakdown_factor", "culture_raid", G_LEGITIMACY_RAID, "vik_legitimacy", faction);
	culture_mechanics_panel_mide:InterfaceFunction("add_culture_mechanics_breakdown_factor", "culture_confederation", G_LEGITIMACY_CONFEDERATION, "vik_legitimacy", faction);
	culture_mechanics_panel_mide:InterfaceFunction("add_culture_mechanics_breakdown_factor", "culture_technology", G_LEGITIMACY_TECH, "vik_legitimacy", faction);
	culture_mechanics_panel_mide:InterfaceFunction("add_culture_mechanics_breakdown_factor", "culture_events", G_LEGITIMACY_EVENT, "vik_legitimacy", faction);
	culture_mechanics_panel_mide:InterfaceFunction("add_culture_mechanics_breakdown_factor", "culture_buildings", G_LEGITIMACY_BUILDING, "vik_legitimacy", faction);
	culture_mechanics_panel_mide:InterfaceFunction("add_culture_mechanics_breakdown_factor", "culture_decrees", G_LEGITIMACY_FAIR, "vik_legitimacy", faction);
	culture_mechanics_panel_mide:InterfaceFunction("add_culture_mechanics_breakdown_factor", "culture_decay", G_LEGITIMACY_DECAY, "vik_legitimacy", faction);
		
	--Check if confederation option should be available or not
	if G_LEGITIMACY > 20 then
		MideConfederationOption(true);
	else
		MideConfederationOption(false);
	end
	
	LegitimacyUpdateBundle(faction);

	output("Legitimacy is: "..G_LEGITIMACY)
end

------------------------------------------------
---------------- Legitimacy Effect Bundles -----
------------------------------------------------

function LegitimacyUpdateBundle(faction)

	LegitimacyRemoveBundle(faction)
	LegitimacyApplyBundle(faction)
	DecreesAlertIcon(faction)

end

function LegitimacyRemoveBundle(faction)

	output("Removing Legitimacy bundles for "..faction)
	for i = 0, 5 do
		cm:remove_effect_bundle("vik_legitimacy_"..i, faction)
	end

end

function LegitimacyApplyBundle(faction)

	local legitimacy = 0
	local legitimacy_level = 0
	local culture_mechanics_panel = find_uicomponent(cm:ui_root(), "culture_mechanics");
	
	if faction == "vik_fact_mide" then
		legitimacy = G_LEGITIMACY
		legitimacy_level = G_LEGITIMACY_LEVEL
	elseif faction == "vik_fact_circenn" then
		legitimacy = SCOT_LEGITIMACY
		legitimacy_level = SCOT_LEGITIMACY_LEVEL
	end

	if legitimacy < -40 then
		legitimacy_level = 0
	elseif legitimacy >= -40 and legitimacy < -20 then
		legitimacy_level = 1
	elseif legitimacy >= -20 and legitimacy < 0 then
		legitimacy_level = 2
	elseif legitimacy >= 0 and legitimacy < 20 then
		legitimacy_level = 3
	elseif legitimacy >= 20 and legitimacy < 40 then
		legitimacy_level = 4
	else
		legitimacy_level = 5
	end

	output("Applying Legitimacy bundle for "..faction)
	cm:apply_effect_bundle("vik_legitimacy_"..legitimacy_level, faction, 0)
	culture_mechanics_panel:InterfaceFunction("set_culture_mechanics_data", "vik_legitimacy_"..legitimacy_level, faction, legitimacy, 60);
	
	if faction == "vik_fact_mide" then
		G_LEGITIMACY_LEVEL = legitimacy_level
	elseif faction == "vik_fact_circenn" then
		SCOT_LEGITIMACY_LEVEL = legitimacy_level
	end
end

function GaelicMaximumLegitimacy()
	-- Make sure Legitimacy doesn't go over 50
	if G_LEGITIMACY > 60 then
		G_LEGITIMACY = 60;
	end
	
	if G_LEGITIMACY < -60 then
		G_LEGITIMACY = -60;
	end
end

function MideConfederateCheck(context, faction)
	if faction == "vik_fact_mide" then
		if context:is_form_confederation() == true and context:character():faction():name() == faction then
			local other_faction = context:recipient();
			local other_settlements = other_faction:region_list():num_items(); 
			G_LAND = G_LAND + other_settlements;
			G_LEGITIMACY = G_LEGITIMACY - 20;
			G_LEGITIMACY_CONFEDERATION = G_LEGITIMACY_CONFEDERATION - 20;
			GaelicLegitimacyCheck(faction);
		end
	end
end

function MideConfederationOption(enable)
	local faction_list = cm:model():world():faction_list();
	for j = 0, faction_list:num_items() - 1 do
		local temp_faction = faction_list:item_at(j):name();
		
		if temp_faction ~= "vik_fact_mide" then
			cm:force_diplomacy("vik_fact_mide", temp_faction, "form confederation", enable, enable);
			cm:force_diplomacy(temp_faction, "vik_fact_mide", "form confederation", enable, enable);
		end
	end
end

------------------------------------------------
---------------- Saving/Loading ----------------
------------------------------------------------

cm:register_loading_game_callback(
	function(context)
		G_LEGITIMACY = cm:load_value("G_LEGITIMACY", 9, context);
		G_LEGITIMACY_LAST_TURN = cm:load_value("G_LEGITIMACY_LAST_TURN", 9, context);
		G_LEGITIMACY_LEVEL = cm:load_value("G_LEGITIMACY_LEVEL", 3, context);
		G_LEGITIMACY_ALLY = cm:load_value("G_LEGITIMACY_ALLY", 5, context);
		G_LEGITIMACY_SETTLEMENTS = cm:load_value("G_LEGITIMACY_SETTLEMENTS", 4, context);
		G_LEGITIMACY_CONFEDERATION = cm:load_value("G_LEGITIMACY_CONFEDERATION", 0, context);
		G_LEGITIMACY_FAIR = cm:load_value("G_LEGITIMACY_FAIR", 0, context);
		G_LEGITIMACY_TECH = cm:load_value("G_LEGITIMACY_TECH", 0, context);
		G_LAND_BONUS_1 = cm:load_value("G_LAND_BONUS_1", false, context);
		G_LAND_BONUS_2 = cm:load_value("G_LAND_BONUS_2", false, context);
		G_LAND_BONUS_3 = cm:load_value("G_LAND_BONUS_3", false, context);
		G_FIRST_BOOT = cm:load_value("G_FIRST_BOOT", false, context);
		M_TECH_LEADER = cm:load_value("M_TECH_LEADER", false, context);
		M_TECH_TRADE = cm:load_value("M_TECH_TRADE", false, context);
		G_LAND = cm:load_value("G_LAND", 0, context);
		G_LEGITIMACY_EVENT = cm:load_value("G_LEGITIMACY_EVENT", 0, context);
		G_LEGITIMACY_DECAY = cm:load_value("G_LEGITIMACY_DECAY", 0, context);
		G_LEGITIMACY_RAID = cm:load_value("G_LEGITIMACY_RAID", 0, context);
		M_HIGH_CROSS_LEGITIMACY = cm:load_value("M_HIGH_CROSS_LEGITIMACY", 0, context);
		G_LEGITIMACY_BUILDING = cm:load_value("G_LEGITIMACY_BUILDING", 0, context);
	end
);

cm:register_saving_game_callback(
	function(context)
		cm:save_value("G_LEGITIMACY", G_LEGITIMACY, context);
		cm:save_value("G_LEGITIMACY_LAST_TURN", G_LEGITIMACY_LAST_TURN, context);
		cm:save_value("G_LEGITIMACY_LEVEL", G_LEGITIMACY_LEVEL, context);
		cm:save_value("G_LEGITIMACY_ALLY", G_LEGITIMACY_ALLY, context);
		cm:save_value("G_LEGITIMACY_SETTLEMENTS", G_LEGITIMACY_SETTLEMENTS, context);
		cm:save_value("G_LEGITIMACY_CONFEDERATION", G_LEGITIMACY_CONFEDERATION, context);
		cm:save_value("G_LEGITIMACY_FAIR", G_LEGITIMACY_FAIR, context);
		cm:save_value("G_LEGITIMACY_TECH", G_LEGITIMACY_TECH, context);
		cm:save_value("G_LAND_BONUS_1", G_LAND_BONUS_1, context);
		cm:save_value("G_LAND_BONUS_2", G_LAND_BONUS_2, context);
		cm:save_value("G_LAND_BONUS_3", G_LAND_BONUS_3, context);
		cm:save_value("G_FIRST_BOOT", G_FIRST_BOOT, context);
		cm:save_value("M_TECH_LEADER", M_TECH_LEADER, context);
		cm:save_value("M_TECH_TRADE", M_TECH_TRADE, context);
		cm:save_value("G_LAND", G_LAND, context);
		cm:save_value("G_LEGITIMACY_EVENT", G_LEGITIMACY_EVENT, context);
		cm:save_value("G_LEGITIMACY_DECAY", G_LEGITIMACY_DECAY, context);
		cm:save_value("G_LEGITIMACY_RAID", G_LEGITIMACY_RAID, context);
		cm:save_value("M_HIGH_CROSS_LEGITIMACY", M_HIGH_CROSS_LEGITIMACY, context);
		cm:save_value("G_LEGITIMACY_BUILDING", G_LEGITIMACY_BUILDING, context);
	end
);
