# App Store images

What the 0.1.1 App Store listing uses: `iphone/` (1320×2868) and `ipad/`
(2752×2064), in store order. `icon/` holds the icon options as SVG; the app
ships `whose.svg`.

To retake them:

1. Boot an iPhone Pro Max and a 13-inch iPad (landscape) simulator with a Debug
   build, and set the status bar to 9:41.
2. Put twelve photos named `0.jpg` to `11.jpg` in a folder, then run
   `shoot.sh <udid> iphone <folder>` and `shoot.sh <udid> ipad <folder>`.
   Raw shots go to `build/shots` (ignored by git).
3. Run `python3 compose.py` to add the captions and frames.

## Photos

No people, all free for commercial use.

| File | Photo | License |
| --- | --- | --- |
| 0 | [Birthday Cake](https://stocksnap.io/photo/birthday-cake-W7T1J6B7DM), Altered Reality | CC0 |
| 1 | [Jellyfish](https://unsplash.com/photos/wpTWYBll4_w), Marat Gilyadzinov | Unsplash |
| 2 | [Fun Carnival](https://stocksnap.io/photo/fun-carnival-96J2EPZ99Q), Sebastian Davenport-Handley | CC0 |
| 3 | [Mountains Hiking](https://stocksnap.io/photo/mountains-hiking-PIYB6U0OSJ), Travel Adventures | CC0 |
| 4 | [Pug in a blanket](https://unsplash.com/photos/U5rMrSI7Pn4), Matthew Wiebe | Unsplash |
| 5 | [Pizza Cheese](https://stocksnap.io/photo/pizza-cheese-L1S7QIJIAT), Peter Belch | CC0 |
| 6 | [Black puppy](https://unsplash.com/photos/8wTPqxlnKM4), André Spieker | Unsplash |
| 7 | [Van Vehicle](https://stocksnap.io/photo/van-vehicle-B666HPWJV3), Abigail Keenan | CC0 |
| 8 | [Concert Show](https://stocksnap.io/photo/concert-show-5FGWJW4Z5D), Nainoa Shizuru | CC0 |
| 9 | [Coffee Latte](https://stocksnap.io/photo/coffee-latte-RP0EJV51J6), Nolan Issac | CC0 |
| 10 | [Beach Shore](https://stocksnap.io/photo/beach-shore-I3QWA2OLLM), Ian Schneider | CC0 |
| 11 | [Cat nose](https://unsplash.com/photos/N-1XGL54pQg), Ryan Mcguire | Unsplash |
