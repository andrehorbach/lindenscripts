// UUIDs
key CUSTOM_UUID = "c4e26f23-4f62-be83-239e-9fdeb1a82a05";
key SMOKE_UUID = "df08c8d0-3016-bb55-c3f5-80023755eea7"; 

float start_alpha = 0.5;
integer gSmokeOn = TRUE;
integer gTextOn = TRUE;
string gIntensity = "Medium"; 
float gScale = 1.0; 

list gOriginalParams = []; 

integer gMenuChannel;
integer gMenuListen;

storeOriginals() {
    gOriginalParams = [];
    integer i;
    integer num = llGetNumberOfPrims();
    for (i = 1; i <= num; i++) {
        gOriginalParams += llGetLinkPrimitiveParams(i, [PRIM_SIZE, PRIM_POS_LOCAL]);
    }
}

resetObjectScale() {
    gScale = 1.0;
    integer i;
    integer num = llGetNumberOfPrims();
    for (i = 1; i <= num; i++) {
        integer idx = (i - 1) * 2;
        vector size = llList2Vector(gOriginalParams, idx);
        vector pos = llList2Vector(gOriginalParams, idx + 1);
        llSetLinkPrimitiveParamsFast(i, [PRIM_SIZE, size, PRIM_POS_LOCAL, pos]);
    }
    updateAll();
}

updateObjectScale(float factor) {
    gScale *= factor;
    if (gScale < 0.01) gScale = 0.01;
    if (gScale > 10.0) gScale = 10.0;

    integer i;
    integer num = llGetNumberOfPrims();
    for (i = 1; i <= num; i++) {
        list params = llGetLinkPrimitiveParams(i, [PRIM_SIZE, PRIM_POS_LOCAL]);
        vector size = llList2Vector(params, 0);
        vector pos = llList2Vector(params, 1);
        
        size *= factor;
        if (i > 1) pos *= factor; 
        
        llSetLinkPrimitiveParamsFast(i, [PRIM_SIZE, size, PRIM_POS_LOCAL, pos]);
    }
    updateAll();
}

updateAll() {
    updateSmoke(start_alpha);
    updateText(start_alpha);
}

updateSmoke(float alpha) {
    llParticleSystem([]); 
    if (!gSmokeOn) { llLinkParticleSystem(2, []); return; }
    
    if (gIntensity == "Low") { alpha = 0.25; }
    else if (gIntensity == "High") { alpha = 0.75; }
   
    float base_scale = 0.6 * gScale;
    vector accel = <0.0, 0.0, -0.003 * gScale>; 
   
    llLinkParticleSystem(2, [
        PSYS_PART_FLAGS,            PSYS_PART_INTERP_COLOR_MASK | PSYS_PART_INTERP_SCALE_MASK | PSYS_PART_EMISSIVE_MASK,
        PSYS_SRC_PATTERN,           PSYS_SRC_PATTERN_ANGLE_CONE,
        PSYS_PART_START_ALPHA,      alpha,
        PSYS_PART_END_ALPHA,        0.0,
        PSYS_PART_START_COLOR,      <0.75, 0.75, 0.75>, 
        PSYS_PART_END_COLOR,        <0.2, 0.2, 0.2>,
        PSYS_PART_START_SCALE,      <base_scale * 0.1, base_scale * 0.1, 0.0>,
        PSYS_PART_END_SCALE,        <base_scale * 1.0, base_scale * 1.0, 0.0>, 
        PSYS_PART_MAX_AGE,          9.0,
        PSYS_SRC_BURST_RATE,        3.5,
        PSYS_SRC_BURST_PART_COUNT,  1,
        PSYS_SRC_BURST_SPEED_MIN,   0.04 * gScale,
        PSYS_SRC_BURST_SPEED_MAX,   0.05 * gScale,
        PSYS_SRC_ACCEL,             accel,
        PSYS_SRC_TEXTURE,           SMOKE_UUID,
        PSYS_SRC_OUTERANGLE,        0.1
    ]);
}

updateText(float alpha) {
    if (!gTextOn) { llLinkParticleSystem(3, []); return; }
   
    float base_scale = 0.6 * gScale;
    vector accel = <0.0, 0.0, -0.006 * gScale>; 
   
    llLinkParticleSystem(3, [
        PSYS_PART_FLAGS,            PSYS_PART_INTERP_COLOR_MASK | PSYS_PART_INTERP_SCALE_MASK | PSYS_PART_EMISSIVE_MASK,
        PSYS_SRC_PATTERN,           PSYS_SRC_PATTERN_ANGLE_CONE,
        PSYS_PART_START_ALPHA,      alpha - 0.15,
        PSYS_PART_END_ALPHA,        0.0,
        PSYS_PART_START_COLOR,      <0.75, 0.75, 0.75>, 
        PSYS_PART_END_COLOR,        <0.2, 0.2, 0.2>,
        PSYS_PART_START_SCALE,      <base_scale * 0.05, base_scale * 0.05, 0.0>,
        PSYS_PART_END_SCALE,        <base_scale * 0.5, base_scale * 0.5, 0.0>,  
        PSYS_PART_MAX_AGE,          9.0,
        PSYS_SRC_BURST_RATE,        3.7,
        PSYS_SRC_BURST_PART_COUNT,  1,
        PSYS_SRC_BURST_SPEED_MIN,   0.035 * gScale,
        PSYS_SRC_BURST_SPEED_MAX,   0.045 * gScale,
        PSYS_SRC_ACCEL,             accel,
        PSYS_SRC_OUTERANGLE,        0.1,
        PSYS_SRC_TEXTURE,           CUSTOM_UUID
    ]);
}

default {
    state_entry() {
        gMenuChannel = (integer)(llFrand(-1000000) - 1000000);
        storeOriginals();
        updateAll();
    }

    touch_start(integer n) {
        if (llDetectedKey(0) != llGetOwner()) return;
        llListenRemove(gMenuListen);
        gMenuListen = llListen(gMenuChannel, "", llGetOwner(), "");
        llDialog(llGetOwner(), "Emitter Controls:", ["Smoke/Text", "Intensity", "Resize", "Reset"], gMenuChannel);
    }

    listen(integer chan, string name, key id, string msg) {
        if (msg == "Smoke/Text") {
            llDialog(id, "Toggles:", ["Smoke On/Off", "Text On/Off", "Back"], gMenuChannel);
        }
        else if (msg == "Smoke On/Off") { gSmokeOn = !gSmokeOn; updateAll(); }
        else if (msg == "Text On/Off") { gTextOn = !gTextOn; updateAll(); }
        else if (msg == "Intensity") {
            llDialog(id, "Select Intensity:", ["Low", "Medium", "High"], gMenuChannel);
        }
        else if (msg == "Low" || msg == "Medium" || msg == "High") {
            gIntensity = msg; updateAll();
        }
        else if (msg == "Resize") {
            llDialog(id, "Resize (Current Scale: " + (string)((integer)(gScale * 100)) + "%)", 
                ["+1%", "+5%", "+10%", "-1%", "-5%", "-10%", "Size Reset", "Back"], gMenuChannel);
        }
        else if (msg == "+1%")  updateObjectScale(1.01);
        else if (msg == "+5%")  updateObjectScale(1.05);
        else if (msg == "+10%") updateObjectScale(1.10);
        else if (msg == "-1%")  updateObjectScale(0.99);
        else if (msg == "-5%")  updateObjectScale(0.95);
        else if (msg == "-10%") updateObjectScale(0.90);
        else if (msg == "Size Reset") resetObjectScale();
        else if (msg == "Back") {
            llDialog(id, "Emitter Controls:", ["Smoke/Text", "Intensity", "Resize", "Reset"], gMenuChannel);
        }
        else if (msg == "Reset") llResetScript();
    }
}

/*//-- License Text --//*/ /*// Free to copy, use, modify, with attribution. If sold/transfered, script must be locked. //*/ /*// ©2023 (CC-BY) [ http://creativecommons.org/licenses/by/3.0 ] //*/
 /*// Andrek Titanium [ https://andrektitanium.vercel.app ] //*/ /*// All usages must contain a plain text copy of the previous 2 lines. //*/ /*//-- --//*/