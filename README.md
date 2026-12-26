# FASTIMAGES - benchmark for human replay detection (MEG)

MEG recordings from 30 healthy participants viewing fast visual sequences, plus resting-state and empty-room recordings. The participant recordings were Maxwell-filtered and resampled before release, so this is a **derivative** dataset, not unprocessed acquisition data.

## Source

Kern, S., Wittkuhn, L., Buss, E., Schuck, N. W., & Feld, G. B. FASTIMAGES MEG BIDS repository, G-Node GIN, version 2.0. https://doi.org/10.12751/g-node.glw982, https://gin.g-node.org/skjerns/FASTIMAGES-MEG-bids (CC-BY-4.0).

Article: Kern et al. (2026), bioRxiv, https://doi.org/10.64898/2026.05.26.727586. Analysis code: https://github.com/CIMH-Clinical-Psychology/FASTIMAGES-benchmark

## Contents

- 31 `sub-*` directories: `sub-01` to `sub-30` and `sub-emptyroom`
- `sub-01` to `sub-30`: three recordings each (`task-main`, `task-rest1` before the task, `task-rest2` after it), with behavioural data for the main task
- `sub-emptyroom`: 11 empty-room `task-noise` sessions
- 161 files with the `meg` suffix: 101 recordings, 30 crosstalk calibration FIF files and 30 fine-calibration files (the last 60 are not recordings)
- `derivatives/sub-01` to `derivatives/sub-30`: outputs of mne-bids-pipeline (cleaned recordings at 100 Hz). The upstream processing log workbook (`task-main_log.xlsx`) is not included
- `code/`: the authors' conversion and preprocessing scripts. They expect the authors' unreleased source files and local settings

Anatomical MRI is not included.

## Recording and processing

- System: MEGIN (Elekta) TRIUX, 306 sensors; power line 50 Hz
- Participant recordings: temporal signal-space separation with movement compensation, then resampled to 250 Hz (channel tables list 331 channels, of which 307 are the MEG and trigger channels)
- Empty-room recordings: 1000 Hz, 319 channels
- `acq_time` is set to `n/a` for de-identification
- For sub-03, sub-09 and sub-13 the post-task rest recording started after the start trigger, so only the stop trigger is present

## Participants

All participants are healthy volunteers. The source `participants.tsv` gives a `sex` value that contradicts the article, so `sex` is set to `n/a` here. The article reports a mean age of 24.2 years (SD 2.9, range 20-35) for the MEG participants; the released `age` column does not reproduce that mean and should be used with caution. Body weight and height are not provided.

## De-identification

In every FIF file, the subject name, subject ID, subject comment and operator name are blanked, the birth date is replaced by a fixed placeholder, the subject sex field is set to unknown, and measurement dates are removed (files carrying annotations use a 1970-01-01 placeholder origin). Sample data are unchanged. The empty-room session labels (`ses-YYYYMMDD`, BIDS convention) still carry the date of each empty-room recording. `sub-emptyroom` is the BIDS name for noise recordings, not a participant.

## Ethics

Quoted verbatim from the article:

> All participants provided written informed consent. The ethics commission of the German Psychological Society (DGPs) approved the fMRI study protocol (NS 012018) and the Ethics Committee II of the University of Heidelberg approved the MEG study protocol (2023-634).

## Licence

CC-BY-4.0; see `LICENSE`.

## License

Upstream GIN license file: https://gin.g-node.org/skjerns/FASTIMAGES-MEG-bids/raw/master/LICENSE
