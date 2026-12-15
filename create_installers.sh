# Linux
./zig.0.13.sh build -Dinstaller-data=$HOME/git/itzulpenak/$1/data -Doptimize=ReleaseSmall -Dcpu=baseline
mv zig-out/bin/installer embed_installer/src
cd embed_installer
./build_embedded.sh
cd ..
mv embed_installer/zig-out/bin/embed_installer $HOME/git/itzulpenak/$1/instalatzailea/$1_euskaraz_linux

# ARM Linux
./zig.0.13.sh build -Dinstaller-data=$HOME/git/itzulpenak/$1/data -Dtarget=aarch64-linux-gnu -Doptimize=ReleaseSmall 
mv zig-out/bin/installer $HOME/git/itzulpenak/$1/instalatzailea/$1_euskaraz_arm_linux
# MacOS M1
./zig.0.13.sh build -Dinstaller-data=$HOME/git/itzulpenak/$1/data -Dtarget=aarch64-macos -Doptimize=ReleaseSmall 
mv zig-out/bin/installer $HOME/git/itzulpenak/$1/instalatzailea/$1_euskaraz_macos_m1
# MacOS
./zig.0.13.sh build -Dinstaller-data=$HOME/git/itzulpenak/$1/data -Dtarget=x86_64-macos -Doptimize=ReleaseSmall 
mv zig-out/bin/installer $HOME/git/itzulpenak/$1/instalatzailea/$1_euskaraz_macos
# Windows
./zig.0.13.sh build -Dinstaller-data=$HOME/git/itzulpenak/$1/data -Dtarget=x86_64-windows -Doptimize=ReleaseSmall 
mv zig-out/bin/installer.exe $HOME/git/itzulpenak/$1/instalatzailea/$1_euskaraz.exe