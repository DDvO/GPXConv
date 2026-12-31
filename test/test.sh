#!/bin/bash

echo "### test_minimal ###################################################"
../gpxconv -info_wpts -warn_wpts test_minimal.gpx  >test_minimal.out  2>test_minimal.log || (cat test_minimal.log && kill $$);
    diff test_minimal{_reference,}.out;
    diff test_minimal{_reference,}.log
../gpxconv test_minimal.out  >test_minimal.out2 2>test_minimal.log2
# 3rd iteration should not lead to changes compared to 2nd one:
../gpxconv test_minimal.out2 >test_minimal.out3 2>test_minimal.log3;
    diff test_minimal.out{2,3};
    diff test_minimal.log{2,3}

        ../gpxconv -info_wpts -warn_wpts -lean_stat_wpts test_minimal.gpx -merge test_minimal.gpx >test_minimal_merge.out 2>test_minimal_merge.log;
    diff test_minimal_merge{_reference,}.out;
    diff test_minimal_merge{_reference,}.log
#   diff test_minimal{,_merge}_reference.out
#   diff test_minimal{,_merge}_reference.log
# with -info_wpts, there must be no Perl warning on waypoints not being in time order:
echo '<wpt lat="0" lon="0"><time>1970-01-01T00:00:10Z</time></wpt>
<wpt lat="0" lon="0"><time>1970-01-01T00:00:05Z</time></wpt>
<trkpt lat="0" lon="0"><time>1970-01-01T00:00:10Z</time></trkpt>' |
    ../gpxconv -info_wpts 2>&1 >/dev/null | grep "^Use of uninit" | sed "s/^/> /"

echo
echo "### test_route #####################################################"
# as the first file has no trackpoint, its two routes should be taken as tracks, resulting in two segments,
# while the route in the second file should be ignored because there is also a track;
# the first file has no line break before the first route, which should not lead to a Perl warning,
# and self-closing metadata, which should be filled rather than adding further metadata;
# both files have a line break directly after '<gpx', which must not hinder recognizing this element,
# and the first one has a '>' within an attribute value of <gpx>, which must not be taken as the end of the tag
../gpxconv -lean_stat_wpts test_route.gpx test_route2.gpx >test_route.out 2>test_route.log;
    diff test_route{_reference,}.out;
    diff test_route{_reference,}.log
# if the first file has just waypoints, its end must not be included in the output:
echo '<gpx><wpt lat="0" lon="0"/></gpx>' >test_no_track.gpx
[ "$(../gpxconv test_no_track.gpx test_route2.gpx 2>/dev/null | grep -c "</gpx>")" = 1 ] || echo "> wrong number of </gpx>"
rm -f test_no_track.gpx
# any route kept because there is also a track must be placed after the waypoints, and the times of its points must be kept:
../gpxconv test_route2.gpx 2>/dev/null | grep -E "^<(wpt|rtept) " | tail -1 | grep -q "<rtept.*<time>" || echo "> wrong route"

echo
echo "### test, initial pass#############################################"
export GPXCONV_TEST_ARGS="-walk -min_ext value 101 -max_ext value 101 -smooth -weight 50 -phases -segs 2..4+100 -cmt_wpts elevation -src_wpts substituted|inserted"
../gpxconv $GPXCONV_TEST_ARGS test.gpx  >test.out  2>test.log;
    diff test{_reference,}.out;
    diff test{_reference,}.log
../gpxconv $GPXCONV_TEST_ARGS test.out  >test.out2 2>test.log2
../gpxconv $GPXCONV_TEST_ARGS test.out2 >test.out3 2>test.log3;
# 3rd iteration should not lead to changes compared to 2nd one:
echo
echo "### test, after three iterations ###################################"
    diff -w test.out{2,3};
    diff -w test.log{2,3}

echo
echo "### test_minimization ##############################################"
# the input includes a name in the metadata containing '&amp;', which should be decoded because CDATA is used on output,
# attributes of <trk> and <trkseg>, which GPX does not allow and must be ignored,
# and extensions of the track but not of the metadata, before which <bounds> and <time> must not be inserted;
# the second segment starts 1 second before the end of the first one, which should be given as a negative time gap
# and should not reduce the gross duration, which thus is the same as the total duration and should not be given
../gpxconv -fly -resolution 1 -min_dist 10 -min_angle 10 test_minimization.gpx >test_minimization.out 2>test_minimization.log;
# invalid values must be rejected:
../gpxconv -min_dist 10m  test_minimization.gpx >/dev/null 2>>test_minimization.log;
../gpxconv -min_angle -10 test_minimization.gpx >/dev/null 2>>test_minimization.log;
    diff test_minimization{_reference,}.out;
    diff test_minimization{_reference,}.log

echo
echo "### test_sanitization ##############################################"
../gpxconv -src_wpts corrected test_sanitization.gpx >test_sanitization.out 2>test_sanitization.log;
    diff test_sanitization{_reference,}.out;
    diff test_sanitization{_reference,}.log

echo
echo "### test_merge #####################################################"
../gpxconv -cmt_wpts alternative test_merge1.gpx -merge test_merge2.gpx -days -tz 0 -split test_merge_out -lean_stat_wpts >test_merge.out 2>test_merge.log;
    diff test_merge{_reference,}.out;
    diff test_merge{_reference,}.log;
    diff test_merge{_reference,}_out_1.gpx;
    diff test_merge{_reference,}_out_2.gpx
# merging that starts before the last regular point, which gets skipped, and continues after it must be counted as just one section:
echo '<trkpt lat="0" lon="1"><ele>1</ele><time>2000-01-01T23:02:00Z</time></trkpt>
<trkpt lat="0" lon="1"><ele>3</ele><time>2000-01-01T23:11:00Z</time></trkpt>' |
    ../gpxconv -begin 2000-01-01T23:02:00Z -merge test_merge2.gpx 2>&1 >/dev/null | grep -q "^1 section merged" || echo "> wrong number of sections"
# the 2nd day must be recognized also if the points just before it have no time:
../gpxconv -days -tz 0 -split test_days test.gpx 2>&1 >/dev/null | grep -q "^number of days  *= 2$" || echo "> wrong number of days"
# the file for the 1st day must contain all of its segments:
[ "$(grep -c "^<trkseg>" test_days_1.gpx)" = 5 ] || echo "> wrong number of segments in 1st day"
rm -f test_days_[12].gpx

echo
echo "### test_merge_with_gaps ###########################################"
# no points should be inserted before the last point because the gap there is longer than one day;
# the prefix gpxtpx, which is declared only in the header of the second file, should be declared also in the output;
# the empty name in the metadata of the first file should be replaced;
# using the same file for input and output:
cp test_merge_with_gaps1.gpx test_merge_with_gaps.out
../gpxconv -smooth test_merge_with_gaps.out -merge test_merge_with_gaps2.gpx -o test_merge_with_gaps.out -lean_stat_wpts 2>test_merge_with_gaps.log;
# on write error, here due to a file size limit, the existing file must be kept:
(trap '' XFSZ; ulimit -f 1; ../gpxconv test_merge_with_gaps.out -o test_merge_with_gaps.out 2>/dev/null);
# also a write-protected file must be kept:
chmod u-w test_merge_with_gaps.out; ../gpxconv test_merge_with_gaps1.gpx -o test_merge_with_gaps.out 2>/dev/null
chmod u+w test_merge_with_gaps.out
    diff test_merge_with_gaps{_reference,}.out;
    diff test_merge_with_gaps{_reference,}.log
# the time of the point in the middle, calculated as slightly less due to floating-point error, must not be 1 second too early:
echo '<trkpt lat="0" lon="0"><ele>0</ele><time>2000-01-01T11:00:00Z</time></trkpt>
<trkpt lat="0" lon="0"><ele>0</ele><time>2000-01-01T13:30:04Z</time></trkpt>' |
    ../gpxconv 2>/dev/null | grep -q "^<trkpt.*T12:15:02Z" || echo "> wrong time of inserted point"

echo
echo "### test_merge_phases ##############################################"
../gpxconv -cycle -phases test_merge_phases1.gpx -merge test_merge_phases2.gpx >test_merge_phases.out 2>test_merge_phases.log;
    diff test_merge_phases{_reference,}.out;
    diff test_merge_phases{_reference,}.log
# for a phase starting without a time, no average speed and rate should be given because they are unknown:
echo '<trkpt lat="0.000" lon="0"><ele>0</ele></trkpt>
<trkpt lat="0.001" lon="0"><ele>20</ele><time>1970-01-01T00:00:00Z</time></trkpt>
<trkpt lat="0.002" lon="0"><ele>40</ele><time>1970-01-01T00:00:30Z</time></trkpt>' |
    ../gpxconv -cycle -phases 2>&1 >/dev/null | grep "1st max.*avg" | sed "s/^/> /"

echo
echo "### test_distance ##################################################"
../gpxconv -smooth test_distance.gpx >test_distance.out 2>test_distance.log;
    diff test_distance{_reference,}.out;
    diff test_distance{_reference,}.log

echo
echo "### test_merge_distance ############################################"
../gpxconv test_merge_distance1.gpx -merge test_merge_distance2.gpx >test_merge_distance.out 2>test_merge_distance.log;
    diff test_merge_distance{_reference,}.out;
    diff test_merge_distance{_reference,}.log

echo
echo "### test_missing_time ##############################################"
../gpxconv -begin 1970-01-01T02:00:00+02:00 -end 1970-01-01T00:00:05 test_missing_time.gpx >test_missing_time.out 2>test_missing_time.log;
    diff test_missing_time{_reference,}.out;
    diff test_missing_time{_reference,}.log

echo
echo "### test_merge_phase_end ###########################################"
../gpxconv -cycle -phases test_merge_phase_end1.gpx -merge test_merge_phase_end2.gpx >test_merge_phase_end.out 2>test_merge_phase_end.log;
    diff test_merge_phase_end{_reference,}.out;
    diff test_merge_phase_end{_reference,}.log

echo
echo "### test_interpolated_time #########################################"
# 3rd and 4th point should be ignored as their time is not past the one of the 1st point, while the 2nd one has no time
../gpxconv test_interpolated_time.gpx>test_interpolated_time.out 2>test_interpolated_time.log;
    diff test_interpolated_time{_reference,}.out;
    diff test_interpolated_time{_reference,}.log

echo
echo "### test_missing_altitude ##########################################"
# the input includes a self-closing point, single quotes, a line break after '<trkpt', and unusual forms of numbers
../gpxconv test_missing_altitude.gpx >test_missing_altitude.out 2>test_missing_altitude.log;
    diff test_missing_altitude{_reference,}.out;
    diff test_missing_altitude{_reference,}.log

echo
echo "### test_no_sanitize ###############################################"
../gpxconv -no_sanitize test_no_sanitize.gpx >test_no_sanitize.out 2>test_no_sanitize.log;
    diff test_no_sanitize{_reference,}.out;
    diff test_no_sanitize{_reference,}.log

echo
echo "### test_merge_speed_no_sanitize ###################################"
../gpxconv -no_sanitize test_merge_speed1.gpx -merge test_merge_speed2.gpx >test_merge_speed_no_sanitize.out 2>test_merge_speed_no_sanitize.log;
    diff test_merge_speed_no_sanitize{_reference,}.out;
    diff test_merge_speed_no_sanitize{_reference,}.log

echo
echo "### test_merge_speed ###############################################"
../gpxconv test_merge_speed1.gpx -merge test_merge_speed2.gpx >test_merge_speed.out 2>test_merge_speed.log;
    diff test_merge_speed{_reference,}.out;
    diff test_merge_speed{_reference,}.log

echo
echo "### test_smooth_speed ##############################################"
../gpxconv -smooth test_smooth_speed.gpx >test_smooth_speed.out 2>test_smooth_speed.log;
    diff test_smooth_speed{_reference,}.out;
    diff test_smooth_speed{_reference,}.log

echo
echo "### test_smooth_no_movement ########################################"
../gpxconv -smooth test_smooth_no_movement.gpx >test_smooth_no_movement.out 2>test_smooth_no_movement.log;
    diff test_smooth_no_movement{_reference,}.out;
    diff test_smooth_no_movement{_reference,}.log

echo
echo "### test_merge_missing_time ########################################"
# the 2nd segment of the regular input gets the end time of the 1st one, which must not lead to an abort due to the different position
../gpxconv test_merge_missing_time1.gpx -merge test_merge_missing_time2.gpx >test_merge_missing_time.out 2>test_merge_missing_time.log;
    diff test_merge_missing_time{_reference,}.out;
    diff test_merge_missing_time{_reference,}.log

echo
echo "### test_merge_same_position #######################################"
../gpxconv test_merge_same_position1.gpx -merge test_merge_same_position2.gpx >test_merge_same_position.out 2>test_merge_same_position.log;
    diff test_merge_same_position{_reference,}.out;
    diff test_merge_same_position{_reference,}.log

echo
echo "### test_split #####################################################"
# there is no 3rd segment, so this should give just two parts;
# the 1st waypoint is not close to the track, but there is a later trackpoint, so no warning should be given that there is none;
# the warning on its distance should be given also as a waypoint, which should mention just its name and not have a time:
../gpxconv -warn_wpts -segs 1..3 -split test_split_out test_split.gpx >test_split.out 2>test_split.log;
    diff test_split{_reference,}.out;
    diff test_split{_reference,}.log;
    diff test_split{_reference,}_out_1.gpx;
    diff test_split{_reference,}_out_2.gpx

echo
echo "### test_angles ####################################################"
../gpxconv -min_angle 1 test_angles.gpx >test_angles.out 2>test_angles.log;
    diff test_angles{_reference,}.out;
    diff test_angles{_reference,}.log

echo
echo "### test_meridian ##################################################"
../gpxconv -smooth test_meridian.gpx >test_meridian.out 2>test_meridian.log;
    diff test_meridian{_reference,}.out;
    diff test_meridian{_reference,}.log
