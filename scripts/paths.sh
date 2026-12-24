# Sets PACKAGE_PATHS to the folders of the units, as Arti Studio passes them. Source this from the
# root of the repository.
PACKAGE_PATHS=
for folder in $(find src -name '*.pas' | sed 's|/[^/]*$||' | LC_ALL=C sort -u); do
  PACKAGE_PATHS="$PACKAGE_PATHS -Fu$folder -Fi$folder"
done
