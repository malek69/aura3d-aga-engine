; ============================================================================
; AURA-3D AGA ENGINE v2.0 — 4-AKTOWY POKAZ SILNIKA 640x480 NON-INTERLACED
; 16-bit Z-Buffer + 64x64 UV Texture Mapping + 128 Gwiazd 3D + ProTracker .MOD
; ============================================================================
    machine 68040
    section code,code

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
    bsr.w   pt_init
    move.w  #$820f,$dff096
    bsr.w   pt_init

    clr.w   cam_ox
    clr.w   cam_oy
    move.w  #-250,cam_oz
    move.w  #0,cam_sin
    move.w  #256,cam_cos
    clr.l   vbl_tick

mainloop:
    bsr.w   clear_chunky
    bsr.w   clear_zbuffer_v2

    move.l  vbl_tick,d7
    move.w  d7,d0
    asr.w   #8,d0
    and.w   #3,d0                   ; 4 akty po 256 klatek (~5s kazdy)
    beq.w   .act0_trefoil
    cmp.w   #1,d0
    beq.w   .act1_fighter
    cmp.w   #2,d0
    beq.w   .act2_reactor

    ; === AKT 4: Węzeł Trefoil + Orbitujący Rdzeń Plazmowy (Z-Buffer!) ===
    move.w  d7,d0
    move.w  d7,d1
    add.w   d1,d1
    move.w  d7,d2
    neg.w   d2
    bsr.w   build_rot_matrix_3d

    lea     trefoil3d_verts(pc),a0
    lea     v2_proj_buf,a1
    move.w  #trefoil3d_vert_count,d7
    moveq   #0,d4
    moveq   #0,d5
    move.w  #250,d6
    bsr.w   transform_and_project_verts

    lea     trefoil3d_uv_mesh(pc),a0
    lea     v2_proj_buf,a1
    lea     uv_tex_bank,a2
    bsr.w   draw_mesh_v2
    bsr.w   draw_orbiting_cores
    bra.w   .draw_stars

.act0_trefoil:
    ; === AKT 1: Tytanowo-Złoty Węzeł Trefoil 3D (672 trójkąty) ===
    move.w  d7,d0
    add.w   d0,d0
    move.w  d7,d1
    move.w  d7,d2
    asr.w   #1,d2
    bsr.w   build_rot_matrix_3d

    lea     trefoil3d_verts(pc),a0
    lea     v2_proj_buf,a1
    move.w  #trefoil3d_vert_count,d7
    moveq   #0,d4
    moveq   #0,d5
    move.w  #250,d6
    bsr.w   transform_and_project_verts

    lea     trefoil3d_uv_mesh(pc),a0
    lea     v2_proj_buf,a1
    lea     uv_tex_bank,a2
    bsr.w   draw_mesh_v2
    bra.w   .draw_stars

.act1_fighter:
    ; === AKT 2: Myśliwiec Bojowy Aether Falcon 3D ===
    move.w  d7,d0
    add.w   d0,d0
    lea     sin_tab,a2
    move.w  d7,d1
    add.w   d1,d1
    and.w   #$ff,d1
    move.w  (a2,d1.w*2),d1
    asr.w   #4,d1                   ; plynne pochylanie dziobu (pitch)
    move.w  64(a2,d1.w*2),d2
    asr.w   #3,d2                   ; przechyl na skrzydlo (roll)
    bsr.w   build_rot_matrix_3d

    lea     fighter3d_verts(pc),a0
    lea     v2_proj_buf,a1
    move.w  #fighter3d_vert_count,d7
    moveq   #0,d4
    moveq   #0,d5
    move.w  #-35,d6
    bsr.w   transform_and_project_verts

    lea     fighter3d_uv_mesh(pc),a0
    lea     v2_proj_buf,a1
    lea     uv_tex_bank,a2
    bsr.w   draw_mesh_v2
    bra.w   .draw_stars

.act2_reactor:
    ; === AKT 3: Pierścień Reaktora 3D + 2 Orbitujące Rdzenie (Z-Buffer!) ===
    move.w  d7,d0
    move.w  d7,d1
    add.w   d1,d1
    move.w  d7,d2
    asr.w   #1,d2
    bsr.w   build_rot_matrix_3d

    lea     torus3d_verts(pc),a0
    lea     v2_proj_buf,a1
    move.w  #torus3d_vert_count,d7
    moveq   #0,d4
    moveq   #0,d5
    move.w  #250,d6
    bsr.w   transform_and_project_verts

    lea     torus3d_uv_mesh(pc),a0
    lea     v2_proj_buf,a1
    lea     uv_tex_bank,a2
    bsr.w   draw_mesh_v2
    bsr.w   draw_orbiting_cores

.draw_stars:
    bsr.w   render_starfield_640x480

.present:
    move.b  #1,swap_ready
    bsr.w   c2p_640x480_to_aga
    bsr.w   wait_vbl

    btst    #6,CIAAPRA
    beq.s   shutdown
    move.b  $bfec01,d0
    not.b   d0
    ror.b   #1,d0
    cmp.b   #$45,d0
    bne.w   mainloop

shutdown:
    move.w  #$000f,$dff096
    moveq   #IPC_ST_OK,d0
    moveq   #0,d1
    move.w  vbl_tick+2,d2
    bsr.w   vec_ipc_commit_out
    bsr.w   sys_restore
exit_program:
    movem.l (sp)+,d0-a6
    moveq   #0,d0
    rts

; Dwa mniejsze rdzenie energetyczne krazace w 3D wokol glownego obiektu
draw_orbiting_cores:
    movem.l d0-d7/a0-a2,-(sp)
    move.l  vbl_tick,d7
    move.w  d7,d0
    lsl.w   #2,d0
    move.w  d0,d1
    move.w  d0,d2
    bsr.w   build_rot_matrix_3d

    lea     sin_tab,a2
    move.w  d7,d0
    mulu.w  #3,d0
    and.w   #$ff,d0
    move.w  (a2,d0.w*2),d4
    asr.w   #1,d4                   ; X = -128..+128
    move.w  64(a2,d0.w*2),d6
    asr.w   #1,d6                   ; Z = -128..+128 (przelatuje przed i za obiektem!)
    move.w  d4,d5
    asr.w   #2,d5

    lea     orb3d_verts(pc),a0
    lea     v2_proj_buf,a1
    move.w  #orb3d_vert_count,d7
    bsr.w   transform_and_project_verts

    lea     orb3d_uv_mesh(pc),a0
    lea     v2_proj_buf,a1
    lea     uv_tex_bank,a2
    bsr.w   draw_mesh_v2

    ; Drugi rdzen po przeciwnej stronie orbity
    neg.w   d4
    neg.w   d5
    neg.w   d6
    lea     orb3d_verts(pc),a0
    lea     v2_proj_buf,a1
    move.w  #orb3d_vert_count,d7
    bsr.w   transform_and_project_verts

    lea     orb3d_uv_mesh(pc),a0
    lea     v2_proj_buf,a1
    lea     uv_tex_bank,a2
    bsr.w   draw_mesh_v2
    movem.l (sp)+,d0-d7/a0-a2
    rts

; 128 gwiazd 3D w tle (rysuja sie tylko tam, gdzie Z-Buffer == $7fff)
render_starfield_640x480:
    movem.l d0-d7/a0-a3,-(sp)
    lea     star_coords,a0
    lea     chunky_buf,a1
    lea     zbuf_3d,a2
    move.l  vbl_tick,d7
    moveq   #127,d6
.st_lp:
    move.w  (a0)+,d0                ; sx (0..639)
    move.w  (a0)+,d1                ; sy (0..479)
    move.w  (a0)+,d2                ; predkosc (1..4)
    move.w  d7,d3
    mulu.w  d2,d3
    sub.w   d3,d0
    and.w   #511,d0
    add.w   #64,d0                  ; rozlozenie na 640px
    move.w  d1,d4
    mulu.w  #640,d4
    ext.l   d0
    add.l   d0,d4
    cmp.w   #$7fff,(a2,d4.l*2)      ; test Z-Bufora: nie rysuj na obiekcie 3D!
    bne.s   .st_nx
    moveq   #84,d5
    add.w   d2,d5
    add.w   d2,d5
    move.b  d5,(a1,d4.l)
.st_nx:
    dbf     d6,.st_lp
    movem.l (sp)+,d0-d7/a0-a3
    rts

    include "engine_ipc.i"
    include "gfx_engine.i"
    include "c2p_chunky.i"
    include "aura3d_v2.i"
    include "pt_player.i"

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

    include "aura_showcase_meshes.i"

    section rom_p,data_p
    cnop    0,4
uv_tex_bank:     incbin "uv_textures.bin"
    cnop    0,4
aga_pal256:      incbin "pal256.bin"
    cnop    0,4
; shade_lut_v2:    incbin "shade_lut_v2.bin"

    section sintab_p,data_p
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

star_coords:
    dc.w 0, 2, 1
    dc.w 73, 43, 2
    dc.w 146, 84, 3
    dc.w 219, 125, 4
    dc.w 292, 166, 1
    dc.w 365, 207, 2
    dc.w 438, 248, 3
    dc.w 511, 289, 4
    dc.w 72, 330, 1
    dc.w 145, 371, 2
    dc.w 218, 412, 3
    dc.w 291, 453, 4
    dc.w 364, 18, 1
    dc.w 437, 59, 2
    dc.w 510, 100, 3
    dc.w 71, 141, 4
    dc.w 144, 182, 1
    dc.w 217, 223, 2
    dc.w 290, 264, 3
    dc.w 363, 305, 4
    dc.w 436, 346, 1
    dc.w 509, 387, 2
    dc.w 70, 428, 3
    dc.w 143, 469, 4
    dc.w 216, 34, 1
    dc.w 289, 75, 2
    dc.w 362, 116, 3
    dc.w 435, 157, 4
    dc.w 508, 198, 1
    dc.w 69, 239, 2
    dc.w 142, 280, 3
    dc.w 215, 321, 4
    dc.w 288, 362, 1
    dc.w 361, 403, 2
    dc.w 434, 444, 3
    dc.w 507, 9, 4
    dc.w 68, 50, 1
    dc.w 141, 91, 2
    dc.w 214, 132, 3
    dc.w 287, 173, 4
    dc.w 360, 214, 1
    dc.w 433, 255, 2
    dc.w 506, 296, 3
    dc.w 67, 337, 4
    dc.w 140, 378, 1
    dc.w 213, 419, 2
    dc.w 286, 460, 3
    dc.w 359, 25, 4
    dc.w 432, 66, 1
    dc.w 505, 107, 2
    dc.w 66, 148, 3
    dc.w 139, 189, 4
    dc.w 212, 230, 1
    dc.w 285, 271, 2
    dc.w 358, 312, 3
    dc.w 431, 353, 4
    dc.w 504, 394, 1
    dc.w 65, 435, 2
    dc.w 138, 476, 3
    dc.w 211, 41, 4
    dc.w 284, 82, 1
    dc.w 357, 123, 2
    dc.w 430, 164, 3
    dc.w 503, 205, 4
    dc.w 64, 246, 1
    dc.w 137, 287, 2
    dc.w 210, 328, 3
    dc.w 283, 369, 4
    dc.w 356, 410, 1
    dc.w 429, 451, 2
    dc.w 502, 16, 3
    dc.w 63, 57, 4
    dc.w 136, 98, 1
    dc.w 209, 139, 2
    dc.w 282, 180, 3
    dc.w 355, 221, 4
    dc.w 428, 262, 1
    dc.w 501, 303, 2
    dc.w 62, 344, 3
    dc.w 135, 385, 4
    dc.w 208, 426, 1
    dc.w 281, 467, 2
    dc.w 354, 32, 3
    dc.w 427, 73, 4
    dc.w 500, 114, 1
    dc.w 61, 155, 2
    dc.w 134, 196, 3
    dc.w 207, 237, 4
    dc.w 280, 278, 1
    dc.w 353, 319, 2
    dc.w 426, 360, 3
    dc.w 499, 401, 4
    dc.w 60, 442, 1
    dc.w 133, 7, 2
    dc.w 206, 48, 3
    dc.w 279, 89, 4
    dc.w 352, 130, 1
    dc.w 425, 171, 2
    dc.w 498, 212, 3
    dc.w 59, 253, 4
    dc.w 132, 294, 1
    dc.w 205, 335, 2
    dc.w 278, 376, 3
    dc.w 351, 417, 4
    dc.w 424, 458, 1
    dc.w 497, 23, 2
    dc.w 58, 64, 3
    dc.w 131, 105, 4
    dc.w 204, 146, 1
    dc.w 277, 187, 2
    dc.w 350, 228, 3
    dc.w 423, 269, 4
    dc.w 496, 310, 1
    dc.w 57, 351, 2
    dc.w 130, 392, 3
    dc.w 203, 433, 4
    dc.w 276, 474, 1
    dc.w 349, 39, 2
    dc.w 422, 80, 3
    dc.w 495, 121, 4
    dc.w 56, 162, 1
    dc.w 129, 203, 2
    dc.w 202, 244, 3
    dc.w 275, 285, 4
    dc.w 348, 326, 1
    dc.w 421, 367, 2
    dc.w 494, 408, 3
    dc.w 55, 449, 4

    section fastram_data,data
    cnop    0,4
cam_ox:         dc.w 0
cam_oy:         dc.w 0
cam_oz:         dc.w -250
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

        section code,code
vbl_poll_kbd_lmb:
        rts
paula14_mix_frame:
        rts

    section chip_mod,data_c
    cnop    0,4
mod_data:    incbin "demo_tune.mod"

    section fastram_bss,bss_p
    cnop    0,16
chunky_buf:  ds.b 640*480
