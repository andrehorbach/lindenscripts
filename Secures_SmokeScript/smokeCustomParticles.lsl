// UUIDs
// Custom Image UUID - Insert the UUID of the image requested by customer.
key CUSTOM_UUID = "c4e26f23-4f62-be83-239e-9fdeb1a82a05";
// Smoke UUID - No need to change, unless you want to create a different smoke type.
key SMOKE_UUID = "df08c8d0-3016-bb55-c3f5-80023755eea7"; 

// Default "Medium" Settings
float start_alpha = 0.5;

integer gSmokeOn = TRUE;
integer gTextOn = TRUE;
string gIntensity = "Medium"; 

integer gMenuChannel;
integer gMenuListen;

// Helper to update both systems
updateAll() {
    updateSmoke(start_alpha);
    updateText(start_alpha);
}

updateSmoke(float start_alpha) {
    // ONLY checks gSmokeOn. If FALSE, it clears particles from the main prim.
    if (!gSmokeOn) { 
        llParticleSystem([]); 
        return; 
    }
    
    if (gIntensity == "Low") { start_alpha = 0.25; }
    else if (gIntensity == "High") { start_alpha = 0.75; }
   
    float scale = 0.5;
    vector accel = <0.0, 0.0, -0.003>; 
   
    llParticleSystem([
        PSYS_PART_FLAGS,            PSYS_PART_INTERP_COLOR_MASK | PSYS_PART_INTERP_SCALE_MASK | PSYS_PART_EMISSIVE_MASK,
        PSYS_SRC_PATTERN,           PSYS_SRC_PATTERN_ANGLE_CONE,
        PSYS_SRC_ANGLE_BEGIN,       0.00, 
        PSYS_SRC_ANGLE_END,         0.00,
        PSYS_PART_START_ALPHA,      start_alpha,
        PSYS_PART_END_ALPHA,        0.0,
        PSYS_PART_START_COLOR,      <0.75, 0.75, 0.75>, 
        PSYS_PART_END_COLOR,        <0.2, 0.2, 0.2>,
        PSYS_PART_START_SCALE,      <scale * 0.1, scale * 0.1, 0>,
        PSYS_PART_END_SCALE,        <scale * 1.0, scale * 1.0, 0>, 
        PSYS_PART_MAX_AGE,          9.0,
        PSYS_SRC_BURST_RATE,        3.5,
        PSYS_SRC_BURST_PART_COUNT,  1,
        PSYS_SRC_BURST_SPEED_MIN,   0.04,
        PSYS_SRC_BURST_SPEED_MAX,   0.05,
        PSYS_SRC_ACCEL,             accel,
        PSYS_SRC_TEXTURE,           SMOKE_UUID,
        PSYS_SRC_INNERANGLE,        0.0,
        PSYS_SRC_OUTERANGLE,        0.1
    ]);
}

updateText(float start_alpha) {
    // REMOVED the !gSmokeOn check. Now text only cares about gTextOn.
    if (!gTextOn) { 
        llLinkParticleSystem(LINK_ALL_CHILDREN, []); 
        return; 
    }
   
    float scale = 0.5;
    vector accel = <0.0, 0.0, -0.006>; 
   
    llLinkParticleSystem(LINK_ALL_CHILDREN, [
        PSYS_PART_FLAGS,            PSYS_PART_INTERP_COLOR_MASK | PSYS_PART_INTERP_SCALE_MASK | PSYS_PART_EMISSIVE_MASK,
        PSYS_SRC_PATTERN,           PSYS_SRC_PATTERN_ANGLE_CONE,
        PSYS_SRC_ANGLE_BEGIN,       0.00, 
        PSYS_SRC_ANGLE_END,         0.00,
        PSYS_PART_START_ALPHA,      start_alpha - 0.15,
        PSYS_PART_END_ALPHA,        0.0,
        PSYS_PART_START_COLOR,      <0.75, 0.75, 0.75>, 
        PSYS_PART_END_COLOR,        <0.2, 0.2, 0.2>,
        PSYS_PART_START_SCALE,      <scale * 0.05, scale * 0.05, 0>,
        PSYS_PART_END_SCALE,        <scale * 0.5, scale * 0.5, 0>,  
        PSYS_PART_MAX_AGE,          9.0,
        PSYS_SRC_BURST_RATE,        3.7,
        PSYS_SRC_BURST_PART_COUNT,  1,
        PSYS_SRC_BURST_SPEED_MIN,   0.035,
        PSYS_SRC_BURST_SPEED_MAX,   0.045,
        PSYS_SRC_ACCEL,             accel,
        PSYS_SRC_INNERANGLE,        0.0,
        PSYS_SRC_OUTERANGLE,        0.1,
        PSYS_SRC_TEXTURE,           CUSTOM_UUID
    ]);
}

default {
    state_entry() {
        gMenuChannel = (integer)(llFrand(-1000000) - 1000000);
        updateAll();
    }

    touch_start(integer n) {
        if (llDetectedKey(0) != llGetOwner()) return;
        llListenRemove(gMenuListen);
        gMenuListen = llListen(gMenuChannel, "", llGetOwner(), "");
        llDialog(llGetOwner(), "Emitter Controls:", ["Smoke On/Off", "Intensity", "Text On/Off", "Reset"], gMenuChannel);
    }

    listen(integer chan, string name, key id, string msg) {
        if (msg == "Smoke On/Off") gSmokeOn = !gSmokeOn;
        else if (msg == "Text On/Off") gTextOn = !gTextOn;
        else if (msg == "Intensity") {
            llDialog(id, "Select Intensity:", ["Low", "Medium", "High"], gMenuChannel);
            return;
        }
        else if (msg == "Low" || msg == "Medium" || msg == "High") gIntensity = msg;
        else if (msg == "Reset") llResetScript();
        
        updateAll();
    }
    
    changed(integer change) {
        if (change & CHANGED_LINK) updateAll(); 
    }
}