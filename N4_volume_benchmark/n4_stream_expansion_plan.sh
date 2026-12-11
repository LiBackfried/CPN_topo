#!/bin/bash
# Shared immutable campaign settings; source from the submission/analysis helpers.
n4_expansion_plan() {
    L=$1
    case $L in
        66)
            proposals=26136 depth=110000 old_count=12 fresh_count=12 batches=3
            old_ids=(22587433 22587434 22587435)
            segments=(110000) simulation_time=04:00:00 analysis_time=08:00:00
            mc_id=22587511 mc_group=mcmc_66_N4_beta0p9_3x100k reference_beta=0.9
            targets=(0.7 0.75 0.8 0.85 0.9 0.95 1.0) depths=(80000 100000 110000)
            ;;
        90)
            proposals=48600 depth=210000 old_count=12 fresh_count=12 batches=3
            old_ids=(22810844 22810845 22810846)
            segments=(210000) simulation_time=12:00:00 analysis_time=08:00:00
            mc_id=22635137 mc_group=mcmc_90_N4_beta0p95_3x100k reference_beta=0.95
            targets=(0.9 0.95 1.0) depths=(150000 180000 210000)
            ;;
        120)
            proposals=172800 depth=300000 old_count=24 fresh_count=8 batches=2
            old_ids=(23502237 23502240 23615821 23615824 23615827 23615830)
            segments=(100000 100000 100000) simulation_time=12:00:00 analysis_time=12:00:00
            mc_id=22780263 mc_group=mcmc_120_N4_beta1p0_3x100k reference_beta=1.0
            targets=(0.9 0.95 1.0) depths=(240000 270000 300000)
            ;;
        *) echo 'Expected L=66,90,120' >&2; return 1 ;;
    esac
    total_count=$((old_count+fresh_count))
}

# Second expansion: preserve the historical plan above for existing campaigns.
n4_32_stream_plan() {
    n4_expansion_plan "$1" || return
    case $L in
        66) old_ids+=(24165967 24165969 24165970) ;;
        90) old_ids+=(24211897 24165975 24165976) ;;
        *) echo 'The 24-to32 expansion supports only L=66,90.' >&2; return 1 ;;
    esac
    old_count=24 fresh_count=8 batches=2 total_count=32
}

# Third expansion: 32 completed streams plus twelve fresh streams per volume.
n4_44_stream_plan() {
    case $1 in
        66) n4_32_stream_plan "$1" || return; old_ids+=(24393417 24393418) ;;
        90) n4_32_stream_plan "$1" || return; old_ids+=(24393420 24393421) ;;
        120) n4_expansion_plan "$1" || return; old_ids+=(24229114 24165984) ;;
        *) echo 'Expected L=66,90,120 for the 32-to44 expansion.' >&2; return 1 ;;
    esac
    old_count=32 fresh_count=12 batches=3 total_count=44 analysis_time=12:00:00
}

# Fourth expansion: retain all completed 44 streams and add twelve per volume.
n4_56_stream_plan() {
    n4_44_stream_plan "$1" || return
    case $L in
        66) old_ids+=(24595651 24595652 24595653) ;;
        90) old_ids+=(24595655 24595656 24595657) ;;
        120) old_ids+=(24595661 24595664 24595667) ;;
    esac
    old_count=44 fresh_count=12 batches=3 total_count=56 analysis_mem=8G
    if ((L==120)); then analysis_mem=12G; fi
}

# Retain all fourteen completed four-stream leaves per volume.
n4_72_stream_plan() {
    n4_56_stream_plan "$1" || return
    case $L in
        66) old_ids+=(24732552 24732553 24732554) ;;
        90) old_ids+=(24732556 24732557 24732558) ;;
        120) old_ids+=(24732562 24732565 24732568) ;;
    esac
    old_count=56 fresh_count=16 batches=4 total_count=72 analysis_mem=12G
    if ((L==120)); then analysis_mem=16G; fi
}
