# Weathers96 README
This application accepts a US zip code as input and displays the weather for that zip code in a retro Windows UI.

![See it in action](docs/recording.gif)

## Technologies
- Ruby 4.0.4
- Rails 8.1.3
- SQLite3
- Solid Cache, Cable, and Queue (using SQLite3)
- [Win95.CSS](https://alexbsoft.github.io/win95.css/) and [Bootstrap](https://getbootstrap.com/)

## Set Up
Before you begin, ensure that SQLite3 is installed: https://sqlite.org

Directions for setting things up using asdf:

```shell
cd weathers96
asdf install # or use the version manager of your choice
             # will install Ruby 4.0.4
asdf reshim
gem install bundler
bundle install
bin/rails db:prepare
```


## Running the App
```shell
bin/rails server
# the app will be live at http://localhost:3000
```

## Running Tests
```shell
bin/rspec
```
NOTE: The system specs use Firefox per the config in `spec/support/capybara.rb`. In order for system specs to run, you may need to follow the directions below for downloading Geckodriver or comment out the Firefox config lines in the file above in order to use Chrome:

> #### Troubleshooting geckodriver
> - Download from: https://github.com/mozilla/geckodriver/releases
> - Download geckodriver to:
>     - Linux: `/home/$USER/.local/bin/geckodriver`

## Next Steps
- Read about the architecture of this app in [`docs/architecture_overview.md`](docs/architecture_overview.md).
