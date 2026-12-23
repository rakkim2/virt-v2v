#!/bin/bash -
# libguestfs virt-v2v test script
# Copyright (C) 2014-2025 Red Hat Inc.
#
# This program is free software; you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation; either version 2 of the License, or
# (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with this program; if not, write to the Free Software
# Foundation, Inc., 51 Franklin Street, Fifth Floor, Boston, MA 02110-1301 USA.

# Test --progress=simple option.

source ./functions.sh
set -e
set -x

skip_if_skipped
windows=../test-data/phony-guests/windows.img
requires test -s $windows
requires bash -c 'virt-v2v --machine-readable | grep -sq progress-option'

export VIRT_TOOLS_DATA_DIR="$srcdir/../test-data/fake-virt-tools"

d=test-progress-simple.d
rm -rf $d
cleanup_fn rm -rf $d
mkdir $d

truncate -s $((100*1024*1024)) $d/disk-2.img

$VG virt-v2v --debug-gc \
    --parallel=2 --progress=simple \
    -i disk \
    $windows \
    $d/disk-2.img \
    -o local -os $d > $d/log 2>&1
cat $d/log

# 100/100 must always be printed for each disk.
grep "^disk1of2 100/100$" $d/log
grep "^disk2of2 100/100$" $d/log
