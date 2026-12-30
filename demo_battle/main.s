; ============================================================================
; AURA-3D AGA ENGINE v2.0.7 — DEMO 2: CINEMATIC BATTLE (640x480, 256 kol.)
; Prawdziwa filmowa scena 3D na rdzeniu Aura3D v2.0.7:
;   * 3 plynne ujecia rezyserskie kamery 3D (world - cam, po 6 s kazde):
;       0: najazd wzdluz burty niebieskiego krazownika (fs2_capital)
;       1: dynamiczne sledzenie zywego mysliwca AI (a3d_cam_follow_entity)
;       2: panorama znad linii ognia z prawej burty (fs2_deimos)
;   * Prawdziwe modele i tekstury z Astral Frontier (fs2_models.i + fs2_texbank)
;   * Prawdziwe AI (a3d_ai_step) + fizyka 3D z masa (a3d_phys_step)
;   * Lasery i salwy 3D (a3d_draw_beam_3d) + iskry (aura3d_particles.i)
;   * 128 gwiazd 3D wokol kamery (aura3d_draw_starfield) + ProTracker .MOD
;   * Sterowanie: auto co 6 s | SPACJA = nastepne ujecie kamery | ESC/LPM = wyjscie
; ============================================================================
        section code,code

DEMO_STAR_COUNT equ 128
BATTLE_CENTER_Z equ 4000

start:
        movem.l d0-a6,-(sp)
        tst.l   d0
        bne.s   .standalone
        move.l  a0,d1
        beq.s   .standalone
        bsr.w   vec_ipc_validate
        tst.l   d0
        bmi.w   exit_program
        bra.s   .init_hw
.standalone:
        clr.l   vec_ipc_active_ptr

.init_hw:
        bsr.w   sys_takeover
        tst.l   d0
        beq.w   exit_program

        lea     aga_pal256,a0
        bsr.w   load_aga_256_palette

        jsr     pt_init
        move.w  #$820f,$dff096

        jsr     aura3d_particles_init
        bsr.w   battle_reset_scene

        clr.w   demo_shot_override
        clr.b   demo_space_prev
        clr.w   demo_fps_val
        clr.w   demo_fps_frames
        clr.w   a3d_flash_boost
        clr.w   demo_timer
        clr.l   demo_shot_offset
        move.l  hw_vbl_cnt,demo_time_base

        bsr.w   clear_chunky
        bsr.w   clear_zbuffer_v2
        moveq   #A3D_VIEW_LETTERBOX,d0
        jsr     a3d_scene_set_viewport  ; wspolny viewport Y=44..395 dla wszystkich warstw!
        move.b  #2,demo_hud_dirty       ; pierwsze 2 klatki odswieza oba bufory letterboxa
        move.l  hw_vbl_cnt,demo_fps_timer

; ----------------------------------------------------------------------------
; Glowna petla
; ----------------------------------------------------------------------------
mainloop:
        jsr     a3d_dlss_update         ; Amiga FSR: adaptacyjne 2x2 + wektory ruchu + EVEN/ODD!
        ; Licznik FPS (co 50 VBL = 1 s)
        move.l  hw_vbl_cnt,d0
        sub.l   demo_fps_timer,d0
        cmp.l   #50,d0
        blo.s   .no_fps
        move.w  demo_fps_frames,demo_fps_val
        clr.w   demo_fps_frames
        move.l  hw_vbl_cnt,demo_fps_timer
        move.b  #2,demo_hud_dirty       ; odswiez oba bufory paska FPS
.no_fps:
        addq.w  #1,demo_fps_frames
        addq.w  #1,demo_frame_cnt

        move.l  hw_vbl_cnt,d0
        sub.l   demo_time_base,d0
        add.l   demo_shot_offset,d0
        move.w  d0,demo_timer
        tst.w   a3d_flash_boost
        beq.s   .no_fl
        subq.w  #1,a3d_flash_boost
.no_fl:

        ; Krok prawdziwego AI i fizyki 3D
        jsr     a3d_ai_step
        jsr     a3d_phys_step
        bsr.w   battle_clamp_arena

        ; Aktualizuj filmowa kamere 3D (3 plynne ujecia po 300 tickow)
        bsr.w   battle_update_camera

        ; Wyczysc tylko aktywne okno 3D letterbox (gdy a3d_win_scale > 0 -> jeszcze mniej linii = wyzszy FPS!)
        tst.b   demo_hud_dirty
        beq.s   .clr_win
        bsr.w   clear_chunky
        bsr.w   clear_zbuf_win
        bra.s   .clr_dn
.clr_win:
        tst.w   a3d_win_scale
        beq.s   .clr_full_win
        bsr.w   db_clear_chunky_range
        bsr.w   db_clear_zbuf_range
        bra.s   .clr_dn
.clr_full_win:
        bsr.w   clear_chunky_win
        bsr.w   clear_zbuf_win
.clr_dn:

        ; 1. 128 gwiazd 3D wokol kamery (tlo z prawdziwa paralaksa 6DoF!)
        lea     star_coords_3d,a0
        move.w  #DEMO_STAR_COUNT,d7
        jsr     aura3d_draw_starfield

        ; 2. Wszystkie zywe obiekty swiata a3d_ents (2 flagowce + 4 mysliwce)
        bsr.w   battle_draw_all_entities

        ; 3. Wymiana laserow 3D i salw miedzy flagowcami i mysliwcami
        bsr.w   battle_draw_fire

        ; 4. Czasteczki 3D (iskry/eksplozje)
        jsr     aura3d_update_draw_particles

        ; 4b. Auto-narrator bitwy (zmiana meldunku w dolnej belce co ~5 s, srodek 3D czysty!)
        move.w  demo_timer,d0
        lsr.w   #8,d0
        and.w   #7,d0
        cmp.w   demo_narr_idx,d0
        beq.s   .no_narr_chg
        move.w  d0,demo_narr_idx
        move.b  #2,demo_hud_dirty
.no_narr_chg:

        ; 4c. Pelna 2D ramka kadrujaca Doom/Wolfenstein gdy a3d_win_scale > 0 (X + Y!)
        tst.w   a3d_win_scale
        beq.w   .no_lb_bars
        movem.l d0-d4/a0-a1,-(sp)
        moveq   #0,d1
        move.w  a3d_clip_ymin,d0
        sub.w   #48,d0
        ble.s   .dl_bot
        lea     chunky_buf+48*640,a0
        mulu.w  #160,d0
        subq.l  #1,d0
.dl_t:  move.l  d1,(a0)+
        dbf     d0,.dl_t
.dl_bot:move.w  #431,d0
        sub.w   a3d_clip_ymax,d0
        ble.s   .dl_sides
        move.w  a3d_clip_ymax,d2
        addq.w  #1,d2
        mulu.w  #640,d2
        lea     chunky_buf,a0
        add.l   d2,a0
        mulu.w  #160,d0
        subq.l  #1,d0
.dl_b:  move.l  d1,(a0)+
        dbf     d0,.dl_b
.dl_sides:
        move.w  a3d_clip_xmin,d2
        lsr.w   #2,d2
        ble.w   .dl_dn
        subq.w  #1,d2
        move.w  a3d_clip_ymin,d3
        move.w  a3d_clip_ymax,d4
        sub.w   d3,d4
        mulu.w  #640,d3
        lea     chunky_buf,a0
        add.l   d3,a0
        move.w  a3d_clip_xmax,d3
        addq.w  #1,d3
.dl_sy: move.l  a0,a1
        move.w  d2,d0
.dl_sl: move.l  d1,(a1)+
        dbf     d0,.dl_sl
        move.b  #25,-1(a1)
        lea     (a0,d3.w),a1
        move.w  d2,d0
.dl_sr: move.l  d1,(a1)+
        dbf     d0,.dl_sr
        move.b  #25,(a0,d3.w)
        lea     640(a0),a0
        dbf     d4,.dl_sy
        move.w  a3d_clip_xmax,d2
        sub.w   a3d_clip_xmin,d2
        addq.w  #2,d2                   ; objęcie rogów 1 px z lewej i prawej!
        move.w  a3d_clip_ymin,d3
        subq.w  #2,d3                   ; 2 px górna belka ramki 3D (a3d_clip_ymin-2..-1)
        mulu.w  #640,d3
        moveq   #0,d0
        move.w  a3d_clip_xmin,d0
        subq.l  #1,d0
        add.l   d0,d3
        lea     chunky_buf,a0
        add.l   d3,a0
        move.w  d2,d0
.dl_ht: move.b  #25,(a0)+
        move.b  #25,639(a0)
        dbf     d0,.dl_ht
        move.w  a3d_clip_ymax,d3
        addq.w  #1,d3                   ; 2 px dolna belka ramki 3D (a3d_clip_ymax+1..+2)
        mulu.w  #640,d3
        moveq   #0,d0
        move.w  a3d_clip_xmin,d0
        subq.l  #1,d0
        add.l   d0,d3
        lea     chunky_buf,a0
        add.l   d3,a0
        move.w  d2,d0
.dl_hb: move.b  #25,(a0)+
        move.b  #25,639(a0)
        dbf     d0,.dl_hb
.dl_dn: movem.l (sp)+,d0-d4/a0-a1
.no_lb_bars:

        ; 5. HUD letterbox (rysuj i przerabiaj C2P na pelne 480 tylko gdy demo_hud_dirty > 0!)
        tst.b   demo_hud_dirty
        beq.s   .fast_c2p
        subq.b  #1,demo_hud_dirty
        bsr.w   demo_draw_hud_2x
        bsr.w   c2p_640x480_to_aga
        bra.s   .c2p_done
.fast_c2p:
        tst.w   a3d_win_scale
        beq.s   .fast_c2p_full
        bsr.w   db_c2p_win_range
        bra.s   .c2p_done
.fast_c2p_full:
        bsr.w   c2p_win_384_to_aga
.c2p_done:
        move.b  #1,swap_ready
        bsr.w   wait_vbl

        btst    #6,CIAAPRA
        beq.w   shutdown
        move.b  demo_last_key,d0
        beq.w   mainloop
        clr.b   demo_last_key
        cmp.b   #$45,d0                 ; ESC = wyjscie
        beq.w   shutdown
        cmp.b   #$0b,d0                 ; '-' zmniejsz okno 3D (Doom/Wolf)
        beq.s   .db_win_minus
        cmp.b   #$4a,d0                 ; '-' numpad
        beq.s   .db_win_minus
        cmp.b   #$0c,d0                 ; '+'/'=' powieksz okno 3D
        beq.s   .db_win_plus
        cmp.b   #$5e,d0                 ; '+' numpad
        beq.s   .db_win_plus
        cmp.b   #$40,d0                 ; SPACJA = nastepne ujecie kamery
        bne.w   mainloop
        add.l   #300,demo_shot_offset
        move.b  #2,demo_hud_dirty       ; odswiez nazwe kamery w obu buforach!
        bra.w   mainloop
.db_win_minus:
        cmp.w   #3,a3d_win_scale
        bge.w   mainloop
        addq.w  #1,a3d_win_scale
        moveq   #A3D_VIEW_LETTERBOX,d0
        jsr     a3d_scene_set_viewport
        move.b  #2,demo_hud_dirty
        bra.w   mainloop
.db_win_plus:
        tst.w   a3d_win_scale
        ble.w   mainloop
        subq.w  #1,a3d_win_scale
        moveq   #A3D_VIEW_LETTERBOX,d0
        jsr     a3d_scene_set_viewport
        move.b  #2,demo_hud_dirty
        bra.w   mainloop

shutdown:
        move.w  #$000f,$dff096
        moveq   #IPC_ST_OK,d0
        moveq   #0,d1
        move.w  hw_vbl_cnt+2,d2
        bsr.w   vec_ipc_commit_out
        bsr.w   sys_restore
exit_program:
        movem.l (sp)+,d0-a6
        moveq   #0,d0
        rts

; ----------------------------------------------------------------------------
; Filmowa kamera 3D (3 plynne ujecia po 6 s, plaski horyzont Ry=0)
; ----------------------------------------------------------------------------
battle_update_camera:
        movem.l d0-d6/a0,-(sp)
        moveq   #0,d4                   ; cel: centrum bitwy (0, 0, 4000)
        moveq   #0,d5
        move.w  #BATTLE_CENTER_Z,d6

        move.w  demo_timer,d0
.tm_lp: cmp.w   #1200,d0
        blt.s   .tm_ok
        sub.w   #1200,d0
        bra.s   .tm_lp
.tm_ok:
        cmp.w   #300,d0
        blt.s   .shot0_capital
        cmp.w   #600,d0
        blt.s   .shot1_follow_viper
        cmp.w   #900,d0
        blt.s   .shot2_follow_enemy
        bra.s   .shot3_panorama

.shot0_capital:
        move.w  #0,demo_shot_idx
        move.w  d0,d1
        muls.w  #7,d1
        add.w   #-3100,d1               ; ex: -3100 -> -1000
        move.w  #560,d3
        sub.w   d0,d3
        cmp.w   #300,d3
        bge.s   .s0y
        move.w  #300,d3                 ; ey: 560 -> 300
.s0y:   move.w  #500,d2
        add.w   d0,d2                   ; ez: 500 -> 800
        bra.w   .apply_cam

.shot1_follow_viper:
        move.w  #1,demo_shot_idx
        lea     a3d_ents,a0             ; zywy mysliwiec GTVA #0
        tst.w   A3D_E_HULL(a0)
        ble.s   .shot0_capital
        move.w  #920,d0
        move.w  #210,d1
        jsr     a3d_cam_follow_entity
        movem.l (sp)+,d0-d6/a0
        rts

.shot2_follow_enemy:
        move.w  #2,demo_shot_idx
        lea     a3d_ents+(2*A3D_ENT_SIZE),a0 ; zywy mysliwiec wroga #2
        tst.w   A3D_E_HULL(a0)
        ble.s   .shot0_capital
        move.w  #920,d0
        move.w  #210,d1
        jsr     a3d_cam_follow_entity
        movem.l (sp)+,d0-d6/a0
        rts

.shot3_panorama:
        move.w  #3,demo_shot_idx
        sub.w   #900,d0                 ; 0..299
        move.w  d0,d1
        muls.w  #6,d1
        neg.w   d1
        add.w   #4100,d1                ; ex: 4100 -> 2300
        move.w  #1150,d3
        sub.w   d0,d3                   ; ey: 1150 -> 850
        move.w  #1200,d2
        sub.w   d0,d2                   ; ez: 1200 -> 900

.apply_cam:
        ; Wytyczne sektora Aura3D: klamra kamery (X/Z: +-12000, Y: +-6000)
        cmp.w   #12000,d1
        ble.s   .ac_x1
        move.w  #12000,d1
.ac_x1: cmp.w   #-12000,d1
        bge.s   .ac_x2
        move.w  #-12000,d1
.ac_x2: cmp.w   #6000,d3
        ble.s   .ac_y1
        move.w  #6000,d3
.ac_y1: cmp.w   #-6000,d3
        bge.s   .ac_y2
        move.w  #-6000,d3
.ac_y2: cmp.w   #12000,d2
        ble.s   .ac_z1
        move.w  #12000,d2
.ac_z1: cmp.w   #-12000,d2
        bge.s   .ac_z2
        move.w  #-12000,d2
.ac_z2:
        move.w  d1,d0
        ext.l   d0
        asl.l   #8,d0
        asl.l   #6,d0
        move.l  d0,cam_x
        move.w  d3,d0
        ext.l   d0
        asl.l   #8,d0
        asl.l   #6,d0
        move.l  d0,cam_y
        move.w  d2,d0
        ext.l   d0
        asl.l   #8,d0
        asl.l   #6,d0
        move.l  d0,cam_z

        move.w  d4,d0
        sub.w   d1,d0                   ; dx
        move.w  d5,d1
        sub.w   d3,d1                   ; dy
        move.w  d2,d3
        move.w  d6,d2
        sub.w   d3,d2                   ; dz
        jsr     aura3d_camera_lookat
        clr.w   cam_ox
        clr.w   cam_oy
        clr.w   cam_oz
        movem.l (sp)+,d0-d6/a0
        rts

; ----------------------------------------------------------------------------
; Render wszystkich 6 zywych obiektow w ukladzie (world - cam)
; ----------------------------------------------------------------------------
battle_draw_all_entities:
        movem.l d0-d7/a0-a4,-(sp)
        lea     a3d_ents,a4
        moveq   #5,d7
.de_lp:
        tst.w   A3D_E_HULL(a4)
        ble.w   .de_nx
        move.w  d7,-(sp)
        move.l  a4,-(sp)

        ; Relatywna pozycja obiektu wzgledem kamery: (pos - cam) >> 14
        move.l  A3D_E_POS_X(a4),d4
        sub.l   cam_x,d4
        asr.l   #8,d4
        asr.l   #6,d4
        move.l  A3D_E_POS_Y(a4),d5
        sub.l   cam_y,d5
        asr.l   #8,d5
        asr.l   #6,d5
        move.l  A3D_E_POS_Z(a4),d6
        sub.l   cam_z,d6
        asr.l   #8,d6
        asr.l   #6,d6

        ; Odrzuc obiekty poza zasiegiem
        cmp.l   #-9000,d6
        blt.w   .de_pop_nx
        cmp.l   #12000,d6
        bgt.w   .de_pop_nx

        ; Macierz rotacji obiektu
        move.w  A3D_E_YAW(a4),d0
        move.w  A3D_E_PITCH(a4),d1
        move.w  A3D_E_ROLL(a4),d2
        bsr.w   build_rot_matrix_3d

        ; Wybor modelu
        move.b  A3D_E_TYPE(a4),d0
        cmp.b   #2,d0
        beq.w   .m_cap
        cmp.b   #3,d0
        beq.w   .m_dei
        tst.b   A3D_E_TEAM(a4)
        bne.s   .m_mara
        ; Mysliwce: pelny LOD0 (<=2200), gladki LODM (<=5500), lekki LOD1 (>5500)
        cmp.w   #5500,d6
        bhi.s   .m_herc_l1
        cmp.w   #2200,d6
        bhi.s   .m_herc_lm
        lea     fs2_hercules_verts,a0
        move.w  #fs2_hercules_vert_count,d7
        lea     fs2_hercules_mesh,a3
        bra.w   .m_draw
.m_herc_lm:
        lea     fs2_hercules_lodm_verts,a0
        move.w  #fs2_hercules_lodm_vert_count,d7
        lea     fs2_hercules_lodm_mesh,a3
        bra.w   .m_draw
.m_herc_l1:
        lea     fs2_hercules_lod1_verts,a0
        move.w  #fs2_hercules_lod1_vert_count,d7
        lea     fs2_hercules_lod1_mesh,a3
        bra.w   .m_draw
.m_mara:
        ; Czerwone mysliwce: pelny LOD0 (<=2200), gladki LODM (>2200 — nigdy dziurawego LOD1!)
        cmp.w   #2200,d6
        bhi.s   .m_mara_lm
        lea     fs2_mara_verts,a0
        move.w  #fs2_mara_vert_count,d7
        lea     fs2_mara_mesh,a3
        bra.w   .m_draw
.m_mara_lm:
        lea     fs2_mara_lodm_verts,a0
        move.w  #fs2_mara_lodm_vert_count,d7
        lea     fs2_mara_lodm_mesh,a3
        bra.w   .m_draw
.m_cap:
        cmp.w   #5000,d6
        bgt.s   .m_cap_l1
        lea     fs2_capital_lodm_verts,a0
        move.w  #fs2_capital_lodm_vert_count,d7
        lea     fs2_capital_lodm_mesh,a3
        bra.s   .m_draw
.m_cap_l1:
        lea     fs2_capital_lod1_verts,a0
        move.w  #fs2_capital_lod1_vert_count,d7
        lea     fs2_capital_lod1_mesh,a3
        bra.s   .m_draw
.m_dei:
        cmp.w   #5000,d6
        bgt.s   .m_dei_l1
        lea     fs2_deimos_lodm_verts,a0
        move.w  #fs2_deimos_lodm_vert_count,d7
        lea     fs2_deimos_lodm_mesh,a3
        bra.s   .m_draw
.m_dei_l1:
        lea     fs2_deimos_lod1_verts,a0
        move.w  #fs2_deimos_lod1_vert_count,d7
        lea     fs2_deimos_lod1_mesh,a3
.m_draw:
        lea     v2_proj_buf,a1
        bsr.w   transform_and_project_verts
        move.l  a3,a0
        lea     v2_proj_buf,a1
        lea     uv_tex_bank,a2
        jsr     draw_mesh_v2

.de_pop_nx:
        move.l  (sp)+,a4
        move.w  (sp)+,d7
.de_nx:
        lea     A3D_ENT_SIZE(a4),a4
        dbf     d7,.de_lp
        movem.l (sp)+,d0-d7/a0-a4
        rts

; ----------------------------------------------------------------------------
; Inicjalizacja bitwy 2v2 + 2 flagowce w swiecie (centrum = 0, 0, 4000)
; ----------------------------------------------------------------------------
battle_reset_scene:
        movem.l d0/a0,-(sp)
        jsr     a3d_scene_reset

        ; Slot 0: Hercules #1 (GTVA) — sledzony przez kamere w ujeciu 1!
        lea     a3d_ents,a0
        move.l  #-900*16384,A3D_E_POS_X(a0)
        move.l  #120*16384,A3D_E_POS_Y(a0)
        move.l  #3200*16384,A3D_E_POS_Z(a0)
        move.w  #60,A3D_E_YAW(a0)
        move.w  #100,A3D_E_HULL(a0)
        move.w  #140,A3D_E_RADIUS(a0)
        move.w  #1,A3D_E_MASS(a0)
        move.b  #0,A3D_E_TYPE(a0)
        move.b  #0,A3D_E_TEAM(a0)
        move.b  #A3D_ENT_F_ALIVE,A3D_E_FLAGS(a0)
        move.w  #18,A3D_E_MAX_SPD(a0)
        move.w  #3,A3D_E_TURN_RATE(a0)
        move.w  #2,A3D_E_TGT_IDX(a0)

        ; Slot 1: Hercules #2 (GTVA)
        lea     a3d_ents+A3D_ENT_SIZE,a0
        move.l  #-600*16384,A3D_E_POS_X(a0)
        move.l  #-220*16384,A3D_E_POS_Y(a0)
        move.l  #4600*16384,A3D_E_POS_Z(a0)
        move.w  #84,A3D_E_YAW(a0)
        move.w  #100,A3D_E_HULL(a0)
        move.w  #140,A3D_E_RADIUS(a0)
        move.w  #1,A3D_E_MASS(a0)
        move.b  #0,A3D_E_TYPE(a0)
        move.b  #0,A3D_E_TEAM(a0)
        move.b  #A3D_ENT_F_ALIVE,A3D_E_FLAGS(a0)
        move.w  #18,A3D_E_MAX_SPD(a0)
        move.w  #3,A3D_E_TURN_RATE(a0)
        move.w  #3,A3D_E_TGT_IDX(a0)

        ; Slot 2: Mara #1 (Wrog)
        lea     a3d_ents+(2*A3D_ENT_SIZE),a0
        move.l  #900*16384,A3D_E_POS_X(a0)
        move.l  #-80*16384,A3D_E_POS_Y(a0)
        move.l  #3500*16384,A3D_E_POS_Z(a0)
        move.w  #194,A3D_E_YAW(a0)
        move.w  #100,A3D_E_HULL(a0)
        move.w  #140,A3D_E_RADIUS(a0)
        move.w  #1,A3D_E_MASS(a0)
        move.b  #1,A3D_E_TYPE(a0)
        move.b  #1,A3D_E_TEAM(a0)
        move.b  #A3D_ENT_F_ALIVE,A3D_E_FLAGS(a0)
        move.w  #18,A3D_E_MAX_SPD(a0)
        move.w  #3,A3D_E_TURN_RATE(a0)
        move.w  #0,A3D_E_TGT_IDX(a0)

        ; Slot 3: Mara #2 (Wrog)
        lea     a3d_ents+(3*A3D_ENT_SIZE),a0
        move.l  #680*16384,A3D_E_POS_X(a0)
        move.l  #240*16384,A3D_E_POS_Y(a0)
        move.l  #4800*16384,A3D_E_POS_Z(a0)
        move.w  #172,A3D_E_YAW(a0)
        move.w  #100,A3D_E_HULL(a0)
        move.w  #140,A3D_E_RADIUS(a0)
        move.w  #1,A3D_E_MASS(a0)
        move.b  #1,A3D_E_TYPE(a0)
        move.b  #1,A3D_E_TEAM(a0)
        move.b  #A3D_ENT_F_ALIVE,A3D_E_FLAGS(a0)
        move.w  #18,A3D_E_MAX_SPD(a0)
        move.w  #3,A3D_E_TURN_RATE(a0)
        move.w  #1,A3D_E_TGT_IDX(a0)

        ; Slot 4: Niebieski krazownik GTVA (CAPITAL) — burta w burte, ZERO scalania!
        lea     a3d_ents+(4*A3D_ENT_SIZE),a0
        move.l  #-2600*16384,A3D_E_POS_X(a0)
        move.l  #-180*16384,A3D_E_POS_Y(a0)
        move.l  #4200*16384,A3D_E_POS_Z(a0)
        move.w  #0,A3D_E_YAW(a0)
        move.w  #1000,A3D_E_HULL(a0)
        move.w  #650,A3D_E_RADIUS(a0)
        move.w  #100,A3D_E_MASS(a0)
        move.b  #2,A3D_E_TYPE(a0)
        move.b  #0,A3D_E_TEAM(a0)
        move.b  #A3D_ENT_F_ALIVE|A3D_ENT_F_CAPITAL,A3D_E_FLAGS(a0)
        move.w  #1,A3D_E_MAX_SPD(a0)
        move.w  #0,A3D_E_TURN_RATE(a0)
        move.w  #-1,A3D_E_TGT_IDX(a0)

        ; Slot 5: Czerwony niszczyciel wroga (CAPITAL) — dystans 5200 jedn. od GTVA!
        lea     a3d_ents+(5*A3D_ENT_SIZE),a0
        move.l  #2600*16384,A3D_E_POS_X(a0)
        move.l  #160*16384,A3D_E_POS_Y(a0)
        move.l  #4600*16384,A3D_E_POS_Z(a0)
        move.w  #128,A3D_E_YAW(a0)
        move.w  #1000,A3D_E_HULL(a0)
        move.w  #650,A3D_E_RADIUS(a0)
        move.w  #100,A3D_E_MASS(a0)
        move.b  #3,A3D_E_TYPE(a0)
        move.b  #1,A3D_E_TEAM(a0)
        move.b  #A3D_ENT_F_ALIVE|A3D_ENT_F_CAPITAL,A3D_E_FLAGS(a0)
        move.w  #1,A3D_E_MAX_SPD(a0)
        move.w  #0,A3D_E_TURN_RATE(a0)
        move.w  #-1,A3D_E_TGT_IDX(a0)

        move.w  #6,a3d_ent_count
        movem.l (sp)+,d0/a0
        rts

battle_clamp_arena:
        movem.l d0-d1/a0,-(sp)
        lea     a3d_ents,a0
        moveq   #3,d1                   ; tylko mysliwce 0..3
.bc_lp:
        move.l  A3D_E_POS_X(a0),d0
        cmp.l   #2200*16384,d0
        ble.s   .bx1
        move.l  #2200*16384,A3D_E_POS_X(a0)
        neg.l   A3D_E_VEL_X(a0)
.bx1:   cmp.l   #-2200*16384,d0
        bge.s   .by0
        move.l  #-2200*16384,A3D_E_POS_X(a0)
        neg.l   A3D_E_VEL_X(a0)
.by0:   move.l  A3D_E_POS_Y(a0),d0
        cmp.l   #900*16384,d0
        ble.s   .by1
        move.l  #900*16384,A3D_E_POS_Y(a0)
        neg.l   A3D_E_VEL_Y(a0)
.by1:   cmp.l   #-900*16384,d0
        bge.s   .bz0
        move.l  #-900*16384,A3D_E_POS_Y(a0)
        neg.l   A3D_E_VEL_Y(a0)
.bz0:   move.l  A3D_E_POS_Z(a0),d0
        cmp.l   #6200*16384,d0
        ble.s   .bz1
        move.l  #6200*16384,A3D_E_POS_Z(a0)
        neg.l   A3D_E_VEL_Z(a0)
.bz1:   cmp.l   #1800*16384,d0
        bge.s   .bnx
        move.l  #1800*16384,A3D_E_POS_Z(a0)
        neg.l   A3D_E_VEL_Z(a0)
.bnx:   lea     A3D_ENT_SIZE(a0),a0
        dbf     d1,.bc_lp
        movem.l (sp)+,d0-d1/a0
        rts

; Filmowe salwy burtowe 3D (wiele baterii) + ogien 2v2 + blyski trafien
battle_draw_fire:
        movem.l d0-d7/a0-a2,-(sp)
        move.l  hw_vbl_cnt,d0
        and.w   #31,d0

        ; Naprzemienna salwa 3-wiazek z burt obu flagowcow
        lea     a3d_ents+(4*A3D_ENT_SIZE),a1 ; GTVA capital
        lea     a3d_ents+(5*A3D_ENT_SIZE),a2 ; wrog deimos
        cmp.w   #6,d0
        bhi.w   .chk_enemy_salvo
        ; 3 baterie GTVA (cyjan) wzdluz burty
        lea     demo_beam_buf,a0
        move.l  A3D_E_POS_X(a1),(a0)
        move.l  A3D_E_POS_Y(a1),d1
        sub.l   #120*16384,d1
        move.l  d1,4(a0)
        move.l  A3D_E_POS_Z(a1),d2
        sub.l   #500*16384,d2
        move.l  d2,8(a0)
        move.l  A3D_E_POS_X(a2),12(a0)
        move.l  A3D_E_POS_Y(a2),16(a0)
        move.l  A3D_E_POS_Z(a2),d3
        sub.l   #320*16384,d3
        move.l  d3,20(a0)
        move.b  #255,d6
        move.b  #154,d7
        jsr     a3d_draw_beam_3d

        add.l   #120*16384,4(a0)
        add.l   #500*16384,8(a0)
        add.l   #320*16384,20(a0)
        jsr     a3d_draw_beam_3d

        add.l   #120*16384,4(a0)
        add.l   #500*16384,8(a0)
        add.l   #320*16384,20(a0)
        jsr     a3d_draw_beam_3d

        move.l  A3D_E_POS_X(a2),d0
        move.l  A3D_E_POS_Y(a2),d1
        move.l  A3D_E_POS_Z(a2),d2
        moveq   #10,d7
        move.b  #191,d6
        jsr     aura3d_spawn_particles
        move.w  #3,a3d_flash_boost
        bra.w   .chk_fgt_fire

.chk_enemy_salvo:
        cmp.w   #16,d0
        blo.w   .chk_fgt_fire
        cmp.w   #22,d0
        bhi.s   .chk_fgt_fire
        ; 2 ciezkie czerwono-pomaranczowe promienie z niszczyciela wroga
        lea     demo_beam_buf,a0
        move.l  A3D_E_POS_X(a2),(a0)
        move.l  A3D_E_POS_Y(a2),4(a0)
        move.l  A3D_E_POS_Z(a2),d2
        sub.l   #360*16384,d2
        move.l  d2,8(a0)
        move.l  A3D_E_POS_X(a1),12(a0)
        move.l  A3D_E_POS_Y(a1),16(a0)
        move.l  A3D_E_POS_Z(a1),d3
        sub.l   #420*16384,d3
        move.l  d3,20(a0)
        move.b  #255,d6
        move.b  #190,d7
        clr.b   a3d_beam_thin           ; okret liniowy: grube dzialo 4x4!
        jsr     a3d_draw_beam_3d

        add.l   #720*16384,8(a0)
        add.l   #840*16384,20(a0)
        jsr     a3d_draw_beam_3d

        move.l  A3D_E_POS_X(a1),d0
        move.l  A3D_E_POS_Y(a1),d1
        move.l  A3D_E_POS_Z(a1),d2
        moveq   #10,d7
        move.b  #159,d6
        jsr     aura3d_spawn_particles
        move.w  #2,a3d_flash_boost

.chk_fgt_fire:
        ; Naprzemienny ogien mysliwcow (wg demo_frame_cnt -> pewny na 10 FPS i 50 FPS!)
        move.w  demo_frame_cnt,d0
        and.w   #15,d0
        cmp.w   #7,d0
        bgt.s   .chk_red_fgt
        lea     a3d_ents,a1
        lea     a3d_ents+(2*A3D_ENT_SIZE),a2
        move.b  #154,d7
        move.b  #1,a3d_beam_thin
        bsr.w   .fire_fgt_direct
        bra.s   .chk_fgt2
.chk_red_fgt:
        ; Czerwony mysliwiec (Slot 2) odpowiada ogniem do niebieskiego (Slot 0)!
        lea     a3d_ents+(2*A3D_ENT_SIZE),a1
        lea     a3d_ents,a2
        move.b  #190,d7
        move.b  #1,a3d_beam_thin
        bsr.w   .fire_fgt_direct
.chk_fgt2:
        ; Czerwony szturmowiec/bombowiec (Slot 3) wali widoczna ognista rakieta w niebieski krazownik (Slot 4)!
        move.w  demo_frame_cnt,d0
        and.w   #15,d0
        cmp.w   #9,d0
        blo.s   .bdf_done
        lea     a3d_ents+(3*A3D_ENT_SIZE),a1
        lea     a3d_ents+(4*A3D_ENT_SIZE),a2
        lea     demo_beam_buf,a0
        move.l  A3D_E_POS_X(a1),(a0)
        move.l  A3D_E_POS_Y(a1),4(a0)
        move.l  A3D_E_POS_Z(a1),8(a0)
        move.l  A3D_E_POS_X(a2),12(a0)
        move.l  A3D_E_POS_Y(a2),16(a0)
        move.l  A3D_E_POS_Z(a2),20(a0)
        move.b  #255,d6
        move.b  #190,d7
        clr.b   a3d_beam_thin           ; gruba ognista torpeda/rakieta 4x4!
        jsr     a3d_draw_beam_3d
        move.l  A3D_E_POS_X(a2),d0
        move.l  A3D_E_POS_Y(a2),d1
        move.l  A3D_E_POS_Z(a2),d2
        moveq   #4,d7
        move.b  #191,d6
        jsr     aura3d_spawn_particles
.bdf_done:
        movem.l (sp)+,d0-d7/a0-a2
        rts

; Pewny strzal mysliwca a1 -> a2 (zeby na kazdym ujeciu obie strony walczyly!)
.fire_fgt_direct:
        lea     demo_beam_buf,a0
        move.l  A3D_E_POS_X(a1),(a0)
        move.l  A3D_E_POS_Y(a1),4(a0)
        move.l  A3D_E_POS_Z(a1),8(a0)
        move.l  A3D_E_POS_X(a2),12(a0)
        move.l  A3D_E_POS_Y(a2),16(a0)
        move.l  A3D_E_POS_Z(a2),20(a0)
        move.b  #255,d6
        jsr     a3d_draw_beam_3d
        clr.b   a3d_beam_thin
        rts

; Strzela z dziobu a1 do a2 TYLKO gdy (a2 - a1) . fwd(a1) > 0 (nigdy z rufy!)
.fire_fgt_if_front:
        move.l  A3D_E_POS_X(a2),d0
        sub.l   A3D_E_POS_X(a1),d0
        asr.l   #8,d0
        asr.l   #6,d0                   ; dx
        move.l  A3D_E_POS_Y(a2),d1
        sub.l   A3D_E_POS_Y(a1),d1
        asr.l   #8,d1
        asr.l   #6,d1                   ; dy
        move.l  A3D_E_POS_Z(a2),d2
        sub.l   A3D_E_POS_Z(a1),d2
        asr.l   #8,d2
        asr.l   #6,d2                   ; dz

        ; Iloczyn skalarny: dx*fwd_x + dy*fwd_y + dz*fwd_z
        move.w  d0,d3
        muls.w  A3D_E_FWD_X(a1),d3
        move.w  d1,d4
        muls.w  A3D_E_FWD_Y(a1),d4
        add.l   d4,d3
        move.w  d2,d4
        muls.w  A3D_E_FWD_Z(a1),d4
        add.l   d4,d3
        ble.s   .fff_ret                ; cel za lub obok mysliwca -> NIE strzelaj!

        ; Start z dziobu: pos + fwd * 140 (zeby nigdy nie wychodzilo z ogona!)
        lea     demo_beam_buf,a0
        move.w  A3D_E_FWD_X(a1),d0
        muls.w  #140,d0
        asl.l   #6,d0
        add.l   A3D_E_POS_X(a1),d0
        move.l  d0,(a0)
        move.w  A3D_E_FWD_Y(a1),d0
        muls.w  #140,d0
        asl.l   #6,d0
        add.l   A3D_E_POS_Y(a1),d0
        move.l  d0,4(a0)
        move.w  A3D_E_FWD_Z(a1),d0
        muls.w  #140,d0
        asl.l   #6,d0
        add.l   A3D_E_POS_Z(a1),d0
        move.l  d0,8(a0)

        move.l  A3D_E_POS_X(a2),12(a0)
        move.l  A3D_E_POS_Y(a2),16(a0)
        move.l  A3D_E_POS_Z(a2),20(a0)
        move.b  #255,d6
        move.b  #1,a3d_beam_thin        ; mysliwiec: smukla wiazka!
        jsr     a3d_draw_beam_3d
        clr.b   a3d_beam_thin
.fff_ret:
        rts

; Duzy czytelny HUD 2x (10x14 px z cieniem)
demo_draw_hud_2x:
        movem.l d0-d7/a0-a3,-(sp)
        lea     chunky_buf,a0
        lea     46*640(a0),a1
        lea     433*640(a0),a2
        move.w  #640-1,d0
        move.b  #252,d1                 ; stonowana linia HUD (odroznia sie od ramki 3D #25!)
.hl_lp: move.b  d1,(a1)+
        move.b  d1,(a2)+
        dbf     d0,.hl_lp

        lea     txt_title,a0
        moveq   #20,d0
        moveq   #14,d1
        move.b  #255,d2
        bsr.w   demo_draw_str_2x

        lea     txt_fps_buf,a0
        move.w  demo_fps_val,d0
        cmp.w   #99,d0
        ble.s   .fps_ok
        moveq   #99,d0
.fps_ok:
        ext.l   d0
        divu.w  #10,d0
        add.b   #'0',d0
        move.b  d0,4(a0)
        swap    d0
        add.b   #'0',d0
        move.b  d0,5(a0)
        move.w  #542,d0
        moveq   #14,d1
        move.b  #25,d2
        bsr.w   demo_draw_str_2x

        move.w  demo_narr_idx,d0
        and.w   #7,d0
        lea     narr_msg_ptrs,a1
        move.l  (a1,d0.w*4),a0
        moveq   #20,d0
        move.w  #450,d1
        move.b  #25,d2
        bsr.w   demo_draw_str_2x

        lea     txt_keys,a0
        move.w  #384,d0
        move.w  #450,d1
        move.b  #252,d2
        bsr.w   demo_draw_str_2x
        movem.l (sp)+,d0-d7/a0-a3
        rts

; ----------------------------------------------------------------------------
; Dynamiczne czyszczenie i C2P ograniczone do a3d_clip_ymin-1 .. a3d_clip_ymax+1
; Dzieki temu zmniejszanie okna (+/-) realnie przyspiesza i podnosi FPS!
; ----------------------------------------------------------------------------
db_clear_chunky_range:
        movem.l d0-d7/a0-a5,-(sp)
        move.w  a3d_clip_ymax,d2
        addq.w  #2,d2                   ; +2 px dolna krawedz ramki
        move.w  a3d_clip_ymin,d1
        subq.w  #2,d1                   ; -2 px gorna krawedz ramki
        cmp.w   #48,d1
        bge.s   .ccr_y0
        moveq   #48,d1
.ccr_y0:cmp.w   #431,d2
        ble.s   .ccr_y1
        move.w  #431,d2
.ccr_y1:sub.w   d1,d2
        addq.w  #1,d2                   ; liczba linii
        move.w  d1,d3
        add.w   d2,d3                   ; koniec (pierwsza linia po zakresie)
        mulu.w  #640,d3
        lea     chunky_buf,a0
        add.l   d3,a0
        move.w  d2,-(sp)                ; licznik linii na stosie (d0-d7/a2-a5 wolne!)
        moveq   #0,d0
        moveq   #0,d1
        moveq   #0,d2
        moveq   #0,d3
        moveq   #0,d4
        moveq   #0,d5
        moveq   #0,d6
        moveq   #0,d7
        move.l  d0,a2
        move.l  d0,a3
        move.l  d0,a4
        move.l  d0,a5
.ccr_lp:
        REPT 13
        movem.l d0-d7/a2-a5,-(a0)       ; 13 * 48 = 624 B
        ENDR
        movem.l d0-d3,-(a0)             ; + 16 B = 640 B / linia
        subq.w  #1,(sp)
        bne.s   .ccr_lp
        addq.l  #2,sp
        movem.l (sp)+,d0-d7/a0-a5
        rts

db_clear_zbuf_range:
        movem.l d0-d7/a0-a5,-(sp)
        move.w  a3d_clip_ymax,d2
        move.w  a3d_clip_ymin,d1
        sub.w   d1,d2
        addq.w  #1,d2                   ; liczba linii
        move.w  d1,d3
        add.w   d2,d3
        mulu.w  #1280,d3
        lea     zbuf_3d,a0
        add.l   d3,a0
        move.w  d2,-(sp)                ; licznik linii na stosie (d0-d7/a2-a5 wolne!)
        move.l  #$7fff7fff,d0
        move.l  d0,d1
        move.l  d0,d2
        move.l  d0,d3
        move.l  d0,d4
        move.l  d0,d5
        move.l  d0,d6
        move.l  d0,d7
        move.l  d0,a2
        move.l  d0,a3
        move.l  d0,a4
        move.l  d0,a5
.czr_lp:
        REPT 26
        movem.l d0-d7/a2-a5,-(a0)       ; 26 * 48 = 1248 B
        ENDR
        movem.l d0-d7,-(a0)             ; + 32 B = 1280 B / linia
        subq.w  #1,(sp)
        bne.s   .czr_lp
        addq.l  #2,sp
        movem.l (sp)+,d0-d7/a0-a5
        rts

db_c2p_win_range:
        movem.l d0-d7/a0-a6,-(sp)
        move.w  a3d_clip_ymin,d1
        subq.w  #2,d1
        cmp.w   #48,d1
        bge.s   .c2r_y0
        moveq   #48,d1
.c2r_y0:move.w  a3d_clip_ymax,d2
        addq.w  #2,d2
        cmp.w   #431,d2
        ble.s   .c2r_y1
        move.w  #431,d2
.c2r_y1:sub.w   d1,d2
        addq.w  #1,d2                   ; liczba linii (np. 218 zamiast 384 dla scale=3!)
        move.w  d1,d0
        mulu.w  #640,d0
        lea     chunky_buf,a0
        add.l   d0,a0
        move.w  d1,d0
        mulu.w  #80,d0
        move.l  draw_bpl1,a1
        move.l  draw_bpl2,a2
        move.l  draw_bpl3,a3
        move.l  draw_bpl4,a4
        add.l   d0,a1
        add.l   d0,a2
        add.l   d0,a3
        add.l   d0,a4
        mulu.w  #80,d2
        move.l  a1,d0
        add.l   d2,d0
        move.l  d0,c2p_end
        bra.w   c2p_common_body

; ----------------------------------------------------------------------------
; Kinowe napisy wprowadzajace na tle zywej bitwy (0..5 s, zero narzutu pozniej)
; ----------------------------------------------------------------------------
demo_draw_intro:
        movem.l d0-d2/a0,-(sp)
        move.w  demo_timer,d0
        cmp.w   #120,d0
        bhs.s   .di_part2
        lea     txt_intro_1a(pc),a0
        move.w  #170,d0
        move.w  #206,d1
        move.b  #255,d2
        bsr.w   demo_draw_str_2x
        lea     txt_intro_1b(pc),a0
        move.w  #148,d0
        move.w  #232,d1
        move.b  #25,d2
        bsr.w   demo_draw_str_2x
        bra.s   .di_done
.di_part2:
        lea     txt_intro_2a(pc),a0
        move.w  #164,d0
        move.w  #206,d1
        move.b  #255,d2
        bsr.w   demo_draw_str_2x
        lea     txt_intro_2b(pc),a0
        move.w  #178,d0
        move.w  #232,d1
        move.b  #252,d2
        bsr.w   demo_draw_str_2x
.di_done:
        movem.l (sp)+,d0-d2/a0
        rts

txt_intro_1a:       dc.b "AURA3D AGA ENGINE V2.0.9",0
txt_intro_1b:       dc.b "640X480  256 COLORS  50HZ PAL",0
txt_intro_2a:       dc.b "BATTLE CINEMATIC SHOWCASE",0
txt_intro_2b:       dc.b "SPACE  CAMERA   ESC  EXIT",0
        even

demo_draw_str_2x:
        movem.l d0-d7/a0-a3,-(sp)
        move.w  d0,d4
        move.w  d1,d5
.ds_lp: moveq   #0,d0
        move.b  (a0)+,d0
        beq.w   .ds_done
        cmp.b   #'a',d0
        blo.s   .ds_up
        cmp.b   #'z',d0
        bhi.s   .ds_up
        sub.b   #32,d0
.ds_up: cmp.b   #32,d0
        blo.s   .ds_adv
        cmp.b   #90,d0
        bhi.s   .ds_adv
        sub.w   #32,d0
        lea     font5x7,a1
        mulu.w  #7,d0
        add.w   d0,a1
        lea     chunky_buf,a2
        move.w  d5,d3
        mulu.w  #640,d3
        ext.l   d4
        add.l   d4,d3
        lea     (a2,d3.l),a2
        moveq   #6,d6
.gy:    move.b  (a1)+,d3
        moveq   #4,d7
        move.l  a2,a3
.gx:    btst    d7,d3
        beq.s   .g_sk
        clr.b   2+1280(a3)
        clr.b   3+1280(a3)
        clr.b   2+1920(a3)
        clr.b   3+1920(a3)
        move.b  d2,(a3)
        move.b  d2,1(a3)
        move.b  d2,640(a3)
        move.b  d2,641(a3)
.g_sk:  addq.l  #2,a3
        dbf     d7,.gx
        lea     1280(a2),a2
        dbf     d6,.gy
.ds_adv:
        add.w   #12,d4
        bra.w   .ds_lp
.ds_done:
        movem.l (sp)+,d0-d7/a0-a3
        rts

vbl_poll_kbd_lmb:
        ; Pewny odczyt klawiatury Amigi (jak engine/input_ctrl.i: bez $bfed01, pelny ACK 2 linie rastra!)
        move.b  $bfec01,d0
        cmp.b   demo_last_sdr,d0
        beq.s   .vk_done
        move.b  d0,demo_last_sdr
        or.b    #$40,$bfee01            ; SPMODE = output (ACK dla kontrolera klawiatury)
        move.b  $dff006,d1
.vk_a1: cmp.b   $dff006,d1
        beq.s   .vk_a1
        move.b  $dff006,d1
.vk_a2: cmp.b   $dff006,d1
        beq.s   .vk_a2
        and.b   #$bf,$bfee01            ; SPMODE = input
        not.b   d0
        lsr.b   #1,d0                   ; Carry = 1 -> key-up
        bcs.s   .vk_done
        move.b  d0,demo_last_key
.vk_done:
        rts
paula14_mix_frame:
        rts

        include "engine_ipc.i"
        include "gfx_engine.i"
        include "c2p_chunky.i"
        include "aura3d_v2.i"
        include "aura3d_pipeline.i"
        include "pt_player.i"

        include "fs2_models.i"

        section rom_p,data_p
        cnop    0,4
uv_tex_bank:    incbin "fs2_texbank.bin"
        cnop    0,4
aga_pal256:     incbin "fs2_pal256_rgb24.bin"
        cnop    0,4
sin_tab:
        dc.w 0,6,13,19,25,31,38,44,50,56,62,68,74,80,86,92
        dc.w 98,104,109,115,121,126,132,137,142,147,152,157,162,167,172,177
        dc.w 181,185,190,194,198,202,206,209,213,216,220,223,226,229,231,234
        dc.w 237,239,241,243,245,247,248,250,251,252,253,254,255,255,256,256
        dc.w 256,256,256,255,255,254,253,252,251,250,248,247,245,243,241,239
        dc.w 237,234,231,229,226,223,220,216,213,209,206,202,198,194,190,185
        dc.w 181,177,172,167,162,157,152,147,142,137,132,126,121,115,109,104
        dc.w 98,92,86,80,74,68,62,56,50,44,38,31,25,19,13,6
        dc.w 0,-6,-13,-19,-25,-31,-38,-44,-50,-56,-62,-68,-74,-80,-86,-92
        dc.w -98,-104,-109,-115,-121,-126,-132,-137,-142,-147,-152,-157,-162,-167,-172,-177
        dc.w -181,-185,-190,-194,-198,-202,-206,-209,-213,-216,-220,-223,-226,-229,-231,-234
        dc.w -237,-239,-241,-243,-245,-247,-248,-250,-251,-252,-253,-254,-255,-255,-256,-256
        dc.w -256,-256,-256,-255,-255,-254,-253,-252,-251,-250,-248,-247,-245,-243,-241,-239
        dc.w -237,-234,-231,-229,-226,-223,-220,-216,-213,-209,-206,-202,-198,-194,-190,-185
        dc.w -181,-177,-172,-167,-162,-157,-152,-147,-142,-137,-132,-126,-121,-115,-109,-104
        dc.w -98,-92,-86,-80,-74,-68,-62,-56,-50,-44,-38,-31,-25,-19,-13,-6
        dc.w 0,6,13,19,25,31,38,44,50,56,62,68,74,80,86,92
        dc.w 98,104,109,115,121,126,132,137,142,147,152,157,162,167,172,177
        dc.w 181,185,190,194,198,202,206,209,213,216,220,223,226,229,231,234
        dc.w 237,239,241,243,245,247,248,250,251,252,253,254,255,255,256,256

star_coords_3d:
        dc.w -1536, -900,  300,  -812,  420,  950,   320, -640, 1400,  1120,  250,  500
        dc.w  -400, 1100, -300,   980, -320, -850, -1700,  180,  720,   640,  890, -150
        dc.w  -950, -450, 1750,   150, -980,  420,  1480, -760,  210,  -260,  560, 1250
        dc.w   780,  310, 1680, -1240,  740, -620,   430,-1180, -480,  1690,  640, -910
        dc.w -1820, -210, -780,   -90,  830, -950,   880, 1340,  620,  -640,-1420,  810
        dc.w  1210, -540, 1320,  -310,  140, -1700,  560,  470,  890, -1080,  980,  310
        dc.w  1840, -190,  740,  -720, -680, -1220,  240, 1520, -410,   910, -890, -350
        dc.w -1410,  390, 1120,   670, -260,  1850, -510, 1260,  740,  1360,  520, -540
        dc.w  -880,  610, 1490,   490,-1040,  1100, 1750,  110, -260, -1610, -820,  450
        dc.w   110,  720, 1620,  -380, -520,  680,  1040,  960, 1180,  -990, 1450, -710
        dc.w   730, -790,  580, -1320, -310, -1480,  360,  320, -640,  1540, 1080,  290
        dc.w  -610, 1010, -110,   840,  -80,  960, -1790,  540, -290,   290,-1380, 1520
        dc.w  1190, -960, -780,  -460,  280,  1380,  610, 1640,  140, -1150, -740,  920
        dc.w  1620, -410, 1060,  -210, -940, -860,   920,  680, -1140, -760,  190,  610
        dc.w   410, 1210, 1290, -1490,  860,  480,  1280, -180, -390,   -40, -610, 1140
        dc.w   690,  940, -520, -1040,-1120,  340,  1810,  430,  820,  -580, 1380, -690
        dc.w  -140,  510,  790,  1090, -670, 1420,  -840, -290, 1640,   520, 1110, -890
        dc.w  1410,  280, -120, -1680,  920, -460,   310,-1290,  640,  -420,  760, -1380
        dc.w   860,  180,  350, -1210, -560, -910,  1720, -720,  510,   190, 1440,  980
        dc.w  -690, -880, 1210,   580, -140, -1580, 1340,  810,  680,  -920, 1190,  240
        dc.w  -340, 1610,  410,  1150,  460, 1090, -1560, -440, -610,   440, -760, 1740
        dc.w   960,-1140,  220,  -530,  390, -980,  1490,  940, -740, -1100, -160,  830
        dc.w   260,  860, -430,  -780, 1520,  620,  1010, -340, 1560,  -190,-1080,  310
        dc.w   620, 1290, -270, -1380,  680, 1010,  1660, -890, -560,  -490,  110, -1290
        dc.w   390, -580,  840, -1020,  490, -1120, 1220, 1180,  460,   -70, 1320, -840
        dc.w   790, -110, 1280, -1740,  240,  690,   510,  710, -1420, -640,-1340, -410
        dc.w  1380,  390, 1480,  -280,  940,  260,   880,-1020,  990, -1460, -780,  580
        dc.w   140,  620, -710,  1580,  540,  380,  -910,  830, -1540,  460, -490, 1180
        dc.w  -360, 1140, 1620,  1060, -860, -280, -1290,  120,  440,   710, 1480,  760
        dc.w  1120,  210, -960,  -620, -640,  520,   330,-1160, -1180, 1790,  790,  190
        dc.w  -850, 1260, 1040,   590,  360, 1760, -1620, -980, -220,   210,  980, 1340
        dc.w  -470, -390,  910,  1260,  640, -1080, -1140,  710, -360,  640, -940,  160

font5x7:
        dc.b $00,$00,$00,$00,$00,$00,$00 ; ' '
        dc.b $04,$04,$04,$04,$04,$00,$04 ; '!'
        dc.b $0a,$0a,$00,$00,$00,$00,$00 ; '"'
        dc.b $0a,$1f,$0a,$0a,$1f,$0a,$00 ; '#'
        dc.b $04,$0f,$14,$0e,$05,$1e,$04 ; '$'
        dc.b $18,$19,$02,$04,$08,$13,$03 ; '%'
        dc.b $08,$14,$14,$08,$15,$12,$0d ; '&'
        dc.b $04,$04,$00,$00,$00,$00,$00 ; '''
        dc.b $02,$04,$08,$08,$08,$04,$02 ; '('
        dc.b $08,$04,$02,$02,$02,$04,$08 ; ')'
        dc.b $00,$0a,$04,$1f,$04,$0a,$00 ; '*'
        dc.b $00,$04,$04,$1f,$04,$04,$00 ; '+'
        dc.b $00,$00,$00,$00,$04,$04,$08 ; ','
        dc.b $00,$00,$00,$1f,$00,$00,$00 ; '-'
        dc.b $00,$00,$00,$00,$00,$0c,$0c ; '.'
        dc.b $01,$02,$02,$04,$08,$08,$10 ; '/'
        dc.b $0e,$11,$13,$15,$19,$11,$0e ; '0'
        dc.b $04,$0c,$04,$04,$04,$04,$0e ; '1'
        dc.b $0e,$11,$01,$02,$04,$08,$1f ; '2'
        dc.b $1e,$01,$01,$0e,$01,$01,$1e ; '3'
        dc.b $02,$06,$0a,$12,$1f,$02,$02 ; '4'
        dc.b $1f,$10,$1e,$01,$01,$11,$0e ; '5'
        dc.b $06,$08,$10,$1e,$11,$11,$0e ; '6'
        dc.b $1f,$01,$02,$04,$08,$08,$08 ; '7'
        dc.b $0e,$11,$11,$0e,$11,$11,$0e ; '8'
        dc.b $0e,$11,$11,$0f,$01,$02,$0c ; '9'
        dc.b $00,$0c,$0c,$00,$0c,$0c,$00 ; ':'
        dc.b $00,$0c,$0c,$00,$0c,$04,$08 ; ';'
        dc.b $02,$04,$08,$10,$08,$04,$02 ; '<'
        dc.b $00,$00,$1f,$00,$1f,$00,$00 ; '='
        dc.b $08,$04,$02,$01,$02,$04,$08 ; '>'
        dc.b $0e,$11,$01,$02,$04,$00,$04 ; '?'
        dc.b $0e,$11,$17,$15,$17,$10,$0f ; '@'
        dc.b $0e,$11,$11,$1f,$11,$11,$11 ; 'A'
        dc.b $1e,$11,$11,$1e,$11,$11,$1e ; 'B'
        dc.b $0e,$11,$10,$10,$10,$11,$0e ; 'C'
        dc.b $1c,$12,$11,$11,$11,$12,$1c ; 'D'
        dc.b $1f,$10,$10,$1e,$10,$10,$1f ; 'E'
        dc.b $1f,$10,$10,$1e,$10,$10,$10 ; 'F'
        dc.b $0e,$11,$10,$17,$11,$11,$0f ; 'G'
        dc.b $11,$11,$11,$1f,$11,$11,$11 ; 'H'
        dc.b $0e,$04,$04,$04,$04,$04,$0e ; 'I'
        dc.b $07,$02,$02,$02,$02,$12,$0c ; 'J'
        dc.b $11,$12,$14,$18,$14,$12,$11 ; 'K'
        dc.b $10,$10,$10,$10,$10,$10,$1f ; 'L'
        dc.b $11,$1b,$15,$15,$11,$11,$11 ; 'M'
        dc.b $11,$19,$15,$13,$11,$11,$11 ; 'N'
        dc.b $0e,$11,$11,$11,$11,$11,$0e ; 'O'
        dc.b $1e,$11,$11,$1e,$10,$10,$10 ; 'P'
        dc.b $0e,$11,$11,$11,$15,$12,$0d ; 'Q'
        dc.b $1e,$11,$11,$1e,$14,$12,$11 ; 'R'
        dc.b $0f,$10,$10,$0e,$01,$01,$1e ; 'S'
        dc.b $1f,$04,$04,$04,$04,$04,$04 ; 'T'
        dc.b $11,$11,$11,$11,$11,$11,$0e ; 'U'
        dc.b $11,$11,$11,$11,$11,$0a,$04 ; 'V'
        dc.b $11,$11,$11,$15,$15,$1b,$11 ; 'W'
        dc.b $11,$11,$0a,$04,$0a,$11,$11 ; 'X'
        dc.b $11,$11,$0a,$04,$04,$04,$04 ; 'Y'
        dc.b $1f,$01,$02,$04,$08,$10,$1f ; 'Z'
        even

txt_title:      dc.b "AURA3D CINEMATIC",0
txt_keys:       dc.b "SPC KAM +/- OKNO ESC",0
txt_sh0:        dc.b "CAM 1/4 CRUISER FLYBY",0
txt_sh1:        dc.b "CAM 2/4 VIPER CHASE CAM",0
txt_sh2:        dc.b "CAM 3/4 ENEMY CHASE CAM",0
txt_sh3:        dc.b "CAM 4/4 BATTLE PANORAMA",0
        even
shot_name_ptrs:
        dc.l txt_sh0,txt_sh1,txt_sh2,txt_sh3

txt_n0:         dc.b "SECTOR DURIUS ENGAGED",0
txt_n1:         dc.b "ARTEMIS: PLASMA SALVO",0
txt_n2:         dc.b "ALPHA: INTERCEPTING",0
txt_n3:         dc.b "ALERT: ENEMY JUMP IN",0
txt_n4:         dc.b "SHIELDS AT 80 PERCENT",0
txt_n5:         dc.b "BOMBERS ON PORT FLANK",0
txt_n6:         dc.b "ALL GUNS OPEN FIRE",0
txt_n7:         dc.b "HOLD BATTLE FORMATION",0
        even
narr_msg_ptrs:
        dc.l txt_n0,txt_n1,txt_n2,txt_n3,txt_n4,txt_n5,txt_n6,txt_n7

        section fastram_data,data
        cnop    0,4
disp_bpl1:      dc.l 0
disp_bpl2:      dc.l 0
disp_bpl3:      dc.l 0
disp_bpl4:      dc.l 0
disp_bpl5:      dc.l 0
disp_bpl6:      dc.l 0
disp_bpl7:      dc.l 0
disp_bpl8:      dc.l 0
draw_bpl1:      dc.l 0
draw_bpl2:      dc.l 0
draw_bpl3:      dc.l 0
draw_bpl4:      dc.l 0
draw_bpl5:      dc.l 0
draw_bpl6:      dc.l 0
draw_bpl7:      dc.l 0
draw_bpl8:      dc.l 0

cam_ox:         dc.w 0
cam_oy:         dc.w 0
cam_oz:         dc.w 0
cam_sin:        dc.w 0
cam_cos:        dc.w 256
cam_x:          dc.l 0
cam_y:          dc.l 0
cam_z:          dc.l 0
cam_yaw:        dc.w 0
cam_pitch:      dc.w 0
user_yaw:       dc.w 0
user_pitch:     dc.w 0
user_zoom:      dc.w 0

demo_timer:         dc.w 0
demo_narr_idx:      dc.w 0
demo_time_base:     dc.l 0
demo_shot_offset:   dc.l 0
demo_shot_idx:      dc.w 0
demo_shot_override: dc.w 0
demo_fps_timer:     dc.l 0
demo_fps_frames:    dc.w 0
demo_frame_cnt:     dc.w 0
demo_fps_val:       dc.w 0
demo_space_prev:    dc.b 0
demo_last_key:      dc.b 0
demo_last_sdr:      dc.b 0
demo_hud_dirty:     dc.b 2
        even
txt_fps_buf:        dc.b "FPS 00",0
        even
demo_beam_buf:      ds.l 6

        section chip_mod,data_c
        cnop    0,4
mod_data:       incbin "demo_tune.mod"

        section fastram_bss,bss_p
        cnop    0,16
chunky_buf:     ds.b 640*480
