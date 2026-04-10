######################
####  buildroot  #####
######################
.PHONY: buildroot/build
buildroot/build:
	@ git clone git@github.com:buildroot/buildroot.git
	@ cd buildroot && git checkout 56c6862bc81ef41c0fe012677eafa24381b1f76c
	@ cd buildroot && make qemu_x86_64_defconfig
	@ cd buildroot && sed -i 's/^BR2_TARGET_ROOTFS_EXT2_2=y/# BR2_TARGET_ROOTFS_EXT2_2 is not set/' .config
	@ cd buildroot && sed -i 's/.*BR2_TARGET_ROOTFS_EXT2_4.*/BR2_TARGET_ROOTFS_EXT2_4=y/' .config
	@ cd buildroot && make olddefconfig
	@ cd buildroot && make -j$(shell nproc)

#########################
####  linux kernel  #####
#########################
.PHONY: linux/build
linux/build:
	@ git clone --depth 1 -b v6.8 https://git.kernel.org/pub/scm/linux/kernel/git/torvalds/linux.git
	@ cd linux && make defconfig
	@ cd linux && make CC="gcc -std=gnu11" HOSTCC="gcc -std=gnu11"  -j$(nproc)

##########################
#########  QEMU ##########
##########################
.PHONY: qemu/build
qemu/build:
	@ git clone git@github.com:qemu/qemu.git
	@ cd qemu && git checkout v10.0.0
	@ cd qemu && python -m venv ./my-venv
	@ cd qemu && source ./my-venv/bin/activate && \
		pip install --upgrade setuptools && \
		pip install --upgrade distlib && \
		./configure --target-list=x86_64-softmmu && \
		make -j$(nproc)

.PHONY: qemu/run
qemu/run: 
	@ $(PWD)/qemu/build/qemu-system-x86_64 \
		-M pc \
		-kernel linux/arch/x86/boot/bzImage \
		-drive file=buildroot/output/images/rootfs.ext2,if=virtio,format=raw \
		-append "root=/dev/vda console=ttyS0" \
		-net nic,model=virtio \
		-net user \
 		-nographic
