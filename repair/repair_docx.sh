#!/usr/bin/env bash
set -e
IN=QA_Framework_AB_Payment_Gateway.docx
WORK=docx_work
OUT=repaired_QA_Framework_AB_Payment_Gateway.docx

[ -f "$IN" ] || { echo "$IN not found in current dir"; exit 1; }
rm -rf "$WORK" && mkdir "$WORK"
unzip -q "$IN" -d "$WORK"
# Back up originals
cp -a "$WORK" "$WORK.orig"

# Remove likely offenders (Word can recreate them)
rm -f "$WORK/word/comments.xml"
rm -f "$WORK/word/_rels/comments.xml.rels"
rm -f "$WORK/word/header"*.xml
rm -f "$WORK/word/footer"*.xml
rm -rf "$WORK/customXml"
rm -f "$WORK/word/endnotes.xml" "$WORK/word/footnotes.xml" || true

# Try to recover document.xml using xmllint if present
if command -v xmllint >/dev/null; then
  if xmllint --noout "$WORK/word/document.xml" 2>/dev/null; then
    echo "document.xml looks valid"
  else
    echo "attempting xmllint --recover on document.xml"
    xmllint --recover "$WORK/word/document.xml" -o "$WORK/word/document.xml.recovered" && mv "$WORK/word/document.xml.recovered" "$WORK/word/document.xml"
  fi
else
  echo "xmllint not found — skipping XML recover step"
fi

# Repack (zip contents, not folder)
cwd=$(pwd)
cd "$WORK"
zip -q -r "../$OUT" *
cd "$cwd"
echo "Repacked as $OUT (compare with original, open in Word and use Save As)"
