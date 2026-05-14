# Capture

En iOS-app för att samla resminnen tillsammans med vänner.

Skapa en resa (t.ex. *Italien 2026*), bjud in vännerna som var med, och bygg ett
delat album med bilder. Varje bild kan få en caption och ett citat — för det där
roliga någon sa på piazzan klockan tre på natten.

## Funktioner

- **Resor** — skapa resor med titel, destination, datum, emoji och anteckningar.
- **Vänner** — håll koll på resekompisar och bjud in dem till specifika resor.
- **Delat album** — lägg till bilder via Photos-pickern. Bilderna visas som
  polaroider med en lätt slumpad lutning.
- **Caption + citat** — varje bild kan få både en kort caption och ett citat
  ("Marco sa: 'Är det här verkligen rätt buss?'").
- **Lokal lagring** — bygger på SwiftData. Alla data finns på enheten;
  CloudKit-sync kan slås på senare genom att lägga till `.cloudKitDatabase`-konfig
  och rätt entitlements.

## Designspråk

- Apple-clean med en charmig twist: serifrubriker (`.serif`), runda
  `Form`-fält, polaroidkort med skugga och rotation, mjuka pasteller och en
  varm accentfärg (`#F37F60`).
- All UI är SwiftUI, byggd för iOS 17+.
- SF Symbols genomgående.

## Projektstruktur

```
Capture/
├── project.yml                  # XcodeGen-spec (generera .xcodeproj härifrån)
├── Capture/
│   ├── CaptureApp.swift         # @main + ModelContainer + TabView
│   ├── Info.plist               # Photos/Camera-användning + launch-bg
│   ├── Assets.xcassets/         # AppIcon, AccentColor, LaunchBackground
│   ├── Models/
│   │   ├── Trip.swift           # @Model Trip (relationer till Photo/Friend)
│   │   ├── Friend.swift         # @Model Friend
│   │   └── Photo.swift          # @Model Photo (.externalStorage för bilddata)
│   ├── Theme/
│   │   └── Theme.swift          # Färgpalett, typografi, kort-modifier
│   └── Views/
│       ├── TripsListView.swift  # Startvy med alla resor
│       ├── TripDetailView.swift # Album, polaroidgrid, bjud in vänner
│       ├── NewTripView.swift    # Skapa resa-formulär
│       ├── PhotoDetailView.swift# Visa/redigera caption + citat
│       ├── FriendsListView.swift# Vännerlista + FriendPicker
│       └── Components/
│           ├── TripCard.swift   # Resekort med cover + avatarstack
│           ├── PolaroidTile.swift
│           ├── AvatarView.swift
│           └── EmptyStateView.swift
```

## Komma igång

1. Installera [XcodeGen](https://github.com/yonaskolb/XcodeGen):
   ```bash
   brew install xcodegen
   ```
2. Generera Xcode-projektet:
   ```bash
   cd Capture
   xcodegen generate
   ```
3. Öppna `Capture.xcodeproj` i Xcode 15+ och kör på en simulator eller enhet
   (iOS 17+).

App-ID är `com.fortivdesign.capture`. Byt ut det till ditt eget innan App
Store-uppladdning.

## Att göra härnäst (mot App Store)

- Lägg till en riktig **AppIcon** (1024×1024) i `AppIcon.appiconset`.
- Slå på **CloudKit + SwiftData**-sync så att album verkligen delas mellan
  inbjudna iCloud-användare (i `CaptureApp.init` skapa `ModelConfiguration`
  med `.automatic` cloudKit-database och lägg till capabilities i Xcode).
- Implementera **inbjudningar via iCloud Share** (`CKShare`) för riktigt
  multi-användarläge.
- Lokalisera strängar (svenska finns inline nu — flytta till `.strings`).
- Lägg till **enhetstester** för modellerna och **screenshot-tests** för UI.
