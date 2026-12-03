tar --exclude='./Kernel-Hardened' \
    --exclude='./kernel-fastheaders-2026' \
    --exclude='./_Kernels' \
    --exclude='./rpmbuild' \
    --exclude='./.cache' \
    -cvzf KBuild-OLD.tar.gz .
