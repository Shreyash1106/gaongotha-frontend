import shutil
import os

src = "/home/dhiraj-tambe/Downloads/ChatGPT Image Jul 24, 2026, 11_32_37 AM.png"
dst1 = "/home/dhiraj-tambe/Desktop/gaon_gotha_fe/assets/images/onboarding_aerial_farm.jpg"
dst2 = "/home/dhiraj-tambe/Desktop/gaon_gotha_fe/assets/images/onboarding_farmstead.jpg"
dst3 = "/home/dhiraj-tambe/Desktop/gaon_gotha_fe/assets/images/onboarding_wheat_field.jpg"

if os.path.exists(src):
    shutil.copy(src, dst1)
    shutil.copy(src, dst2)
    shutil.copy(src, dst3)
    print("SUCCESS: Copied ChatGPT Image July 24 to onboarding assets")
else:
    print(f"ERROR: Source file not found: {src}")
