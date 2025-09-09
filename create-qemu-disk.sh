#!/usr/bin/bash

set -e

# Variables
ROOTFS_URL="https://cdimage.ubuntu.com/ubuntu-base/releases/22.04.5/release/ubuntu-base-22.04.5-base-arm64.tar.gz"
DISK_IMG="ubuntu-aarch64-100M.img"
DISK_SIZE="100M"
MOUNT_DIR="./mnt_rootfs"
LOOP_DEVICE=""

echo "Downloading latest Ubuntu Base aarch64 rootfs..."
wget -c $ROOTFS_URL -O ubuntu-base-arm64.tar.gz

echo "Creating $DISK_SIZE raw disk image..."
sudo fallocate -l $DISK_SIZE $DISK_IMG

echo "Formatting disk image with ext4 filesystem..."
sudo mkfs.ext4 $DISK_IMG

sudo mkdir -p $MOUNT_DIR

echo "Setting up loop device..."
LOOP_DEVICE=$(sudo losetup --find --show $DISK_IMG)
echo "Loop device: $LOOP_DEVICE"

echo "Mounting disk image to $MOUNT_DIR..."
sudo mount $LOOP_DEVICE $MOUNT_DIR

echo "Extracting Ubuntu rootfs into disk image..."
sudo tar -xzf ubuntu-base-arm64.tar.gz -C $MOUNT_DIR

sudo sync

echo "Unmounting disk image..."
sudo umount $MOUNT_DIR

echo "Detaching loop device..."
sudo losetup -d $LOOP_DEVICE

echo "Cleaning up..."
sudo rm ubuntu-base-arm64.tar.gz
sudo rmdir $MOUNT_DIR

echo "Done. The disk image $DISK_IMG is ready for use with qemu-system-aarch64."
