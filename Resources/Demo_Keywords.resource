*** Settings ***
Library      SeleniumLibrary
Library      Collections
Library      ../Resources/utils.py
Library      ../Resources/convert_date.py
Variables    ../Page_Objects/PopUp_Locators.py


*** KeyWords ***

Open MakeMyTrip Website
    Open Browser    ${url}    chrome


View that PopUp is visible
    Wait Until Element Is Visible    ${pop}


Close the Popup
    Click Element    ${cutpop}


View that DashBoard is visible
    Wait Until Element Is Visible    ${dashboard}


Click on Hotel
    Click Element    ${click_hotel}


Select Group Deals
    Wait Until Element Is Visible    ${selectRooms}
    Click Element    ${selectRooms}


Select Upto 4 Rooms
    Wait Until Element Is Visible    ${selectR4}
    Click Element    ${selectR4}


Check the Floating Menu
    Wait Until Element Is Visible    ${fmenu}


Close the Menu
    Click Element    ${cmenu}


Verify the visibility of City Search Section
    Wait Until Element Is Visible    ${vsection}
    Sleep    03s


Click Default City Name
    Click Element    ${defaultcity}


Input City
    [Arguments]    ${city_data}
    Maximize Browser Window
    Wait Until Element Is Visible    ${cityselect}
    Click Element    ${cityselect}
    InputText       ${cityselect}    ${city_data.From_city}

    ${f_city}=      Set Variable    ${city_data.From_city}
    ${xpath}=       Set Variable
    ...             //li[contains(normalize-space(.), '${f_city}')]

    Log To Console  ${f_city}
    Wait Until Element Is Visible    ${citylst}
    Click Element   ${xpath}

    Sleep    3s
    Wait Until Element Is Visible    ${dashboard}


Select Checkin and Checkout Date
    [Arguments]    ${city_data}

    ${checkin}=    Get From Dictionary    ${city_data}    Checkin
    ${checkout}=   Get From Dictionary    ${city_data}    Checkout

    Log To Console    Look Here--->${city_data}

    ${checkin_formatted}=    Convert Date    ${checkin}
    ${checkout_formatted}=   Convert Date    ${checkout}

    Log To Console    Checkin Formatted: ${checkin_formatted}
    Log To Console    Checkout Formatted: ${checkout_formatted}

    ${checkin_xpath}=    Set Variable    //div[contains(@aria-label,'${checkin_formatted}')]
    ${checkout_xpath}=   Set Variable    //div[contains(@aria-label,'${checkout_formatted}')]

    Wait Until Element Is Visible    ${input_check_in_date}    timeout=10s
    Wait Until Element Is Visible    ${checkin_xpath}         timeout=10s
    Click Element                   ${checkin_xpath}

    Wait Until Element Is Visible    ${checkout_xpath}        timeout=10s
    Click Element                   ${checkout_xpath}

    Sleep    1s


Select Room And Members
    [Arguments]    ${city_data}

    Wait Until Element Is Visible    ${guestBox}

    ${rooms}=     Get From Dictionary    ${city_data}    Rooms
    ${rooms}=     Convert To Integer    ${rooms}
    ${clicks}=    Evaluate              ${rooms} - 1

    Log To Console    Rooms = ${rooms}
    Log To Console    Clicks = ${clicks}

    FOR    ${i}    IN RANGE    ${clicks}
        Click Element    ${increase_room}
        Sleep            0.5s
    END


Select Adults
    [Arguments]    ${city_data}

    Click Element                    ${select_guest}
    Wait Until Element Is Visible    ${guestBox}

    ${adults}=    Get From Dictionary    ${city_data}    Adults
    ${adults}=    Convert To Integer    ${adults}

    # MakeMyTrip default adults = 2
    ${clicks}=    Evaluate    ${adults} - 2
    Run Keyword If    ${clicks} < 0    Set Variable    ${clicks}    0

    Log To Console    Adults from Excel = ${adults}
    Log To Console    Clicks Required = ${clicks}

    ${adult_btn}=    Get WebElement    ${increase_adults}

    FOR    ${i}    IN RANGE    ${clicks}
        Execute JavaScript    arguments[0].scrollIntoView({block: "center"});    ARGUMENTS    ${adult_btn}
        Execute JavaScript    arguments[0].click();                               ARGUMENTS    ${adult_btn}
        Sleep    0.5s
    END




Select Children
    [Arguments]    ${city_data}

    Log To Console    ${increase_child}

    ${child}=    Get From Dictionary    ${city_data}    Children
    ${child}=    Convert To Integer    ${child}

    Log To Console    ${child}

    FOR    ${i}    IN RANGE    ${child}
        Click Element    ${increase_child}
        Sleep            0.5s
    END


Select Child Age
    [Arguments]    ${city_data}

    Wait Until Element Is Visible    ${Child_Container}

    ${child_count}=    Convert To Integer    ${city_data.Children}

    FOR    ${index}    IN RANGE    1    ${child_count}+1
        ${age}=    Get From Dictionary    ${city_data}    Child${index}_Age

        ${dd_xpath}=    Set Variable
        ...    //p[contains(normalize-space(.), 'Child') and contains(normalize-space(.), '${index}')]/parent::div/div//span[@class='gstSlct__text']

        Wait Until Element Is Visible    ${dd_xpath}    timeout=10s
        Click Element                   ${dd_xpath}
        Execute JavaScript              window.scrollBy(0, 100)

        ${age_xpath}=    Set Variable
        ...    //li[contains(normalize-space(.), '${age}')]

        Wait Until Element Is Visible    ${age_xpath}    timeout=10s
        Click Element                   ${age_xpath}

        Sleep    0.3s
    END


Select Pets
    [Arguments]    ${city_data}

    ${pet}=    Get From Dictionary    ${city_data}    WithPet
    Run Keyword If    '${pet}' == 'Yes'    Click Element    ${pets}


Click on Apply
    Maximize Browser Window
    Wait Until Element Is Visible    ${apply}
    Click Element                    ${apply}
    Execute JavaScript               window.scrollBy(0, -100)


Apply Price Filter
    Click Element    ${filter}


Select Price From List
    [Arguments]    ${city_data}

    ${pcrange}=    Set Variable    ${city_data.Price_Range}
    ${xpath}=      Set Variable    //li[contains(normalize-space(.), '${pcrange}')]

    Wait Until Element Is Visible    ${xpath}    timeout=10s
    Click Element                   ${xpath}


Click Search Button
    Click Element    ${click_search}


Close Website
    Close Browser

Verifying the details matching with excel data
    [Arguments]    ${city_data}

    ${data}=    Create Dictionary    &{city_data}

    ${city}=      Get Element Attribute    ${input_location}        value
#    ${checkin}=   Get Text    ${input_check_in_date}
#    ${checkout}=  Get Text    ${input_check_out_date}
    ${guests}=    Get Element Attribute    ${select_guest}          value

    Log To Console    City: ${city}
#    Log To Console    Check-in Date: ${checkin}
#    Log To Console    Check-out Date: ${checkout}
    Log To Console    Guests: ${guests}

#    ${expected_checkin}=     Convert Date    ${city_data.Checkin}
#    ${expected_checkout}=    Convert Date    ${city_data.Checkout}

    Should Contain    ${city}    ${city_data.From_city}

    # -------- ROOMS --------
    Run Keyword If    '${city_data.Rooms}' == '1'
    ...    Should Contain    ${guests}    1 Room
    ...    ELSE    Should Contain    ${guests}    ${city_data.Rooms} Rooms

    # -------- ADULTS --------
    Run Keyword If    '${city_data.Adults}' == '1'
    ...    Should Contain    ${guests}    1 Adult
    ...    ELSE    Should Contain    ${guests}    ${city_data.Adults} Adults

    # -------- CHILDREN --------
    Run Keyword If    '${city_data.Children}' == '1'
    ...    Should Contain    ${guests}    1 Child
    ...    ELSE    Should Contain    ${guests}    ${city_data.Children} Children





