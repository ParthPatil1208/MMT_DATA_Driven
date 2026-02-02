*** Settings ***
Library    SeleniumLibrary
Library    Collections
Library    DataDriver    file=${EXCEL_PATH}${/}MMTData_Driven.xlsx
Resource    ../Resources/Demo_Keywords.resource
Variables    ../Page_Objects/PopUp_Locators.py

Test Setup    Open MakeMyTrip Website
Test TearDown    Close Website
Test Template    Test Template For Hotels Module Flow

*** Variables ***
${EXCEL_PATH}    ${CURDIR}/../TestData
${sheet_name}    Sheet1
*** Test Cases ***
Test Template For Hotels Module Flow    ${TC_ID}

*** Keywords ***
Test Template For Hotels Module Flow
    [Arguments]    ${TC_ID}
#    Open MakeMyTrip Website
    &{city_data}=    Fetch Testdata By Id    ${EXCEL_PATH}${/}MMTData_Driven.xlsx    ${sheet_name}    ${TC_ID}
    View that PopUp is visible
    Close the Popup
    View that DashBoard is visible
    Check the Floating Menu
    Close the Menu
    Click on Hotel
    Select Group Deals
    Select Upto 4 Rooms
    Verify the visibility of City Search Section
    Click Default City Name
    Wait Until Element Is visible    ${citylist}
    Input city    ${city_data}
    Select Checkin and Checkout Date    ${city_data}
    Select Room And Members    ${city_data}
    Select Adults    ${city_data}
    Select Children     ${city_data}
    Select Child Age    ${city_data}
    Select Pets    ${city_data}
    Click on Apply
    Apply Price Filter
    Wait Until Element is Visible    ${price_list}
    Select Price From List    ${city_data}
    Click Search Button
    Verifying the details matching with excel data    ${city_data}





