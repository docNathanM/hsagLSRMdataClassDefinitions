[![Common Changelog](https://common-changelog.org/badge.svg)](https://common-changelog.org)

# Changelog

For `TASK16.2_SmokelessSiloDynEnv`.

- Level 2 headings should all be #.#.# - YYYY-MM-DD.
- Level 3 headings should be one of Changed, Fixed, Added, or Removed.
- Entries should be in a bullet enumerated list and each entry should be followed by the author's name.

## 2.0.2 - 2026-07-23

### Changed

- Changed the object names to `hsagLSRMdataPackageObject.m` and `hsagSignalsDataObject.m`. Resaved the files with the new names to ensure compatibility. These class files are now common between both Task 15 and Task 16 data sets. (Nathan Murray)

### Added

- Added plotting routines for to the `hsagLSRMdataPackageObject.m` class. (Nathan Murray)

## 2.0.1 - 2026-07-22

### Added

- Added a `TzeroIndex` property to `lsrmSignalsDataObject`. (Nathan Murray)
- Added `TzeroIndex` values and re-saved the files. (Nathan Murray)
- Added `demo_loadAndAccessDataSets.m` to illustrate loading data. (Nathan Murray)

### Removed

- Removed the `lsrmStaticDataObject.m` class from the data set because it wasn't used and had not be implemented. (Nathan Murray)

### Changed

- Changed the object names to `hsagLSRMdataPackageObject.m` and `hsagSignalsDataObject.m`. Resaved the files with the new names to ensure compatibility. (Nathan Murray)

## 2.0.0 - 2026-07-20

### Changed

- Changed `lsrmSignalDataObject` names in the data structure. (Nathan Murray)

### Fixed

- Fixed the inconsistency in units so that all are absolute in kPa. (Nathan Murray)
- Fixed the pre-run dip in dynamic signal caused by the filter applied to the PCB signals. (Nathan Murray)

## 1.0.2 - 2026-07-19

### Fixed

- Implemented a downsampling for the static wall pressure values and resaved the data files with the updated data.

### Changed

- Changed `binFileName` to `sourceFileName` in `lsrmSignalsDataObject`. (Nathan Murray)
- Updated/completed comments finalizing `nm_reduceSiloPressureData.m` as used for the Task16.2 data reduction. (Nathan Murray)

### Added

- Added a property for the `Tzero_sec` value in the `lsrmDataPackageObject` class. (Nathan Murray)

## 1.0.1 - 2026-07-18

### Added

- Added source control in Matlab in the `TASK-16.2_SmokelessSiloDynEnv` folder. (Nathan Murray)

### Changed

- Moved the class files and run summary information into the `TASK16.2_DataForDelivery` folder. (Nathan Murray)
  - NOTE: Currently `lsrmStaticDataObject.m` isn't being used in the TASK 16 data.

### Removed

- Removed the `Matlab_Murray_UtilitiesGeneral` folder from `TASK-16.2_SmokelessSiloDynEnv` because it is an independently tracked github repository. (Nathan Murray)

## 1.0.0 - 2026-07-16

:seedling: Initial release.

*Compiled the dynamic pressure and heat flux data for the smokeless silo dynamic environment test campaign.* (Nathan Murray)

### Added

- The file `nm_reduceSiloPressureData.m` completely includes *all* the information on sensors and test events for the Task 16.2 effort. The file reads the raw data and packages the data into the class file structure and saves the files as `*.mat` format. (Nathan Murray)
- Added all the original files that Praveen had created to read the data to the `paniprav_*` folder for archiving. (Nathan Murray)
