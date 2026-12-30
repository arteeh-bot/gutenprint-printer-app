kind: manual
description: Build the Gutenprint Printer Application against the shared fsdk-containers printing base.

sources:
  - kind: local
    path: Makefile
  - kind: local
    path: gutenprint-printer-app.c
  - kind: local
    path: gutenprint-printer-app.1
  - kind: local
    path: gutenprint-printer-app.service
  - kind: local
    path: testpage.ps

build-depends:
  - fsdk-containers.bst:freedesktop-sdk.bst:public-stacks/buildsystem-autotools.bst

depends:
  - fsdk-containers.bst:printing/base.bst

environment:
  MAXJOBS: "%{max-jobs}"

environment-nocache:
  - MAXJOBS

config:
  build-commands:
    # PAPPL renders the application's footer on Add Printer. Keep the
    # manual setup hint local to this image and preserve the license text.
    - |
      sed -i '/^#define SYSTEM_WEB_IF_FOOTER "/s|"$|<br>Missing a network printer? If it supports raw TCP printing (usually port 9100), choose Network Printer under Device. Enter its IP address or hostname in Hostname/IP Address and select its driver."|' gutenprint-printer-app.c
    - make clean
    - make -j"${MAXJOBS}" VERSION="%{gutenprint-version}" LDFLAGS="$LDFLAGS -ljpeg"
  install-commands:
    # Keep the application's filter and backend directories independent of
    # the shared FSDK CUPS owner.
    - make DESTDIR="%{install-root}" VERSION="%{gutenprint-version}" LDFLAGS="$LDFLAGS -ljpeg" cupsserverbin= unitdir= install
