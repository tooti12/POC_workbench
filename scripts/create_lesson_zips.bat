@echo off
REM Script to create individual zip files for each lesson folder
REM This creates zips compatible with the course platform structure

echo Creating lesson zip files...
echo.

REM Create lesson-zips directory if it doesn't exist
if not exist "lesson-zips" mkdir "lesson-zips"

REM Section 2: Introduction to Mobile Development for Shiny
echo Processing Section 2...
if exist "examples\2. Introduction to Mobile Development for Shiny\2.3_SimulatingDevices_problem" (
    powershell -Command "Compress-Archive -Path 'examples\2. Introduction to Mobile Development for Shiny\2.3_SimulatingDevices_problem\*' -DestinationPath 'lesson-zips\2.3_SimulatingDevices_problem.zip' -Force"
    echo   Created 2.3_SimulatingDevices_problem.zip
)

REM Section 3: Behind shinyMobile
echo Processing Section 3...
if exist "examples\3. Behind shinyMobile\3.1_IntroductionToFramework7_problem" (
    powershell -Command "Compress-Archive -Path 'examples\3. Behind shinyMobile\3.1_IntroductionToFramework7_problem\*' -DestinationPath 'lesson-zips\3.1_IntroductionToFramework7_problem.zip' -Force"
    echo   Created 3.1_IntroductionToFramework7_problem.zip
)
if exist "examples\3. Behind shinyMobile\3.2_SettingUpshinyMobile_problem" (
    powershell -Command "Compress-Archive -Path 'examples\3. Behind shinyMobile\3.2_SettingUpshinyMobile_problem\*' -DestinationPath 'lesson-zips\3.2_SettingUpshinyMobile_problem.zip' -Force"
    echo   Created 3.2_SettingUpshinyMobile_problem.zip
)
if exist "examples\3. Behind shinyMobile\3.3_AboutHTMLDependencies_problem" (
    powershell -Command "Compress-Archive -Path 'examples\3. Behind shinyMobile\3.3_AboutHTMLDependencies_problem\*' -DestinationPath 'lesson-zips\3.3_AboutHTMLDependencies_problem.zip' -Force"
    echo   Created 3.3_AboutHTMLDependencies_problem.zip
)
if exist "examples\3. Behind shinyMobile\3.4_Framework7Layouts" (
    powershell -Command "Compress-Archive -Path 'examples\3. Behind shinyMobile\3.4_Framework7Layouts\*' -DestinationPath 'lesson-zips\3.4_Framework7Layouts.zip' -Force"
    echo   Created 3.4_Framework7Layouts.zip
)
if exist "examples\3. Behind shinyMobile\3.5_AppInitialization" (
    powershell -Command "Compress-Archive -Path 'examples\3. Behind shinyMobile\3.5_AppInitialization\*' -DestinationPath 'lesson-zips\3.5_AppInitialization.zip' -Force"
    echo   Created 3.5_AppInitialization.zip
)
if exist "examples\3. Behind shinyMobile\3.6_AppConfigurationThemeAndColors" (
    powershell -Command "Compress-Archive -Path 'examples\3. Behind shinyMobile\3.6_AppConfigurationThemeAndColors\*' -DestinationPath 'lesson-zips\3.6_AppConfigurationThemeAndColors.zip' -Force"
    echo   Created 3.6_AppConfigurationThemeAndColors.zip
)
if exist "examples\3. Behind shinyMobile\3.7_PassingAppConfigurationFromRtoJS" (
    powershell -Command "Compress-Archive -Path 'examples\3. Behind shinyMobile\3.7_PassingAppConfigurationFromRtoJS\*' -DestinationPath 'lesson-zips\3.7_PassingAppConfigurationFromRtoJS.zip' -Force"
    echo   Created 3.7_PassingAppConfigurationFromRtoJS.zip
)
if exist "examples\3. Behind shinyMobile\3.8_OtherAppAndComponentConfiguration" (
    powershell -Command "Compress-Archive -Path 'examples\3. Behind shinyMobile\3.8_OtherAppAndComponentConfiguration\*' -DestinationPath 'lesson-zips\3.8_OtherAppAndComponentConfiguration.zip' -Force"
    echo   Created 3.8_OtherAppAndComponentConfiguration.zip
)
if exist "examples\3. Behind shinyMobile\3.9_ModularizingJSCode" (
    powershell -Command "Compress-Archive -Path 'examples\3. Behind shinyMobile\3.9_ModularizingJSCode\*' -DestinationPath 'lesson-zips\3.9_ModularizingJSCode.zip' -Force"
    echo   Created 3.9_ModularizingJSCode.zip
)
if exist "examples\3. Behind shinyMobile\3.10_CustomMessageHandlers" (
    powershell -Command "Compress-Archive -Path 'examples\3. Behind shinyMobile\3.10_CustomMessageHandlers\*' -DestinationPath 'lesson-zips\3.10_CustomMessageHandlers.zip' -Force"
    echo   Created 3.10_CustomMessageHandlers.zip
)

REM Section 4: Build a Mobile Sports App
echo Processing Section 4...
if exist "examples\4. Build a Mobile Sports App\4.1_TheDataWomensBasketball" (
    powershell -Command "Compress-Archive -Path 'examples\4. Build a Mobile Sports App\4.1_TheDataWomensBasketball\*' -DestinationPath 'lesson-zips\4.1_TheDataWomensBasketball.zip' -Force"
    echo   Created 4.1_TheDataWomensBasketball.zip
)
if exist "examples\4. Build a Mobile Sports App\4.2_SettingUpTheLayout" (
    powershell -Command "Compress-Archive -Path 'examples\4. Build a Mobile Sports App\4.2_SettingUpTheLayout\*' -DestinationPath 'lesson-zips\4.2_SettingUpTheLayout.zip' -Force"
    echo   Created 4.2_SettingUpTheLayout.zip
)
if exist "examples\4. Build a Mobile Sports App\4.3_BuildingAModularCodebase" (
    powershell -Command "Compress-Archive -Path 'examples\4. Build a Mobile Sports App\4.3_BuildingAModularCodebase\*' -DestinationPath 'lesson-zips\4.3_BuildingAModularCodebase.zip' -Force"
    echo   Created 4.3_BuildingAModularCodebase.zip
)
if exist "examples\4. Build a Mobile Sports App\4.4_RankingPage" (
    powershell -Command "Compress-Archive -Path 'examples\4. Build a Mobile Sports App\4.4_RankingPage\*' -DestinationPath 'lesson-zips\4.4_RankingPage.zip' -Force"
    echo   Created 4.4_RankingPage.zip
)
if exist "examples\4. Build a Mobile Sports App\4.5_TeamPage" (
    powershell -Command "Compress-Archive -Path 'examples\4. Build a Mobile Sports App\4.5_TeamPage\*' -DestinationPath 'lesson-zips\4.5_TeamPage.zip' -Force"
    echo   Created 4.5_TeamPage.zip
)
if exist "examples\4. Build a Mobile Sports App\4.6_PlayerPage" (
    powershell -Command "Compress-Archive -Path 'examples\4. Build a Mobile Sports App\4.6_PlayerPage\*' -DestinationPath 'lesson-zips\4.6_PlayerPage.zip' -Force"
    echo   Created 4.6_PlayerPage.zip
)
if exist "examples\4. Build a Mobile Sports App\4.7_LoginFunctionality" (
    powershell -Command "Compress-Archive -Path 'examples\4. Build a Mobile Sports App\4.7_LoginFunctionality\*' -DestinationPath 'lesson-zips\4.7_LoginFunctionality.zip' -Force"
    echo   Created 4.7_LoginFunctionality.zip
)
if exist "examples\4. Build a Mobile Sports App\4.8_LivePageData" (
    powershell -Command "Compress-Archive -Path 'examples\4. Build a Mobile Sports App\4.8_LivePageData\*' -DestinationPath 'lesson-zips\4.8_LivePageData.zip' -Force"
    echo   Created 4.8_LivePageData.zip
)
if exist "examples\4. Build a Mobile Sports App\4.9_HomePage" (
    powershell -Command "Compress-Archive -Path 'examples\4. Build a Mobile Sports App\4.9_HomePage\*' -DestinationPath 'lesson-zips\4.9_HomePage.zip' -Force"
    echo   Created 4.9_HomePage.zip
)
if exist "examples\4. Build a Mobile Sports App\4.10_CreatingAMessagingSystem" (
    powershell -Command "Compress-Archive -Path 'examples\4. Build a Mobile Sports App\4.10_CreatingAMessagingSystem\*' -DestinationPath 'lesson-zips\4.10_CreatingAMessagingSystem.zip' -Force"
    echo   Created 4.10_CreatingAMessagingSystem.zip
)
if exist "examples\4. Build a Mobile Sports App\4.11_UserSettingsAndPreferences" (
    powershell -Command "Compress-Archive -Path 'examples\4. Build a Mobile Sports App\4.11_UserSettingsAndPreferences\*' -DestinationPath 'lesson-zips\4.11_UserSettingsAndPreferences.zip' -Force"
    echo   Created 4.11_UserSettingsAndPreferences.zip
)
if exist "examples\4. Build a Mobile Sports App\4.12_LoadingExperience" (
    powershell -Command "Compress-Archive -Path 'examples\4. Build a Mobile Sports App\4.12_LoadingExperience\*' -DestinationPath 'lesson-zips\4.12_LoadingExperience.zip' -Force"
    echo   Created 4.12_LoadingExperience.zip
)

REM Section 5: shinyMobile and PWA
echo Processing Section 5...
if exist "examples\5. shinyMobile and PWA\5.2_ManifestServiceWorkerAndOfflinePage" (
    powershell -Command "Compress-Archive -Path 'examples\5. shinyMobile and PWA\5.2_ManifestServiceWorkerAndOfflinePage\*' -DestinationPath 'lesson-zips\5.2_ManifestServiceWorkerAndOfflinePage.zip' -Force"
    echo   Created 5.2_ManifestServiceWorkerAndOfflinePage.zip
)
if exist "examples\5. shinyMobile and PWA\5.3_GooglePWACompatibility" (
    powershell -Command "Compress-Archive -Path 'examples\5. shinyMobile and PWA\5.3_GooglePWACompatibility\*' -DestinationPath 'lesson-zips\5.3_GooglePWACompatibility.zip' -Force"
    echo   Created 5.3_GooglePWACompatibility.zip
)
if exist "examples\5. shinyMobile and PWA\5.4_Shortcuts" (
    powershell -Command "Compress-Archive -Path 'examples\5. shinyMobile and PWA\5.4_Shortcuts\*' -DestinationPath 'lesson-zips\5.4_Shortcuts.zip' -Force"
    echo   Created 5.4_Shortcuts.zip
)
if exist "examples\5. shinyMobile and PWA\5.5_HandlingInstallation" (
    powershell -Command "Compress-Archive -Path 'examples\5. shinyMobile and PWA\5.5_HandlingInstallation\*' -DestinationPath 'lesson-zips\5.5_HandlingInstallation.zip' -Force"
    echo   Created 5.5_HandlingInstallation.zip
)
if exist "examples\5. shinyMobile and PWA\5.6_ToTheAppStoreCapacitor" (
    powershell -Command "Compress-Archive -Path 'examples\5. shinyMobile and PWA\5.6_ToTheAppStoreCapacitor\*' -DestinationPath 'lesson-zips\5.6_ToTheAppStoreCapacitor.zip' -Force"
    echo   Created 5.6_ToTheAppStoreCapacitor.zip
)

REM Section 6: Multilayout
echo Processing Section 6...
if exist "examples\6. Multilayout\6.2_GettingToKnowBrochure" (
    powershell -Command "Compress-Archive -Path 'examples\6. Multilayout\6.2_GettingToKnowBrochure\*' -DestinationPath 'lesson-zips\6.2_GettingToKnowBrochure.zip' -Force"
    echo   Created 6.2_GettingToKnowBrochure.zip
)
if exist "examples\6. Multilayout\6.3_MultiLayoutinshinyMobile" (
    powershell -Command "Compress-Archive -Path 'examples\6. Multilayout\6.3_MultiLayoutinshinyMobile\*' -DestinationPath 'lesson-zips\6.3_MultiLayoutinshinyMobile.zip' -Force"
    echo   Created 6.3_MultiLayoutinshinyMobile.zip
)

REM Section 7: Recap and Next Steps
echo Processing Section 7...
if exist "examples\7. Recap and Next Steps\7.1_CourseSummary" (
    powershell -Command "Compress-Archive -Path 'examples\7. Recap and Next Steps\7.1_CourseSummary\*' -DestinationPath 'lesson-zips\7.1_CourseSummary.zip' -Force"
    echo   Created 7.1_CourseSummary.zip
)

echo.
echo Done! All lesson zip files have been created in the lesson-zips folder.
echo.
pause
