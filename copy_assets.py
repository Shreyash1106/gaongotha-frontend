import shutil
import os

src = "/home/dhiraj-tambe/Desktop/gaon_gotha_fe/assets/images/ChatGPT Image Jul 24, 2026, 11_32_37 AM.png"
if not os.path.exists(src):
    src = "/home/dhiraj-tambe/Downloads/ChatGPT Image Jul 24, 2026, 11_32_37 AM.png"

targets = [
    "/home/dhiraj-tambe/Desktop/gaon_gotha_fe/assets/images/onboarding_aerial_farm.jpg",
    "/home/dhiraj-tambe/Desktop/gaon_gotha_fe/assets/images/onboarding_farmstead.jpg",
    "/home/dhiraj-tambe/Desktop/gaon_gotha_fe/assets/images/onboarding_wheat_field.jpg",
    "/home/dhiraj-tambe/Desktop/gaon_gotha_fe/assets/images/onboarding_july24.png"
]

if os.path.exists(src):
    for t in targets:
        shutil.copy(src, t)
    print("SUCCESSFULLY_COPIED_ALL_IMAGES")
else:
    print("SRC_NOT_FOUND")
