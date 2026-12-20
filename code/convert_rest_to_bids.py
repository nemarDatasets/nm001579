#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Convert the pre-task (rest1) and post-task (rest2) resting-state recordings
to BIDS. Follows the conversion of the main task in convert_to_bids.py,
including resampling to 250 Hz.

usage: python convert_rest_to_bids.py [subject ids, e.g. 01 02]

the BIDS root can be overwritten with the environment variable BIDS_ROOT

@author: <PATH_TO_DATA>
"""
import os
import sys
import mne
from dotenv import dotenv_values
from tqdm import tqdm
from mne_bids import BIDSPath, write_raw_bids
import misc

cfg = dotenv_values(f'{os.path.dirname(__file__)}/config.env')
raw_files_folder = cfg['RAW_DIR']

bids_root_path = os.path.abspath(os.path.dirname(globals().get('__file__', '.')) + '/../')
bids_root_path = os.environ.get('BIDS_ROOT', bids_root_path)

subjects = sorted([x for x in os.listdir(f'{raw_files_folder}/data-MEG/') if x.startswith('mfr')])
if len(sys.argv) > 1:
    subjects = [x for x in subjects if x.split('_', 1)[-1] in sys.argv[1:]]

print(f'{len(subjects)=} subjects found')

#%% convert to BIDS
reports = []
for subj in tqdm(subjects, desc='processing subjects'):
    subj_id = subj.split('_', 1)[-1]
    assert len(subj_id)==2

    etsss_folder = f'{raw_files_folder}/data-MEG/{subj}/etsss/'

    files_subj = misc.list_files(etsss_folder, patterns='*etsss_mc.fif')

    for rs in [1, 2]:
        fif_file = [x for x in files_subj if f'_rs{rs}_' in x]
        assert len(fif_file)==1, f'{fif_file=} for {subj=}'
        raw = mne.io.read_raw_fif(fif_file[0])
        assert misc.check_maxfilter(raw)=='mne-tsss', f'not mne maxfiltered {subj=}'

        raw, report = misc.check_and_fix_channels(raw)
        reports += [report]

        events = mne.find_events(raw, min_duration=3/raw.info['sfreq'])
        event_id = {'resting state start': 1, 'resting state stop': 2}
        bids_task = BIDSPath(subject=subj_id,
                             datatype='meg',
                             task=f'rest{rs}',
                             root=bids_root_path)

        # resample, because otherwise it's too large for sharing
        raw, events = raw.resample(250, n_jobs=-1, events=events, verbose='WARNING')
        write_raw_bids(raw=raw,
                       bids_path=bids_task,
                       allow_preload = True,
                       events=events,
                       event_id=event_id,
                       format='FIF',
                       overwrite=True,
                       verbose=True
                       )
