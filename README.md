# GPXConv

GPX track converter: post-process routes and tracks produced by GPS loggers etc.

* Reads from file(s) given as argument or STDIN and writes to STDOUT or a file.
* Concatenates segments of multiple given tracks or routes (sequential composition),
  using (header) metadata of the first track, preserving segments, and collecting waypoints.
* Takes routes as tracks if the input file does not contain any trackpoint;
  names etc. of route points are not kept.
* Optionally augments main input by merging data from alternative input (from parallel tracks),
  ignoring metadata and segment information of the alternative input.

* Reports statistics including total length and time, moving time, average moving speed and max speed,
  min and max altitude, total ascent and descent, as well as max ascent and descent rate and slope.
* Reports missing data and by default ignores points containing implausible data w.r.t.
  altitude, ascent/descent rate, speed, acceleration/deceleration, and direction change.
* Between segments and on start/end of merged sections, speed and ascent/descent rate and slope are ignored.
* Corrects implausible elevation gain/loss after gaps, typically on exit of tunnel or building
* Optionally filters out points before or after given time limits.
* Optionally filters out points with an element value below or above given limits.
* Optionally reduces output size by removing points that are rather close-by or on rather straight line.
* Optionally prunes comments, extensions, or extension elements with value below or above given limits.
* By default carries over missing altitude and time data between segments.
* By default fills in missing altitude and time data by interpolation within segments.
* By default inserts interpolated points in long time gaps (default 1800 seconds sufficient for exiftool),
  but not in gaps of more than one day.
* Provides the speed in km/h, as far as recorded or computed, in trackpoint extension elements of the form `<x:kmh>`,
  using a namespace of its own for conformance with GPX 1.1. Other tools may ignore them.
* Optionally smoothens tracks.
* Optionally (via configuration variable) corrects elevation w.r.t. geoid height (= ellipsoidal - orthometric height).
  <!-- see http://www.unavco.org/edu_outreach/tutorial/geoidcorr.html-->
* Optionally produces additional statistics on a per-segment or per-day basis.
* Optionally analyzes climbing phases with extra ascent/descent and speed statistics.
* Optionally calculates approximate total energy spent by biking along the resulting track.
* Prints information and warnings (unless disabled), as well as any errors, to STDERR.

Usage:

```text
  gpxconv <option(s) and infile(s)> [> <outfile>] [2> <logfile>]
```

Command-line options:

```text
  -h | -help | --help          - print these hints and exit
  -version                     - print tool name and version and exit
  -swim, -walk, -cycle, -drive, -fly - type of recorded activity, default: drive
  -no_sanitize                 - do not sanitize trackpoints with implausible data
  -no_insert                   - do not insert trackpoints on long time gaps
  -smooth                      - smoothen tracks
  -phases                      - analyze and provide statistics for ascent/descent phases
  -segs [<n>..[<m>][(+|-)<d>]] - add statistics per segment n..m, may adapt indexes +/-d
  -days [<n>..[<m>][(+|-)<d>]] - add statistics per day n..m, may adapt indexes +/-d
  -tz <hours>                  - offset from UTC (timezone+DST) for -days, default taken from system
  -split <basename>            - produce GPX files per day or segment, with name <basename>_<i>.gpx
  -lean_stat_wpts              - only one stat. wpt per segment/day with data except ascent/descent
  -info_wpts                   - provide info points also in the form of waypoints
  -warn_wpts                   - provide warning points also in the form of waypoints
  -cmt_wpts <pattern>          - add info waypoints for trackpoints with matching 'cmt' element
  -src_wpts <pattern>          - add warning waypoints for trackpoints with matching 'src' element
  -merge <file>                - augment tracks in infile(s) with data from given alternative GPX file
  -weight <value>              - calculate biking energy for given total weight of rider and bike in kg
  -begin <time>                - ignore points before given time
  -end <time>                  - ignore points after given time
                               - times are given like 2024-08-21T18:00:00+02:00, by default in UTC
  -resolution <seconds>        - minimum time difference between trackpoints on input, default: 2
  -min_dist <meters>           - output only points that have at least the given distance
  -min_angle <degree>          - output only points after at least the given deviation angle
                               - a value around 15 is good for optimizing size vs. accuracy
  -min <name> <limit>          - filter out points with element value below limit
  -max <name> <limit>          - filter out points with element value above limit
                               - use name x:kmh for the speed in km/h in files produced by this tool
  -min_ext <name> <limit>      - prune extension elements with value below limit
  -max_ext <name> <limit>      - prune extension elements with value above limit
  -prune_wpts                  - remove waypoints
  -prune_cmts                  - remove comments
  -prune_exts                  - remove extensions
  -ni                          - do not output information
  -nw                          - do not output warnings
  -o <outfile>                 - output the resulting track to <outfile>
                               - it is used without extension as name of the track and in metadata
  -debug                       - enable internal consistency checks and debug output
```

Other options can be set by changing values of the configuration variables.

Here is an example for using GPXConv with its `-merge` option
to combine two incomplete partially overlapping track recordings:

```sh
gpxconv 2024-08-21_Kopenhagen1.gpx  -merge  2024-08-21_Kopenhagen2.gpx -lean_stat_wpts \
      > 2024-08-21_Kopenhagen_merged.gpx 2> 2024-08-21_Kopenhagen_merged.log
```

It is instructive to compare the output of [GPSVisualizer](https://www.gpsvisualizer.com/map_input?form=leaflet)
for the two inputs (in red and green) and the merged result (in blue).

<!-- markdownlint-disable MD033 - HTML is needed for limiting the image width -->
<img src="2024-08-21_Kopenhagen_1_and_2.png" width="800" alt="the two input tracks, in red and green">\
<img src="2024-08-21_Kopenhagen_merged.png"  width="800" alt="the merged track, in blue">

<!--
Local IspellDict: american
LocalWords: GPXConv STDOUT STDERR exiftool gpxconv trackpoint trackpoints waypoint
LocalWords: infile outfile logfile nw ni segs ext wpts cmts exts stat wpt cmt src gpx img png
LocalWords: GPSVisualizer Kopenhagen namespace kmh
-->
