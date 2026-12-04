# Binary-repack spec: the binaries are built by Bazel in a separate step
# (scripts/build-upstream.sh, mirroring upstream's Linux CI) and handed to
# rpmbuild as mozc.zip. The zip already contains the final install layout:
#
#   usr/lib/mozkey/{mozc_server,mozc_tool,mozc_renderer}
#   usr/lib/ibus-mozkey/ibus-engine-mozkey
#   usr/share/ibus/component/mozkey.xml
#   usr/share/icons/mozkey/*.png
#   usr/share/ibus-mozkey/*.png
#
# All paths are Mozkey-specific, so this package coexists with ibus-mozc.

%global mozkey_version 1.2.0

Name:           ibus-mozkey
Version:        %{mozkey_version}
Release:        1%{?dist}
Summary:        Mozkey Japanese input method for IBus (Mozc fork)
License:        BSD-3-Clause AND Apache-2.0 AND LGPL-2.1-or-later
URL:            https://github.com/koyasi777/mozkey
Source0:        mozc.zip

BuildArch:      x86_64
BuildRequires:  unzip

Requires:       ibus
Requires:       glib2
# mozc_renderer / mozc_tool are Qt6 Widgets applications.
Requires:       qt6-qtbase-gui

# The payload is prebuilt by Bazel; do not strip or debuginfo it.
%global __os_install_post %{nil}
%define debug_package %{nil}

%description
Mozkey is a fork of Mozc (Google Japanese Input) with delayed live
conversion, local Zenz correction, appearance customisation and improved
learning logic. This package provides the IBus engine built from the
Mozkey source tree for Linux.

Note: the Zenz runtime is not yet included in the Linux package; see the
project README for the current scope.

%prep
# Nothing to unpack here; %install works directly from SOURCE0.

%build
# Binaries are prebuilt by Bazel (see scripts/build-upstream.sh).

%install
rm -rf %{buildroot}
mkdir -p %{buildroot}
unzip -q %{SOURCE0} -d %{buildroot}

# Sanity-check the expected layout so a changed upstream package fails
# the build loudly instead of shipping an empty RPM.
test -x %{buildroot}%{_libexecdir}/mozkey/mozc_server || \
  test -x %{buildroot}/usr/lib/mozkey/mozc_server
test -f %{buildroot}%{_datadir}/ibus/component/mozkey.xml
test -x %{buildroot}/usr/lib/ibus-mozkey/ibus-engine-mozkey

chmod 755 %{buildroot}/usr/lib/mozkey/mozc_server \
          %{buildroot}/usr/lib/mozkey/mozc_tool \
          %{buildroot}/usr/lib/mozkey/mozc_renderer \
          %{buildroot}/usr/lib/ibus-mozkey/ibus-engine-mozkey

%files
%defattr(-,root,root,-)
/usr/lib/mozkey/mozc_server
/usr/lib/mozkey/mozc_tool
/usr/lib/mozkey/mozc_renderer
/usr/lib/ibus-mozkey/ibus-engine-mozkey
%{_datadir}/ibus/component/mozkey.xml
%{_datadir}/icons/mozkey/
%{_datadir}/ibus-mozkey/

%post
# Make IBus pick up the new component on next restart; nothing to do here.
:

%changelog
* Fri Dec 04 2026 Kotaro Hiramatsu <https://github.com/Kotya31415> - 1.2.0-1
- Initial package of Mozkey v1.2.0 for Linux (IBus).
