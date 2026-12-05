# resized-photo

**Batch-resize every JPG, JPEG, and PNG image in a folder to 50% with ImageMagick, without touching the originals.**

![Shell: Bash](https://img.shields.io/badge/shell-Bash-4EAA25?logo=gnubash&logoColor=white)
![Requires: ImageMagick](https://img.shields.io/badge/requires-ImageMagick-0055A4)
![License: Apache 2.0](https://img.shields.io/badge/license-Apache%202.0-blue)

[English](#english) | [العربية](#arabic)

---

<a id="english"></a>

## English

### Overview

`resize.sh` scales down the images in the current folder using ImageMagick — 50% by default. The resized copies are saved under the same file names in a `resized` subfolder; the original images are left unchanged. JPG, JPEG, PNG and WebP are handled, and both ImageMagick 7 (`magick`) and 6 (`convert`) work.

### What it does

1. **Checks for ImageMagick.** It uses `magick` when present and falls back to `convert`; if neither exists it exits with a clear message.
2. **Finds the images.** It collects every `*.jpg`, `*.jpeg`, `*.png` and `*.webp` file in the current folder (case-insensitive; subfolders are not searched). If there are none, it exits with a clear message.
3. **Creates the output folder** `./resized` (no error if it already exists).
4. **Resizes each image** to the requested percentage, or to `--max-width` when given, keeping the aspect ratio.
5. **Strips metadata by default** (`-strip`), which is usually most of what keeps a shrunken photo heavy; use `--keep-metadata` to keep EXIF and the colour profile.
6. **Skips images already in `resized/`** unless `--force` is given.
7. **Reports what happened:** size before and after for each image, the total saving, and a resized/skipped/failed count.

### Requirements

- Bash
- [ImageMagick](https://imagemagick.org/) (the script uses the `convert` command)

On Debian/Ubuntu, for example:

```bash
sudo apt install imagemagick
```

### Installation

```bash
git clone https://github.com/fahad4x4/resized-photo.git
cd resized-photo
chmod +x resize.sh
```

### Usage

Run the script from inside the folder that holds your images (no `sudo` needed):

```bash
cd /path/to/your/photos
/path/to/resized-photo/resize.sh
```

Or copy `resize.sh` into that folder and run:

```bash
./resize.sh
```

The resized images appear in `./resized`.

### Options

| Option | Meaning |
| --- | --- |
| `-h`, `--help` | Show usage and exit |
| `-V`, `--version` | Show the script version and exit |
| `-p`, `--percent N` | Scale to N% of the original (default `50`, 1–100) |
| `-w`, `--max-width PX` | Never exceed this width, whatever `--percent` says |
| `-Q`, `--quality N` | JPEG/WebP quality, 1–100 (default `85`) |
| `--keep-metadata` | Keep EXIF and the colour profile (removed by default) |
| `-o`, `--out DIR` | Output folder (default `resized`) |
| `-f`, `--force` | Overwrite files that already exist in the output folder |
| `-n`, `--dry-run` | Show the command for each image, change nothing |
| `-q`, `--quiet` | Print warnings and errors only |

```bash
./resize.sh --percent 25
./resize.sh --max-width 1200 --quality 80
./resize.sh -n            # see the exact commands first
```

### Exit codes

| Code | Meaning |
| --- | --- |
| `0` | Every image was resized or skipped |
| `1` | At least one image failed |

### Project structure

```
resized-photo/
├── resize.sh    # The resize script
├── README.md    # This file
└── LICENSE      # Apache License 2.0
```

### License

This project is licensed under the [Apache License 2.0](LICENSE).

### Author

**Fahad ALGhathbar**, GitHub: [@fahad4x4](https://github.com/fahad4x4)

---

<a id="arabic"></a>

## العربية

<div dir="rtl">

### نظرة عامة

يقوم السكربت `resize.sh` بتصغير الصور في المجلد الحالي باستخدام ImageMagick — إلى 50% افتراضيًا. تُحفَظ النسخ المصغّرة بالأسماء نفسها داخل مجلد فرعي باسم `resized`، وتبقى الصور الأصلية دون تغيير. الصيغ المدعومة: JPG وJPEG وPNG وWebP، ويعمل مع ImageMagick 7 (`magick`) و6 (`convert`).

### ماذا يفعل

1. **التحقق من وجود ImageMagick:** يستخدم `magick` إن وُجد وإلا `convert`، فإن لم يوجد أي منهما خرج برسالة واضحة.
2. **البحث عن الصور:** يجمع كل ملفات `*.jpg` و`*.jpeg` و`*.png` و`*.webp` في المجلد الحالي (دون تمييز بين الأحرف الكبيرة والصغيرة، ولا يبحث في المجلدات الفرعية). إذا لم يجد أي صورة خرج برسالة واضحة.
3. **إنشاء مجلد الإخراج** `./resized` (دون خطأ إذا كان موجودًا مسبقًا).
4. **تصغير كل صورة** إلى النسبة المطلوبة، أو إلى `--max-width` عند تحديده، مع الحفاظ على نسبة الأبعاد.
5. **إزالة البيانات الوصفية افتراضيًا** (`-strip`)، وهي غالبًا أكثر ما يثقّل الصورة المصغّرة؛ استخدم `--keep-metadata` للإبقاء على EXIF وملف الألوان.
6. **تخطّي الصور الموجودة** في `resized/` إلا مع `--force`.
7. **تقرير بما حدث:** الحجم قبل وبعد لكل صورة، وإجمالي التوفير، وعدد المصغَّر والمتخطّى والفاشل.

### المتطلبات

- Bash
- [ImageMagick](https://imagemagick.org/) (يستخدم السكربت الأمر `convert`)

على Debian أو Ubuntu مثلًا:

```bash
sudo apt install imagemagick
```

### التثبيت

```bash
git clone https://github.com/fahad4x4/resized-photo.git
cd resized-photo
chmod +x resize.sh
```

### الاستخدام

شغّل السكربت من داخل المجلد الذي يحتوي على الصور (لا حاجة إلى `sudo`):

```bash
cd /path/to/your/photos
/path/to/resized-photo/resize.sh
```

أو انسخ `resize.sh` إلى ذلك المجلد ثم شغّله:

```bash
./resize.sh
```

ستجد الصور المصغّرة في المجلد `./resized`.

### الخيارات

| الخيار | المعنى |
| --- | --- |
| `-h`، `--help` | عرض الاستخدام والخروج |
| `-V`، `--version` | عرض إصدار السكربت والخروج |
| `-p`، `--percent N` | التصغير إلى N% من الأصل (الافتراضي `50`، من 1 إلى 100) |
| `-w`، `--max-width PX` | عدم تجاوز هذا العرض مهما كانت النسبة |
| `-Q`، `--quality N` | جودة JPEG/WebP من 1 إلى 100 (الافتراضي `85`) |
| `--keep-metadata` | الإبقاء على EXIF وملف الألوان (تُزال افتراضيًا) |
| `-o`، `--out DIR` | مجلد الإخراج (الافتراضي `resized`) |
| `-f`، `--force` | استبدال الملفات الموجودة في مجلد الإخراج |
| `-n`، `--dry-run` | عرض الأمر لكل صورة دون تنفيذ |
| `-q`، `--quiet` | إظهار التحذيرات والأخطاء فقط |

```bash
./resize.sh --percent 25
./resize.sh --max-width 1200 --quality 80
./resize.sh -n            # اعرض الأوامر أولًا
```

### رموز الخروج

| الرمز | المعنى |
| --- | --- |
| `0` | صُغّرت كل صورة أو تُخطّيت |
| `1` | فشلت صورة واحدة على الأقل |

### هيكل المشروع

```
resized-photo/
├── resize.sh    # سكربت التصغير
├── README.md    # هذا الملف
└── LICENSE      # رخصة Apache 2.0
```

### الرخصة

هذا المشروع مرخّص بموجب [رخصة Apache 2.0](LICENSE).

### المؤلف

**فهد الغثبر (Fahad ALGhathbar)**، على GitHub: [@fahad4x4](https://github.com/fahad4x4)

</div>
