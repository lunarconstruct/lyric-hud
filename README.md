# lyric-hud
a hud for my car that displays lyrics in sync with a subsonic server !

this is quite literally my first peek into this kind of programming so its gonna be very scuffed, dont expect this to be anything polished or good

python is new to me and so is working with most physical hardware like microcontrollers so ! it's gonna be an adventure x3


## structure

### server
first is the server, which does most of the heavy lifting. it runs the lyric engine and talks to your navidrome/subsonic server. it also hosts a web ui for you to access settings. the web ui has multiple modes for viewing the lyrics.

1. standard mode
    - this mode shows everything - your connection status, settings, and of course the lyrics.
2. lyrics only mode
    - this mode is similar to standard, except it only shows the lyrics. good for displaying on your phone (mounted somewhere, not in your hands!!) or your car's infotainment system. (also just on any device i suppose lmao)
3. phone hud mode
    - this mode is a simplified version of the lyrics only mode, with black bg, white text, and flipped text which makes it perfect for using your phone as the HUD if you don't have an actual dedicated display. just throw your phone up on your dashboard with your brightness all the way up and the lyrics will reflect off of your windshield :)

using the web ui is a good option if you don't want to get specific hardware for this, but obviously not as convenient x3

#### setup
the server side is run in docker! you can use plain old docker run but i prefer compose myself. until i get a stable image up on ghcr, it can be built from source.

1. first, clone the repo to your system.
    ```
    git clone https://github.com/lunarconstruct/lyric-hud.git
    cd lyric-hud
    ```
2. then you can copy the .env and docker compose example files to their actual names...
    ```
    cp docker-compose.yml.example docker-compose.yml
    cp .env.example .env
    ```
3. the .env file will contain information about your server, such as your username and password - so keep this file safe or use a secret manager.
    ```.env
    NAVIDROME_URL=https://navidrome.example.com/rest/
    NAVIDROME_USER=your-navidrome-username
    NAVIDROME_PASSWORD=replace-with-your-password

    # you can change this if you want, but these defaults should be fine.
    NAVIDROME_CLIENT=lyric-hud
    NAVIDROME_API_VERSION=1.16.1
    ```
4. the docker-compose.yml file should be pretty straightforward, you probably won't need to make any edits unless you're trying to change the port or put behind a reverse proxy or smth (but im gonna assume you know how to do that im not a teacher lmfao)
    ```
    services:
        lyric-hud:
            container_name: lyric-hud
            build:
                context: .
                dockerfile: Dockerfile
            environment:
                NAVIDROME_URL: ${NAVIDROME_URL}
                NAVIDROME_USER: ${NAVIDROME_USER}
                NAVIDROME_PASSWORD: ${NAVIDROME_PASSWORD}
                NAVIDROME_CLIENT: ${NAVIDROME_CLIENT:-lyric-hud}
                NAVIDROME_API_VERSION: ${NAVIDROME_API_VERSION:-1.16.1}
            ports:
                - "42069:42069"
            volumes:
                - ./config:/app/web/config
                - ./cache:/app/lib/lyriq/cache
    ```
5. now you can run ```docker compose up -d```, and it should start building the image and booting up! when its done booting, it should expose the web ui, you should be able to see it at http://localhost:42069 or whatever ip you're hosting this from!!!

### microcontroller + display
the second piece of the puzzle is the microcontroller and display unit! i'll be building this with an ESP32 microcontroller and probably some sort of SSD1322 OLED display, so the code for that is going to be focused on the SSD1322 protocols(?) but maybe in the future i'll make it compatible with other types of displays x3

#### hardware
plans are for this to be built with:
- ESP32 microcontroller
- 5.5" 256x64 OLED SSD1322 Display
- 3D printed housing?
- (i have no clue if this will be adequate power but) hopefully plugs into the cigarette lighter plug in my car??


## Credits and libraries

### Python server
- [Cutlet](https://github.com/polm/cutlet) for Japanese romanization
- [fugashi](https://github.com/polm/fugashi) and [unidic-lite](https://github.com/polm/unidic-lite) for Japanese tokenization and dictionary data
- [jaconv](https://github.com/ikegami-yukino/jaconv) for kana conversion
- [korean-romanizer](https://github.com/osori/korean-romanizer) for Korean romanization
- [langdetect](https://github.com/Mimino666/langdetect) for lyric language detection
- [Requests](https://github.com/psf/requests) for Navidrome API requests
- [PyYAML](https://github.com/yaml/pyyaml) for settings files
- [lyriq by TN3W](https://github.com/tn3w/lyriq) for LRCLIB lyrics

### ESP32
- [micropython-ssd1322 by rdagger](https://github.com/rdagger/micropython-ssd1322) for the OLED display driver
- [MicroPython aioble by Jim Mussared](https://github.com/micropython/micropython-lib/tree/master/micropython/bluetooth/aioble) for Bluetooth LE support
