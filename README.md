# Blank Rails 8 Project created using
rails new --name=Assessment --css tailwind technical_assessment

# added folders
/db/migrate/*
/app/models/*
/test/fixtures/*

# To setup tables
rails db:prepare db:fixtures:load



# My Approach

I mainly focused on:
- Clean and efficient code structure
- Comprehensive test coverage using RSpec for core functionalities

Before I started to code, I analyzed the code base with requirements. Following changes I made it to the `schema.rb`.
- Added `travellers` table for multi-traveller support
- Removed `age` column from `quotes` table. Keep traveller's details in travellers table.

- Implemented all business rules as validations on models.
  - Easier to test
  - Protects data intergrity regardless of entry point
  - Clear error message for users
  - Prevents invalid data in database

- Cover model relationship changed
  - Changed `Cover` from option to required on `Quote` model
  - This chnage is to prevent nil errors during calculate premium

- Separate business logics into services
  - Easy to test services separately
  - Keeps models focused on validations and relationships
  - Services can be resued
  - Follows Single Responsibility Principle
  - ***PremiumCalculatorService***: Calculates the premiums for single quote & cover combination.
  - ***QuoteBuilderService***: Generates pricing options for all 3 covers

- Use Ajax for dynamic UI update
  - Use Stimulus and fetch API for add-ons price calculation
  - Reduces server load (Once calculation instaed of 3 separate requests)
  - Better user experience for customer without reloading the page
  - Regardless of model validations, basic validation implemented at UI level
  - This is one of the key requiremnt

- Rounding Currency Amounts
  - Round all premium calculations to 2 `decimal` places
  - To prevent floating point display issues


### Compile Tailwindcss

If the user interface is not displaying properly, please run the below command:

```
bundle exec rails tailwindcss:build
```


## How to Run the Project

1. Clone the repository:

```
https://github.com/kirikamal/go-insurance-coding-test
cd go-insurance-coding-test
```

2. Install the dependencies

```
bundle install
```

3. Load the sample data into database

```
rails db:prepare db:fixtures:load
```

4. Run the project

```
bundle exec rails s
```


## Run Test Suite

Comprehensive test specs written for
- ***Models*** - Quote, Traveller, Age & Duration
- ***Services*** - PremiumCalculatorService & QuoteBuilderService
- ***Controllers*** - QuotesController
- ***Test Fixtures*** - Copied from test/fixtures folder

```
bundle exec rspec
```


## Trade-offs

Because of time constraint,
- I don't implement `Docker` container
- User interface could be created with Hotwire & turbo frames instead of JavaScript


## Enhancements
- This is a simple quote generation application. This can be expanded as full fledge system by adding following components:
  - ***Admin Dashboard*** - Add Admin dashboard to handle administrative tasks
  - ***Email Services*** - Send generated quotes via email to customers
  - ***Payment Gateway*** -Add payment gateway to allow customers to make the payment
  - ***Quote Validity Period*** - Add quote valid period
  - ***User Accounts*** - Alow users to create their account and generate quotes instead of guest users