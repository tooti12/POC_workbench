#!/bin/bash
# Script to create individual zip files for each lesson folder
# This creates zips compatible with the course platform structure

echo "Creating lesson zip files..."
echo ""

# Create lesson-zips directory if it doesn't exist
mkdir -p lesson-zips

# Section 2: Introduction to Mobile Development for Shiny
echo "Processing Section 2..."
if [ -d "examples/2. Introduction to Mobile Development for Shiny/2.3_SimulatingDevices_problem" ]; then
    cd "examples/2. Introduction to Mobile Development for Shiny/2.3_SimulatingDevices_problem" && zip -r "../../../lesson-zips/2.3_SimulatingDevices_problem.zip" . && cd ../../..
    echo "  Created 2.3_SimulatingDevices_problem.zip"
fi

# Section 3: Behind shinyMobile
echo "Processing Section 3..."
if [ -d "examples/3. Behind shinyMobile/3.1_IntroductionToFramework7_problem" ]; then
    cd "examples/3. Behind shinyMobile/3.1_IntroductionToFramework7_problem" && zip -r "../../../lesson-zips/3.1_IntroductionToFramework7_problem.zip" . && cd ../../..
    echo "  Created 3.1_IntroductionToFramework7_problem.zip"
fi
if [ -d "examples/3. Behind shinyMobile/3.2_SettingUpshinyMobile_problem" ]; then
    cd "examples/3. Behind shinyMobile/3.2_SettingUpshinyMobile_problem" && zip -r "../../../lesson-zips/3.2_SettingUpshinyMobile_problem.zip" . && cd ../../..
    echo "  Created 3.2_SettingUpshinyMobile_problem.zip"
fi
if [ -d "examples/3. Behind shinyMobile/3.3_AboutHTMLDependencies_problem" ]; then
    cd "examples/3. Behind shinyMobile/3.3_AboutHTMLDependencies_problem" && zip -r "../../../lesson-zips/3.3_AboutHTMLDependencies_problem.zip" . && cd ../../..
    echo "  Created 3.3_AboutHTMLDependencies_problem.zip"
fi
if [ -d "examples/3. Behind shinyMobile/3.4_Framework7Layouts" ]; then
    cd "examples/3. Behind shinyMobile/3.4_Framework7Layouts" && zip -r "../../../lesson-zips/3.4_Framework7Layouts.zip" . && cd ../../..
    echo "  Created 3.4_Framework7Layouts.zip"
fi
if [ -d "examples/3. Behind shinyMobile/3.5_AppInitialization" ]; then
    cd "examples/3. Behind shinyMobile/3.5_AppInitialization" && zip -r "../../../lesson-zips/3.5_AppInitialization.zip" . && cd ../../..
    echo "  Created 3.5_AppInitialization.zip"
fi
if [ -d "examples/3. Behind shinyMobile/3.6_AppConfigurationThemeAndColors" ]; then
    cd "examples/3. Behind shinyMobile/3.6_AppConfigurationThemeAndColors" && zip -r "../../../lesson-zips/3.6_AppConfigurationThemeAndColors.zip" . && cd ../../..
    echo "  Created 3.6_AppConfigurationThemeAndColors.zip"
fi
if [ -d "examples/3. Behind shinyMobile/3.7_PassingAppConfigurationFromRtoJS" ]; then
    cd "examples/3. Behind shinyMobile/3.7_PassingAppConfigurationFromRtoJS" && zip -r "../../../lesson-zips/3.7_PassingAppConfigurationFromRtoJS.zip" . && cd ../../..
    echo "  Created 3.7_PassingAppConfigurationFromRtoJS.zip"
fi
if [ -d "examples/3. Behind shinyMobile/3.8_OtherAppAndComponentConfiguration" ]; then
    cd "examples/3. Behind shinyMobile/3.8_OtherAppAndComponentConfiguration" && zip -r "../../../lesson-zips/3.8_OtherAppAndComponentConfiguration.zip" . && cd ../../..
    echo "  Created 3.8_OtherAppAndComponentConfiguration.zip"
fi
if [ -d "examples/3. Behind shinyMobile/3.9_ModularizingJSCode" ]; then
    cd "examples/3. Behind shinyMobile/3.9_ModularizingJSCode" && zip -r "../../../lesson-zips/3.9_ModularizingJSCode.zip" . && cd ../../..
    echo "  Created 3.9_ModularizingJSCode.zip"
fi
if [ -d "examples/3. Behind shinyMobile/3.10_CustomMessageHandlers" ]; then
    cd "examples/3. Behind shinyMobile/3.10_CustomMessageHandlers" && zip -r "../../../lesson-zips/3.10_CustomMessageHandlers.zip" . && cd ../../..
    echo "  Created 3.10_CustomMessageHandlers.zip"
fi

# Section 4: Build a Mobile Sports App
echo "Processing Section 4..."
if [ -d "examples/4. Build a Mobile Sports App/4.1_TheDataWomensBasketball" ]; then
    cd "examples/4. Build a Mobile Sports App/4.1_TheDataWomensBasketball" && zip -r "../../../lesson-zips/4.1_TheDataWomensBasketball.zip" . && cd ../../..
    echo "  Created 4.1_TheDataWomensBasketball.zip"
fi
if [ -d "examples/4. Build a Mobile Sports App/4.2_SettingUpTheLayout" ]; then
    cd "examples/4. Build a Mobile Sports App/4.2_SettingUpTheLayout" && zip -r "../../../lesson-zips/4.2_SettingUpTheLayout.zip" . && cd ../../..
    echo "  Created 4.2_SettingUpTheLayout.zip"
fi
if [ -d "examples/4. Build a Mobile Sports App/4.3_BuildingAModularCodebase" ]; then
    cd "examples/4. Build a Mobile Sports App/4.3_BuildingAModularCodebase" && zip -r "../../../lesson-zips/4.3_BuildingAModularCodebase.zip" . && cd ../../..
    echo "  Created 4.3_BuildingAModularCodebase.zip"
fi
if [ -d "examples/4. Build a Mobile Sports App/4.4_RankingPage" ]; then
    cd "examples/4. Build a Mobile Sports App/4.4_RankingPage" && zip -r "../../../lesson-zips/4.4_RankingPage.zip" . && cd ../../..
    echo "  Created 4.4_RankingPage.zip"
fi
if [ -d "examples/4. Build a Mobile Sports App/4.5_TeamPage" ]; then
    cd "examples/4. Build a Mobile Sports App/4.5_TeamPage" && zip -r "../../../lesson-zips/4.5_TeamPage.zip" . && cd ../../..
    echo "  Created 4.5_TeamPage.zip"
fi
if [ -d "examples/4. Build a Mobile Sports App/4.6_PlayerPage" ]; then
    cd "examples/4. Build a Mobile Sports App/4.6_PlayerPage" && zip -r "../../../lesson-zips/4.6_PlayerPage.zip" . && cd ../../..
    echo "  Created 4.6_PlayerPage.zip"
fi
if [ -d "examples/4. Build a Mobile Sports App/4.7_LoginFunctionality" ]; then
    cd "examples/4. Build a Mobile Sports App/4.7_LoginFunctionality" && zip -r "../../../lesson-zips/4.7_LoginFunctionality.zip" . && cd ../../..
    echo "  Created 4.7_LoginFunctionality.zip"
fi
if [ -d "examples/4. Build a Mobile Sports App/4.8_LivePageData" ]; then
    cd "examples/4. Build a Mobile Sports App/4.8_LivePageData" && zip -r "../../../lesson-zips/4.8_LivePageData.zip" . && cd ../../..
    echo "  Created 4.8_LivePageData.zip"
fi
if [ -d "examples/4. Build a Mobile Sports App/4.9_HomePage" ]; then
    cd "examples/4. Build a Mobile Sports App/4.9_HomePage" && zip -r "../../../lesson-zips/4.9_HomePage.zip" . && cd ../../..
    echo "  Created 4.9_HomePage.zip"
fi
if [ -d "examples/4. Build a Mobile Sports App/4.10_CreatingAMessagingSystem" ]; then
    cd "examples/4. Build a Mobile Sports App/4.10_CreatingAMessagingSystem" && zip -r "../../../lesson-zips/4.10_CreatingAMessagingSystem.zip" . && cd ../../..
    echo "  Created 4.10_CreatingAMessagingSystem.zip"
fi
if [ -d "examples/4. Build a Mobile Sports App/4.11_UserSettingsAndPreferences" ]; then
    cd "examples/4. Build a Mobile Sports App/4.11_UserSettingsAndPreferences" && zip -r "../../../lesson-zips/4.11_UserSettingsAndPreferences.zip" . && cd ../../..
    echo "  Created 4.11_UserSettingsAndPreferences.zip"
fi
if [ -d "examples/4. Build a Mobile Sports App/4.12_LoadingExperience" ]; then
    cd "examples/4. Build a Mobile Sports App/4.12_LoadingExperience" && zip -r "../../../lesson-zips/4.12_LoadingExperience.zip" . && cd ../../..
    echo "  Created 4.12_LoadingExperience.zip"
fi

# Section 5: shinyMobile and PWA
echo "Processing Section 5..."
if [ -d "examples/5. shinyMobile and PWA/5.2_ManifestServiceWorkerAndOfflinePage" ]; then
    cd "examples/5. shinyMobile and PWA/5.2_ManifestServiceWorkerAndOfflinePage" && zip -r "../../../lesson-zips/5.2_ManifestServiceWorkerAndOfflinePage.zip" . && cd ../../..
    echo "  Created 5.2_ManifestServiceWorkerAndOfflinePage.zip"
fi
if [ -d "examples/5. shinyMobile and PWA/5.3_GooglePWACompatibility" ]; then
    cd "examples/5. shinyMobile and PWA/5.3_GooglePWACompatibility" && zip -r "../../../lesson-zips/5.3_GooglePWACompatibility.zip" . && cd ../../..
    echo "  Created 5.3_GooglePWACompatibility.zip"
fi
if [ -d "examples/5. shinyMobile and PWA/5.4_Shortcuts" ]; then
    cd "examples/5. shinyMobile and PWA/5.4_Shortcuts" && zip -r "../../../lesson-zips/5.4_Shortcuts.zip" . && cd ../../..
    echo "  Created 5.4_Shortcuts.zip"
fi
if [ -d "examples/5. shinyMobile and PWA/5.5_HandlingInstallation" ]; then
    cd "examples/5. shinyMobile and PWA/5.5_HandlingInstallation" && zip -r "../../../lesson-zips/5.5_HandlingInstallation.zip" . && cd ../../..
    echo "  Created 5.5_HandlingInstallation.zip"
fi
if [ -d "examples/5. shinyMobile and PWA/5.6_ToTheAppStoreCapacitor" ]; then
    cd "examples/5. shinyMobile and PWA/5.6_ToTheAppStoreCapacitor" && zip -r "../../../lesson-zips/5.6_ToTheAppStoreCapacitor.zip" . && cd ../../..
    echo "  Created 5.6_ToTheAppStoreCapacitor.zip"
fi

# Section 6: Multilayout
echo "Processing Section 6..."
if [ -d "examples/6. Multilayout/6.2_GettingToKnowBrochure" ]; then
    cd "examples/6. Multilayout/6.2_GettingToKnowBrochure" && zip -r "../../../lesson-zips/6.2_GettingToKnowBrochure.zip" . && cd ../../..
    echo "  Created 6.2_GettingToKnowBrochure.zip"
fi
if [ -d "examples/6. Multilayout/6.3_MultiLayoutinshinyMobile" ]; then
    cd "examples/6. Multilayout/6.3_MultiLayoutinshinyMobile" && zip -r "../../../lesson-zips/6.3_MultiLayoutinshinyMobile.zip" . && cd ../../..
    echo "  Created 6.3_MultiLayoutinshinyMobile.zip"
fi

# Section 7: Recap and Next Steps
echo "Processing Section 7..."
if [ -d "examples/7. Recap and Next Steps/7.1_CourseSummary" ]; then
    cd "examples/7. Recap and Next Steps/7.1_CourseSummary" && zip -r "../../../lesson-zips/7.1_CourseSummary.zip" . && cd ../../..
    echo "  Created 7.1_CourseSummary.zip"
fi

echo ""
echo "Done! All lesson zip files have been created in the lesson-zips folder."
echo ""
