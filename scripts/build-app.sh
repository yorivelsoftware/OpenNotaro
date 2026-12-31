#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")/.."
app="$PWD/dist/OpenNotaro.app"
cache="$PWD/.build/module-cache"
architecture="${OPENNOTARO_ARCH:-$(uname -m)}"
mkdir -p "$cache"

flags=(-parse-as-library -O -target "${architecture}-apple-macosx14.0" -module-cache-path "$cache")
swift_include="$(dirname "$(dirname "$(xcrun --find swiftc)")")/include/swift"
if [[ -f "$swift_include/module.modulemap" && -f "$swift_include/bridging.modulemap" ]] &&
    /usr/bin/grep -q '^module SwiftBridging' "$swift_include/module.modulemap" &&
    /usr/bin/grep -q '^module SwiftBridging' "$swift_include/bridging.modulemap"; then
    # Some Command Line Tools upgrades leave a second copy of this module definition.
    # Mask the old copy for this invocation without changing the installed toolchain.
    overlay="$PWD/.build/toolchain"
    mkdir -p "$overlay"
    : > "$overlay/empty.modulemap"
    cat > "$overlay/overlay.yaml" <<YAML
version: 0
roots:
  - type: file
    name: '$swift_include/module.modulemap'
    external-contents: '$overlay/empty.modulemap'
YAML
    flags+=(-vfsoverlay "$overlay/overlay.yaml" -Xcc -ivfsoverlay -Xcc "$overlay/overlay.yaml")
fi

if [[ "${1:-}" == "--check" ]]; then
    cp Sources/OpenNotaro/Resources/Comuni.tsv .build/Comuni.tsv
    swiftc "${flags[@]}" -Onone -g Sources/OpenNotaro/{Document,FieldDefinition,PageFooter,WordPagination,NotarialData,RecordBindings,Articles,ClauseCommand,OpeningFormula,NotarialSample,CapraunaSample,AdditionalSamples,InterVivosSample,MortisCausaSample,CommercialSample,DonazioneSample,DivisioneSample,MutuoSample,ServituSample,PattoFamigliaSample,GuidedDeed,GuidedDeedTemplate,GuideCatalog,DonationDivisionGuides,MortgageEasementGuides,FamilyGuide,GuidedDeedChecks,SaleSchema,SaleSpecialCases,SaleData,SaleText,SaleTemplate,PagedEditor,Workspace}.swift Checks/*.swift -o .build/smoke
    shift
    exec .build/smoke "$@"
fi

mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp Mac/Info.plist "$app/Contents/Info.plist"
cp Sources/OpenNotaro/Resources/* "$app/Contents/Resources/"
cp Mac/Artwork/OpenNotaro.icns "$app/Contents/Resources/OpenNotaro.icns"
swiftc "${flags[@]}" Sources/OpenNotaro/*.swift -o "$app/Contents/MacOS/OpenNotaro"
codesign --force --sign - "$app"
printf '%s\n' "$app"
