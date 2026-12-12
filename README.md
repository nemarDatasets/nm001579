
# FASTIMAGES-MEG-bids

BIDS dataset for the MEG replication of Wittkuhn et al. 2021. The dataset is ~39 GB large.

The data is hosted on [GIN (G-Node Infrastructure)](https://gin.g-node.org/skjerns/FASTIMAGES-MEG-bids). It includes raw data as well as preprocessed data at `/derivatives`.

### Using GIN (recommended)

Install the GIN client from https://gin.g-node.org/G-Node/gin-cli-releases, then:

```bash
gin get skjerns/FASTIMAGES-MEG-bids
cd FASTIMAGES-MEG-bids
gin get-content
```

`gin get-content` downloads all file content (the clone alone only fetches metadata), which are stored in the background via `git annex`. You can also selectively download specific files or folders by passing paths to `gin get-content`.


### Using DataLad

DataLad download is theoretically possible since GIN uses git-annex under the hood. Use at your own caution.

```bash
datalad install https://gin.g-node.org/skjerns/FASTIMAGES-MEG-bids
cd FASTIMAGES-MEG-bids
datalad get .
```

## Usage

To use the data, please refer to the [FASTIMAGES-benchmark](https://github.com/CIMH-Clinical-Psychology/FASTIMAGES-benchmark) repository.

Preprocessed data is present under `/derivatives`.

In addition to the main task, the dataset contains a pre-task (`task-rest1`, 5-7 min) and a post-task (`task-rest2`, 5-6.5 min) resting-state recording of each participant, both as raw data (250 Hz, like the main task) and preprocessed under `/derivatives` (100 Hz). For sub-03, sub-09 and sub-13, the post-task recording was started after the resting-state start trigger, so only the stop trigger is present.

## Preprocessing

The preprocessed `.fif` files in `/derivatives` were produced with [`mne-bids-pipeline`](https://mne.tools/mne-bids-pipeline/) using the config in `code/preprocessing_pipeline_conf.py`. You only need to run this yourself if you want to regenerate the derivatives and the steps in between or want to change parameters — the published dataset already contains them. The resting-state derivatives (`task-rest1`, `task-rest2`) were produced in the same pipeline run as the main task (shared ICA, common head position).

```bash
make install-preprocessing   # creates .venv and installs mne_bids_pipeline==1.10.0
make init                    # initialise the /derivatives tree for all three tasks
make preprocessing           # run the full pipeline (main task) — several hours
```

On a SLURM cluster you can parallelise across subjects + tasks instead:

```bash
# adapt .sbatch script before to your setup
make preprocessing_slurm     # submits code/run_preprocessing.sbatch (array job),
```

After analysis you can free disk space by removing intermediate files:

```bash
make preprocessing-cleanup   # confirms before deleting non-clean .fif, .venv, cache
```

The preprocessing venv (`.venv`) is intentionally separate from the BIDS-creation venv (`venv`) so the heavy `mne-bids-pipeline` install does not interfere with the conversion environment.

## Appendix: Recreating the BIDS-dataset

This repository already contains the final BIDS dataset. For most purposes you can stop reading here. If you have the raw data, you can replicate the process by the following commands to convert the raw data to BIDS. The raw data have not been uploaded, so this is more for transparency and as a reminder for myself. Beforehand you might need to edit the path to the raw data in your `code/config.env`

#### 1. run mne-maxfilter on the raw data

first we need to run maxfilter on the raw data. Some records had missing cHPI segments, but `mne` handles that by interpolating the segment's cHPI positions.

run it either by `python code/run_maxfilter.py` or if you have SLURM, use the `run_maxfilter.sbatch` script. This will add the `*_etsss.fif` files to your raw files directory.

#### 2. run anatomical preprocessing and defacing

next run the following in that order to create the venv, run anatomical preprocessing and defacing and then finally copy the MEG data to the BIDS dir. Note that MRI images are not uploaded publicly due to data protection laws.

```bash
make venv
make install
make anat
make defacing
make meg
```

## References

Appelhoff, S., Sanderson, M., Brooks, T., Vliet, M., Quentin, R., Holdgraf, C., Chaumon, M., Mikulan, E., Tavabi, K., Höchenberger, R., Welke, D., Brunner, C., Rockhill, A., Larson, E., Gramfort, A. and Jas, M. (2019). MNE-BIDS: Organizing electrophysiological data into the BIDS format and facilitating their analysis. Journal of Open Source Software 4: (1896). https://doi.org/10.21105/joss.01896

Niso, G., Gorgolewski, K. J., Bock, E., Brooks, T. L., Flandin, G., Gramfort, A., Henson, R. N., Jas, M., Litvak, V., Moreau, J., Oostenveld, R., Schoffelen, J., Tadel, F., Wexler, J., Baillet, S. (2018). MEG-BIDS, the brain imaging data structure extended to magnetoencephalography. Scientific Data, 5, 180110. https://doi.org/10.1038/sdata.2018.110
