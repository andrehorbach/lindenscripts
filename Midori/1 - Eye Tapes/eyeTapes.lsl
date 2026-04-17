integer COMMS_CHANNEL = -99876;
integer DIALOG_CHANNEL = -55443;
integer listener;
key targetTexture;

// Add your 30 UUIDs here in order. 
// Index 0 corresponds to prim named "1", Index 1 to prim "2", etc.
list texture_list = [
  "dd552e53-a569-dc6f-9d5b-ad4844135669",
  "1f08b75f-75e0-24ae-0c85-7fb90ba68159",
  "777d04d1-525a-fb3e-82fd-a6cb67bd3fcc",
  "9588e9b8-758c-ae7c-3a89-3ae6357d9790",
  "4cd85404-6787-cf34-839a-08d74d98e6ec",
  "9d4faf69-7f6b-73c7-3e50-5654db0aba7d",
  "99193d13-f6e0-c2ba-3553-84d80b86e6c4",
  "8f3bd827-1216-a451-352b-1892c3c9ee59",
  "db3574dc-5b67-6c88-d6cc-795a1e5d320e",
  "5857fa9d-8486-6609-47b0-8f1f16db532c",
  "e7234c99-9861-5056-e201-0afc77c27435",
  "d1d653ae-cb88-b878-3a1f-385122e44600",
  "e8ad5739-0d5c-e82a-1c3b-f49b0b254e8c",
  "97955dd1-644c-df02-382e-b80f59b04039",
  "d8278fc4-1a6b-f6d7-247b-0371b9022b3e",
  "025f4dc8-7851-b041-9be4-1e7654947ddc",
  "5ac37325-3a6f-5f8a-994a-f6aeead2490f",
  "62f54873-d69b-773e-21c7-8d7aa48f5db2",
  "8cf43535-1ed0-3178-0ba1-ec481edaee9b",
  "585f36d1-1cc8-946b-8b7f-7b0c251da8ca",
  "f35a6bae-2f33-787c-0155-74b50bcb59f5",
  "0939e4cb-e1bd-4797-0b5a-2c8130b77b3a",
  "2466242d-5a64-f4b3-be50-80daf790c2a8",
  "7aaca830-d9c9-9f0a-3ec6-ccc62cfdd235",
  "ed36cca8-b37a-054b-105f-e5f34963c073",
  "8d08e28a-3d99-4336-3b05-3defb11669f0",
  "a3c92096-79f3-74c5-c7bf-c6af9e5ef275",
  "4b0cf9b0-1fe6-d21b-69b4-115ca4846ec6",
  "bfb57183-f38b-740f-529a-347dc5110b93",
  "dfd3e72f-f8ca-9615-317a-d9702b749ec1"

];

show_menu(key user) {
    llListenRemove(listener);
    listener = llListen(DIALOG_CHANNEL, "", user, "");
    llSetTimerEvent(30.0); 
    llDialog(user, "\nSelect which eye to apply the texture to:", ["LEFT", "RIGHT", "BOTH"], DIALOG_CHANNEL);
}

default {
    touch_start(integer total_number) {
        key user = llDetectedKey(0);
        string clickedName = llGetLinkName(llDetectedLinkNumber(0));
        
        // Convert prim name "1" to integer 1, then subtract 1 to get list index 0
        integer index = (integer)clickedName - 1;

        if (index >= 0 && index < llGetListLength(texture_list)) {
            targetTexture = (key)llList2String(texture_list, index);
            show_menu(user);
        }
    }

    listen(integer channel, string name, key id, string message) {
        if (channel == DIALOG_CHANNEL) {
            llSetTimerEvent(0.0);
            llListenRemove(listener);
            
            // Only send if we actually have a texture stored
            if (targetTexture != NULL_KEY) {
                llRegionSayTo(llGetOwner(), COMMS_CHANNEL, message + "|" + (string)targetTexture);
            }
        }
    }

    timer() {
        llListenRemove(listener);
        llSetTimerEvent(0.0);
    }
}