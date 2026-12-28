# My Template for Zephyr projects

This repository contains the template that I am using for embedded firmware
projects using the [Zephyr RTOS](zephyrproject.org).

[copier](https://copier.readthedocs.io/en/stable/) is used to derive projects
from the template and to update projects after changes to this template.


## Usage
### Using copier directly
#### Dependencies

- [copier](https://copier.readthedocs.io/en/stable/), tested with ≥9.11.0
- [west](https://docs.zephyrproject.org/latest/develop/west/index.html#west)
- [Just](https://just.systems/)
- [direnv](https://direnv.net/)
- [Nix](https://nix.dev/) (optional)
- [pre-commit](https://pre-commit.com/) (optional, formats the generated files;
  `just setup` installs it into the project's environment)

If the project is generated with a Nix flake, only copier, Git and Nix are
required.  The flake provides the other tools.


#### Creating a New Project

```bash
# Generate the firmware repository.  It contains one or more applications and is
# also the West workspace.  It must not be inside of another West workspace.
FIRMWARE_PATH="/path/to/firmware"
copier copy --trust https://github.com/lrittel/template-zephyr.git "$FIRMWARE_PATH"
# Answer the questions and generate the project ..

cd "$FIRMWARE_PATH"

# Only if direnv and just are not installed: open the development shell of the
# generated flake, which provides them.
nix develop

# Allow direnv to load the development environment.
direnv allow

# Initialize the west workspace and install the dependencies and the SDK.
# Zephyr is checked out to deps/ and the SDK is installed to .zephyr-sdk/.  Both
# are ignored by Git.
just setup

# Create the first application in apps/.
just new-app my-app

# Create an initial commit.
git add .
git commit -m "chore: initial commit"

# Follow the instructions in the generated repository
# ($FIRMWARE_PATH/README.md) to set up the development environment.

# Start programming. :)
```


#### Updating an Existing Project

Update an existing project to the newest revision of this template:

1. `cd` into the firmware repository
2. Run copier `$ copier update --trust .`
3. Update the west workspace, the Python packages and the SDK: `$ just setup`


Updates never touch `apps/`.  Changes to the application skeleton only affect new
applications.


#### Migrating from a Workspace in the Parent Directory

Older versions of this template placed the West workspace in the parent directory
of the repository.  After updating, delete `.west/`, `zephyr/`, `modules/` and
`.zephyr-sdk/` from the **parent** directory, then run `just setup`.  West refuses
to create a workspace inside of another one.  Move your own changes to `west.yml`
to `manifest/west.yml`.


#### Migrating a Single-Application Project

Older versions of this template generated a repository with a single application
in its root directory.  Copy the application before updating:

```bash
APP="apps/my-app"
mkdir -p "$APP/boards"
cp -r CMakeLists.txt prj.conf src "$APP/"
cp boards/*.overlay "$APP/boards/"
git add apps
git commit -m "refactor: copy the application to $APP"
copier update --trust .
```

Do not use `git mv`: copier would treat `CMakeLists.txt` and `prj.conf` as deleted
and skip all new files with these names.  The update removes the original files
that came from the template.  Delete your own leftovers in `src/` afterwards.

Then adapt the application:

1. `CMakeLists.txt`: Remove the `CMAKE_MODULE_PATH` and `GenerateVersionFromGit`
   lines.
2. `src/`: Delete `version.h.in`, remove its `configure_file()` call and include
   `git_version.h` instead of `version.h`.
3. `prj.conf`: Add `CONFIG_GIT_VERSION=y`.
4. Copy `.app-skeleton/sample.yaml` and replace `@APP_NAME@`.
5. Remove the old `build` directory and run `just setup`.

The repository directory does not need to be renamed.


### Using Nix

This repository can be executed with `$ nix run`.


#### Dependencies

- [Nix](https://nix.dev/), tested with ≥2.28.3


#### Creating a New Project

Same as above, but replace the copier command with:
`$ nix run github:lrittel/template-zephyr copy --trust https://github.com/lrittel/template-zephyr.git "$FIRMWARE_PATH"`


#### Updating an Existing Project

Same as above, but replace the copier command with:
`$ nix run github:lrittel/template-zephyr update --trust .`
