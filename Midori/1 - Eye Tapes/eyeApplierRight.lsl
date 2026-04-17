integer COMMS_CHANNEL = -99876;

default {
    state_entry() {
        llListen(COMMS_CHANNEL, "", NULL_KEY, "");
    }

    listen(integer channel, string name, key id, string message) {
        if (llGetOwnerKey(id) != llGetOwner()) return;

        list data = llParseString2List(message, ["|"], []);
        string side = llList2String(data, 0);
        key texture = (key)llList2String(data, 1);
    
        // Script só ativa se HUD disser "RIGHT" ou "BOTH"
        if (side == "RIGHT" || side == "BOTH") {
            llSetTexture(texture, ALL_SIDES);
        }
    }
}