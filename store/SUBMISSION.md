# Publishing to the Microsoft Store

What to enter in Partner Center, in the order it asks. The Store signs the package, so
players can install it with Smart App Control turned on.

## 1. Registration and name (done)

The developer account is registered and the name `Dots Boxes: Paper Game` is reserved, with
Store ID `9MVJDNTSZNF3`. Submit it within three months of December 26, 2026, or the
reservation ends. The product is at <https://aka.ms/submitwindowsapp>.

## 2. Package identity (done)

[`identity.json`](identity.json) holds the values from **Product management > Product
identity**. They must match that page exactly:

| Partner Center | `identity.json` |
| --- | --- |
| Package/Identity/Name | `name` |
| Package/Identity/Publisher | `publisher` |
| Package/Properties/PublisherDisplayName | `publisherDisplayName` |
| The reserved name | `displayName` |

These values are not secret; every published package contains them.

## 3. Get the package

Merge the change into `V1.5` first, because the privacy policy link below only works once
`PRIVACY.md` is there. Then start the **Windows installer** workflow on `V1.5` from the Actions
tab. Download `DotsAndBoxes-Store` from the finished run and unzip it. Upload the `.msix` file
inside. Don't upload the `Test` package.

## 4. Fill in the submission

**Pricing and availability**

- Markets: all, with public visibility
- Base price: **Free**
- Free trial and sale pricing: none
- Add-ons: don't create any. The game is free to play, with no ads or in-app purchases.

**Properties**

- Category: Games, with the closest board or puzzle genre
- Personal information: the game collects and sends none, but Store policy 10.5.1 expects a
  policy from desktop apps
- Privacy policy: `https://github.com/edselleighton/DOTESANDBOXES1/blob/V1.5/PRIVACY.md`
- Website: `https://github.com/edselleighton/DOTESANDBOXES1`
- Support contact: `https://github.com/edselleighton/DOTESANDBOXES1/issues`

**Age ratings:** answer the questionnaire yourself. Facts that help: it is an abstract board
game with no violence, gambling, purchases, ads, chat, online play, location or data sharing.
Player names are typed in and shown only on the same computer.

**Packages:** the `.msix` from step 3, for Windows desktop.

**Submission options**, reason for `runFullTrust`:

> This is a classic Win32 desktop game built with Python and Qt, packaged as MSIX. It needs
> runFullTrust because a Win32 executable cannot run from a package without it. The game
> runs as the signed-in user, never asks for administrator rights, works offline, and only
> writes its own settings and high scores to the user's local app data folder.

**Notes for certification:**

> No account or internet connection is needed. The game opens full screen; F11 switches to a
> window. Choose Play, then Start match. Draw lines with the mouse, or with the arrow keys
> and Enter. To leave, choose Settings, then Quit game.

## 5. Store listing (English, United States)

**Description**

> Dots Boxes: Paper Game brings the classic pencil-and-paper game to your desktop, drawn like a page on a craft table.
>
> Take turns joining two dots. Draw the fourth side of a box to claim it, score a point and go again. When all 25 boxes are claimed, the player with the most wins.
>
> Play against the computer at three difficulty levels, or share the keyboard and mouse with a friend. New to the game? A short practice exercise shows you how to close your first box.
>
> The game works offline, with no ads, accounts or purchases. Your settings and high scores stay on your computer.

**Short description**

> The classic pencil-and-paper game. Join the dots, close the most boxes, and play against a friend or the computer.

**Product features**

- Play against the computer on easy, medium or hard
- Two-player matches on one computer
- Hints whenever it's your turn
- Undo for moves that didn't close a box in two-player games
- Practice exercise for closing your first box
- High scores for your best matches
- Full mouse and keyboard control
- Reduced motion and stronger board contrast settings
- Original music and pencil-and-paper sounds, with separate volume controls

**Search terms** (seven at most): `dots and boxes`, `pencil and paper`, `board game`,
`two player`, `strategy`, `connect dots`, `offline game`

**Additional license terms**

> This app includes third-party software under its own licenses, including Qt under the LGPL version 3. The notices and license texts are in the app's installation folder and at https://github.com/edselleighton/DOTESANDBOXES1/tree/V1.5/installer. Nothing in these terms limits your rights under those licenses.

**What's new:** leave empty for the first version.

**Screenshots and captions**, from [`listing/screenshots`](listing/screenshots):

| File | Caption |
| --- | --- |
| `1-match.png` | Close a box to score a point and go again. |
| `2-welcome.png` | The classic game on a paper craft table. |
| `3-setup.png` | Play a friend, or pick how hard the computer plays. |
| `4-result.png` | Claim the most boxes to win. |
| `5-high-scores.png` | Your best matches, saved on your computer. |

**Store logos**, from [`listing`](listing): `app-tile-300x300.png` (1:1 app tile icon),
`box-art-1080x1080.png` (1:1 box art) and `poster-art-1440x2160.png` (2:3 poster art).

## Later versions

Change the version as described in the [development notes](../docs/DEVELOPMENT.md), build the
package again and start an update in Partner Center. Leave `identity.json` as it is.
