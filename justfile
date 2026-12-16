# Justfile — Hoerbuecher-Sync: Libation (~/Music/Libation/Books) -> AudioBookShelf.
#
# Voraussetzungen:
#   - pass-cli Session entsperrt; Token-Item in Proton Pass
#     (Referenz in ~/.config/abs-sync.env, 0600)
#   - Libation konfiguriert, Books-Location = ~/Music/Libation/Books (Libation-Default)
#   - /mnt/audiobookshelf gemountet (fstab, credentials=/etc/cred/nas-arch)
#
# Der Token wird von `pass-cli run` als ENV (ABS_API_TOKEN) injiziert —
# config.py faellt darauf zurueck (kein Klartext in Argumenten/Dateien).

default:
    @just --list

# Sync: Buecher mit Kaufdatum <= <age> Tagen von ~/Music/Libation/Books nach
# Audiobookshelf verschieben (default 7 Tage), danach ABS-Scan + Match
sync age="7":
    pass-cli run --env-file "$HOME/.config/abs-sync.env" -- python3 openaudible_to_ab.py \
      --server-url "http://audiobookshelf.volker-boehme.de" \
      --library-id "1fa65bbd-deec-4748-b671-f0253890075d" \
      --source-audio-book-directory "$HOME/Music/Libation/Books" \
      --destination-book-directory "/mnt/audiobookshelf/audiobooks" \
      --log-file-path "./book_processing.txt" \
      --audio-file-extension ".m4b" \
      --download-program "Libation" \
      --libation-folder-cleanup True \
      --purchased-how-long-ago {{ age }} \
      --books-json-path "$HOME/Music/Libation/Books/libation.json"
