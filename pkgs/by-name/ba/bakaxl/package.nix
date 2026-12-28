{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  wrapGAppsHook3,
  buildFHSEnv,
  addDriverRunpath,

  webkitgtk_4_1,
  gtk3,
  libsoup_3,
  glib,
  glib-networking,
  gdk-pixbuf,
  cairo,
  pango,
  harfbuzz,
  fontconfig,
  freetype,
  dbus,
  dconf,
  bubblewrap,
  gst_all_1,

  jdk25,
  jdk21,
  jdk17,
  jdk8,
  alsa-lib,
  flite,
  gamemode,
  glfw3-minecraft,
  libdecor,
  libjack2,
  libpulseaudio,
  libusb1,
  libx11,
  libxcursor,
  libxext,
  libxi,
  libxrandr,
  libxrender,
  libxtst,
  libxxf86vm,
  openal,
  pciutils,
  pipewire,
  udev,
  vulkan-loader,
  wayland,
  xrandr,
  libGL,
  libdrm,
  libxkbcommon,
  zlib,
  expat,

  enableFHS ? false,
  webkitRenderDevice ? null,
  jdks ? [
    jdk25
    jdk21
    jdk17
    jdk8
  ],
}:

let
  version = "4.0.4";
  homepage = "https://github.com/BakaXL-Launcher/BakaXL";
  meta = {
    inherit homepage;
    description = "Minecraft launcher for managing and playing game instances";
    changelog = "${homepage}/releases/tag/${version}";
    license = lib.licenses.unfree;
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };

  # Prism passes its list through PRISMLAUNCHER_JAVA_PATHS. BakaXL instead
  # uses JAVA_HOME, PATH and common JVM locations on Linux.
  javaVersions = map (jdk: lib.versions.major jdk.version) jdks;
  missingVersions = lib.subtractLists javaVersions [
    "25"
    "21"
    "17"
    "8"
  ];
  javaHome = jdk: jdk.home or jdk;
  javaDir = jdk: "java-${lib.versions.major jdk.version}";
  javaLinks =
    dir:
    lib.optionalString (jdks != [ ]) ''
      mkdir -p "${dir}"
      ${lib.concatMapStringsSep "\n" (jdk: ''
        test -x "${javaHome jdk}/bin/java"
        ln -sT "${javaHome jdk}" "${dir}/${javaDir jdk}"
      '') jdks}
    '';

  launcherLibs = [
    webkitgtk_4_1
    gtk3
    libsoup_3
    glib
    glib-networking
    gdk-pixbuf
    cairo
    pango
    harfbuzz
    fontconfig
    freetype
    dbus
    dconf
    gst_all_1.gstreamer
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-good
    gst_all_1.gst-plugins-bad
  ];
  runtimePrograms = [
    pciutils
    xrandr
  ];

  # External Nix JVMs can use a different glibc cache and miss the OpenGL and
  # Vulkan libraries loaded by LWJGL. Expose them without overriding all of
  # the JVM dependencies with /usr/lib64.
  runtimeLibs = [
    alsa-lib
    flite
    gamemode.lib
    glfw3-minecraft
    libdecor
    libjack2
    libpulseaudio
    libusb1
    libx11
    libxcursor
    libxext
    libxi
    libxrandr
    libxrender
    libxtst
    libxxf86vm
    openal
    pipewire
    udev
    vulkan-loader
    wayland
    libGL
    libdrm
    libxkbcommon
    zlib
    expat
  ];

  libraryPath = "${addDriverRunpath.driverLink}/lib:${
    # An inherited GTK can load a newer libpangoft2 alongside WebKit's older
    # libpango, leaving pango_font_description_get_width unresolved in its helpers.
    lib.makeLibraryPath (
      [
        gtk3
        pango
        (lib.getLib stdenv.cc.cc)
      ]
      ++ runtimeLibs
    )
  }";

  unwrapped = stdenv.mkDerivation {
    pname = "bakaxl-unwrapped";
    inherit version meta;

    src = fetchurl {
      url = "${homepage}/releases/download/${version}/bakaxl-${version}-linux-x86_64.deb";
      hash = "sha256-96tQ25rp0VIDrjZtb10Wn2akjsipiTZ5sVY1RMR4NFI=";
    };

    # Keep the upstream ELF interpreter and plugin layout inside the FHS environment.
    dontUnpack = true;
    dontFixup = true;
    installPhase = ''
      runHook preInstall
      mkdir -p "$out"
      ar p "$src" data.tar.gz | tar -xz -C "$out" --strip-components=1 usr
      test -x "$out/bin/BakaXL"
      test -f "$out/lib/BakaXL/gstreamer-1.0/libgsttauriasset.so"
      # Keep one main category so desktops do not list the launcher twice.
      substituteInPlace "$out/share/applications/BakaXL.desktop" \
        --replace-fail "Exec=BakaXL" "Exec=bakaxl" \
        --replace-fail "Categories=Game;Utility;" "Categories=Game;"
      runHook postInstall
    '';
  };

  common = {
    pname = "bakaxl";
    inherit version;
    passthru = {
      inherit
        unwrapped
        jdks
        enableFHS
        webkitRenderDevice
        ;
    };
    meta = meta // {
      mainProgram = "bakaxl";
    };
  };
in
assert lib.assertMsg (lib.allUnique javaVersions) "bakaxl: choose one JDK per Java major version.";
assert lib.assertMsg (
  webkitRenderDevice == null
  || (builtins.isString webkitRenderDevice && lib.hasPrefix "/" webkitRenderDevice)
) "bakaxl: webkitRenderDevice must be null or an absolute device path as a string.";
lib.warnIf (missingVersions != [ ])
  "bakaxl: jdks replaces the entire default list, it does not merge it. Java ${lib.concatStringsSep ", " missingVersions} not bundled. Instances may have no compatible Java, especially with jdks = [ ]."
  (
    if enableFHS then
      buildFHSEnv (
        common
        // {
          targetPkgs =
            _:
            [
              unwrapped
              bubblewrap
            ]
            ++ launcherLibs
            ++ runtimePrograms
            ++ runtimeLibs;

          # In the x86_64 FHS, /usr/lib is an absolute link to /usr/lib64.
          extraBuildCommands =
            javaLinks "$out/usr/lib64/jvm"
            + lib.optionalString (jdks != [ ]) ''
              ln -s "/usr/lib/jvm/${javaDir (builtins.head jdks)}/bin/java" "$out/usr/bin/java"
            '';

          profile = ''
            ${lib.optionalString (webkitRenderDevice != null) ''
              export WEBKIT_WEB_RENDER_DEVICE_FILE=${lib.escapeShellArg webkitRenderDevice}
            ''}
            export GIO_EXTRA_MODULES="/usr/lib/gio/modules''${GIO_EXTRA_MODULES:+:$GIO_EXTRA_MODULES}"
            export GST_PLUGIN_PATH_1_0="/usr/lib/BakaXL/gstreamer-1.0:/usr/lib/gstreamer-1.0''${GST_PLUGIN_PATH_1_0:+:$GST_PLUGIN_PATH_1_0}"
            export LD_LIBRARY_PATH="${libraryPath}''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
            ${lib.optionalString (jdks != [ ]) ''
              export JAVA_HOME="/usr/lib/jvm/${javaDir (builtins.head jdks)}"
            ''}
          '';

          runScript = "/usr/bin/BakaXL";
          extraInstallCommands = ''
            ln -s ${unwrapped}/share "$out/share"
          '';
        }
      )
    else
      stdenv.mkDerivation (
        common
        // {
          dontUnpack = true;
          nativeBuildInputs = [
            autoPatchelfHook
            wrapGAppsHook3
          ];
          buildInputs = launcherLibs ++ [ (lib.getLib stdenv.cc.cc) ];

          installPhase = ''
            runHook preInstall
            install -Dm755 ${unwrapped}/bin/BakaXL "$out/bin/bakaxl"
            cp -r ${unwrapped}/lib ${unwrapped}/share "$out/"
            chmod -R u+w "$out/lib" "$out/share"
            ${javaLinks "$out/share/bakaxl/jvm"}
            runHook postInstall
          '';

          preFixup = ''
            gappsWrapperArgs+=(
              --prefix GST_PLUGIN_PATH_1_0 : "$out/lib/BakaXL/gstreamer-1.0"
              --prefix LD_LIBRARY_PATH : "${libraryPath}"
              --prefix PATH : "${lib.makeBinPath (jdks ++ runtimePrograms)}"
              ${lib.optionalString (webkitRenderDevice != null) ''
                --set WEBKIT_WEB_RENDER_DEVICE_FILE ${lib.escapeShellArg webkitRenderDevice}
              ''}
              ${lib.optionalString (jdks != [ ]) ''
                --set JAVA_HOME "${javaHome (builtins.head jdks)}"
              ''}
            )
          '';
        }
      )
  )
