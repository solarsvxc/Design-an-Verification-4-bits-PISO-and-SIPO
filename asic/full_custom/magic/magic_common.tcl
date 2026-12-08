# Shared SkyWater 130nm Full-Custom layout primitives (4.00 um standard rail pitch)
# Coordinates are specified in microns (um) for clarity and DRC determinism.

proc box_um {x1 y1 x2 y2} {
    box values ${x1}um ${y1}um ${x2}um ${y2}um
}

proc paint_rect {layer x1 y1 x2 y2} {
    set lx1 [expr {$x1 < $x2 ? $x1 : $x2}]
    set lx2 [expr {$x1 < $x2 ? $x2 : $x1}]
    set ly1 [expr {$y1 < $y2 ? $y1 : $y2}]
    set ly2 [expr {$y1 < $y2 ? $y2 : $y1}]
    box_um $lx1 $ly1 $lx2 $ly2
    paint $layer
}

# Paint standard 4.00 um tall power/ground met1 rails, continuous nwell, and left-edge taps
proc draw_cell_frame {w_um} {
    paint_rect nwell -0.20 1.90 [expr {$w_um + 0.20}] 4.44
    paint_rect met1   0.00 -0.24 $w_um 0.24
    paint_rect met1   0.00  3.76 $w_um 4.24

    paint_rect psubdiff 0.20 -0.22 0.56 0.22
    paint_rect psc      0.295 -0.085 0.465 0.085
    paint_rect li1      0.24  -0.18  0.52  0.18
    paint_rect viali    0.295 -0.085 0.465 0.085

    paint_rect nsubdiff 0.20 3.78 0.56 4.22
    paint_rect nsc      0.295 3.915 0.465 4.085
    paint_rect li1      0.24  3.82  0.52  4.18
    paint_rect viali    0.295 3.915 0.465 4.085
}

proc draw_cmos_chain {x0 n_fingers {draw_pmos 1} {draw_nmos 1}} {
    set pitch 0.56
    set x_first_sd [expr {$x0}]
    set x_last_sd  [expr {$x0 + $n_fingers * $pitch}]
    set diff_x1    [expr {$x_first_sd - 0.17}]
    set diff_x2    [expr {$x_last_sd  + 0.17}]

    if {$draw_pmos} {
        paint_rect pdiff $diff_x1 2.25 $diff_x2 3.25
    }
    if {$draw_nmos} {
        paint_rect ndiff $diff_x1 0.75 $diff_x2 1.25
    }

    for {set i 0} {$i < $n_fingers} {incr i} {
        set xg [expr {$x0 + ($i + 0.5) * $pitch}]
        set gx1 [expr {$xg - 0.075}]
        set gx2 [expr {$xg + 0.075}]
        if {$draw_pmos && $draw_nmos} {
            paint_rect poly $gx1 0.53 $gx2 3.47
        } elseif {$draw_pmos} {
            paint_rect poly $gx1 2.03 $gx2 3.47
        } elseif {$draw_nmos} {
            paint_rect poly $gx1 0.53 $gx2 1.47
        }
    }

    for {set k 0} {$k <= $n_fingers} {incr k} {
        set xsd [expr {$x0 + $k * $pitch}]
        set cx1 [expr {$xsd - 0.085}]
        set cx2 [expr {$xsd + 0.085}]
        if {$draw_pmos} {
            paint_rect pdc $cx1 2.665 $cx2 2.835
            paint_rect li1 [expr {$xsd - 0.115}] 2.40 [expr {$xsd + 0.115}] 3.10
        }
        if {$draw_nmos} {
            paint_rect ndc $cx1 0.915 $cx2 1.085
            paint_rect li1 [expr {$xsd - 0.115}] 0.81 [expr {$xsd + 0.115}] 1.19
        }
    }
}

proc draw_poly_contact_m1 {xc yc} {
    paint_rect poly  [expr {$xc - 0.165}] [expr {$yc - 0.175}] [expr {$xc + 0.165}] [expr {$yc + 0.175}]
    paint_rect pc    [expr {$xc - 0.085}] [expr {$yc - 0.085}] [expr {$xc + 0.085}] [expr {$yc + 0.085}]
    paint_rect li1   [expr {$xc - 0.135}] [expr {$yc - 0.175}] [expr {$xc + 0.135}] [expr {$yc + 0.175}]
    paint_rect viali [expr {$xc - 0.085}] [expr {$yc - 0.085}] [expr {$xc + 0.085}] [expr {$yc + 0.085}]
    paint_rect met1  [expr {$xc - 0.155}] [expr {$yc - 0.175}] [expr {$xc + 0.155}] [expr {$yc + 0.175}]
}

proc draw_viali_m1 {xc yc} {
    paint_rect li1   [expr {$xc - 0.125}] [expr {$yc - 0.175}] [expr {$xc + 0.125}] [expr {$yc + 0.175}]
    paint_rect viali [expr {$xc - 0.085}] [expr {$yc - 0.085}] [expr {$xc + 0.085}] [expr {$yc + 0.085}]
    paint_rect met1  [expr {$xc - 0.155}] [expr {$yc - 0.175}] [expr {$xc + 0.155}] [expr {$yc + 0.175}]
}

# Compact via1 (m2c): 0.09um X-end enclosure (>=0.085um via.5a), 0.06um Y-side enclosure (>=0.055um via.4a)
# Total height = 0.29um -> fits 7 horizontal met2 tracks at 0.45um pitch with 0.16um (>=0.14um) clearance!
proc draw_via1_m2 {xc yc} {
    paint_rect met1 [expr {$xc - 0.175}] [expr {$yc - 0.145}] [expr {$xc + 0.175}] [expr {$yc + 0.145}]
    paint_rect m2c  [expr {$xc - 0.13}]  [expr {$yc - 0.13}]  [expr {$xc + 0.13}]  [expr {$yc + 0.13}]
    paint_rect met2 [expr {$xc - 0.175}] [expr {$yc - 0.145}] [expr {$xc + 0.175}] [expr {$yc + 0.145}]
}

# Connect a met1 pin at (xc, y_pin) vertically on met1 to met2 track at y_track and drop via1
proc connect_m1_to_m2_track {xc y_pin y_track} {
    set y1 [expr {$y_pin < $y_track ? $y_pin - 0.09 : $y_track - 0.09}]
    set y2 [expr {$y_pin > $y_track ? $y_pin + 0.09 : $y_track + 0.09}]
    paint_rect met1 [expr {$xc - 0.08}] $y1 [expr {$xc + 0.08}] $y2
    draw_via1_m2 $xc $y_track
}

# Draw a horizontal met2 bus segment on y_track from x1 to x2 (width = 0.18 um)
proc draw_m2_bus {y_track x1 x2} {
    paint_rect met2 [expr {$x1 - 0.09}] [expr {$y_track - 0.09}] [expr {$x2 + 0.09}] [expr {$y_track + 0.09}]
}

# Place subcell instance with lower-left origin (0,0) at (x_off, y_off)
proc place_subcell {subcell inst_id x_off {y_off 0.00}} {
    box_um $x_off $y_off $x_off $y_off
    getcell $subcell child 0 0 parent ${x_off}um ${y_off}um
    identify $inst_id
}

proc add_port {name layer idx x1 y1 x2 y2} {
    box_um $x1 $y1 $x2 $y2
    label $name c $layer
    select area label
    port make $idx
}

# Standard DRC + GDS + LVS SPICE + Flattened RC PEX SPICE export for any leaf or hierarchical cell
proc verify_and_export_cell {cell_name mag_dir out_dir gen_spice_dir} {
    load $cell_name
    select top cell
    drc on
    drc check
    drc catchup
    set drc_cnt [drc list count total]

    set rpt_fp [open "$out_dir/${cell_name}_drc.rpt" w]
    puts $rpt_fp "CELL=$cell_name"
    puts $rpt_fp "DRC_ERRORS=$drc_cnt"
    if {$drc_cnt > 0} {
        box values -10um -10um 500um 500um
        set why_list [drc listall why]
        puts $rpt_fp "DRC_WHY=$why_list"
        puts stderr "DRC FAILED ($drc_cnt) on $cell_name: $why_list"
    }
    close $rpt_fp

    save ${cell_name}
    gds write "$out_dir/${cell_name}.gds"

    # 1) Hierarchical LVS netlist (preserves exact port order 1..N)
    extract do local
    extract all
    ext2spice lvs
    ext2spice subcircuit top on
    ext2spice -o "$gen_spice_dir/${cell_name}.lvs.spice"

    # Parse canonical port order from .lvs.spice top .subckt header
    set lfp [open "$gen_spice_dir/${cell_name}.lvs.spice" r]
    set ltxt [read $lfp]
    close $lfp
    set canon_ports {}
    set in_lhdr 0
    foreach ln [split $ltxt "\n"] {
        if {[regexp "^\\.subckt\\s+${cell_name}\\s+(.*)$" $ln -> rest]} {
            foreach t [split [string trim $rest]] {
                if {$t ne ""} { lappend canon_ports $t }
            }
            set in_lhdr 1
        } elseif {$in_lhdr && [regexp {^\+\s*(.*)$} $ln -> cont]} {
            foreach t [split [string trim $cont]] {
                if {$t ne ""} { lappend canon_ports $t }
            }
        } else {
            set in_lhdr 0
        }
    }

    # 2) Flatten into temporary cell for full transistor + parasitic R/C extraction
    load $cell_name
    select top cell
    set flat_name "${cell_name}_pex_flat"
    flatten $flat_name
    load $flat_name
    select top cell

    extract do local
    extract all
    ext2sim labels on
    ext2sim
    extresist tolerance 10
    extresist
    ext2spice lvs
    ext2spice cthresh 0
    ext2spice extresist on
    ext2spice subcircuit top on
    ext2spice -o "$gen_spice_dir/${cell_name}.raw_pex.spice"

    # Wrap/normalize .subckt header to match exact canonical LVS port order
    set rfp [open "$gen_spice_dir/${cell_name}.raw_pex.spice" r]
    set rtxt [read $rfp]
    close $rfp

    set raw_ports {}
    set body_lines {}
    set in_rhdr 0
    set found_rhdr 0
    foreach ln [split $rtxt "\n"] {
        if {!$found_rhdr && [regexp "^\\.subckt\\s+${flat_name}\\s+(.*)$" $ln -> rest]} {
            foreach t [split [string trim $rest]] {
                if {$t ne ""} { lappend raw_ports $t }
            }
            lappend body_lines "__PEX_HDR__"
            set in_rhdr 1
            set found_rhdr 1
        } elseif {$in_rhdr && [regexp {^\+\s*(.*)$} $ln -> cont]} {
            foreach t [split [string trim $cont]] {
                if {$t ne ""} { lappend raw_ports $t }
            }
        } else {
            set in_rhdr 0
            lappend body_lines $ln
        }
    }

    set dedup_ports {}
    set ties {}
    foreach rp $raw_ports {
        if {[lsearch -exact $canon_ports $rp] >= 0} {
            set cp $rp
        } else {
            set cp ""
            foreach cand $canon_ports {
                if {[string match "*.$cand" $rp] || [string match "*/$cand" $rp]} {
                    set cp $cand
                    break
                }
            }
            if {$cp eq ""} {
                puts stderr "ERROR: Unmapped PEX port '$rp' in $cell_name (expected one of: $canon_ports)"
                exit 1
            }
            lappend ties "R_pextie_[llength $ties] $cp $rp 1m"
        }
        if {[lsearch -exact $dedup_ports $cp] < 0} {
            lappend dedup_ports $cp
        }
    }

    set out_lines {}
    foreach ln $body_lines {
        if {$ln eq "__PEX_HDR__"} {
            lappend out_lines ".subckt ${cell_name}_extracted [join $dedup_ports { }]"
            foreach tie $ties { lappend out_lines $tie }
        } else {
            lappend out_lines $ln
        }
    }
    lappend out_lines ""
    lappend out_lines ".subckt ${cell_name} [join $canon_ports { }]"
    lappend out_lines "Xext [join $dedup_ports { }] ${cell_name}_extracted"
    lappend out_lines ".ends"
    lappend out_lines ""

    set pfp [open "$gen_spice_dir/${cell_name}.pex.spice" w]
    puts $pfp [join $out_lines "\n"]
    close $pfp

    file delete -force "$gen_spice_dir/${cell_name}.raw_pex.spice"
    foreach tmp [glob -nocomplain *.ext *.sim *.nodes ${flat_name}.mag] {
        file delete -force $tmp
    }
}
