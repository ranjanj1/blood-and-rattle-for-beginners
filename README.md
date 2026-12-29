# Blood and Rattle for beginners

The code from the video [Blood and Rattle for Beginners: Write Your First Program, Step by Step](https://youtu.be/WByh1saM--E) on the channel It's Not Magic.

Blood and Rattle are two new programming languages. Both came out in December 2026. Here you make the same small program in each one: you give it a price and a coupon, and it tells you what you pay.

This is not an official Blood or Rattle project.

| Folder | What is in it |
|---|---|
| [`blood/shop`](blood/shop) | the finished shop program in Blood |
| [`blood/steps`](blood/steps) | the same file at every step of the video |
| [`blood/prices`](blood/prices) | the price list, zipped and unzipped with Blood's own zlib |
| [`rattle/shop`](rattle/shop) | the finished shop program in Rattle |
| [`rattle/steps`](rattle/steps) | the same file at every step of the video |
| [`rattle/prices`](rattle/prices) | the price list and the small mistake for Rattle's zlib |
| [`rattle/results`](rattle/results) | what Rattle said at each step, saved from real runs |

## Blood: install it and run the program

You need a newer Mac (Apple Silicon) or Linux. On a Mac, Blood also needs Apple's Command Line Tools.

1. Install Blood. This is the first line under "Get started" on [Blood's page](https://github.com/anomalyco/blood#get-started):

   ```sh
   curl -fsSL https://blood-lang.org/install.sh | sh
   export PATH="$HOME/.blood/bin:$PATH"
   ```

   The video uses version 0.0.26. Blood changes fast, so a newer version may behave differently. To get the same one, use `curl -fsSL https://blood-lang.org/install.sh | BLOOD_VERSION=0.0.26 sh` instead of the first line.

2. Download this project and go into the shop folder:

   ```sh
   git clone https://github.com/ranjanj1/blood-and-rattle-for-beginners
   cd blood-and-rattle-for-beginners/blood/shop
   ```

3. Run the program:

   ```sh
   blood run
   ```

   It says `You pay 0`, because the coupon (100) is bigger than the price (10).

To start from an empty project like in the video, type `blood new shop` in another folder, open `main.blood`, clear it and start typing.

### Every step of the video

Copy a step over `main.blood` and run it. For example, step 1:

```sh
cp ../steps/1-first-program.blood main.blood
blood run
```

| Step | Price, coupon | What happens |
|---|---|---|
| `1-first-program` | 50, 20 | `You pay 30` |
| `2-coupon-too-big` | 10, 20 | it stops: `integer_overflow` |
| `3-first-fix` | 10, 20 | `You pay 10` |
| `4-wrong-price` | 10, 100 | `You pay 90`, and that is wrong |
| `5-promise` | 10, 100 | it stops: `ensures_violation` |
| `6-good-numbers` | 50, 20 | `You pay 30`, but the mistake is still there |
| `7-random-test` | random | type `blood test`: it finds the mistake on the third try |
| `8-real-fix` | 10, 100 | `You pay 0` |

The promise is this line. It says that you never pay more than the price:

```
ensures { pay => pay <= price }
```

## Rattle: build it on GitHub

Rattle needs Linux, and its page says that building Rattle itself takes four to six hours on a strong computer. So here GitHub does it for you, with a copy of Rattle that is already built.

1. Click **Fork** at the top of this page. Now you have your own copy.
2. In your copy, open the **Actions** tab and turn the workflows on.
3. Choose **Rattle** on the left, then **Run workflow**. Pick one:
   - `my program` builds `rattle/shop/src/main.rt`. Change that file and run it again to try your own code.
   - `all five steps` builds every step of the video.
4. Open the run. The first one takes about 12 minutes. The answer is on its page, under the summary.

| Step | Price, coupon | What happens |
|---|---|---|
| `1-first-program` | 50, 20 | Rattle refuses to build it |
| `2-first-fix` | 50, 20 | `You pay 30` |
| `3-wrong-price` | 10, 100 | `You pay 90`, and that is wrong |
| `4-promise` | 50, 20 | Rattle refuses to build it |
| `5-real-fix` | 10, 100 | `You pay 0` |

A Rattle program has three files: the code (`src/main.rt`), how to build it (`BUILD.bazel`) and the proofs (`proofs/Lib.antt`).

## The price list and zlib

zlib is the code that makes files smaller, like a zip file. Both languages have their own version. The mistake below is ours. It is not a bug in Blood or in Rattle.

### In Blood

```sh
cd blood/prices
blood run zip.main -- prices.txt prices.z
blood run unzip.main -- prices.z back.txt
```

`back.txt` is the same list as `prices.txt`. Now make the mistake. Open `zlib/encode/scratch.blood`, go to line 260 and add `+ 1`:

```
if diff != 0 { return l + (diff.trailing_zeros() >> 3) + 1 }
```

Zip and unzip again. There is no error, but the notebook costs 8 dollars and the blue T-shirt costs 85. Blood's own tests do notice it, and 11 of the 29 fail:

```sh
blood test zlib_tests.blood
```

Then write a promise in `zip.blood`, under the line `pub fn zip(file: [u8]) -> Zipped`:

```
    ensures { zipped => same(zipped.back, file) }
```

Zip the list again. Now Blood stops before it saves the wrong prices.

### In Rattle

The same mistake is in [`rattle/prices/plus-one.patch`](rattle/prices/plus-one.patch). It changes one line in Rattle's own zlib example, and Rattle refuses to build it. The full answer is in [`prices-plus-one.txt`](rattle/results/prices-plus-one.txt). The build without the mistake is in [`prices-correct-build.txt`](rattle/results/prices-correct-build.txt), and the zipped and unzipped list is in [`prices-correct-run.txt`](rattle/results/prices-correct-run.txt).

The workflow here doesn't build zlib, because that takes a lot longer. The first time, with all the proofs, took us almost 34 minutes.

## Good to know

- Both languages are very new. Use them to learn, and not for anything important yet.
- A promise only covers what you write in it. In step 3, Rattle builds the wrong price too, because nobody told it that the price is wrong.
- Versions: Blood 0.0.26 and Rattle [`3237c149`](https://github.com/anthropics/rattle/commit/3237c1496bb7566637d2bacf51c67d8c984d4e56), tested on 28 and 29 December 2026.
- `blood/prices/zlib` and `blood/prices/zlib_tests.blood` are Blood's own zlib and its tests, copied from [its standard library](https://github.com/anomalyco/blood/tree/v0.0.26/std/compress/deflate). Only the names in them are changed, so that you can edit them here. They have [Blood's MIT license](blood/prices/zlib/LICENSE).
- The built copy of Rattle is under [Releases](https://github.com/ranjanj1/blood-and-rattle-for-beginners/releases), with Rattle's Apache 2.0 license and notices.

Official pages: [Blood](https://github.com/anomalyco/blood) and [Rattle](https://github.com/anthropics/rattle).
