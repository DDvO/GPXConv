#!/bin/bash

[[ $PWD != */test ]] && cd test

mv test_minimal{,_reference}.log
mv test_minimal{,_reference}.out

mv test_minimal_merge{,_reference}.log
mv test_minimal_merge{,_reference}.out

mv test{,_reference}.log
mv test{,_reference}.out

mv test_sanitization{,_reference}.log
mv test_sanitization{,_reference}.out

mv test_minimization{,_reference}.log
mv test_minimization{,_reference}.out

mv test_merge{,_reference}.log
mv test_merge{,_reference}.out
mv test_merge{,_reference}_out_1.gpx
mv test_merge{,_reference}_out_2.gpx

cp test_merge_with_gaps{,_reference}.log
cp test_merge_with_gaps{,_reference}.out

mv test_merge_phases{,_reference}.log
mv test_merge_phases{,_reference}.out

mv test_distance{,_reference}.log
mv test_distance{,_reference}.out

mv test_merge_distance{,_reference}.log
mv test_merge_distance{,_reference}.out

mv test_missing_time{,_reference}.log
mv test_missing_time{,_reference}.out

mv test_merge_phase_end{,_reference}.log
mv test_merge_phase_end{,_reference}.out

mv test_interpolated_time{,_reference}.log
mv test_interpolated_time{,_reference}.out

mv test_missing_altitude{,_reference}.log
mv test_missing_altitude{,_reference}.out

mv test_no_sanitize{,_reference}.log
mv test_no_sanitize{,_reference}.out

mv test_merge_speed_no_sanitize{,_reference}.log
mv test_merge_speed_no_sanitize{,_reference}.out

mv test_merge_speed{,_reference}.log
mv test_merge_speed{,_reference}.out

mv test_smooth_speed{,_reference}.log
mv test_smooth_speed{,_reference}.out

mv test_smooth_no_movement{,_reference}.log
mv test_smooth_no_movement{,_reference}.out

mv test_merge_missing_time{,_reference}.log
mv test_merge_missing_time{,_reference}.out

mv test_merge_same_position{,_reference}.log
mv test_merge_same_position{,_reference}.out

mv test_split{,_reference}.log
mv test_split{,_reference}.out
mv test_split{,_reference}_out_1.gpx
mv test_split{,_reference}_out_2.gpx

mv test_angles{,_reference}.log
mv test_angles{,_reference}.out

mv test_meridian{,_reference}.log
mv test_meridian{,_reference}.out
