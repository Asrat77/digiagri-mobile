# DigiAgriApp

This is the source code of the DigiAgriApp mobile application.

You can install it on your Android devide using f-droid

[<img src="https://fdroid.gitlab.io/artwork/badge/get-it-on.png"
     alt="Get it on F-Droid"
     height="80">](https://f-droid.org/packages/org.digiagriapp/)

## Localisation engine

The app's localised strings can be found in the `/lib/l10n/app_{language name}.arb` file. New strings can be added by just editing the file and running the localisation generation string from the button on the top right of the VSCode editor.

New languages can be added by just creating new files in the folder, maintaining the existing naming convention.

## Test f-droid

To test if the code committed works properly you can run procedure of f-droid. It is possible to follow the [quick start guide of f.droid](https://f-droid.org/en/docs/Submitting_to_F-Droid_Quick_Start_Guide/) to get more info however the following action should be done. To work properly you need at least 5GB free space and 2/4GB RAM, you need also to install Docker

1. Clone the DigiAgriApp f-droid data repository

    ```bash
    git clone --depth=1 https://gitlab.com/YOUR_ACCOUNT/fdroiddata fdroiddata
    ```

2. Clone the fdroid server repository

    ```bash
    git clone --depth=1 https://gitlab.com/fdroid/fdroidserver ~/fdroidserver
    ```

3. Run the container of f-droid server

    ```bash
    docker run --rm -itu vagrant --entrypoint /bin/bash \
    -v ./fdroiddata:/build:z \
    -v ./fdroidserver:/home/vagrant/fdroidserver:Z \
    registry.gitlab.com/fdroid/fdroidserver:buildserver
    ```

4. Inside the container launch the following code

    ```bash
    . /etc/profile
    export PATH="$fdroidserver:$PATH" PYTHONPATH="$fdroidserver"
    export JAVA_HOME=$(java -XshowSettings:properties -version 2>&1 > /dev/null | grep 'java.home' | awk -F'=' '{print $2}' | tr -d ' ')
    cd /build
    fdroid readmeta
    fdroid rewritemeta org.digiagriapp
    fdroid checkupdates --allow-dirty org.digiagriapp
    fdroid lint org.digiagriapp
    fdroid build org.digiagriapp
    ```

5. You should find the builded app in the output folder.
