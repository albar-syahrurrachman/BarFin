from pathlib import Path

from PIL import Image


ROOT = Path(__file__).resolve().parent.parent
MOBILE_IMAGES = ROOT / "BarFin_mobile" / "assets" / "images"
SOURCE = MOBILE_IMAGES / "app_icon.png"
BACKGROUND = MOBILE_IMAGES / "app_icon_background.png"
FOREGROUND = MOBILE_IMAGES / "app_icon_foreground.png"
SIZE = 1024
FOREGROUND_SIZE = 640
# The source illustration places the wallet in the center; this excludes stray
# transparent-edge artwork while keeping the complete wallet and its details.
OBJECT_REGION = (0.24, 0.27, 0.78, 0.70)


def make_background() -> Image.Image:
    image = Image.new("RGB", (SIZE, SIZE))
    pixels = image.load()
    start = (0x3F, 0x86, 0xFF)
    end = (0x45, 0x38, 0xF5)

    for y in range(SIZE):
        for x in range(SIZE):
            ratio = (x + y) / (2 * (SIZE - 1))
            pixels[x, y] = tuple(
                round(first + (last - first) * ratio)
                for first, last in zip(start, end)
            )

    return image


def extract_foreground(source: Image.Image) -> Image.Image:
    rgba = source.convert("RGBA")
    hsv = rgba.convert("RGB").convert("HSV")
    source_alpha = rgba.getchannel("A")
    hue, saturation, _ = hsv.split()
    hue_pixels = hue.load()
    saturation_pixels = saturation.load()
    alpha_pixels = source_alpha.load()
    mask = Image.new("L", rgba.size)
    mask_pixels = mask.load()

    for y in range(rgba.height):
        for x in range(rgba.width):
            h = hue_pixels[x, y]
            s = saturation_pixels[x, y]
            is_blue_background = 130 <= h <= 240 and s >= 35
            mask_pixels[x, y] = 0 if is_blue_background else alpha_pixels[x, y]

    left = round(rgba.width * OBJECT_REGION[0])
    top = round(rgba.height * OBJECT_REGION[1])
    right = round(rgba.width * OBJECT_REGION[2])
    bottom = round(rgba.height * OBJECT_REGION[3])
    region = (left, top, right, bottom)
    region_bbox = mask.crop(region).getbbox()
    if region_bbox is None:
        raise ValueError(f"No foreground object found in {SOURCE}")

    bbox = (
        left + region_bbox[0],
        top + region_bbox[1],
        left + region_bbox[2],
        top + region_bbox[3],
    )
    rgba.putalpha(mask)
    object_image = rgba.crop(bbox)
    object_image.thumbnail(
        (FOREGROUND_SIZE, FOREGROUND_SIZE), Image.Resampling.LANCZOS
    )

    foreground = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    foreground.alpha_composite(
        object_image,
        ((SIZE - object_image.width) // 2, (SIZE - object_image.height) // 2),
    )
    return foreground


def main() -> None:
    original = Image.open(SOURCE).convert("RGBA")
    background = make_background()
    foreground = extract_foreground(original)

    BACKGROUND.parent.mkdir(parents=True, exist_ok=True)
    background.save(BACKGROUND, format="PNG")
    foreground.save(FOREGROUND, format="PNG")

    icon = background.convert("RGBA")
    icon.alpha_composite(foreground)
    opaque_icon = icon.convert("RGB")
    opaque_icon.save(SOURCE, format="PNG")

    for relative_path in (
        "BarFin_web/public/logo.png",
        "BarFin_web/public/app_icon.png",
        "BarFin_web/src/app/icon.png",
        "BarFin_web/src/app/apple-icon.png",
    ):
        opaque_icon.save(ROOT / relative_path, format="PNG")


if __name__ == "__main__":
    main()
