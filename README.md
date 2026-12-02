# iDeal Mobile SA
Flutter Web catalogue for new and pre-owned iPhones in South Africa.

## Setup
Install Flutter, then run `flutter pub get` and `flutter run -d chrome`.

## Stock
Edit the inventory in `lib/main.dart`. Demo entries are marked **Price on enquiry** and **Availability to confirm** until real stock is provided. Replace the WhatsApp number placeholder before launch.

## CI and hosting
GitHub Actions checks and compiles Flutter on every push to main, uploading the compiled site as a workflow artifact. Import this repository into Vercel; the supplied `vercel.json` builds Flutter Web and serves `build/web`. Vercel automatically redeploys on pushes after connecting the repo.
