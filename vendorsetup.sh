#
#	This file is part of the OrangeFox Recovery Project
# 	Copyright (C) 2019-2021 The OrangeFox Recovery Project
#	
#	OrangeFox is free software: you can redistribute it and/or modify
#	it under the terms of the GNU General Public License as published by
#	the Free Software Foundation, either version 3 of the License, or
#	any later version.
#
#	OrangeFox is distributed in the hope that it will be useful,
#	but WITHOUT ANY WARRANTY; without even the implied warranty of
#	MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
#	GNU General Public License for more details.
#
# 	This software is released under GPL version 3 or any later version.
#	See <http://www.gnu.org/licenses/>.
# 	
# 	Please maintain this if you use this script or any part of it
#

	export OF_KEEP_FORCED_ENCRYPTION=1
	export OF_PATCH_AVB20=1
	export OF_MAINTAINER=Qwerty735
	export FOX_VARIANT=A16
	#export OF_SCREEN_H=2340
	#export OF_STATUS_H=80
	#export OF_STATUS_INDENT_LEFT=48
	#export OF_STATUS_INDENT_RIGHT=48
	export OF_USE_MAGISKBOOT=0
	export FOX_DELETE_MAGISK_ADDON=1
	export FOX_AB_DEVICE=1
	export OF_USE_MAGISKBOOT_FOR_ALL_PATCHES=0
	export OF_DONT_PATCH_ENCRYPTED_DEVICE=1
	export FOX_USE_TWRP_RECOVERY_IMAGE_BUILDER=1
	export OF_NO_TREBLE_COMPATIBILITY_CHECK=1
	#export OF_FORCE_MAGISKBOOT_BOOT_PATCH_MIUI=1; # if you disable this, then enable the next line
	export OF_NO_MIUI_PATCH_WARNING=1
	export OF_USE_GREEN_LED=0

	# use magisk 21.4 for the magisk addon
	#export FOX_USE_SPECIFIC_MAGISK_ZIP=~/Magisk/Magisk-21.4.zip

	export FOX_USE_BASH_SHELL=1
	export FOX_ASH_IS_BASH=1
	# Nano is built from source by default on OrangeFox fox_16.0
	# (FOX_USE_NANO_EDITOR is rejected as obsolete by orangefox.mk)
	export FOX_USE_TAR_BINARY=1
	export FOX_USE_ZIP_BINARY=1
	export FOX_USE_SED_BINARY=1
	export FOX_USE_XZ_UTILS=1
	export FOX_REPLACE_BUSYBOX_PS=1
	export OF_USE_NEW_MAGISKBOOT=0
	#export FOX_BUGGED_AOSP_ARB_WORKAROUND="1510672800"; # Tue Nov 14 15:20:00 GMT 2017

	# OTA for custom ROMs
	# NOTE: not enabled - the device inherits virtual_ab_ota.mk, so OrangeFox
	# sets FOX_VIRTUAL_AB_DEVICE=1 / FOX_VANILLA_BUILD=1, which is incompatible
	# with OF_SUPPORT_ALL_BLOCK_OTA_UPDATES (orangefox.mk aborts the build).

	# -- add settings for R11 --
	export FOX_R11=1
	export OF_DISABLE_MIUI_OTA_BY_DEFAULT=1
	export OF_QUICK_BACKUP_LIST="/boot;/data;"
	# -- end R11 settings --

	# let's see what are our build VARs
	if [ -n "$FOX_BUILD_LOG_FILE" -a -f "$FOX_BUILD_LOG_FILE" ]; then
	   export | grep "FOX" >> $FOX_BUILD_LOG_FILE
	   export | grep "OF_" >> $FOX_BUILD_LOG_FILE
	   export | grep "TARGET_" >> $FOX_BUILD_LOG_FILE
	   export | grep "TW_" >> $FOX_BUILD_LOG_FILE
	fi

