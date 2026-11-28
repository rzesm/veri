#!/bin/bash

TEMP_IMG="/tmp/ssm.png"
PREVIEW_IMG="/tmp/ssm_padded.png"
SAVE_DIR="$HYPRSHOT_DIR"
rm "$TEMP_IMG"
rm "$PREVIEW_IMG"
mkdir -p "$SAVE_DIR"

# Cancel active selection if there is one
if pgrep -f "slurp" > /dev/null; then
    pkill -x wayfreeze
    pkill -x slurp
    pkill -x grim
    exit 0
fi

# Take the screenshot and check for output
wayfreeze & PID=$!; sleep .1; grim -g "$(slurp -b 00000033 -c ffffff99 -w 1)" $TEMP_IMG; kill $PID
if [ ! -f "$TEMP_IMG" ]; then
    exit 0
fi

magick "$TEMP_IMG" -resize 300x302 -background transparent -gravity center -extent 300x302 "$PREVIEW_IMG"

OPTION_OPEN="  View"
OPTION_EDIT="  Edit"
OPTION_SAVE="  Save"
OPTION_COPY="  Copy image"
OPTION_OCR="  Copy text"
OPTION_SEARCH="  Search with Google"

pkill -x rofi

# Launch Rofi and get the option
CHOICE=$(echo -en "$OPTION_OPEN\n$OPTION_EDIT\n$OPTION_SAVE\n$OPTION_COPY\n$OPTION_OCR\n$OPTION_SEARCH" | rofi -dmenu -i -theme-str "
	window {
		width: 320px;
	}
	
    mainbox {
        children: [preview, listview];
    }

    preview {
        background-image: url(\"$PREVIEW_IMG\", both);
        background-color: rgba(0, 0, 0, 0.6);
        padding: 140px;
        border-radius: 25px;
        expand: false;
    }

    listview {
    	expand: true;
    }

    entry { enabled: false; }
    prompt { enabled: false; }

    element-text {
        horizontal-align: 0.5;
        margin: 0 20 0 -20; 
    }
")

# Handle selection
case "$CHOICE" in
    *"$OPTION_OPEN"*)
        qview "$TEMP_IMG"
        ;;
    *"$OPTION_EDIT"*)
        photocraft "$TEMP_IMG"
        ;;
    *"$OPTION_SAVE"*)
        wl-copy < $TEMP_IMG
        TIMESTAMP=$(date +%Y-%m-%d-%H%M%S)
        SAVE_PATH="$SAVE_DIR/${TIMESTAMP}_hyprshot.png"
        mv "$TEMP_IMG" "$SAVE_PATH"
        notify-send "Image saved"
        ;;
    *"$OPTION_COPY"*)
        wl-copy < $TEMP_IMG
        notify-send "Image copied"
        ;;
    *"$OPTION_OCR"*)
        TEXT=$(tesseract "$TEMP_IMG" stdout)
        if [[ -z $TEXT ]]; then
            notify-send "No text detected"
        else
            wl-copy $TEXT
            notify-send "Text copied" "$TEXT"
        fi
        ;;
    *"$OPTION_SEARCH"*)
        RESPONSE=$(curl -s -H "Authorization: Client-ID 546c25a59c58ad7" -F "image=@$TEMP_IMG" https://api.imgur.com/3/upload)
        UPLOAD_URL=$(echo "$RESPONSE" | jq -r '.data.link')

        if [ "$UPLOAD_URL" != "null" ] && [ -n "$UPLOAD_URL" ]; then
            zen-browser --new-window "https://lens.google.com/uploadbyurl?url=$UPLOAD_URL"
        else
            notify-send "Failed to upload image"
        fi
        ;;
esac

rm "$TEMP_IMG"
rm "$PREVIEW_IMG"


