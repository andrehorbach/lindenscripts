// UUIDs
// Custom Image UUID - Insert the UUID of the image requested by customer.
key CUSTOM_UUID = "c4e26f23-4f62-be83-239e-9fdeb1a82a05";
// Smoke UUID - No need to change, unless you want to create a different smoke type.
key SMOKE_UUID = "df08c8d0-3016-bb55-c3f5-80023755eea7"; 

integer gSmokeOn = TRUE;
integer gTextOn = TRUE;
string gIntensity = "Medium"; 

// Menu Channel
integer gMenuChannel;
integer gMenuListen;

// Particle Logic
updateParticles(key texture, integer isText) {
    if (!gSmokeOn && !isText) {
        llParticleSystem([]);
        return;
    }

    // Default "Medium" Settings
    float age = 9.0;
    float scale = 0.5;
    float burst_rate = 3;
    float start_alpha = 0.5;
    integer count = 1;
    vector accel = <0.0, 0.0, -0.006>; // Upward lift

    if (gIntensity == "Low") { start_alpha = 0.25; }
    else if (gIntensity == "High") { start_alpha = 0.75; }

    list params = [
        PSYS_PART_FLAGS,            PSYS_PART_INTERP_COLOR_MASK | PSYS_PART_INTERP_SCALE_MASK | 
                                    PSYS_PART_EMISSIVE_MASK,
        PSYS_SRC_PATTERN,           PSYS_SRC_PATTERN_ANGLE_CONE,
        PSYS_SRC_ANGLE_BEGIN,       0.00, 
        PSYS_SRC_ANGLE_END,         0.00,
        PSYS_PART_START_ALPHA,      start_alpha,
        PSYS_PART_END_ALPHA,        0.0,
        PSYS_PART_START_COLOR,      <0.75, 0.75, 0.75>, // Realistic Grey
        PSYS_PART_END_COLOR,        <0.2, 0.2, 0.2>,
        PSYS_PART_START_SCALE,      <scale * 0.1, scale * 0.1, 0>,
        PSYS_PART_END_SCALE,        <scale * 1.0, scale * 1.0, 0>, 
        PSYS_PART_MAX_AGE,          age,
        PSYS_SRC_BURST_RATE,        burst_rate,
        PSYS_SRC_BURST_PART_COUNT,  count,
        PSYS_SRC_BURST_SPEED_MIN,   0.04,
        PSYS_SRC_BURST_SPEED_MAX,   0.05,
        PSYS_SRC_ACCEL,             accel,
        PSYS_SRC_TEXTURE,           texture,
        PSYS_SRC_INNERANGLE, 0.0,
        PSYS_SRC_OUTERANGLE, 0.1
    ];

    if(isText) {
        // Custom text rises faster and is more visible
        params += [PSYS_PART_START_ALPHA, 0.6, PSYS_SRC_BURST_PART_COUNT, 1, PSYS_SRC_ACCEL, <0,0,0.8>];
    }

    llParticleSystem(params);
}

default {
    state_entry() {
        // Initial particle start
        updateParticles(SMOKE_UUID, FALSE);
        gMenuChannel = (integer)(llFrand(-1000000) - 1000000);
        llSetTimerEvent(7.0); 
    }

    touch_start(integer total_number) {
        if (llDetectedKey(0) == llGetOwner()) {
            llListenRemove(gMenuListen);
            gMenuListen = llListen(gMenuChannel, "", llGetOwner(), "");
            
            string status = "\nSmoke: " + (string)gSmokeOn + 
                            "\nCustom Text: " + (string)gTextOn + 
                            "\nIntensity: " + gIntensity;
                            
            llDialog(llGetOwner(), "Emitter Controls:" + status, 
                ["Smoke On/Off", "Intensity", "Text On/Off", "Reset"], gMenuChannel);
        }
    }

    listen(integer channel, string name, key id, string message) {
        if (message == "Smoke On/Off") gSmokeOn = !gSmokeOn;
        else if (message == "Text On/Off") gTextOn = !gTextOn;
        else if (message == "Intensity") {
            llDialog(id, "Select Intensity:", ["Low", "Medium", "High"], gMenuChannel);
            return;
        }
        else if (message == "Low" || message == "Medium" || message == "High") gIntensity = message;
        else if (message == "Reset") llResetScript();

        updateParticles(SMOKE_UUID, FALSE);
    }

    timer() {
        if (gSmokeOn && gTextOn && CUSTOM_UUID != NULL_KEY) {
            updateParticles(CUSTOM_UUID, TRUE);
            llSleep(0.2); 
            updateParticles(SMOKE_UUID, FALSE);
        }
    }
}