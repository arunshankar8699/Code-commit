# NOTE: readme.txt contains important information you need to take into account
# before running this suite.

*** Settings ***
Resource               ../resources/Common.robot
Library                FakerLibrary
Library                QForce
Library                String
Library                DateTime
Suite Setup            Setup Browser
Suite Teardown         End suite


*** Variables ***
${username}            # SHOULD BE GIVEN IN CRT VARIABLES SECTION
${password}            # SHOULD BE GIVEN IN CRT SENSITIVE VARIABLES SECTION
${login_url}           # SHOULD BE GIVEN IN CRT VARIABLES SECTION              # Salesforce instance. NOTE: Should be overwritten in CRT variables
${jwt_client_id}       # SHOULD BE GIVEN IN CRT SENSITIVE VARIABLES SECTION
${private_key}         # SHOULD BE GIVEN IN CRT SENSITIVE VARIABLES SECTION
${secret}              ${NONE}                     # SHOULD BE GIVEN IN CRT SENSITIVE VARIABLES SECTION IF NON-ADMIN (OTP) MFA IS NEEDED


*** Test Cases ***
Create Opportunity With Faker Data
    [Documentation]    Creae an opportunity
    [tags]             Opportunity 0006
    Appstate           Home
    VerifyText         Developer Edition           Partial_match=false
    LaunchApp          Sales
    VerifyText         Opportunities
    ClickText          Opportunities
    ClickText          New
    UseModal           On
    VerifyText         New Opportunity


    # Generate fake data
    ${company}=        FakerLibrary.Company
    ${opp_name}=       Set Variable                ${company} Deal
    ${amount}=         FakerLibrary.Random Int     min=1000                    max=100000
    ${next_step}=      FakerLibrary.Catch Phrase
    ${description}=    FakerLibrary.Text           max_nb_chars=150
    ${close_date}=     Get Current Date            result_format=%d/%m/%Y      increment=+30 days

    # Fill required fields (Opportunity Name, Close Date, Stage)
    TypeText           Opportunity Name            ${opp_name}
    TypeText           Close Date                  ${close_date}
    PickList           Stage                       Prospecting

    # Fill optional fields
    TypeText           Amount                      ${amount}
    TypeText           Next Step                   ${next_step}
    TypeText           Description                 ${description}

    ClickText          Save                        partial_match=false
    UseModal           Off

    # Verify the saved opportunity
    VerifyText         ${opp_name}
    ClickText          Details
    VerifyField        Opportunity Name            ${opp_name}
    VerifyField        Stage                       Prospecting
    VerifyField        Close Date                  ${close_date}

    # Create an account with a parent account
    VerifyText         Accounts
    ClickText          Accounts
    ClickText          New
    UseModal           On
    VerifyText         New Account
    TypeText           Account Name                Zoho
    ComboBox           Parent Account              Apple
    ClickText          Save                        partial_match=false
    UseModal           Off

    # Verify the parent account on the saved record
    ClickText          Details
    VerifyField        Parent Account              Apple
