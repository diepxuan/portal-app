/**
 * PortalScreens.generated.swift — TỰ SINH, KHÔNG SỬA TAY.
 *
 * Nguồn: scripts/gen_portal_meta.py đọc repo Portal (../portal).
 * Sinh lại: python3 scripts/gen_portal_meta.py
 *
 * Mỗi màn hình tương ứng một controller API V1 của Portal:
 *   route    = {module}.{kind}.{slug}  (khớp portal.route của menu)
 *   endpoint = /{module}/{kind}/{slug}
 *
 * Định dạng bảng (phân tách bằng \t, mỗi dòng một mục):
 *   SCREEN  route  endpoint  kind  idField  hasShow  hasDetails  writable  fields  filters
 *   FILTER  module key  nhãn        (module = "*" là mặc định toàn cục)
 *   OPTION  module key  value  nhãn
 *   FIELD   module key  nhãn        (module = "*" là mặc định toàn cục)
 *
 * kind: dict | vch | rpt | proc
 */

import Foundation

struct PortalFilterOption: Hashable {
    let value: String
    let label: String
}

struct PortalScreenMeta: Hashable {
    let route: String
    let endpoint: String
    let kind: String
    let idField: String?
    let hasShow: Bool
    let hasDetails: Bool
    let writable: Bool
    /// Thứ tự field của Resource (nếu Portal khai báo tường minh).
    let fields: [String]
    /// Các tham số lọc API chấp nhận (không gồm page/per_page/ma_cty).
    let filters: [String]

    var module: String { String(route.split(separator: ".").first ?? "") }
}


private let portalScreenTable = """
SCREEN	ca.dict.ardmkh	/ca/dict/ardmkh	dict	ma_kh	1	0	1	ma_kh,ten_kh,dia_chi,tel,fax,email,home_page,ma_so_thue,nguoi_gd,ma_ngh,ten_nh,cn_nh,so_tk_nh,tinh_tp_nh,tk,ma_tt,ma_httt,ma_httt_po,gh_no,han_ck,tl_ck,han_tt,ls_qh,ma_plkh1,ma_plkh2,ma_plkh3,ma_nhkh,ghi_chu,is_kh,is_ncc,is_nv,tinh_dt_nb,ksd	search
SCREEN	ca.dict.cadmku	/ca/dict/cadmku	dict	ma_ku	1	0	1	ma_ku,ten_ku,so_ku,ngay_vay,ngay_ky,ngay_dh,ngay_ngung,thoi_han,ma_hd,tai_san,ma_tscd,ten_tscd,ma_nh,ma_loai,nguyen_gia,ty_le_kh,so_kh_thang,gia_tri_ha,ngay_mua,ngay_sd,tai_khoan,khau_hao,chi_phi,chi_phi_pt,vay,tien,ma_nt,tien_nt,lai_suat,ls_qh,tra,tinh_theo,phuong_phap,ky_tt_goc,ky_tt_lai,dien_giai,ghi_chu,ksd	search
SCREEN	ca.dict.sidmngh	/ca/dict/sidmngh	dict	ma_ngh	1	0	1	ma_ngh,ten_ngh,ghi_chu,ksd	search
SCREEN	ca.dict.sidmnt	/ca/dict/sidmnt	dict	ma_nt	1	0	1	ma_nt,ten_nt,ksd	search
SCREEN	ca.dict.sidmtgnt	/ca/dict/sidmtgnt	dict	key	1	0	1	ma_nt,ngay_tg,ty_gia,key	search
SCREEN	ca.rpt.carpttmnh01	/ca/rpt/carpttmnh01	rpt		0	0	0		tk,ngay_ct1,ngay_ct2,ma_nt
SCREEN	ca.rpt.carpttmnh02	/ca/rpt/carpttmnh02	rpt		0	0	0		tk,ngay1,ngay2,ma_nt
SCREEN	ca.rpt.carpttmnh06	/ca/rpt/carpttmnh06	rpt		0	0	0		loai_nt,ma_nt,ngay_ct1,ngay_ct2,tk,ma_ku
SCREEN	ca.rpt.glrptbk01	/ca/rpt/glrptbk01	rpt		0	0	0		ngay_ct1,ngay_ct2,so_ct1,so_ct2,tk,no_co,tk_du,ma_kh,ma_nhkh,ma_bp,ma_phi,ma_hd,ma_ku,ma_spct,ma_lo,ma_ct,dien_giai,ma_nt
SCREEN	ca.rpt.glrptnkc03042008	/ca/rpt/glrptnkc03042008	rpt		0	0	0		tk_list,tkdu_list,ma_bp,ma_nt,ngay_ct1,ngay_ct2
SCREEN	ca.rpt.glrptnkc03042011	/ca/rpt/glrptnkc03042011	rpt		0	0	0		tk_list,tkdu_list,ma_bp,ma_nt,ngay_ct1,ngay_ct2
SCREEN	ca.vch.cavchca1	/ca/vch/cavchca1	vch	stt_rec	0	1	0	stt_rec0,tk,ten_tk,ps_no,ps_co,ps_no_nt,ps_co_nt,ty_gia_gs,ma_kh,ten_kh,du13,dien_giai,ma_bp,ten_bp,ma_phi,ten_phi,ma_hd,ten_hd,ma_spct,ma_lo,ma_ku	ngay_ct1,ngay_ct2,tk_list,tkdu_list,ma_bp,ma_nt
SCREEN	ca.vch.cavchca2	/ca/vch/cavchca2	vch	stt_rec	0	1	0	stt_rec0,tk,ten_tk,ps_no,ps_co,ps_no_nt,ps_co_nt,ty_gia_gs,ma_kh,ten_kh,du13,dien_giai,ma_bp,ten_bp,ma_phi,ten_phi,ma_hd,ten_hd,ma_spct,ma_lo,ma_ku	ngay_ct1,ngay_ct2,tk_list,tkdu_list,ma_bp,ma_nt
SCREEN	ca.vch.cavchca3	/ca/vch/cavchca3	vch	stt_rec	1	1	1	stt_rec0,tk,ten_tk,ps_no,ps_co,ps_no_nt,ps_co_nt,ty_gia_gs,ma_kh,ten_kh,du13,dien_giai,ma_bp,ten_bp,ma_phi,ten_phi,ma_hd,ten_hd,ma_spct,ma_lo,ma_ku	ngay_ct1,ngay_ct2,tk_list,tkdu_list,ma_bp,ma_nt
SCREEN	ca.vch.cavchca4	/ca/vch/cavchca4	vch	stt_rec	0	1	0	stt_rec0,tk,ten_tk,ps_no,ps_co,ps_no_nt,ps_co_nt,ty_gia_gs,ma_kh,ten_kh,du13,dien_giai,ma_bp,ten_bp,ma_phi,ten_phi,ma_hd,ten_hd,ma_spct,ma_lo,ma_ku	ngay_ct1,ngay_ct2,tk_list,tkdu_list,ma_bp,ma_nt
SCREEN	co.dict.codmbom	/co/dict/codmbom	dict	ma_spct	1	1	1	ma_spct,ma_vt,ten_vt,dvt,vt_chinh,so_luong,ten_spct,ngay1,ngay2,don_gia_luong,ghi_chu	search
SCREEN	co.dict.codmnhspct	/co/dict/codmnhspct	dict	ma_nhspct	1	0	1	ma_nhspct,ten_nhspct,cap,stt_nhom,nhom_me,ghi_chu,cong_sl,ksd	search,ma_nhspct
SCREEN	co.dict.codmpb	/co/dict/codmpb	dict	id	1	0	1	id,moduleid,stt,ten_bt,loai_pb,tk_pb,so_ct,tien_pb,tien_pb_nt,theo,spct,bp,tkdu,lo,hd,ksd	module_id
SCREEN	co.dict.codmspct189002	/co/dict/codmspct189002	dict	ma_spct	1	0	0	ma_spct,ten_spct,dvt,ma_nhspct,ten_nhspct,san_pham,ngay_kc,ngay_kt,du_toan,du_toan_nt,dv_tc,ghi_chu,ksd,cdate,cuser,ldate,luser	search,san_pham
SCREEN	co.dict.codmspct189005	/co/dict/codmspct189005	dict	ma_spct	1	0	0	ma_spct,ten_spct,dvt,ma_nhspct,ten_nhspct,san_pham,ngay_kc,ngay_kt,du_toan,du_toan_nt,dv_tc,ghi_chu,ksd,cdate,cuser,ldate,luser	search,san_pham
SCREEN	co.dict.codmspct	/co/dict/codmspct	dict	ma_spct	1	0	0	ma_spct,ten_spct,dvt,ma_nhspct,ten_nhspct,san_pham,ngay_kc,ngay_kt,du_toan,du_toan_nt,dv_tc,ghi_chu,ksd,cdate,cuser,ldate,luser	search,san_pham
SCREEN	co.dict.gldmkc	/co/dict/gldmkc	dict	id	1	0	1	id,moduleid,stt,ten_bt,tag,tk,tk_du,loai_kc,ten_loai,kc,bp,hd,spct,phi,lo,dt_ps,so_ct,stt_seq,ksd	moduleid
SCREEN	co.proc.codd1181011	/co/proc/codd1181011	proc		0	0	0		nam,thang,ma_spct,tk
SCREEN	co.proc.colk	/co/proc/colk	proc	thang	0	0	0	thang,nam,ma_spct,tk,tk_du,ps_no,ps_no_nt,ps_co,ps_co_nt	nam,thang,ma_spct,tk,tk_du
SCREEN	co.rpt.arrptbccn04	/co/rpt/arrptbccn04	rpt		0	0	0		ngay1,ngay2,tk,group,detail,ma_hd,ma_kh,ma_plkh1,ma_plkh2,ma_plkh3,ma_bp,ma_nvkd,ma_spct,ma_nt
SCREEN	co.rpt.corptctpbcptt176008	/co/rpt/corptctpbcptt176008	rpt		0	0	0		ma_bpsd,ma_cp,tk_pb,tk_cp,ma_phi,ma_spct,ngay1,ngay2
SCREEN	co.rpt.corptgt01	/co/rpt/corptgt01	rpt		0	0	0		ma_spct,tk154,ct_vt,ngay1,ngay2
SCREEN	co.rpt.corptgt02	/co/rpt/corptgt02	rpt		0	0	0		ma_s_p_c_t,tk154,ngay1,ngay2
SCREEN	co.rpt.corptgt03182502	/co/rpt/corptgt03182502	rpt		0	0	0		ngay1,ngay2,ma_spct
SCREEN	co.rpt.corptgt03182508	/co/rpt/corptgt03182508	rpt		0	0	0		ngay1,ngay2,ma_spct
SCREEN	co.rpt.corptgt03182511	/co/rpt/corptgt03182511	rpt		0	0	0		ngay1,ngay2,ma_spct
SCREEN	co.rpt.glrptbk01176002	/co/rpt/glrptbk01176002	rpt		0	0	0		ngay_ct1,ngay_ct2,so_ct1,so_ct2,tk,no_co,tk_du,ma_kh,ma_nhkh,ma_bp,ma_phi,ma_hd,ma_ku,ma_spct,ma_lo,ma_ct,dien_giai,ma_nt
SCREEN	co.rpt.glrptth01176005	/co/rpt/glrptth01176005	rpt		0	0	0		ngay_ct1,ngay_ct2,ma_ct,tk,tk_du,ma_plkh1,ma_plkh2,ma_plkh3,ma_kh,so_ct1,so_ct2,ma_nt,ma_hd,ma_phi,dien_giai,ma_bp,ma_spct,ma_lo
SCREEN	co.rpt.inrptbkn04	/co/rpt/inrptbkn04	rpt		0	0	0		ngay1,ngay2,soct1,soct2,loai_pn,ma_hd,ma_kh,ma_vt,ma_kho,ma_vitri,ma_bp,ma_nx,tk_vt,tk_du,ma_nhvt,ma_lo,ma_phi,ma_spct,ma_nt,dvt,grouptype,loai_gd
SCREEN	co.rpt.inrptbkx04	/co/rpt/inrptbkx04	rpt		0	0	0		ngay1,ngay2,grouptype,soct1,soct2,ma_kh,ma_hd,ma_kho,ma_spct,ma_bp,loai_px,loai_gd,ma_nt,ma_vt,ma_nhvt,tk_vt,tk_du,ma_lo,ma_phi,dvt
SCREEN	co.rpt.inrptthn01	/co/rpt/inrptthn01	rpt		0	0	0		ngay1,ngay2,ctu1,ctu2,ma_kh,ma_nhkh,ma_plkh1,ma_plkh2,ma_plkh3,loai_pn,loai_gd,ma_hd,ma_vt,ma_kho,ma_vitri,ma_bp,ma_spct,tk_vt,tk_du,nhom_vt,psdc,ma_nx,ma_lo,ma_phi,ma_nt,dvt
SCREEN	co.rpt.inrptthn02	/co/rpt/inrptthn02	rpt		0	0	0		ngay1,ngay2,ctu1,ctu2,group,detail,ma_kh,ma_nhkh,ma_plkh1,ma_plkh2,ma_plkh3,loai_pn,loai_gd,ma_hd,ma_vt,ma_kho,ma_vitri,ma_bp,ma_spct,tk_vt,tk_du,nhom_vt,psdc,ma_nx,ma_lo,ma_phi,ma_nt,dvt
SCREEN	co.rpt.inrptthx01	/co/rpt/inrptthx01	rpt		0	0	0		ngay1,ngay2,ctu1,ctu2,loai_px,ma_kh,ma_hd,ma_nx,ma_kho_xuat,ma_kho_nhap,ma_lo,ma_vt,nhom_vt,tk_vt,ma_bp,psdc,ma_nt,tk_du,ma_phi,ngoai_te,ma_spct,dvt
SCREEN	co.rpt.inrptthx02	/co/rpt/inrptthx02	rpt		0	0	0		ngay1,ngay2,ctu1,ctu2,loai_px,loai_gd,group,detail,ma_kh,ma_nhkh,ma_hd,ma_dangnx,ma_kho,ma_khon,ma_vitri,ma_vt,nhom_vt,tk_vt,ma_bp,psdc,ma_nt,tk_du,ma_lo,ma_phi,ngoai_te,ma_spct,dvt
SCREEN	co.vch.cocalcgia	/co/vch/cocalcgia	vch		0	0	0		
SCREEN	co.vch.codelpostcp2gl171511	/co/vch/codelpostcp2gl171511	vch		0	0	0		
SCREEN	co.vch.codmcptt171502	/co/vch/codmcptt171502	vch	ma_cty	0	0	0	ma_cty,ma_cptt,so_ct,ngay_ct,ten_cptt,dvt,so_luong,don_gia,ng_gia,gt_da_kh,gt_cl,ky_pb,so_ky,kh_ky,ngay_bdkh,ngay_tkh,kh_so_du,ngay_gt_cl,ngay_giam,tk_cptt,tk_cp,ma_bpsd,ma_spct,ma_phi,cong_suat,ksd,cdate,cuser,ldate,luser	ma_cptt,thoi_kh
SCREEN	co.vch.congungkhcptt171508	/co/vch/congungkhcptt171508	vch	ma_cty	0	0	0	ma_cty,ma_cptt,so_ct,ngay_ct,ten_cptt,dvt,so_luong,don_gia,ng_gia,gt_da_kh,gt_cl,ky_pb,so_ky,kh_ky,ngay_bdkh,ngay_tkh,kh_so_du,ngay_gt_cl,ngay_giam,tk_cptt,tk_cp,ma_bpsd,ma_spct,ma_phi,cong_suat,ksd,cdate,cuser,ldate,luser	ma_cptt
SCREEN	co.vch.copb	/co/vch/copb	vch	id	1	0	0	id,thang,nam,tk_nhan_pb,ten_tk,ma_spct,ten_spct,ma_bp,ten_bp,he_so,tien_nhan	module_id,nam
SCREEN	co.vch.copostcptt2gl171505	/co/vch/copostcptt2gl171505	vch		0	0	0		
SCREEN	co.vch.glpost2glkc	/co/vch/glpost2glkc	vch		0	0	0		
SCREEN	fa.dict.fadmbpsd	/fa/dict/fadmbpsd	dict	ma_bpsd	1	0	1	ma_cty,ma_bpsd,ten_bpsd,ksd,cdate,cuser,ldate,luser	search
SCREEN	fa.dict.fadmldts	/fa/dict/fadmldts	dict	ma_ldtg	1	0	1	ma_ldtg,ten_ldtg,tg,ksd	search
SCREEN	fa.dict.fadmnhts	/fa/dict/fadmnhts	dict	ma_nhts	1	0	1	ma_cty,ma_nhts,loai_nh,ten_nhts,ksd,cdate,cuser,ldate,luser	search
SCREEN	fa.dict.fadmnv	/fa/dict/fadmnv	dict	ma_nv	1	0	1	ma_nv,ten_nv,ksd	search
SCREEN	fa.rpt.farptbcpt10	/fa/rpt/farptbcpt10	rpt		0	0	0		ma_bpsd,ma_cc,ma_phi,ma_spct,tk_pb,tk_cp,ngay_ck,ngay_dk
SCREEN	fa.rpt.farptbcts01	/fa/rpt/farptbcts01	rpt		0	0	0		ma_ts,ma_ts_all,ngay
SCREEN	fa.rpt.farptbcts04	/fa/rpt/farptbcts04	rpt		0	0	0		ma_ts,ma_nhts1,ma_nhts2,ma_nhts3,ma_bpsd,ma_phi,ma_spct,group1,group2,group3,ngay_ck,ngay_dk
SCREEN	fa.rpt.farptbcts05	/fa/rpt/farptbcts05	rpt		0	0	0		ma_bpsd,ma_phi,ma_spct,ngay_ck,ngay_dk
SCREEN	fa.rpt.farptbcts06	/fa/rpt/farptbcts06	rpt		0	0	0		ma_bpsd,ma_phi,ma_spct,ngay_ck,ngay_dk
SCREEN	fa.rpt.farptbcts07	/fa/rpt/farptbcts07	rpt		0	0	0		ma_ts,ma_nhts1,ma_nhts2,ma_nhts3,ma_bpsd,ma_phi,ma_spct,group1,group2,group3,ngay_ck
SCREEN	fa.rpt.farptbcts08	/fa/rpt/farptbcts08	rpt		0	0	0		ma_tscd,ma_nhts,ma_bpsd,ngay1,ngay2
SCREEN	fa.rpt.farptbcts09	/fa/rpt/farptbcts09	rpt		0	0	0		ma_tscd,ma_cc,ma_bpsd,loai,ngay1,ngay2
SCREEN	fa.rpt.inrptbkn04	/fa/rpt/inrptbkn04	rpt		0	0	0		ngay1,ngay2,soct1,soct2,loai_pn,ma_hd,ma_kh,ma_vt,ma_kho,ma_vitri,ma_bp,ma_nx,tk_vt,tk_du,ma_nhvt,ma_lo,ma_phi,ma_spct,ma_nt,dvt,grouptype,loai_gd
SCREEN	fa.rpt.inrptbkx04	/fa/rpt/inrptbkx04	rpt		0	0	0		ngay1,ngay2,grouptype,soct1,soct2,ma_kh,ma_hd,ma_kho,ma_spct,ma_bp,loai_px,loai_gd,ma_nt,ma_vt,ma_nhvt,tk_vt,tk_du,ma_lo,ma_phi,dvt
SCREEN	fa.rpt.inrptthn01	/fa/rpt/inrptthn01	rpt		0	0	0		ngay1,ngay2,ctu1,ctu2,ma_kh,ma_nhkh,ma_plkh1,ma_plkh2,ma_plkh3,loai_pn,loai_gd,ma_hd,ma_vt,ma_kho,ma_vitri,ma_bp,ma_spct,tk_vt,tk_du,nhom_vt,psdc,ma_nx,ma_lo,ma_phi,ma_nt,dvt
SCREEN	fa.rpt.inrptthx01	/fa/rpt/inrptthx01	rpt		0	0	0		ngay1,ngay2,ctu1,ctu2,loai_px,ma_kh,ma_hd,ma_nx,ma_kho_xuat,ma_kho_nhap,ma_lo,ma_vt,nhom_vt,tk_vt,ma_bp,psdc,ma_nt,tk_du,ma_phi,ngoai_te,ma_spct,dvt
SCREEN	fa.vch.faadjustkhts	/fa/vch/faadjustkhts	vch	ma_ts	1	0	1	ma_cty,nam,thang,ma_ts,ma_ts_tgng,ma_bpsd,ma_phi,ma_spct,tk_kh,tk_cp,kh_n1,kh_n2,kh_n3,kh_n4,tang_giam,sua_kh,ngay	nam,thang,ma_ts
SCREEN	fa.vch.fabhcc	/fa/vch/fabhcc	vch	id	1	0	1	id,ma_cc,stt_rec,stt_rec0,so_ct,ngay_ct,ten_cc,dvt,so_luong,don_gia,ngay_giam,tk_cp,tk_cc,ma_bpsd,gt_da_kh,cdate,cuser,ldate,luser	search,ma_cc
SCREEN	fa.vch.facalcgia	/fa/vch/facalcgia	vch		0	0	0		
SCREEN	fa.vch.facalkhts	/fa/vch/facalkhts	vch		0	0	0		
SCREEN	fa.vch.fachuyents201017	/fa/vch/fachuyents201017	vch	key	1	0	1	key,ma_cty,ma_ts,ngay,loai_dt,is_dmts,ma_bpsd,ma_spct,ma_phi,tk_ts,tk_kh,tk_cp,cdate,cuser,ldate,luser	search,ma_ts
SCREEN	fa.vch.fadelcc2gl	/fa/vch/fadelcc2gl	vch		0	0	0		
SCREEN	fa.vch.fadelkhts	/fa/vch/fadelkhts	vch		0	0	0		
SCREEN	fa.vch.fadelts2gl	/fa/vch/fadelts2gl	vch		0	0	0		
SCREEN	fa.vch.fadgts	/fa/vch/fadgts	vch	key	1	0	1	key,ma_cty,ma_ts,ten_ts,ma_ts_tgng,dien_giai,tang_giam,ma_ldtg,so_ct,ngay_ct,ngay_tg,so_luong,st_kh,tl_kh,t_ng_gia,t_gt_kh,t_gt_cl,t_kh_th,sua_kh,is_giam,cdate,cuser,ldate,luser	search,ma_ts
SCREEN	fa.vch.fadmcc	/fa/vch/fadmcc	vch	stt_rec	1	0	1	stt_rec,ma_cc,so_ct,ngay_ct,ten_cc,dvt,so_luong,don_gia,ng_gia,gt_da_kh,gt_cl,so_ky,kh_ky,ngay_bdkh,ngay_gt_cl,tk_cc,tk_cp,ma_bpsd,ma_spct,ma_phi,tinh_kh,sua_kh	search,ma_cc
SCREEN	fa.vch.fadmts	/fa/vch/fadmts	vch	ma_ts	1	0	1	ma_ts,ten_ts,dvt,so_luong,nha_cc,nuoc_sx,nam_sx,ngay_dvsd,ma_bpsd,ma_spct,ma_phi,cong_suat,tai_khoan,ts,kh,cp,ksd	search
SCREEN	fa.vch.fagiamts	/fa/vch/fagiamts	vch	ma_ts	1	0	1	ma_cty,ma_ts,ten_ts,dvt,t_ng_gia,ngay_tang,ngay_bdkh,st_kh,so_luong,so_ct_giam,ngay_ct_giam,ngay_giam,ma_giam_ts,luser	search,ma_ts
SCREEN	fa.vch.fapostcc2gl	/fa/vch/fapostcc2gl	vch		0	0	0		
SCREEN	fa.vch.fapostts2gl	/fa/vch/fapostts2gl	vch		0	0	0		
SCREEN	fa.vch.fathoikhts	/fa/vch/fathoikhts	vch	key	1	0	1	key,ma_cty,ma_ts,ten_ts,ngay_dung_kh,ngay_kh_lai,dien_giai,cdate,cuser,ldate,luser	search,ma_ts
SCREEN	gl.dict.gldmkc	/gl/dict/gldmkc	dict	id	1	0	1	id,moduleid,stt,ten_bt,tag,tk,tk_du,loai_kc,ten_loai,kc,bp,hd,spct,phi,lo,dt_ps,so_ct,stt_seq,ksd	moduleid
SCREEN	gl.dict.gldmtk	/gl/dict/gldmtk	dict	tk	1	0	1	tk,ten_tk,ma_nt,tk_me,bac_tk,chi_tiet,tk_sc,tk_cn,ksd,pp_tinh_tggs_no,pp_tinh_tggs_co,kieu_sd,so_tk,ma_ngh,ten_ngh,tinh_tp	search
SCREEN	gl.dict.sidmbp	/gl/dict/sidmbp	dict	ma_bp	1	0	1	ma_bp,ten_bp,ksd	search
SCREEN	gl.dict.sidmphi179004	/gl/dict/sidmphi179004	dict	ma_phi	1	0	1	ma_phi,ten_phi,ksd	search
SCREEN	gl.dict.sidmphi901020	/gl/dict/sidmphi901020	dict	ma_phi	1	0	1	ma_phi,ten_phi,ksd	search
SCREEN	gl.dict.sidmphi	/gl/dict/sidmphi	dict	ma_phi	1	0	1	ma_phi,ten_phi,ksd	search
SCREEN	gl.proc.glcdtk	/gl/proc/glcdtk	proc	tk	1	0	0	tk,ten_tk,ma_nt,du_no,du_co,du_no_nt,du_co_nt	nam
SCREEN	gl.proc.gltransferglcdtk	/gl/proc/gltransferglcdtk	proc	current_year	0	0	1	current_year,new_year,transfer_date,min_year,max_year,ma_cty	current_year
SCREEN	gl.rpt.gldmctgs	/gl/rpt/gldmctgs	rpt	tag	1	0	1	tag,ma_cty,ma_ct,tk,ten_tk,ten_ctgs,so_hieu,ngay,stt,ksd	ma_ct
SCREEN	gl.rpt.glrptbcpt02	/gl/rpt/glrptbcpt02	rpt		0	0	0		tk,ma_nt,ngay1,ngay2
SCREEN	gl.rpt.glrptbcpt03	/gl/rpt/glrptbcpt03	rpt		0	0	0		ma__cty,loai,thang,nam,so_ky,mau
SCREEN	gl.rpt.glrptbcpt04	/gl/rpt/glrptbcpt04	rpt		0	0	0		nam,thang1,thang2,quy_thang,mau,ma_bp
SCREEN	gl.rpt.glrptbcpt05	/gl/rpt/glrptbcpt05	rpt		0	0	0		nam,tk,ma_phi,ma_bp,ma_spct,group1,group2,group3,group4,ngay1,ngay2
SCREEN	gl.rpt.glrptbcpt08	/gl/rpt/glrptbcpt08	rpt	tag	0	0	0	tag,ma_cty,ma_ct,tk,ten_tk,ten_ctgs,so_hieu,ngay,stt,ksd	ngay1,ngay2
SCREEN	gl.rpt.glrptbct01	/gl/rpt/glrptbct01	rpt		0	0	0		thue_suat,tk_thue,tk_du,ma_bp,mau_bc,ngay1,ngay2
SCREEN	gl.rpt.glrptbct02	/gl/rpt/glrptbct02	rpt		0	0	0		thue_suat,ngay1,ngay2,tk,tk_du
SCREEN	gl.rpt.glrptbct04	/gl/rpt/glrptbct04	rpt		0	0	0		ngay1,ngay2,mau
SCREEN	gl.rpt.glrptbct05	/gl/rpt/glrptbct05	rpt		0	0	0		mau,ngay1,ngay2
SCREEN	gl.rpt.glrptbct06	/gl/rpt/glrptbct06	rpt		0	0	0		mau,ngay1,ngay2
SCREEN	gl.rpt.glrptbctc01	/gl/rpt/glrptbctc01	rpt		0	0	0		tk,bac_tk,tk_sc,ma_nt,ngay_ct1,ngay_ct2
SCREEN	gl.rpt.glrptbctc02	/gl/rpt/glrptbctc02	rpt		0	0	0		qd_cdkt,chi_tieu_co_so_lieu,mau,dest,ngay
SCREEN	gl.rpt.glrptbctc03	/gl/rpt/glrptbctc03	rpt		0	0	0		qd_cdkt,mau,ma_bp,ma_nt,dest,ngay_ct01,ngay_ct02,ngay_ct1,ngay_ct2
SCREEN	gl.rpt.glrptbctc04	/gl/rpt/glrptbctc04	rpt	tag	0	0	0	tag,ma_cty,ma_ct,tk,ten_tk,ten_ctgs,so_hieu,ngay,stt,ksd	qd_cdkt,mau,ma_nt,ngay_ct01,ngay_ct02,ngay_ct1,ngay_ct2
SCREEN	gl.rpt.glrptbctccdtb02	/gl/rpt/glrptbctccdtb02	rpt	tag	0	0	0	tag,ma_cty,ma_ct,tk,ten_tk,ten_ctgs,so_hieu,ngay,stt,ksd	tk
SCREEN	gl.rpt.glrptbctccdtb03	/gl/rpt/glrptbctccdtb03	rpt	tag	0	0	0	tag,ma_cty,ma_ct,tk,ten_tk,ten_ctgs,so_hieu,ngay,stt,ksd	tk,bac,ngay1,ngay2
SCREEN	gl.rpt.glrptbctccdtf02	/gl/rpt/glrptbctccdtf02	rpt	tag	0	0	0	tag,ma_cty,ma_ct,tk,ten_tk,ten_ctgs,so_hieu,ngay,stt,ksd	tk,ma_spct
SCREEN	gl.rpt.glrptbctccdtf03a	/gl/rpt/glrptbctccdtf03a	rpt	tag	0	0	0	tag,ma_cty,ma_ct,tk,ten_tk,ten_ctgs,so_hieu,ngay,stt,ksd	tk_xl,tk_tb,tk_bt,tk_ql,tk_tv,tk_khac,ma_spct,ngay1,ngay2
SCREEN	gl.rpt.glrptbctccdtf03b	/gl/rpt/glrptbctccdtf03b	rpt	tag	0	0	0	tag,ma_cty,ma_ct,tk,ten_tk,ten_ctgs,so_hieu,ngay,stt,ksd	tk_xl,tk_tb,tk_bt,tk_ql,tk_tv,tk_khac,ma_spct,ngay1,ngay2
SCREEN	gl.rpt.glrptbctccdtf03c	/gl/rpt/glrptbctccdtf03c	rpt	tag	0	0	0	tag,ma_cty,ma_ct,tk,ten_tk,ten_ctgs,so_hieu,ngay,stt,ksd	tk,ngay1,ngay2
SCREEN	gl.rpt.glrptbctccdtf03d	/gl/rpt/glrptbctccdtf03d	rpt	tag	0	0	0	tag,ma_cty,ma_ct,tk,ten_tk,ten_ctgs,so_hieu,ngay,stt,ksd	tk,ngay1,ngay2
SCREEN	gl.rpt.glrptbk01	/gl/rpt/glrptbk01	rpt		0	0	0		ngay_ct1,ngay_ct2,so_ct1,so_ct2,tk,no_co,tk_du,ma_kh,ma_nhkh,ma_bp,ma_phi,ma_hd,ma_ku,ma_spct,ma_lo,ma_ct,dien_giai,ma_nt
SCREEN	gl.rpt.glrptctgs01	/gl/rpt/glrptctgs01	rpt		0	0	0		ngay_ct1,ngay_ct2
SCREEN	gl.rpt.glrptctgs02	/gl/rpt/glrptctgs02	rpt		0	0	0		ctu1,ctu2,ngay_ct1,ngay_ct2
SCREEN	gl.rpt.glrptctgs05	/gl/rpt/glrptctgs05	rpt	tag	0	0	0	tag,ma_cty,ma_ct,tk,ten_tk,ten_ctgs,so_hieu,ngay,stt,ksd	ma_ct,tk,tk_du,nhom_kh,ma_plkh1,ma_plkh2,ma_plkh3,ma_kh,so_ct1,so_ct2,so_lo1,so_lo2,ma_nt,ma_hd,ma_phi,dien_giai,ma_bp,ma_spct,ma_ku,ngay_ct1,ngay_ct2,ngay_lo1,ngay_lo2
SCREEN	gl.rpt.glrptf5bccn02	/gl/rpt/glrptf5bccn02	rpt		0	0	0		tk,ngay1,ngay2
SCREEN	gl.rpt.glrptf5bcpt04ct	/gl/rpt/glrptf5bcpt04ct	rpt		0	0	0		nam,thang1,thang2,tk,tk_du,no_co
SCREEN	gl.rpt.glrptf5bctc02	/gl/rpt/glrptf5bctc02	rpt		0	0	0		tk,ngay1,ngay2
SCREEN	gl.rpt.glrptf5bctc02ct	/gl/rpt/glrptf5bctc02ct	rpt		0	0	0		tk,ngay1,ngay2
SCREEN	gl.rpt.glrptf5bctc03ct	/gl/rpt/glrptf5bctc03ct	rpt		0	0	0		tk,tk_du,no_co,ngay1,ngay2
SCREEN	gl.rpt.glrptf5ctgs01	/gl/rpt/glrptf5ctgs01	rpt		0	0	0		ngay_lo,so_lo,tk,tk_du,ngay1,ngay2
SCREEN	gl.rpt.glrptf5ctgs02	/gl/rpt/glrptf5ctgs02	rpt		0	0	0		ngay1,ngay2,ngay_lo,so_lo
SCREEN	gl.rpt.glrptf5ctgs03	/gl/rpt/glrptf5ctgs03	rpt		0	0	0		ngay1,ngay2,ngay_lo,so_lo,tk,tk_du
SCREEN	gl.rpt.glrptf5nkc06	/gl/rpt/glrptf5nkc06	rpt		0	0	0		tk,tk_du,ngay_ct1,ngay_ct2,ma_nt
SCREEN	gl.rpt.glrptf5nkc07	/gl/rpt/glrptf5nkc07	rpt		0	0	0		tk,ngay_ct1,ngay_ct2,ma_nt
SCREEN	gl.rpt.glrptf5th01	/gl/rpt/glrptf5th01	rpt		0	0	0		ngay_ct1,ngay_ct2,ma_ct,tk,tk_du,ma_kh,ma_plkh1,ma_plkh2,ma_plkh3,so_ct1,so_ct2,ma_nt,ma_hd,ma_phi,dien_giai,ma_bp,ma_spct,ma_lo,no_co
SCREEN	gl.rpt.glrptnkc01all	/gl/rpt/glrptnkc01all	rpt	tag	0	0	0	tag,ma_cty,ma_ct,tk,ten_tk,ten_ctgs,so_hieu,ngay,stt,ksd	tk,ma_nt,stt_dong_nkc,ngay_ct1,ngay_ct2
SCREEN	gl.rpt.glrptnkc02	/gl/rpt/glrptnkc02	rpt		0	0	0		ma_nt,ngay_ct1,ngay_ct2
SCREEN	gl.rpt.glrptnkc03022508	/gl/rpt/glrptnkc03022508	rpt	tag	0	0	0	tag,ma_cty,ma_ct,tk,ten_tk,ten_ctgs,so_hieu,ngay,stt,ksd	tk_list,tkdu_list,ma_bp,ma_nt,ngay_ct1,ngay_ct2
SCREEN	gl.rpt.glrptnkc03022511	/gl/rpt/glrptnkc03022511	rpt	tag	0	0	0	tag,ma_cty,ma_ct,tk,ten_tk,ten_ctgs,so_hieu,ngay,stt,ksd	tk_list,tkdu_list,ma_bp,ma_nt,ngay_ct1,ngay_ct2
SCREEN	gl.rpt.glrptnkc04	/gl/rpt/glrptnkc04	rpt		0	0	0		ngay_ct1,ngay_ct2,ds_tk_pt,ds_tk_dt_hh,ds_tk_dt_tp,ds_tk_dt_dv,ma_nt
SCREEN	gl.rpt.glrptnkc05	/gl/rpt/glrptnkc05	rpt		0	0	0		ngay_ct1,ngay_ct2,ds_tk_pt,ds_tk_hh,ds_tk_nvl,ds_tk_khac,ma_nt
SCREEN	gl.rpt.glrptnkc06	/gl/rpt/glrptnkc06	rpt		0	0	0		tk,ma_nt,ma__nt,ngay_ct1,ngay_ct2
SCREEN	gl.rpt.glrptnkc07	/gl/rpt/glrptnkc07	rpt	tag	0	0	0	tag,ma_cty,ma_ct,tk,ten_tk,ten_ctgs,so_hieu,ngay,stt,ksd	tk,ma_nt
SCREEN	gl.rpt.glrptth01	/gl/rpt/glrptth01	rpt		0	0	0		ngay_ct1,ngay_ct2,ma_ct,tk,tk_du,ma_plkh1,ma_plkh2,ma_plkh3,ma_kh,so_ct1,so_ct2,ma_nt,ma_hd,ma_phi,dien_giai,ma_bp,ma_spct,ma_lo
SCREEN	gl.rpt.glrpttmbctc	/gl/rpt/glrpttmbctc	rpt		0	0	0		pMau
SCREEN	gl.vch.glbudget	/gl/vch/glbudget	vch	stt_rec	1	0	1		nam,tk,ma_tk
SCREEN	gl.vch.gldkctgs	/gl/vch/gldkctgs	vch		0	0	1		
SCREEN	gl.vch.glnb	/gl/vch/glnb	vch	stt_rec	1	0	1	ma_cty,ma_ct,stt_rec,so_ct,ngay_ct,ma_nt,ty_gia,tk,dien_giai,ps_co,ps_co_nt,ps_no,ps_no_nt,cdate,cuser,ldate,luser	search,stt_rec
SCREEN	gl.vch.glpost2glkc	/gl/vch/glpost2glkc	vch		0	0	0		
SCREEN	gl.vch.glvchgl1	/gl/vch/glvchgl1	vch	stt_rec	1	1	1	stt_rec,stt_rec0,tk,tk_cn,dien_giai,ps_no,ps_co,ma_nt,ma_kh,ten_kh,nh_dk,ma_ct,so_ct,ngay_ct,t_tien,t_thue_vao,t_thue_ra,t_tt	search,dien_giai,ma_bp,ma_hd,ma_kh,ma_lo,ma_phi,ma_spct,ngay_ct1,ngay_ct2,so_ct1,so_ct2,so_tien1,so_tien2,tk
SCREEN	in.dict.codmspct	/in/dict/codmspct	dict	ma_spct	1	0	0	ma_spct,ten_spct,dvt,ma_nhspct,ten_nhspct,san_pham,ngay_kc,ngay_kt,du_toan,du_toan_nt,dv_tc,ghi_chu,ksd,cdate,cuser,ldate,luser	search,san_pham
SCREEN	in.dict.fadmbpsd	/in/dict/fadmbpsd	dict	ma_bpsd	1	0	1	ma_cty,ma_bpsd,ten_bpsd,ksd,cdate,cuser,ldate,luser	search
SCREEN	in.dict.indmkho	/in/dict/indmkho	dict	ma_kho	1	0	1	ma_kho,ten_kho,dia_chi,dien_thoai,ksd	ma_kho
SCREEN	in.dict.indmlo	/in/dict/indmlo	dict	ma_lo	1	0	1	ma_lo,ten_lo,han_dung,trang_thai,ksd	search
SCREEN	in.dict.indmnhvt	/in/dict/indmnhvt	dict	ma_nhvt	1	0	1	ma_nhvt,ten_nhvt,cap,stt_nhom,nhom_me,cong_sl,tai_khoan,vt,dt,dtnb,gv,tl,ck,ksd	search
SCREEN	in.dict.indmvt	/in/dict/indmvt	dict	ma_vt	1	0	1	ma_vt,ten_vt,loai,part_no,dvt,quy_doi,dvt_ban,hs_dvtban,dvt_mua,hs_dvtmua,dvdg,ton_kho,gia_ton,sl_min,sl_max,tai_khoan,vt,dt,dtnb,gv,tl,ck,thue,ma_thue,tinh_gt,ts_nk,ts_gtgt,ts_xk,ts_ttdb,phan_nhom,ma_nhvt,ma_nhvat,kho,ma_kho,ma_vitri,co_ct,nha_sx,nha_pp,nuoc_sx,ghi_chu,ksd	search
SCREEN	in.dict.sidmct	/in/dict/sidmct	dict	ma_ct	1	0	1	ma_ct,phan_he,ten_ct,ma_ct_me,tai_khoan,no,co,ma_nt,so_lien,stt_nkc,stt_ntxt,vn_prefix,vn_sequence,ct_dc,loc_nsd,menuid,vv,spct,phi,bp,lo,ph,ct,sd,nxt,ksd	search,phan_he
SCREEN	in.dict.sidmhd	/in/dict/sidmhd	dict	ma_hd	1	0	1	ma_hd,so_hd,ma_nhhd,loai,ngay_hd,ngay_hh,ten_hd,ma_kh,noi_dung,ma_nt,tien,tien_nt,ksd	search,ma_hd
SCREEN	in.dict.sidmnhhd	/in/dict/sidmnhhd	dict	ma_nhhd	1	0	1	ma_nhhd,ten_nhhd,ksd	search
SCREEN	in.proc.incdfifo	/in/proc/incdfifo	proc	nam	0	0	0	nam,thang,so_ct,ngay_ct,ma_kho,ma_vt,ten_vt,dvt,so_luong,so_luong_qd,ma_nt,tien,tien_nt,ton_kho,tat_toan	nam,ma_kho,ma_vt,stt_rec_nt,stt_rec0
SCREEN	in.proc.incdvt	/in/proc/incdvt	proc		0	0	0		nam,ma_vt,ma_kho,ma_vitri,tk_vt
SCREEN	in.proc.intransferincdvt	/in/proc/intransferincdvt	proc	year	0	0	1	year,new_year,transfer_date,kho,ma_cty	year
SCREEN	in.rpt.dynamicreport	/in/rpt/dynamicreport	rpt	ma_kho	0	0	0	ma_kho,ma_vt,ten_vt,gia,gia_nt	ma_kho,ma_vt,ngay1,ngay2
SCREEN	in.rpt.inrptbk01	/in/rpt/inrptbk01	rpt	ma_kho	0	0	0	ma_kho,ma_vt,ten_vt,gia,gia_nt	nam,thang,ma_vt,ma_kho
SCREEN	in.rpt.inrptbkn04	/in/rpt/inrptbkn04	rpt		0	0	0		ngay1,ngay2,soct1,soct2,loai_pn,ma_hd,ma_kh,ma_vt,ma_kho,ma_vitri,ma_bp,ma_nx,tk_vt,tk_du,ma_nhvt,ma_lo,ma_phi,ma_spct,ma_nt,dvt,grouptype,loai_gd
SCREEN	in.rpt.inrptbkx04	/in/rpt/inrptbkx04	rpt		0	0	0		ngay1,ngay2,grouptype,soct1,soct2,ma_kh,ma_hd,ma_kho,ma_spct,ma_bp,loai_px,loai_gd,ma_nt,ma_vt,ma_nhvt,tk_vt,tk_du,ma_lo,ma_phi,dvt
SCREEN	in.rpt.inrptcd01	/in/rpt/inrptcd01	rpt	ma_kho	0	0	0	ma_kho,ma_vt,ten_vt,gia,gia_nt	loai_bc,ma_vt,tk_vt,ma_nhvt,ma_kho,ma_vitri,ma_plvt1,ma_plvt2,ma_plvt3,d_v_t,p_s_d_c,ngoai_te,ngay1,ngay2
SCREEN	in.rpt.inrptcd02	/in/rpt/inrptcd02	rpt	ma_kho	0	0	0	ma_kho,ma_vt,ten_vt,gia,gia_nt	ma_vt,ma_kho,ma_vitri,tk_vt,ma_nhvt,d_v_t,ngoai_te,dk_ck,ma_lo,qua_toi_thieu,qua_toi_da,ngay
SCREEN	in.rpt.inrptctvt01142002	/in/rpt/inrptctvt01142002	rpt		0	0	0		ngay1,ngay2,ma_vt,ma_kho,ma_vitri,mau_bc,dvt,tk_vt,ma_nt
SCREEN	in.rpt.inrptctvt01142029	/in/rpt/inrptctvt01142029	rpt		0	0	0		ngay1,ngay2,ma_vt,ma_kho,ma_vitri,mau_bc,dvt,tk_vt,ma_nt
SCREEN	in.rpt.inrptctvt01	/in/rpt/inrptctvt01	rpt		0	0	0		ngay1,ngay2,ma_vt,ma_kho,ma_vitri,mau_bc,dvt,tk_vt,ma_nt
SCREEN	in.rpt.inrptctvt02142005	/in/rpt/inrptctvt02142005	rpt		0	0	0		ngay1,ngay2,ma_vt,tk_vt,ma_nhvt,ma_kho,ma_vitri,dvt,psdc,ngoai_te,mau_bc,ma_nt
SCREEN	in.rpt.inrptctvt02142032	/in/rpt/inrptctvt02142032	rpt		0	0	0		ngay1,ngay2,ma_vt,tk_vt,ma_nhvt,ma_kho,ma_vitri,dvt,psdc,ngoai_te,mau_bc,ma_nt
SCREEN	in.rpt.inrptf5cd01	/in/rpt/inrptf5cd01	rpt		0	0	0		ma_vt,ma_kho,ma_vitri,ma_lo,tk_vt,ngay1,ngay2,nxt,psdc
SCREEN	in.rpt.inrptf5cd05	/in/rpt/inrptf5cd05	rpt		0	0	0		ma_vt,ma_kho,ma_vitri,tk_vt,ma_nhvt,ngay,ma_nt,dvt,ma_lo
SCREEN	in.rpt.inrptf5ct01	/in/rpt/inrptf5ct01	rpt		0	0	0		ngay1,ngay2,ma_vt,ma_kho,ma_khon,ma_vitri,ma_kh,ma_bp,ma_hd,tk_du,ma_ct,nxt,psdc,ma_nhkh,ma_dangnx,ma_nhvt,tk_vt,ma_spct,loai_gd
SCREEN	in.rpt.inrptf5thn02	/in/rpt/inrptf5thn02	rpt		0	0	0		ngay1,ngay2
SCREEN	in.rpt.inrptf5thx02	/in/rpt/inrptf5thx02	rpt		0	0	0		ngay1,ngay2,ctu1,ctu2,loai_px,group,detail,ma_kh,ma_nhkh,ma_hd,ma_dangnx,ma_kho,ma_khon,ma_vitri,ma_vt,nhom_vt,tk_vt,ma_spct,ma_bp,psdc,ma_nt,tk_du,ngoai_te,loai_gd
SCREEN	in.rpt.inrptthn01	/in/rpt/inrptthn01	rpt		0	0	0		ngay1,ngay2,ctu1,ctu2,ma_kh,ma_nhkh,ma_plkh1,ma_plkh2,ma_plkh3,loai_pn,loai_gd,ma_hd,ma_vt,ma_kho,ma_vitri,ma_bp,ma_spct,tk_vt,tk_du,nhom_vt,psdc,ma_nx,ma_lo,ma_phi,ma_nt,dvt
SCREEN	in.rpt.inrptthn02	/in/rpt/inrptthn02	rpt		0	0	0		ngay1,ngay2,ctu1,ctu2,group,detail,ma_kh,ma_nhkh,ma_plkh1,ma_plkh2,ma_plkh3,loai_pn,loai_gd,ma_hd,ma_vt,ma_kho,ma_vitri,ma_bp,ma_spct,tk_vt,tk_du,nhom_vt,psdc,ma_nx,ma_lo,ma_phi,ma_nt,dvt
SCREEN	in.rpt.inrptthx01	/in/rpt/inrptthx01	rpt		0	0	0		ngay1,ngay2,ctu1,ctu2,loai_px,ma_kh,ma_hd,ma_nx,ma_kho_xuat,ma_kho_nhap,ma_lo,ma_vt,nhom_vt,tk_vt,ma_bp,psdc,ma_nt,tk_du,ma_phi,ngoai_te,ma_spct,dvt
SCREEN	in.rpt.inrptthx02	/in/rpt/inrptthx02	rpt		0	0	0		ngay1,ngay2,ctu1,ctu2,loai_px,loai_gd,group,detail,ma_kh,ma_nhkh,ma_hd,ma_dangnx,ma_kho,ma_khon,ma_vitri,ma_vt,nhom_vt,tk_vt,ma_bp,psdc,ma_nt,tk_du,ma_lo,ma_phi,ngoai_te,ma_spct,dvt
SCREEN	in.vch.incalcgias	/in/vch/incalcgias	vch		0	0	0		
SCREEN	in.vch.incalgiabqdd	/in/vch/incalgiabqdd	vch		0	0	0		
SCREEN	in.vch.incalgiantxt	/in/vch/incalgiantxt	vch		0	0	0		
SCREEN	in.vch.incalgiatb	/in/vch/incalgiatb	vch		0	0	0		
SCREEN	in.vch.invchin1	/in/vch/invchin1	vch	stt_rec	1	1	0	stt_rec0,ma_vt,ten_vt,dvt,so_luong,gia,tien,stt_rec,ma_ct,so_ct,ngay_ct,ma_kh,ten_kh,dien_giai,t_so_luong,t_tien	search,ma_kh
SCREEN	in.vch.invchin2	/in/vch/invchin2	vch	stt_rec	1	1	0	stt_rec0,ma_vt,ten_vt,dvt,so_luong,gia,tien,stt_rec,ma_ct,so_ct,ngay_ct,ma_kh,ten_kh,dien_giai,t_so_luong,t_tien	search,ma_kh
SCREEN	in.vch.invchin3	/in/vch/invchin3	vch	stt_rec	1	1	1	stt_rec0,ma_vt,ten_vt,dvt,ma_khox,ten_khox,ma_khon,ten_khon,so_luong,gia,tien,tk_no,tk_vt,stt_rec,ma_ct,so_ct,ngay_ct,ma_kh,ten_kh,dien_giai,t_so_luong,t_tien	search,dien_giai,ma_bp,ma_gd,ma_hd,ma_kh,ma_khon,ma_khox,ma_lo,ma_phi,ma_spct,ma_vt,ngay_ct1,ngay_ct2,nguoi_gd,so_ct1,so_ct2,so_tien1,so_tien2,tk_no,tk_vt
SCREEN	in.vch.invchin5	/in/vch/invchin5	vch	stt_rec	1	1	0	stt_rec0,ma_vt,ten_vt,dvt,so_luong,gia,tien,stt_rec,ma_ct,so_ct,ngay_ct,ma_kh,ten_kh,dien_giai,t_so_luong,t_tien	search,ma_kh
SCREEN	in.vch.invchin6	/in/vch/invchin6	vch	stt_rec	1	1	0	stt_rec0,ma_vt,ten_vt,dvt,so_luong,gia,tien,stt_rec,ma_ct,so_ct,ngay_ct,ma_kh,ten_kh,dien_giai,t_so_luong,t_tien	search,ma_kh
SCREEN	po.dict.ardmkh	/po/dict/ardmkh	dict	ma_kh	1	0	1	ma_kh,ten_kh,dia_chi,tel,fax,email,home_page,ma_so_thue,nguoi_gd,ma_ngh,ten_nh,cn_nh,so_tk_nh,tinh_tp_nh,tk,ma_tt,ma_httt,ma_httt_po,gh_no,han_ck,tl_ck,han_tt,ls_qh,ma_plkh1,ma_plkh2,ma_plkh3,ma_nhkh,ghi_chu,is_kh,is_ncc,is_nv,tinh_dt_nb,ksd	search
SCREEN	po.dict.ardmplkh	/po/dict/ardmplkh	dict	key	1	0	1	ma_plkh,ten_plkh,loai,key,ksd,cdate,cuser,ldate,luser	search,loai
SCREEN	po.dict.podmcp	/po/dict/podmcp	dict	ma_cp	1	0	1	ma_cp,ten_cp,tt_pb,ksd	search
SCREEN	po.dict.podmgiamua	/po/dict/podmgiamua	dict	key	1	0	1	ma_vt,ten_vt,dvt,ngay_ad,ma_nt,gia_nt0,key	search,ma_nt
SCREEN	po.dict.podmhttt	/po/dict/podmhttt	dict	ma_httt	1	0	1	ma_httt,ten_httt,tk,tk_thue_gtgt_ban,tk_thue_gtgt_mua,ksd	search
SCREEN	po.dict.sidmbp	/po/dict/sidmbp	dict	ma_bp	1	0	1	ma_bp,ten_bp,ksd	search
SCREEN	po.dict.sidmct	/po/dict/sidmct	dict	ma_ct	1	0	1	ma_ct,phan_he,ten_ct,ma_ct_me,tai_khoan,no,co,ma_nt,so_lien,stt_nkc,stt_ntxt,vn_prefix,vn_sequence,ct_dc,loc_nsd,menuid,vv,spct,phi,bp,lo,ph,ct,sd,nxt,ksd	search,phan_he
SCREEN	po.dict.sidmhd	/po/dict/sidmhd	dict	ma_hd	1	0	1	ma_hd,so_hd,ma_nhhd,loai,ngay_hd,ngay_hh,ten_hd,ma_kh,noi_dung,ma_nt,tien,tien_nt,ksd	search,ma_hd
SCREEN	po.dict.sidmnhhd	/po/dict/sidmnhhd	dict	ma_nhhd	1	0	1	ma_nhhd,ten_nhhd,ksd	search
SCREEN	po.proc.arcdkh	/po/proc/arcdkh	proc		0	0	0		nam,tk,ma_kh,ma_hd,ma_bp,ma_spct,loai
SCREEN	po.rpt.aprptbk01	/po/rpt/aprptbk01	rpt		0	0	0		
SCREEN	po.rpt.arrptbccn01a103014	/po/rpt/arrptbccn01a103014	rpt		0	0	0		tk,ma_kh,ma_nt,ngay1,ngay2
SCREEN	po.rpt.arrptbccn01a103027	/po/rpt/arrptbccn01a103027	rpt		0	0	0		tk,ma_kh,ma_nt,ngay1,ngay2
SCREEN	po.rpt.arrptbccn02	/po/rpt/arrptbccn02	rpt		0	0	0		ngay1,ngay2,tk,ma_kh,ma_plkh1,ma_plkh2,ma_plkh3,ma_nt,group1,group2,group3
SCREEN	po.rpt.arrptbccn03103020	/po/rpt/arrptbccn03103020	rpt		0	0	0		ngay1,ngay2,ma_nt
SCREEN	po.rpt.arrptbccn03103044	/po/rpt/arrptbccn03103044	rpt		0	0	0		ngay1,ngay2,ma_nt
SCREEN	po.rpt.arrptbccn03103047	/po/rpt/arrptbccn03103047	rpt		0	0	0		ngay1,ngay2,ma_nt
SCREEN	po.rpt.arrptbccn04	/po/rpt/arrptbccn04	rpt		0	0	0		ngay1,ngay2,tk,group,detail,ma_hd,ma_kh,ma_plkh1,ma_plkh2,ma_plkh3,ma_bp,ma_nvkd,ma_spct,ma_nt
SCREEN	po.rpt.arrptbccn05103026	/po/rpt/arrptbccn05103026	rpt		0	0	0		ngay1,ngay2,tk,ma_kh,ma_nt
SCREEN	po.rpt.arrptbccn05103050	/po/rpt/arrptbccn05103050	rpt		0	0	0		ngay1,ngay2,tk,ma_kh,ma_nt
SCREEN	po.rpt.glrptnkc05	/po/rpt/glrptnkc05	rpt		0	0	0		ngay_ct1,ngay_ct2,ds_tk_pt,ds_tk_hh,ds_tk_nvl,ds_tk_khac,ma_nt
SCREEN	po.rpt.porptbcpt03	/po/rpt/porptbcpt03	rpt		0	0	0		tra_lai,ngay1,ngay2,ma_kh,ma_nhkh,ma_plkh1,ma_plkh2,ma_plkh3,ma_hd,ma_nhhd,ma_htt,ma_tt,ma_kho,ma_vitri,ma_lo,ma_phi,ma_vt,ma_nhvt,ma_plvt1,ma_plvt2,ma_plvt3,ma_spct,ma_nt,group,detail
SCREEN	po.rpt.porptbk01	/po/rpt/porptbk01	rpt		0	0	0		trang_thai,soct1,soct2,ma_kh,ma_nhkh,ma_vt,ma_nhvt,ma_kho,ma_vitri,ma_nvkd,ma_nt,ma_hd,ma_plkh1,ma_plkh2,ma_plkh3,ma_ct,ma_lo,ma_httt,ma_tt,ma_bp,ma_spct,ma_plvt1,ma_plvt2,ma_plvt3,ma_nhhd,ma_phi,ngay1,ngay2
SCREEN	po.rpt.porptbk02	/po/rpt/porptbk02	rpt		0	0	0		trang_thai,ma_kh,ma_nhkh,ma_vt,ma_nhvt,ma_kho,ma_bp,ma_nt,ma_hd,soct1,soct2,ma_plkh1,ma_plkh2,ma_plkh3,group_type,ma_ct,ma_nhhd,ma_plvt1,ma_plvt2,ma_plvt3,ma_vitri,ma_lo,ma_httt,ma_tt,ma_spct,ma_phi,ngay1,ngay2
SCREEN	po.rpt.porptbk03	/po/rpt/porptbk03	rpt		0	0	0		ma_kh,ma_nhkh,ma_vt,ma_nhvt,ma_kho,ma_bp,ma_nt,ma_hd,soct1,soct2,ma_plkh1,ma_plkh2,ma_plkh3,group_type,grouptype,ma_nhhd,ma_plvt1,ma_plvt2,ma_plvt3,ma_vitri,ma_lo,ma_httt,ma_tt,ma_spct,ma_phi,ngay1,ngay2
SCREEN	po.rpt.porptf5th02	/po/rpt/porptf5th02	rpt		0	0	0		thang,nam,so_ky,loai,ma_ct,ma_nt,ma_vt
SCREEN	po.rpt.porptf5th0	/po/rpt/porptf5th0	rpt		0	0	0		ngay1,ngay2,ma_ct,ma_kh,ma_nhkh,ma_plkh1,ma_plkh2,ma_plkh3,ma_vt,ma_nhvt,tk_vt,ma_plvt1,ma_plvt2,ma_plvt3,ma_kho,ma__bp,ma__nvkd,ma__hd,ma_nhhd,ma__httt,ma_vitri,ma_nt,trang_thai,ma__t_t
SCREEN	po.rpt.porptth01	/po/rpt/porptth01	rpt		0	0	0		ma_kh,ma_nhkh,ma_plkh1,ma_plkh2,ma_plkh3,ma_hd,ma_kho,ma_vitri,ma_vt,ma_nhvt,ma_nt,ma_ct,trang_thai,ma_nhhd,ma_plvt1,ma_plvt2,ma_plvt3,ma_lo,ma_phi,ma_httt,ma_tt,ma_spct,ngay1,ngay2
SCREEN	po.rpt.porptth02	/po/rpt/porptth02	rpt		0	0	0		loai,ma_ct,thang,nam,so_ky,ma_nt,is_nt
SCREEN	po.rpt.porptth03	/po/rpt/porptth03	rpt		0	0	0		ma_kh,ma_nhkh,ma_plkh1,ma_plkh2,ma_plkh3,ma_hd,ma_kho,ma_vitri,ma_vt,ma_nhvt,ma_nt,ma_nhhd,ma_plvt1,ma_plvt2,ma_plvt3,ma_lo,ma_phi,ma_httt,ma_tt,ma_spct,soct1,soct2,ngay1,ngay2
SCREEN	po.vch.apvchap4	/po/vch/apvchap4	vch	stt_rec	1	1	0	stt_rec0,tk,tk_cn,ma_kh,dien_giai,ps_no,ps_co,stt_rec,ma_ct,so_ct,ngay_ct,ma_nt,t_tien,trang_thai	search,ma_kh
SCREEN	po.vch.potain	/po/vch/potain	vch	stt_rec	1	0	1	key,stt_rec,stt_rec0,ma_ct,ma_bp,ngay_ct,so_seri_mhd,ngay_ct0,so_ct,so_ct0,so_seri0,mau_bc,ma_kh,ten_kh,dia_chi,ma_so_thue,ma_vt,ten_vt,so_luong,gia_nt,tien_hang_nt,thue_nk_nt,thue_ttdb_nt,t_tien_nt,thue_suat,t_thue_nt,ma_nt,ty_gia,gia,tien_hang,thue_nk,thue_ttdb,t_tien,t_thue,tk_thue_no,tk_du,ghi_chu,ma_spct,ma_lo,vat_nk,stt_rec_pc	search
SCREEN	po.vch.povchpo1	/po/vch/povchpo1	vch	stt_rec	1	1	1		search,dien_giai,ma_bp,ma_hd,ma_kh,ma_kho,ma_phi,ma_spct,ma_vt,ngay_ct1,ngay_ct2,nguoi_gd,so_ct1,so_ct2,so_pdn,so_tien1,so_tien2
SCREEN	po.vch.povchpo3	/po/vch/povchpo3	vch	stt_rec	1	1	0		search,ma_kh
SCREEN	po.vch.povchpo4	/po/vch/povchpo4	vch	stt_rec	1	1	1	stt_rec0,ma_vt,ten_vt,dvt,ma_kho,so_luong,ma_nt,tien0,cp,ma_lo,ma_hd,ma_bp,ma_phi,ma_spct,so_pn,stt_rec,ma_ct,so_ct,so_hd,ngay_ct,ma_kh,ten_kh,dien_giai,t_tien,t_thue,t_tt	search,dien_giai,ma_bp,ma_hd,ma_httt,ma_kh,ma_kho,ma_lo,ma_phi,ma_spct,ma_vt,ngay_ct1,ngay_ct2,nguoi_gd,so_ct1,so_ct2,so_pn,so_tien1,so_tien2,tk_vt
SCREEN	po.vch.povchpo5	/po/vch/povchpo5	vch	stt_rec	1	1	1	stt_rec0,ma_vt,ten_vt,dvt,ma_kho,ton_kho,so_luong,gia,tien,ts_gtgt,thue_gtgt,ma_lo,ma_hd,ma_bp,ma_phi,ma_spct,so_pn,stt_rec,ma_ct,so_ct,so_hd,ngay_ct,ma_kh,ten_kh_vat,dien_giai,t_tien,t_thue,t_tt	search,dien_giai,ma_bp,ma_hd,ma_httt,ma_kh,ma_kho,ma_lo,ma_phi,ma_spct,ma_vt,ngay_ct1,ngay_ct2,nguoi_gd,so_ct1,so_ct2,so_tien1,so_tien2,tk_vt
SCREEN	po.vch.povchpo6	/po/vch/povchpo6	vch	stt_rec	1	1	0	stt_rec0,ma_vt,ten_vt,dvt,so_luong,gia,tien,thue_gtgt,stt_rec,ma_ct,ma_kh,ten_kh,so_hd,so_ct,ngay_ct,dien_giai,t_tien,t_thue,t_tt	search,ma_kh
SCREEN	po.vch.povchpo7	/po/vch/povchpo7	vch	stt_rec	1	1	0		search,ma_kh
SCREEN	si.vch.sibackupdata	/si/vch/sibackupdata	vch		0	0	0		
SCREEN	si.vch.sidmct	/si/vch/sidmct	vch	ma_ct	1	0	1	ma_ct,phan_he,ten_ct,ma_ct_me,tai_khoan,no,co,ma_nt,so_lien,stt_nkc,stt_ntxt,vn_prefix,vn_sequence,ct_dc,loc_nsd,menuid,vv,spct,phi,bp,lo,ph,ct,sd,nxt,ksd	search,phan_he
SCREEN	si.vch.siimexdata	/si/vch/siimexdata	vch		0	0	0		search,code_name
SCREEN	si.vch.siinfomationproduct	/si/vch/siinfomationproduct	vch		0	0	0		
SCREEN	si.vch.sireordervouchernumber	/si/vch/sireordervouchernumber	vch		0	0	0		ngay1,ngay2,language
SCREEN	si.vch.sirptlogct	/si/vch/sirptlogct	vch		0	0	0		search,ma_ct,action,date_from,date_to
SCREEN	si.vch.smffy	/si/vch/smffy	vch		0	0	0		
SCREEN	si.vch.smuserinfo902002	/si/vch/smuserinfo902002	vch		0	0	0		search
SCREEN	si.vch.smuserinfo902008	/si/vch/smuserinfo902008	vch		0	0	0		search
SCREEN	si.vch.smuserinfo	/si/vch/smuserinfo	vch		0	0	0		search
SCREEN	si.vch.website	/si/vch/website	vch	code	1	0	0	id,name,code,store_views	
SCREEN	so.dict.ardmkh	/so/dict/ardmkh	dict	ma_kh	1	0	1	ma_kh,ten_kh,dia_chi,tel,fax,email,home_page,ma_so_thue,nguoi_gd,ma_ngh,ten_nh,cn_nh,so_tk_nh,tinh_tp_nh,tk,ma_tt,ma_httt,ma_httt_po,gh_no,han_ck,tl_ck,han_tt,ls_qh,ma_plkh1,ma_plkh2,ma_plkh3,ma_nhkh,ghi_chu,is_kh,is_ncc,is_nv,tinh_dt_nb,ksd	search
SCREEN	so.dict.ardmnhkh	/so/dict/ardmnhkh	dict	ma_nhkh	1	0	1	ma_nhkh,ten_nhkh,ksd	search
SCREEN	so.dict.ardmplkh	/so/dict/ardmplkh	dict	key	1	0	1	ma_plkh,ten_plkh,loai,key,ksd,cdate,cuser,ldate,luser	search,loai
SCREEN	so.dict.sidmbp	/so/dict/sidmbp	dict	ma_bp	1	0	1	ma_bp,ten_bp,ksd	search
SCREEN	so.dict.sidmhd	/so/dict/sidmhd	dict	ma_hd	1	0	1	ma_hd,so_hd,ma_nhhd,loai,ngay_hd,ngay_hh,ten_hd,ma_kh,noi_dung,ma_nt,tien,tien_nt,ksd	search,ma_hd
SCREEN	so.dict.sidmnhhd	/so/dict/sidmnhhd	dict	ma_nhhd	1	0	1	ma_nhhd,ten_nhhd,ksd	search
SCREEN	so.dict.sodmgiaban	/so/dict/sodmgiaban	dict	key	1	0	1	key,ma_vt,ngay_ad,ma_nt,gia_nt2	
SCREEN	so.dict.sodmhttt	/so/dict/sodmhttt	dict	ma_httt	1	0	1	ma_httt,ten_httt,tk,tk_thue_gtgt_ban,tk_thue_gtgt_mua,ksd	search
SCREEN	so.dict.sodmnvkd	/so/dict/sodmnvkd	dict	ma_nvkd	1	0	1	ma_nvkd,ten_nvkd,ksd	search
SCREEN	so.dict.sodmts	/so/dict/sodmts	dict	ma_thue	1	0	1	ma_thue,ten_thue,ts_gtgt,tk_thue_co,kct,ksd	search
SCREEN	so.proc.arcdkh	/so/proc/arcdkh	proc		0	0	0		nam,tk,ma_kh,ma_hd,ma_bp,ma_spct,loai
SCREEN	so.rpt.arrptbccn01063038	/so/rpt/arrptbccn01063038	rpt		0	0	0		ngay1,ngay2,tk,ma_kh,ma_nt
SCREEN	so.rpt.arrptbccn01sl	/so/rpt/arrptbccn01sl	rpt		0	0	0		ngay1,ngay2,tk,ma_kh,ma_nt
SCREEN	so.rpt.arrptbccn01a063017	/so/rpt/arrptbccn01a063017	rpt		0	0	0		tk,ma_kh,ma_nt,ngay1,ngay2
SCREEN	so.rpt.arrptbccn01a063041	/so/rpt/arrptbccn01a063041	rpt		0	0	0		tk,ma_kh,ma_nt,ngay1,ngay2
SCREEN	so.rpt.arrptbccn01a	/so/rpt/arrptbccn01a	rpt		0	0	0		tk,ma_kh,ma_nt,ngay1,ngay2
SCREEN	so.rpt.arrptbccn02	/so/rpt/arrptbccn02	rpt		0	0	0		ngay1,ngay2,tk,ma_kh,ma_plkh1,ma_plkh2,ma_plkh3,ma_nt,group1,group2,group3
SCREEN	so.rpt.arrptbccn03063023	/so/rpt/arrptbccn03063023	rpt		0	0	0		ngay1,ngay2,ma_nt
SCREEN	so.rpt.arrptbccn03063044	/so/rpt/arrptbccn03063044	rpt		0	0	0		ngay1,ngay2,ma_nt
SCREEN	so.rpt.arrptbccn03063047	/so/rpt/arrptbccn03063047	rpt		0	0	0		ngay1,ngay2,ma_nt
SCREEN	so.rpt.arrptbccn03	/so/rpt/arrptbccn03	rpt		0	0	0		ngay1,ngay2,ma_nt
SCREEN	so.rpt.arrptbccn04	/so/rpt/arrptbccn04	rpt		0	0	0		ngay1,ngay2,tk,group,detail,ma_hd,ma_kh,ma_plkh1,ma_plkh2,ma_plkh3,ma_bp,ma_nvkd,ma_spct,ma_nt
SCREEN	so.rpt.arrptbccn05063026	/so/rpt/arrptbccn05063026	rpt		0	0	0		ngay1,ngay2,tk,ma_kh,ma_nt
SCREEN	so.rpt.arrptbccn05063050	/so/rpt/arrptbccn05063050	rpt		0	0	0		ngay1,ngay2,tk,ma_kh,ma_nt
SCREEN	so.rpt.arrptbk01	/so/rpt/arrptbk01	rpt		0	0	0		ma_kh,ma_vt,ma_nhvt,ma_kho,ma_lo,ma_bp,ma_hd,ma_phi,ma_spct,ma_nvkd,ma_nt,soct1,soct2,ma_plkh1,ma_plkh2,ma_plkh3,ngay1,ngay2
SCREEN	so.rpt.arrptf5bccn	/so/rpt/arrptf5bccn	rpt		0	0	0		tk,ma_kh,ngay1,ngay2,ma_nt
SCREEN	so.rpt.glrptnkc04	/so/rpt/glrptnkc04	rpt		0	0	0		ngay_ct1,ngay_ct2,ds_tk_pt,ds_tk_dt_hh,ds_tk_dt_tp,ds_tk_dt_dv,ma_nt
SCREEN	so.rpt.sorptbcpt03062020	/so/rpt/sorptbcpt03062020	rpt		0	0	0		ngay1,ngay2,ma_kh,ma_nhkh,ma_vt,ma_nhvt,ma_kho,ma_bp,ma_nvkd,ma_hd,ma_nhhd,ma_plkh1,ma_plkh2,ma_plkh3,ma_plvt1,ma_plvt2,ma_plvt3,khuyen_mai,tra_ck,hang_ban,tra_lai,ma_nt,tkcp_bh
SCREEN	so.rpt.sorptbcpt03062083	/so/rpt/sorptbcpt03062083	rpt		0	0	0		ngay1,ngay2,ma_kh,ma_nhkh,ma_vt,ma_nhvt,ma_kho,ma_bp,ma_nvkd,ma_hd,ma_nhhd,ma_plkh1,ma_plkh2,ma_plkh3,ma_plvt1,ma_plvt2,ma_plvt3,khuyen_mai,tra_ck,hang_ban,tra_lai,ma_nt,tkcp_bh
SCREEN	so.rpt.sorptbcpt04062023	/so/rpt/sorptbcpt04062023	rpt		0	0	0		ngay1,ngay2,ma_kh,ma_nhkh,ma_vt,ma_nhvt,ma_kho,ma_bp,ma_nvkd,ma_hd,ma_nhhd,ma_plvt1,ma_plvt2,ma_plvt3,khuyen_mai,tra_ck,hang_ban,tra_lai,ma_nt,ma_plkh1,ma_plkh2,ma_plkh3,ma_htt,ma_tt,ma_vitri,ma_lo,type
SCREEN	so.rpt.sorptbcpt04062086	/so/rpt/sorptbcpt04062086	rpt		0	0	0		ngay1,ngay2,ma_kh,ma_nhkh,ma_vt,ma_nhvt,ma_kho,ma_bp,ma_nvkd,ma_hd,ma_nhhd,ma_plvt1,ma_plvt2,ma_plvt3,khuyen_mai,tra_ck,hang_ban,tra_lai,ma_nt,ma_plkh1,ma_plkh2,ma_plkh3,ma_htt,ma_tt,ma_vitri,ma_lo,type
SCREEN	so.rpt.sorptbcpt06	/so/rpt/sorptbcpt06	rpt		0	0	0		detail,group,hang_ban,khuyen_mai,ma_bp,ma_hd,ma_htt,ma_kh,ma_kho,ma_nhhd,ma_nhkh,ma_nhvt,ma_nt,ma_nvkd,ma_plkh1,ma_plkh2,ma_plkh3,ma_plvt1,ma_plvt2,ma_plvt3,ma_vt,ngay1,ngay2,tra_ck,tra_lai
SCREEN	so.rpt.sorptbk01	/so/rpt/sorptbk01	rpt		0	0	0		ma_ct,trang_thai,ma_kh,ma_nhkh,ma_plkh1,ma_plkh2,ma_plkh3,ma_hd,ma_nhhd,ma_vt,ma_nhvt,ma_plvt1,ma_plvt2,ma_plvt3,ma_kho,ma_vitri,ma_lo,ma_httt,ma_tt,ma_bp,ma_nvkd,ma_spct,ma_nt,soct1,soct2,ngay1,ngay2
SCREEN	so.rpt.sorptbk02	/so/rpt/sorptbk02	rpt		0	0	0		ma_ct,trang_thai,ma_kh,ma_nhkh,ma_vt,ma_nhvt,ma_kho,ma_vitri,ma_lo,ma_httt,ma_tt,ma_bp,ma_nvkd,ma_spct,ma_nt,ma_hd,ma_nhhd,soct1,soct2,ma_plkh1,ma_plkh2,ma_plkh3,ma_plvt1,ma_plvt2,ma_plvt3,group_type,ngay1,ngay2
SCREEN	so.rpt.sorptf5bcpt03	/so/rpt/sorptf5bcpt03	rpt		0	0	0		ngay1,ngay2,ma_kh,ma_nhkh,ma_vt,ma_nhvt,ma_kho,ma_bp,ma_nvkd,ma_hd,ma_nhhd,ma_plkh1,ma_plkh2,ma_plkh3,ma_plvt1,ma_plvt2,ma_plvt3,khuyen_mai,tra_ck,hang_ban,tra_lai,ma_nt
SCREEN	so.rpt.sorptf5bcpt04	/so/rpt/sorptf5bcpt04	rpt		0	0	0		ma_kh,ma_nhkh,ma_vt,ma_nhvt,ma_kho,ma_bp,ma_nvkd,ma_hd,khuyen_mai,tra_ck,hang_ban,tra_lai,ngay1,ngay2
SCREEN	so.rpt.sorptf5bcpt06	/so/rpt/sorptf5bcpt06	rpt		0	0	0		ngay1,ngay2,ma_ct,ma_kh,ma_nhkh,ma_plkh1,ma_plkh2,ma_plkh3,ma_vt,ma_nhvt,tk_vt,ma_kho,ma_bp,ma_nvkd,ma_hd,ma_httt,khuyen_mai,tra_ck,hang_ban,tra_lai,ma_nt,dvt
SCREEN	so.rpt.sorptf5th02	/so/rpt/sorptf5th02	rpt		0	0	0		thang,nam,so_ky,loai,loai_ct,ma_nt,ma_vt
SCREEN	so.rpt.sorptf5th0	/so/rpt/sorptf5th0	rpt		0	0	0		ngay1,ngay2,ma_ct,ma_kh,ma_nhkh,ma_plkh1,ma_plkh2,ma_plkh3,ma_vt,ma_nhvt,tk_vt,ma_plvt1,ma_plvt2,ma_plvt3,ma_kho,ma__bp,ma__nvkd,ma__hd,ma_nhhd,ma__httt,hang_ban,khuyen_mai,tra_ck,tra_lai,ma_nt,dvt,ma_tt
SCREEN	so.rpt.sorptlailo062047	/so/rpt/sorptlailo062047	rpt		0	0	0		ma_hd,ma_kh,ngay1,ngay2
SCREEN	so.rpt.sorptlailo062089	/so/rpt/sorptlailo062089	rpt		0	0	0		ma_hd,ma_kh,ngay1,ngay2
SCREEN	so.rpt.sorptlailo	/so/rpt/sorptlailo	rpt		0	0	0		ma_hd,ma_kh,ngay1,ngay2
SCREEN	so.rpt.sorptlailohopdong	/so/rpt/sorptlailohopdong	rpt		0	0	0		ngay1,ngay2,ma_hd,ma_kh,tk_dt,tkdu_dt,psnc_dt,tk_cp,tkdu_cp,psnc_cp,tk_du__c_p,tk_du__d_t
SCREEN	so.rpt.sorptth01	/so/rpt/sorptth01	rpt		0	0	0		ma_kh,ma_nhkh,ma_plkh1,ma_plkh2,ma_plkh3,ma_plvt1,ma_plvt2,ma_plvt3,ma_hd,ma_nhhd,ma_kho,ma_vt,ma_nhvt,hang_ban,khuyen_mai,tra_ck,tra_lai,ma_nt,ma_ct,trang_thai,ma_lo,ma_vitri,ma_httt,ma_tt,ma_bp,ma_nvkd,ma_spct,ngay1,ngay2
SCREEN	so.rpt.sorptth02	/so/rpt/sorptth02	rpt		0	0	0		thang,nam,so_ky,loai,loai_ct,ma_nt,is_nt
SCREEN	so.vch.arvchar4	/so/vch/arvchar4	vch	stt_rec	1	1	0	stt_rec0,tk,ma_kh,dien_giai,ps_no,ps_co,stt_rec,ma_ct,so_ct,ngay_ct,ma_nt,t_tien,t_thue_vao,t_thue_ra	search,ma_kh
SCREEN	so.vch.sotaout	/so/vch/sotaout	vch	stt_rec	1	0	1	key,stt_rec,stt_rec0,ma_ct,ngay_ct,thang,nam,ngay_lct,so_ct,so_seri,so_seri_mhd,ma_kh,ten_kh,dia_chi,ma_so_thue,ma_vt,ten_vt,so_luong,gia,gia_nt,ma_nt,ty_gia,t_tien,t_tien_nt,ma_thue,thue_suat,t_thue,t_thue_nt,tk_thue,tk_du,ma_spct,ma_lo,ma_bp,ma_hd,ghi_chu	search
SCREEN	so.vch.sovchso1	/so/vch/sovchso1	vch	stt_rec	1	1	0	stt_rec0,ma_vt,ten_vt,dvt,so_luong,gia,tien,stt_rec,ma_ct,ma_kh,ten_kh,so_ct,so_hd,ngay_ct,dien_giai,t_tien,t_thue,t_tt	search,ma_kh
SCREEN	so.vch.sovchso3	/so/vch/sovchso3	vch	stt_rec	1	1	0		search,ma_kh
SCREEN	so.vch.sovchso4	/so/vch/sovchso4	vch	stt_rec	1	1	1	stt_rec0,ma_vt,ten_vt,dvt,ma_kho,ten_kho,ton_kho,so_luong,gia,tien,tl_ck,tien_ck,ts_gtgt,thue_gtgt,tk_gv,ten_tk_gv,ma_nvkd,ten_nvkd,stt_rec,ma_ct,so_ct,so_hd,ngay_ct,ma_kh,ten_kh,dien_giai,t_tien,t_thue,t_tt	search,dien_giai,ma_bp,ma_hd,ma_httt,ma_kh,ma_kho,ma_lo,ma_nvkd,ma_vt,ngay_ct1,ngay_ct2,nguoi_gd,so_ct1,so_ct2,so_tien1,so_tien2,tk_gv,tk_tl,tk_vt
SCREEN	so.vch.sovchso5	/so/vch/sovchso5	vch	stt_rec	1	1	0	stt_rec0,ma_vt,ten_vt,dvt,so_luong,gia,tien,stt_rec,ma_ct,ma_kh,ten_kh,so_ct,so_hd,ngay_ct,dien_giai,t_tien,t_thue,t_tt	search,ma_kh
FILTER	ca	cn_nh	Số TK ngân hàng
FILTER	ca	dia_chi	Địa chỉ
FILTER	ca	dien_giai	Diễn giải
FILTER	ca	dien_thoai	Người giao dịch
FILTER	ca	email	Fax
FILTER	ca	ghi_chu	Ghi chú
FILTER	ca	han_ck	Điều khoản TT
FILTER	ca	han_tt	Giới hạn nợ
FILTER	ca	isnv	Là nhà cung cấp
FILTER	ca	ksd	Tính DT nội bộ
FILTER	ca	lai_suat	Lãi suất
FILTER	ca	loaint	VND
FILTER	ca	ls_qh	Tỷ lệ chiết khấu
FILTER	ca	ma_bp	Mã bộ phận
FILTER	ca	ma_hd	Mã HĐ
FILTER	ca	ma_httt	Website
FILTER	ca	ma_kh	Mã KH
FILTER	ca	ma_ku	Mã khế ước
FILTER	ca	ma_nt	Mã ngoại tệ
FILTER	ca	ma_plkh1	Tỉnh/TP ngân hàng
FILTER	ca	ma_so_thue	Địa chỉ
FILTER	ca	mau	Mẫu báo cáo
FILTER	ca	ngay1	Từ ngày
FILTER	ca	ngay2	Đến ngày
FILTER	ca	ngay_ct	Ngày CT
FILTER	ca	ngay_dh	Ngày đáo hạn
FILTER	ca	ngay_ky	Ngày ký
FILTER	ca	ngay_lap	Ngày lập
FILTER	ca	ngay_vay	Ngày vay *
FILTER	ca	nguoi_gd	Người GD
FILTER	ca	phuong_phap	Phương pháp
FILTER	ca	search	Tìm kiếm
FILTER	ca	so_ct	Tên khách hàng ($pKh) ( ) Số CT
FILTER	ca	so_ku	Số KU *
FILTER	ca	ten_kh	Mã NV *
FILTER	ca	ten_ku	Tên KU *
FILTER	ca	ten_nh	Mã ngân hàng
FILTER	ca	thoi_han	Thời hạn
FILTER	ca	tien	Tiền
FILTER	ca	tien_nt	Tiền NT
FILTER	ca	tieu_de	Tiêu đề
FILTER	ca	tinh_theo	Tính theo
FILTER	ca	tk	Kỳ báo cáo
FILTER	ca	tk_cn	HTTT mua
FILTER	ca	tk_co	Tài khoản có
FILTER	ca	tk_cp	TK chi phí
FILTER	ca	tk_cp_pt	TK CP phân bổ
FILTER	ca	tk_list	Kỳ báo cáo
FILTER	ca	tk_no	Tài khoản có
FILTER	ca	tk_vay	TK vay
FILTER	ca	tkdu_list	Ds tài khoản có
FILTER	co	ma_bpsd	Mã BPSD
FILTER	co	ma_cp	Mã CP
FILTER	co	ma_phi	Mã phi
FILTER	co	ma_spct	Mã SPCT
FILTER	co	mau	Mẫu báo cáo
FILTER	co	moduleid	Module
FILTER	co	nam	Năm
FILTER	co	newvt_chinh	Số lượng
FILTER	co	ngay1	Kỳ báo cáo
FILTER	co	search	Tìm kiếm
FILTER	co	thang	Tháng
FILTER	co	tieu_de	Tiêu đề
FILTER	co	tk	Tài khoản
FILTER	co	tk154	Kỳ báo cáo
FILTER	co	tk_cp	TK CP
FILTER	co	tk_pb	TK PB
FILTER	fa	gt_cl_n1	Tổng nguyên giá
FILTER	fa	kh_th_n1	Tổng giá trị còn lại
FILTER	fa	ld_dc	Ngày điều chuyển
FILTER	fa	loai	Tài sản/công cụ
FILTER	fa	loaint	Loại tiền
FILTER	fa	ma_bpsd	Mã BPSD
FILTER	fa	ma_cc	Mã công cụ, dụng cụ
FILTER	fa	ma_nhts	Mã nhóm tài sản
FILTER	fa	ma_nhts1	Mã nhóm TS1
FILTER	fa	ma_nhts2	Mã nhóm TS2
FILTER	fa	ma_nhts3	Mã nhóm TS3
FILTER	fa	ma_phi	Mã phí
FILTER	fa	ma_spct	Mã SPCT
FILTER	fa	ma_ts	Mã tài sản
FILTER	fa	ma_tscd	Mã tài sản
FILTER	fa	mau	Mẫu báo cáo
FILTER	fa	nam	Năm
FILTER	fa	ng_gia_n1	Tỷ lệ khấu hao
FILTER	fa	ngay	Đến ngày
FILTER	fa	ngay1	Kỳ báo cáo
FILTER	fa	ngay_ck	Tại ngày
FILTER	fa	ngay_dk	Kỳ báo cáo
FILTER	fa	ngay_dvsd	Năm sản xuất
FILTER	fa	ngay_gt_cl	Ngày bắt đầu KH
FILTER	fa	ngay_tang	Ngày CT
FILTER	fa	nuoc_sx	Nhà cung cấp
FILTER	fa	pma_nhts1	TK chi phí
FILTER	fa	pma_nhts3	Nhóm TS 2
FILTER	fa	pma_phi	Mã SPCT
FILTER	fa	ptk_cp	TK chi phí
FILTER	fa	so_ct	Mã tăng/giảm TS
FILTER	fa	so_luong	ĐVT
FILTER	fa	st_kh	Tính khấu hao
FILTER	fa	sua_kh	Tổng KH tháng
FILTER	fa	ten_ts	Mã tài sản
FILTER	fa	thang	Tháng
FILTER	fa	tieu_de	Tiêu đề
FILTER	fa	tk_kh	TK tài sản
FILTER	fa	tk_pb	TK phân bổ
FILTER	gl	bac	Bậc tài khoản
FILTER	gl	bac_tk	In đến bậc
FILTER	gl	chitieucosolieu	Kỳ báo cáo
FILTER	gl	ctu1	Kỳ báo cáo
FILTER	gl	ds_tk_dt_dv	TKDT dịch vụ
FILTER	gl	ds_tk_dt_hh	Kỳ báo cáo
FILTER	gl	ds_tk_dt_tp	TKDT thành phẩm
FILTER	gl	ds_tk_hh	TK hàng hoá
FILTER	gl	ds_tk_khac	TK kho khác
FILTER	gl	ds_tk_nvl	TK NVL
FILTER	gl	ds_tk_pt	TK phải trả
FILTER	gl	group	Kỳ báo cáo
FILTER	gl	grouptype	Kỳ báo cáo
FILTER	gl	ky_bc	Kỳ báo cáo
FILTER	gl	loai	Loại
FILTER	gl	loaint	VND
FILTER	gl	ma_bp	Mã bộ phận
FILTER	gl	ma_ct	Mã chứng từ
FILTER	gl	ma_mau	Báo cáo
FILTER	gl	ma_nt	Mã ngoại tệ
FILTER	gl	ma_phi	Mã phí
FILTER	gl	ma_spct	Mã SPCT
FILTER	gl	ma_tk	Tài khoản
FILTER	gl	mau	Mẫu báo cáo
FILTER	gl	moduleid	Module
FILTER	gl	nam	Năm
FILTER	gl	ngay1	Kỳ báo cáo
FILTER	gl	ngay2	Đến ngày
FILTER	gl	ngay_ct01	Kỳ trước
FILTER	gl	ngay_ct1	Kỳ báo cáo
FILTER	gl	ngay_ct2	Đến ngày
FILTER	gl	no_co	Nợ có
FILTER	gl	pdien_giai	Diễn giải
FILTER	gl	pma_bp	Mã bộ phận
FILTER	gl	pma_ct	Mã chứng từ
FILTER	gl	pma_hd	Mã hợp đồng
FILTER	gl	pma_kh	Mã khách hàng
FILTER	gl	pma_ku	Mã khế ước
FILTER	gl	pma_lo	Mã lô
FILTER	gl	pma_nhhd	Mã nhóm HĐ
FILTER	gl	pma_nt	Mã ngoại tệ
FILTER	gl	pma_phi	Mã phí
FILTER	gl	pma_plkh1	P.loại KH1
FILTER	gl	pma_plkh2	P.loại KH2
FILTER	gl	pma_plkh3	P.loại KH3
FILTER	gl	pma_spct	Mã SPCT
FILTER	gl	pngay_ct1	Từ ngày
FILTER	gl	pngay_ct2	Đến ngày
FILTER	gl	pngay_lo	Kỳ báo cáo
FILTER	gl	pngay_lo1	Ngày lô
FILTER	gl	pnhom_kh	Nhóm KH
FILTER	gl	pno_co	Nợ / Có
FILTER	gl	pso_ct1	Chứng từ số
FILTER	gl	pso_lo	Số lô
FILTER	gl	pso_lo1	Số lô
FILTER	gl	ptk	Tài khoản
FILTER	gl	ptk_du	Tài khoản đ/ư
FILTER	gl	quythang	Quý / Tháng
FILTER	gl	search	Tìm kiếm
FILTER	gl	so_ct	Ngày chứng từ
FILTER	gl	so_ky	Số kỳ
FILTER	gl	stt_dong_nkc	Lên tk sổ cái
FILTER	gl	t_thue_ra	Thuế vào
FILTER	gl	t_thue_ra_nt	Thuế vào NT
FILTER	gl	t_tien_nt	Tổng tiền
FILTER	gl	t_trang_thai	Tỷ giá
FILTER	gl	t_tt_nt	Tổng thanh toán
FILTER	gl	thang	Từ tháng
FILTER	gl	thang1	Từ tháng
FILTER	gl	thang2	Tháng đến
FILTER	gl	thue_suat	Thuế suất
FILTER	gl	tieu_de	Tiêu đề
FILTER	gl	tk	Kỳ báo cáo
FILTER	gl	tk_bt	Tk bồi thường
FILTER	gl	tk_du	Tài khoản đ/ư
FILTER	gl	tk_khac	Tk khác
FILTER	gl	tk_list	Kỳ báo cáo
FILTER	gl	tk_ql	Tk QLDA
FILTER	gl	tk_tb	Tk thiết bị
FILTER	gl	tk_thue	Tài khoản thuế
FILTER	gl	tk_tv	Tk tư vấn
FILTER	gl	tk_xl	Kỳ báo cáo
FILTER	gl	tkdu_list	Ds tài khoản có
FILTER	in	ctu1	Chứng từ số
FILTER	in	ctu2	đến số
FILTER	in	detail	Chi tiết theo
FILTER	in	detail_value	Chi tiết theo (value)
FILTER	in	dk_ck	Tồn
FILTER	in	dvt	Đơn vị tính
FILTER	in	group	Kỳ báo cáo
FILTER	in	group_value	Nhóm theo (value)
FILTER	in	grouptype	Theo nhóm
FILTER	in	loai_gd	Loại giao dịch
FILTER	in	loai_pn	Loại phiếu nhập
FILTER	in	loai_px	Loại phiếu xuất
FILTER	in	loaint	VND
FILTER	in	ma_bp	Mã bộ phận
FILTER	in	ma_ct	Mã chứng từ
FILTER	in	ma_dangnx	Dạng nhập xuất
FILTER	in	ma_hd	Mã hợp đồng
FILTER	in	ma_kh	Mã đối tượng
FILTER	in	ma_kho	Mã kho
FILTER	in	ma_khon	Mã kho nhập
FILTER	in	ma_lo	Mã lô
FILTER	in	ma_nhkh	Nhóm khách hàng
FILTER	in	ma_nhvt	Nhóm vật tư
FILTER	in	ma_nt	Mã ngoại tệ
FILTER	in	ma_phi	Mã phí
FILTER	in	ma_plkh1	P.loại KH 1
FILTER	in	ma_plkh2	P.loại KH 2
FILTER	in	ma_plkh3	P.loại KH 3
FILTER	in	ma_spct	Sản phẩm / công trình
FILTER	in	ma_vitri	Mã vị trí
FILTER	in	ma_vt	Mã vật tư
FILTER	in	mau	Mẫu báo cáo
FILTER	in	mau_bc	Mẫu báo cáo
FILTER	in	nam	Năm
FILTER	in	ngay	Ngày
FILTER	in	ngay1	Từ ngày
FILTER	in	ngay2	Đến ngày
FILTER	in	ngay_lct	Ngày phiếu xuất
FILTER	in	ngoai_te	Ngoại tệ
FILTER	in	nguoi_gd	Địa chỉ
FILTER	in	nhom_vt	Nhóm vật tư
FILTER	in	nxt	Nhập / Xuất
FILTER	in	pdvt	Theo ĐVT
FILTER	in	pma_nhvt	Mã nhóm vật tư
FILTER	in	psdc	PS điều chuyển
FILTER	in	ptk_vt	Tài khoản vật tư
FILTER	in	quatoida	Tồn nhỏ hơn mức tối thiểu
FILTER	in	search	Tìm kiếm
FILTER	in	so_pn	Số phiếu xuất
FILTER	in	soct1	Chứng từ số
FILTER	in	ten_kh	Mã khách hàng
FILTER	in	thang	Tháng
FILTER	in	tieu_de	Tiêu đề
FILTER	in	tk_du	TK đối ứng
FILTER	in	tk_vt	TK vật tư
FILTER	in	ty_gia	Mã ngoại tệ
FILTER	po	detail	Chi tiết theo
FILTER	po	dia_chi	Địa chỉ
FILTER	po	dia_chi_vat	Mã NCC
FILTER	po	dien_giai	Diễn giải
FILTER	po	dien_thoai	Người giao dịch
FILTER	po	diengiai	Người giao dịch
FILTER	po	email	Fax
FILTER	po	ghi_chu	VAT nhập khẩu
FILTER	po	gia	Giá NT
FILTER	po	group	Kỳ báo cáo
FILTER	po	grouptype	Nhóm theo
FILTER	po	is_nt	VND
FILTER	po	isncc	Là khách hàng
FILTER	po	ksd	Là nhân viên
FILTER	po	loai	Loại kỳ
FILTER	po	loaint	VND
FILTER	po	ma_bp	Mã bộ phận
FILTER	po	ma_ct	Loại phiếu
FILTER	po	ma_hd	Mã hợp đồng
FILTER	po	ma_httt	Hình thức TT
FILTER	po	ma_kh	Mã nhà cung cấp
FILTER	po	ma_kho	Mã kho
FILTER	po	ma_lo	Mã lô
FILTER	po	ma_nhhd	Nhóm hợp đồng
FILTER	po	ma_nhkh	Nhóm khách hàng
FILTER	po	ma_nhvt	Mã nhóm vật tư
FILTER	po	ma_nt	Mã ngoại tệ
FILTER	po	ma_nvkd	Mã nhân viên KD
FILTER	po	ma_phi	Mã phí
FILTER	po	ma_plkh1	P loại NCC1
FILTER	po	ma_plkh2	P loại NCC2
FILTER	po	ma_plkh3	P loại NCC3
FILTER	po	ma_plvt1	P.loại VT1
FILTER	po	ma_plvt2	P.loại VT2
FILTER	po	ma_plvt3	P.loại VT3
FILTER	po	ma_so_thue	Địa chỉ
FILTER	po	ma_spct	Mã SPCT
FILTER	po	ma_tt	Điều khoản TT
FILTER	po	ma_tt_po	Người bán / giao dịch
FILTER	po	ma_vitri	Mã vị trí
FILTER	po	ma_vt	Mã vật tư
FILTER	po	mabp	Số phiếu nhập
FILTER	po	mahd	Mã lô
FILTER	po	mahttt	Người giao dịch
FILTER	po	makh	Số tiền từ đến
FILTER	po	makho	Diễn giải
FILTER	po	mant	Ngoại tệ
FILTER	po	maphi	Mã SPCT
FILTER	po	maspct	Mã phí
FILTER	po	mau	Mẫu báo cáo
FILTER	po	mavt	Mã kho
FILTER	po	nam	Năm
FILTER	po	ngay_ct	Số ctừ/hóa đơn
FILTER	po	ngay_ct0	Ngày CT
FILTER	po	ngay_hd	Ngày hóa đơn *
FILTER	po	ngay_lct	Ngày đơn hàng
FILTER	po	nguoi_gd	Người giao dịch
FILTER	po	search	Tìm kiếm
FILTER	po	so_ct	Số chứng từ
FILTER	po	so_ct0	Số CT
FILTER	po	so_hd	Số hóa đơn
FILTER	po	so_ky	Số kỳ
FILTER	po	so_luong	Tên VT
FILTER	po	so_pn	Số phiếu nhập
FILTER	po	so_seri	Ký hiệu mẫu
FILTER	po	so_seri0	Ký hiệu mẫu
FILTER	po	soct1	Kỳ báo cáo
FILTER	po	soct2	Đến số
FILTER	po	t_thue_nt	Thuế suất (%)
FILTER	po	t_tien	Tổng tiền NT
FILTER	po	ten_kh	Tên NCC
FILTER	po	thang	Từ tháng
FILTER	po	thue_nk	Thuế NK NT
FILTER	po	thue_ttdb	Thuế TTĐB NT
FILTER	po	tien_hang	Tiền hàng NT
FILTER	po	tieu_de	Tiêu đề
FILTER	po	tk	Tiêu đề Thời gian
FILTER	po	tk_cn	HTTT mua
FILTER	po	tk_pt	TK phải trả
FILTER	po	tk_thue	TK thuế
FILTER	po	tk_thue_no	Tỷ giá
FILTER	po	tk_vt	Mã hàng
FILTER	po	trang_thai	Trạng thái
FILTER	po	ty_gia	Ngoại tệ
FILTER	si	action	Hành động
FILTER	si	codename	Mã chứng từ
FILTER	si	datefrom	Từ ngày
FILTER	si	dateto	Đến ngày
FILTER	si	fullname	Tên đầy đủ
FILTER	si	groupname	Tên nhóm
FILTER	si	ksd	Phân lại quyền
FILTER	si	language	Ngôn ngữ
FILTER	si	ma_ct	Mã CT
FILTER	si	mainmenuid	Phân hệ
FILTER	si	ngay1	Từ ngày
FILTER	si	ngay2	Đến ngày
FILTER	si	ngaykhoaso	Công ty
FILTER	si	phan_he	Phân hệ
FILTER	si	search	Tìm kiếm
FILTER	si	submenuid	Số liệu
FILTER	so	detail	Chi tiết theo
FILTER	so	dia_chi	Tên KH
FILTER	so	dia_chi_vat	Địa chỉ xuất hóa đơn
FILTER	so	dien_giai	Tỷ giá
FILTER	so	dien_thoai	Mã số thuế
FILTER	so	du13	Dư hiện thời
FILTER	so	dvt	Theo ĐVT
FILTER	so	email	Fax
FILTER	so	gh_no	Giới hạn công nợ
FILTER	so	ghi_chu	Ghi chú
FILTER	so	gia_nt	Đơn giá
FILTER	so	group	Nhóm theo
FILTER	so	group1	Thứ tự phân loại
FILTER	so	grouptype	Nhóm theo
FILTER	so	hang_ban	Hàng bán
FILTER	so	iskh	Nhóm KH — Chọn nhóm — ma_nhkh }}"> -
FILTER	so	isnv	Là nhà cung cấp
FILTER	so	loai	Loại kỳ
FILTER	so	loai_ct	Loại chứng từ
FILTER	so	loaint	VND
FILTER	so	ma_bp	Mã bộ phận
FILTER	so	ma_ct	Kỳ báo cáo
FILTER	so	ma_hd	Mã hợp đồng
FILTER	so	ma_httt	Mã hình thức TT
FILTER	so	ma_kh	Mã khách hàng
FILTER	so	ma_kho	Mã kho
FILTER	so	ma_lo	Mã lô
FILTER	so	ma_nhhd	Nhóm hợp đồng
FILTER	so	ma_nhkh	Nhóm khách hàng
FILTER	so	ma_nhvt	Nhóm vật tư
FILTER	so	ma_nt	Mã ngoại tệ
FILTER	so	ma_nvkd	Mã nhân viên KD
FILTER	so	ma_phi	Mã phí
FILTER	so	ma_plkh	Mã phân loại *
FILTER	so	ma_plkh1	P.loại KH 1
FILTER	so	ma_plkh2	P.loại KH 2
FILTER	so	ma_plkh3	P.loại KH 3
FILTER	so	ma_plvt1	P.loại VT 1
FILTER	so	ma_plvt2	P.loại VT 2
FILTER	so	ma_plvt3	P.loại VT 3
FILTER	so	ma_so_thue	Địa chỉ
FILTER	so	ma_spct	Mã SPCT
FILTER	so	ma_tt	Mã thanh toán
FILTER	so	ma_vt	Mã vật tư
FILTER	so	mabp	Tk vật tư
FILTER	so	mahttt	Người giao dịch
FILTER	so	makho	Hợp đồng
FILTER	so	malo	Diễn giải
FILTER	so	mau	Mẫu báo cáo
FILTER	so	mavt	Mã NVKD
FILTER	so	nam	Năm
FILTER	so	ngay1	Kỳ báo cáo
FILTER	so	ngay_ct	Số ctừ
FILTER	so	ngay_dc	Kỳ báo cáo
FILTER	so	ngay_hd	Số hoá đơn
FILTER	so	ngay_lct	Ngày lập CT *
FILTER	so	nguoi_gd	Địa chỉ
FILTER	so	pkhuyen_mai	Khuyến mại
FILTER	so	psnc_bh	Nợ
FILTER	so	psnc_cp	PS nợ/có CP
FILTER	so	psnc_dt	PS nợ/có DT
FILTER	so	psnc_ql	Nợ
FILTER	so	renamenewma	Mã cũ
FILTER	so	search	Tìm kiếm
FILTER	so	so_ct	Số hóa đơn *
FILTER	so	so_ky	Số kỳ
FILTER	so	so_luong	Tỷ giá
FILTER	so	so_px	Số phiếu xuất
FILTER	so	so_seri	Số seri
FILTER	so	so_seri_mhd	Ngày lập
FILTER	so	soct1	Kỳ báo cáo
FILTER	so	stt_rec	Số chứng từ (stt_rec)
FILTER	so	t_thue_nt	Tổng thuế
FILTER	so	t_tien_nt	Tổng tiền
FILTER	so	ten_kh	Tên khách hàng
FILTER	so	ten_kh_vat	Tên trên hóa đơn
FILTER	so	ten_nhkh	Tên nhóm *
FILTER	so	ten_plkh	Tên phân loại *
FILTER	so	thang	Từ tháng
FILTER	so	thue_suat	Mã thuế
FILTER	so	tieu_de	Tiêu đề
FILTER	so	tk	Kỳ báo cáo
FILTER	so	tk_ck_ds	TK chiết khấu doanh số
FILTER	so	tk_cp	TK chi phí
FILTER	so	tk_dt	TK doanh thu
FILTER	so	tk_du	TK thuế
FILTER	so	tk_gv	Tk tỷ lệ
FILTER	so	tk_pt	TK phải thu
FILTER	so	tk_thue	TK thuế GTGT
FILTER	so	tk_vt	TK vật tư
FILTER	so	tkcp_bh	TK CP bán hàng
FILTER	so	tkcp_bh_du	TK DU (CP bán hàng)
FILTER	so	tkcp_ql	TK CP QLDN
FILTER	so	tkcp_ql_du	TK DU (CP QLDN)
FILTER	so	tkdu_cp	TK đối ứng CP
FILTER	so	tkdu_dt	TK đối ứng DT
FILTER	so	tl_ck_ds	Tỷ lệ CK doanh số
FILTER	so	tra_ck	Trả chiết khấu
FILTER	so	tra_lai	Hàng trả lại
FILTER	so	ty_gia	Tỷ giá *
FILTER	*	action	Hành động
FILTER	*	bac	Bậc tài khoản
FILTER	*	bac_tk	In đến bậc
FILTER	*	ctu1	Chứng từ số
FILTER	*	ctu2	đến số
FILTER	*	detail	Chi tiết theo
FILTER	*	dien_giai	Diễn giải
FILTER	*	dk_ck	Tồn
FILTER	*	ds_tk_dt_dv	TKDT dịch vụ
FILTER	*	ds_tk_dt_hh	Kỳ báo cáo
FILTER	*	ds_tk_dt_tp	TKDT thành phẩm
FILTER	*	ds_tk_hh	TK hàng hoá
FILTER	*	ds_tk_khac	TK kho khác
FILTER	*	ds_tk_nvl	TK NVL
FILTER	*	ds_tk_pt	TK phải trả
FILTER	*	dvt	Đơn vị tính
FILTER	*	group	Kỳ báo cáo
FILTER	*	group1	Thứ tự phân loại
FILTER	*	grouptype	Nhóm theo
FILTER	*	hang_ban	Hàng bán
FILTER	*	is_nt	VND
FILTER	*	language	Ngôn ngữ
FILTER	*	loai	Loại
FILTER	*	loai_ct	Loại chứng từ
FILTER	*	loai_gd	Loại giao dịch
FILTER	*	loai_pn	Loại phiếu nhập
FILTER	*	loai_px	Loại phiếu xuất
FILTER	*	ma_bp	Mã bộ phận
FILTER	*	ma_bpsd	Mã BPSD
FILTER	*	ma_cc	Mã công cụ, dụng cụ
FILTER	*	ma_cp	Mã CP
FILTER	*	ma_ct	Loại phiếu
FILTER	*	ma_dangnx	Dạng nhập xuất
FILTER	*	ma_hd	Mã hợp đồng
FILTER	*	ma_httt	Hình thức TT
FILTER	*	ma_kh	Mã khách hàng
FILTER	*	ma_kho	Mã kho
FILTER	*	ma_khon	Mã kho nhập
FILTER	*	ma_ku	Mã khế ước
FILTER	*	ma_lo	Mã lô
FILTER	*	ma_nhhd	Nhóm hợp đồng
FILTER	*	ma_nhkh	Nhóm khách hàng
FILTER	*	ma_nhts	Mã nhóm tài sản
FILTER	*	ma_nhts1	Mã nhóm TS1
FILTER	*	ma_nhts2	Mã nhóm TS2
FILTER	*	ma_nhts3	Mã nhóm TS3
FILTER	*	ma_nhvt	Nhóm vật tư
FILTER	*	ma_nt	Mã ngoại tệ
FILTER	*	ma_nvkd	Mã nhân viên KD
FILTER	*	ma_phi	Mã phí
FILTER	*	ma_plkh1	P.loại KH 1
FILTER	*	ma_plkh2	P.loại KH 2
FILTER	*	ma_plkh3	P.loại KH 3
FILTER	*	ma_plvt1	P.loại VT 1
FILTER	*	ma_plvt2	P.loại VT 2
FILTER	*	ma_plvt3	P.loại VT 3
FILTER	*	ma_spct	Mã SPCT
FILTER	*	ma_tk	Tài khoản
FILTER	*	ma_ts	Mã tài sản
FILTER	*	ma_tscd	Mã tài sản
FILTER	*	ma_tt	Điều khoản TT
FILTER	*	ma_vitri	Mã vị trí
FILTER	*	ma_vt	Mã vật tư
FILTER	*	mau	Mẫu báo cáo
FILTER	*	mau_bc	Mẫu báo cáo
FILTER	*	moduleid	Module
FILTER	*	nam	Năm
FILTER	*	ngay	Đến ngày
FILTER	*	ngay1	Kỳ báo cáo
FILTER	*	ngay2	Đến ngày
FILTER	*	ngay_ck	Tại ngày
FILTER	*	ngay_ct01	Kỳ trước
FILTER	*	ngay_ct1	Kỳ báo cáo
FILTER	*	ngay_ct2	Đến ngày
FILTER	*	ngay_dk	Kỳ báo cáo
FILTER	*	ngoai_te	Ngoại tệ
FILTER	*	nguoi_gd	Người GD
FILTER	*	nhom_vt	Nhóm vật tư
FILTER	*	no_co	Nợ có
FILTER	*	nxt	Nhập / Xuất
FILTER	*	phan_he	Phân hệ
FILTER	*	psdc	PS điều chuyển
FILTER	*	psnc_cp	PS nợ/có CP
FILTER	*	psnc_dt	PS nợ/có DT
FILTER	*	search	Tìm kiếm
FILTER	*	so_ky	Số kỳ
FILTER	*	so_pn	Số phiếu xuất
FILTER	*	soct1	Kỳ báo cáo
FILTER	*	soct2	Đến số
FILTER	*	stt_dong_nkc	Lên tk sổ cái
FILTER	*	stt_rec	Số chứng từ (stt_rec)
FILTER	*	thang	Tháng
FILTER	*	thang1	Từ tháng
FILTER	*	thang2	Tháng đến
FILTER	*	thue_suat	Thuế suất
FILTER	*	tk	Kỳ báo cáo
FILTER	*	tk154	Kỳ báo cáo
FILTER	*	tk_bt	Tk bồi thường
FILTER	*	tk_cp	TK chi phí
FILTER	*	tk_dt	TK doanh thu
FILTER	*	tk_du	Tài khoản đ/ư
FILTER	*	tk_gv	Tk tỷ lệ
FILTER	*	tk_khac	Tk khác
FILTER	*	tk_list	Kỳ báo cáo
FILTER	*	tk_no	Tài khoản có
FILTER	*	tk_pb	TK phân bổ
FILTER	*	tk_ql	Tk QLDA
FILTER	*	tk_tb	Tk thiết bị
FILTER	*	tk_thue	Tài khoản thuế
FILTER	*	tk_tv	Tk tư vấn
FILTER	*	tk_vt	TK vật tư
FILTER	*	tk_xl	Kỳ báo cáo
FILTER	*	tkcp_bh	TK CP bán hàng
FILTER	*	tkdu_cp	TK đối ứng CP
FILTER	*	tkdu_dt	TK đối ứng DT
FILTER	*	tkdu_list	Ds tài khoản có
FILTER	*	tra_ck	Trả chiết khấu
FILTER	*	tra_lai	Hàng trả lại
FILTER	*	trang_thai	Trạng thái
FIELD	ca	dien_giai	Diễn giải
FIELD	ca	firstitem	Tên khế ước
FIELD	ca	ma_bp	B. phận
FIELD	ca	ma_hd	H. đồng
FIELD	ca	ma_kh	Tên khách hàng
FIELD	ca	ma_ku	Mã KU
FIELD	ca	ma_phi	Phí
FIELD	ca	ma_spct	SPCT
FIELD	ca	message	Lỗi:
FIELD	ca	ngay_ct	Mã KH
FIELD	ca	ngay_vay	Tiền
FIELD	ca	ps_co	Ps có VND
FIELD	ca	ps_no	Ps nợ VND
FIELD	ca	so_ct	Ngày CT
FIELD	ca	so_ku	Ngày vay
FIELD	ca	stt_rec	Số CT
FIELD	ca	ten_kh	Tên khách hàng
FIELD	ca	ten_ku	Số KU
FIELD	ca	ten_tk	Tên tài khoản
FIELD	ca	tien	Thao tác
FIELD	ca	tk	TK có
FIELD	ca	tk_co	Tổng tiền
FIELD	ca	tk_no	Tổng tiền
FIELD	co	cdate	Ngày tạo
FIELD	co	cuser	Người tạo
FIELD	co	don_gia	Đơn giá
FIELD	co	dvt	ĐVT
FIELD	co	gt_dd_ck	GT DD CK
FIELD	co	ksd	Người tạo
FIELD	co	ky_pb	Kỳ PB
FIELD	co	ldate	Ngày sửa cuối
FIELD	co	luser	Người sửa cuối
FIELD	co	ma_cptt	Mã CPTT
FIELD	co	ma_nhspct	Mã nhóm
FIELD	co	ma_spct	Mã SPCT
FIELD	co	ma_vt	Mã vật tư
FIELD	co	ng_gia	Nguyên giá
FIELD	co	ngay_ct	Ngày CT
FIELD	co	ps_co	PS Có
FIELD	co	ps_co_nt	PS Có NT
FIELD	co	ps_no	PS Nợ
FIELD	co	ps_no_nt	PS Nợ NT
FIELD	co	san_pham	SP
FIELD	co	sl_dd_ck	SL DD CK
FIELD	co	so_ct	Số CT
FIELD	co	so_ky	Số kỳ
FIELD	co	so_luong	Số lượng
FIELD	co	stt	Tên bút toán
FIELD	co	ten_bt	TK phân bổ
FIELD	co	ten_cptt	Tên CPTT
FIELD	co	ten_nhspct	Tên nhóm
FIELD	co	ten_spct	Tên sản phẩm
FIELD	co	ten_vt	Tên vật tư
FIELD	co	thang	TK
FIELD	co	theospct	KSD
FIELD	co	tk	Mã SPCT
FIELD	co	tk_du	TK đối ứng
FIELD	co	tk_pb	Số ctừ
FIELD	co	vt_chinh	VT chính
FIELD	fa	cdate	cuser
FIELD	fa	cuser	ldate
FIELD	fa	description	Mô tả
FIELD	fa	don_gia	Ngày giảm
FIELD	fa	dvt	Số lượng
FIELD	fa	gt_cl	Ngày BĐKH
FIELD	fa	gt_da_kh	GT còn lại
FIELD	fa	id	Tên CCDC
FIELD	fa	ldate	luser
FIELD	fa	ma_bpsd	Sửa KH
FIELD	fa	ma_cc	Tên CCDC
FIELD	fa	menuid	Menu
FIELD	fa	ng_gia	GT đã KH
FIELD	fa	ngay_bdkh	Ngày GTCL
FIELD	fa	ngay_ct	ĐVT
FIELD	fa	ngay_giam	GT đã KH
FIELD	fa	ngay_gt_cl	TK CCDC
FIELD	fa	so_ct	Ngày CT
FIELD	fa	so_luong	Đơn giá
FIELD	fa	spname	SP tính toán
FIELD	fa	stt_rec	Mã CCDC
FIELD	fa	ten_cc	Số CT
FIELD	fa	tk_cc	TK chi phí
FIELD	fa	tk_cp	Mã BPSD
FIELD	gl	bold	Tên tài khoản
FIELD	gl	cdate	Người tạo
FIELD	gl	chi_tiet	TK sổ cái
FIELD	gl	cuser	Ngày sửa cuối
FIELD	gl	dien_giai	Diễn giải
FIELD	gl	du_co	Dư có
FIELD	gl	du_co_nt	Dư có NT
FIELD	gl	du_no	Dư nợ
FIELD	gl	du_no_nt	Dư nợ NT
FIELD	gl	kc_bp	KC hợp
FIELD	gl	kc_hd	KC
FIELD	gl	kc_phi	KSD
FIELD	gl	kc_spct	KC phí
FIELD	gl	kieu_sd	TK chi tiết
FIELD	gl	ksd	Ngày tạo
FIELD	gl	ldate	Người sửa cuối
FIELD	gl	loai_kc	Tài khoản
FIELD	gl	luser	Bậc TK
FIELD	gl	ma_bo	Mã bộ phận
FIELD	gl	ma_ct	Mã ctừ
FIELD	gl	ma_kh	Mã KH
FIELD	gl	ma_nt	Tổng tiền
FIELD	gl	ma_phi	Mã phí
FIELD	gl	ma_spct	Mã sản phẩm công trình
FIELD	gl	ngay	KSD
FIELD	gl	ngay_ct	Tài khoản
FIELD	gl	nh_dk	ĐK
FIELD	gl	pp_tinh_tggs_co	KSD
FIELD	gl	pp_tinh_tggs_no	PP tính TGGS có
FIELD	gl	ps_co	Ps có VND
FIELD	gl	ps_co_nt	PS nợ
FIELD	gl	ps_no	Ps nợ VND
FIELD	gl	ps_no_nt	PS có NT
FIELD	gl	so_ct	Ngày CT
FIELD	gl	so_hieu	Số ngày
FIELD	gl	stt	Tên bút toán
FIELD	gl	stt_rec	Số CT
FIELD	gl	t_thue_ra	Tổng TT
FIELD	gl	t_thue_vao	Thuế ra
FIELD	gl	t_tien	Thuế vào
FIELD	gl	ten_bt	Tên bút toán
FIELD	gl	ten_ctgs	Số hiệu
FIELD	gl	ten_kh	Tên khách
FIELD	gl	ten_tk	Mã ntệ
FIELD	gl	tk	Tỷ giá
FIELD	gl	tk_cn	Kiểu SD
FIELD	gl	tk_du	TK đối ứng
FIELD	gl	tk_me	TK công nợ
FIELD	gl	tk_sc	PP tính TGGS nợ
FIELD	gl	ty_gia	Mã ntệ
FIELD	in	description	Mô tả
FIELD	in	dien_giai	Diễn giải
FIELD	in	dvt	ĐVT
FIELD	in	gia	Đơn giá
FIELD	in	gia_nt0	Giá NT0
FIELD	in	gia_nt2	Giá NT2
FIELD	in	gia_ton	Giá tồn
FIELD	in	loai	Loại
FIELD	in	ma_kh	Mã KH
FIELD	in	ma_kho	Mã kho
FIELD	in	ma_khon	Kho nhập
FIELD	in	ma_khox	Kho xuất
FIELD	in	ma_nhvat	Nhóm VAT
FIELD	in	ma_nhvt	Nhóm
FIELD	in	ma_thue	Mã thuế
FIELD	in	ma_vitri	Vị trí
FIELD	in	ma_vt	Mã VT
FIELD	in	menuid	Menu
FIELD	in	nam	Năm
FIELD	in	ngay_ct	Ngày CT
FIELD	in	nha_pp	Nhà phân phối
FIELD	in	nha_sx	Nhà sản xuất
FIELD	in	nuoc_sx	Nước sản xuất
FIELD	in	so_ct	Số CT
FIELD	in	so_luong	Số lượng
FIELD	in	spname	SP tính giá
FIELD	in	stt_rec	Số CT
FIELD	in	t_so_luong	Số lượng
FIELD	in	t_tien	Tổng tiền
FIELD	in	ten_kh	Tên
FIELD	in	ten_loai	Tên loại
FIELD	in	ten_vt	Tên vật tư
FIELD	in	tien	Thành tiền
FIELD	in	tk_ck	TK chiết khấu
FIELD	in	tk_dd	TK dở dang
FIELD	in	tk_dtnb	TK DT nội bộ
FIELD	in	tk_gv	TK giá vốn
FIELD	in	tk_km	TK khuyến mại
FIELD	in	tk_no	Tk nợ
FIELD	in	tk_tl	TK trả lại
FIELD	in	tk_vt	Tk có
FIELD	in	ton_kho	Tồn
FIELD	in	ts_gtgt	Thuế GTGT
FIELD	in	ts_nk	Thuế NK
FIELD	in	ts_ttdb	Thuế TTĐB
FIELD	in	ts_xk	Thuế XK
FIELD	po	cp	Chi phí VND
FIELD	po	dien_giai	Diễn giải
FIELD	po	dvt	Đvt
FIELD	po	firstitem	Ngày áp dụng
FIELD	po	gia	Đơn giá VND
FIELD	po	gia0	Đơn giá VND
FIELD	po	label	Diễn giải
FIELD	po	ma_bp	Bộ phận
FIELD	po	ma_ct	Loại CT
FIELD	po	ma_hd	Hợp đồng
FIELD	po	ma_kh	Mã NCC
FIELD	po	ma_kho	Kho
FIELD	po	ma_lo	Lô
FIELD	po	ma_nt	Mã NT
FIELD	po	ma_phi	Phí
FIELD	po	ma_spct	SPCT
FIELD	po	ma_vitri	Vị trí
FIELD	po	ma_vt	Mã hàng
FIELD	po	ngay_ad	Tên vật tư
FIELD	po	ngay_ct	Ngày CT
FIELD	po	ngay_hd	Ngày HĐ
FIELD	po	nguoi_gd	Người GD
FIELD	po	ps_co	PS Có
FIELD	po	ps_no	PS Nợ
FIELD	po	so_ct	Số CT
FIELD	po	so_ct0	Số HĐ
FIELD	po	so_hd	Số HĐ
FIELD	po	so_luong	Số lượng
FIELD	po	so_pn	Số PN
FIELD	po	stt_rec	Số CT
FIELD	po	t_thue	Thuế
FIELD	po	t_tien	Tiền
FIELD	po	t_tien0	Tổng tiền
FIELD	po	t_tt	Tổng TT
FIELD	po	ten_kh	Diễn giải
FIELD	po	ten_kh_vat	Tên NCC
FIELD	po	ten_vt	Tên hàng
FIELD	po	thue_gtgt	VAT VND
FIELD	po	thue_suat	Tổng tiền
FIELD	po	tien	Thành tiền VND
FIELD	po	tien0	Thành tiền VND
FIELD	po	tk_cn	TK công nợ
FIELD	po	ton_kho	Tồn
FIELD	po	trang_thai	Trạng thái
FIELD	po	ts_gtgt	%VAT
FIELD	si	action	Người dùng
FIELD	si	code_name	Loại
FIELD	si	content	Nội dung
FIELD	si	date	Mã CT
FIELD	si	description	Mô tả
FIELD	si	disabled	Bị khoá
FIELD	si	fullname	Họ tên
FIELD	si	isadmin	Admin
FIELD	si	ma_ct	Hành động
FIELD	si	stt_rec	Số CT (stt_rec)
FIELD	si	table1	Bảng 1
FIELD	si	table2	Bảng 2
FIELD	si	table3	Bảng 3
FIELD	si	type	Mã CT
FIELD	si	user	Thời điểm
FIELD	so	cdate	Người tạo
FIELD	so	ck_ds	Chiết khấu doanh số
FIELD	so	ck_ds_nt	Chiết khấu doanh số NT
FIELD	so	cty_nhan	Cty nhận
FIELD	so	cuser	Ngày sửa cuối
FIELD	so	dc_nhan	Địa chỉ nhận
FIELD	so	dia_chi_vat	Địa chỉ (HĐ)
FIELD	so	dien_giai	Diễn giải
FIELD	so	du_co	Dư có
FIELD	so	du_no	Dư nợ
FIELD	so	dvt	Đvt
FIELD	so	firstitem	Tên phân loại
FIELD	so	ghi_chu	Trạng thái
FIELD	so	gia	Đơn giá
FIELD	so	gia2	Giá VND
FIELD	so	gia_nt	Giá NT
FIELD	so	gia_nt2	Ngày tạo
FIELD	so	httt	Tên HTTT
FIELD	so	ksd	Ngày tạo
FIELD	so	label	Tiền
FIELD	so	ldate	Người sửa cuối
FIELD	so	loai	Số HĐ
FIELD	so	luser	Thao tác
FIELD	so	ma_bp	Bộ phận
FIELD	so	ma_ct	Loại CT
FIELD	so	ma_gd	Mã GD
FIELD	so	ma_hd	Số HĐ
FIELD	so	ma_kh	Mã KH
FIELD	so	ma_kho	Mã kho
FIELD	so	ma_lo	Mã lô
FIELD	so	ma_nhhd	KSD
FIELD	so	ma_nhkh	Nhóm KH
FIELD	so	ma_nhvt	Nhóm VT
FIELD	so	ma_nt	Mã NT
FIELD	so	ma_nvkd	NVKD
FIELD	so	ma_phi	Mã phí
FIELD	so	ma_plkh	Mã phân loại
FIELD	so	ma_thue	Mã thuế
FIELD	so	ma_tt	ĐKTT
FIELD	so	ma_vitri	Vị trí
FIELD	so	ma_vt	Mã hàng
FIELD	so	ngay_ad	Mã hàng
FIELD	so	ngay_ct	Ngày CT
FIELD	so	ngay_dh	Ngày ĐH
FIELD	so	ngay_hd	Ngày hết hạn
FIELD	so	ngay_hh	Nội dung
FIELD	so	ngay_lct	Ngày lập
FIELD	so	ngay_pn	Ngày PN
FIELD	so	ngay_px	Ngày PX
FIELD	so	nguoi_gd	Người giao dịch
FIELD	so	nguoi_lap	Người lập
FIELD	so	nguoi_nhan	Người nhận
FIELD	so	noi_dung	Giá trị NT
FIELD	so	post2gl	Đã post GL
FIELD	so	post2in	Đã post IN
FIELD	so	sl_xuat	SL xuất
FIELD	so	sl_xuat_qd	SL xuất QĐ
FIELD	so	so_ct	Số CT
FIELD	so	so_dh	Số ĐH
FIELD	so	so_hd	Tên HĐ
FIELD	so	so_luong	Số lượng
FIELD	so	so_luong_qd	SL quy đổi
FIELD	so	so_pn	Số PN
FIELD	so	so_px	Số PX
FIELD	so	so_seri	Số seri
FIELD	so	so_seri_mhd	Mẫu HĐ
FIELD	so	stt_rec	Số CT
FIELD	so	t_ck	Chiết khấu
FIELD	so	t_ck_ds	Chiết khấu doanh số
FIELD	so	t_ck_ds_nt	Chiết khấu doanh số NT
FIELD	so	t_ck_nt	Chiết khấu NT
FIELD	so	t_cp	Chi phí
FIELD	so	t_cp_nt	Chi phí NT
FIELD	so	t_gg	Giảm giá
FIELD	so	t_gg_nt	Giảm giá NT
FIELD	so	t_so_luong	Tổng SL
FIELD	so	t_thue	Thuế
FIELD	so	t_thue_hh	Thuế HH
FIELD	so	t_thue_hh_nt	Thuế HH NT
FIELD	so	t_thue_nt	Thuế NT
FIELD	so	t_thue_ra	Thuế ra
FIELD	so	t_thue_vao	Thuế vào
FIELD	so	t_tien	Tiền
FIELD	so	t_tien_hh	Tiền hàng hóa
FIELD	so	t_tien_hh_nt	Tiền HH NT
FIELD	so	t_tien_nt	Tiền NT
FIELD	so	t_tien_nt2	Tiền NT
FIELD	so	t_tt	Tổng TT
FIELD	so	t_tt_cp	TT chi phí
FIELD	so	t_tt_cp_nt	TT chi phí NT
FIELD	so	tel_nhan	ĐT nhận
FIELD	so	ten_hd	Tên HĐ
FIELD	so	ten_kh	Tên khách hàng
FIELD	so	ten_kh_vat	Tên KH (HĐ)
FIELD	so	ten_kho	Tên kho
FIELD	so	ten_loai	Mã HĐ
FIELD	so	ten_nhkh	Ghi chú
FIELD	so	ten_nv	Tên NV
FIELD	so	ten_nvkd	Tên NVKD
FIELD	so	ten_plkh	Loại
FIELD	so	ten_tk	Mã KH
FIELD	so	ten_vt	Tên vật tư
FIELD	so	thue_gtgt	VAT VND
FIELD	so	thue_gtgt_nt	Thuế NT
FIELD	so	tien	Thành tiền
FIELD	so	tien2	Tiền bán VND
FIELD	so	tien_ck	Tiền chiết khấu
FIELD	so	tien_ck_nt	Tiền chiết khấu NT
FIELD	so	tien_nt	Tiền NT
FIELD	so	tien_nt2	Tiền NT
FIELD	so	tk_ck_ds	TK chiết khấu doanh số
FIELD	so	tk_gv	TK giá vốn
FIELD	so	tk_pt	TK phải thu
FIELD	so	tk_thue	TK thuế
FIELD	so	tl_ck	%CK
FIELD	so	ton_kho	Tồn
FIELD	so	trang_thai	Trạng thái
FIELD	so	ts_gtgt	Thuế suất
FIELD	so	ty_gia	Tỷ giá
FIELD	*	action	Người dùng
FIELD	*	address	Số 123, đường Lê Lợi, phường Bến Nghé, quận 1, TP.HCM
FIELD	*	bold	Tên tài khoản
FIELD	*	cdate	Người tạo
FIELD	*	chi_tiet	TK sổ cái
FIELD	*	ck_ds	Chiết khấu doanh số
FIELD	*	ck_ds_nt	Chiết khấu doanh số NT
FIELD	*	code_name	Loại
FIELD	*	content	Nội dung
FIELD	*	cp	Chi phí VND
FIELD	*	cty_nhan	Cty nhận
FIELD	*	cuser	Ngày sửa cuối
FIELD	*	date	Mã CT
FIELD	*	dc_nhan	Địa chỉ nhận
FIELD	*	description	Mô tả
FIELD	*	dia_chi_vat	Địa chỉ (HĐ)
FIELD	*	dien_giai	Diễn giải
FIELD	*	disabled	Bị khoá
FIELD	*	don_gia	Đơn giá
FIELD	*	du_co	Dư có
FIELD	*	du_co_nt	Dư có NT
FIELD	*	du_no	Dư nợ
FIELD	*	du_no_nt	Dư nợ NT
FIELD	*	dvt	ĐVT
FIELD	*	firstitem	Tên phân loại
FIELD	*	fullname	Họ tên
FIELD	*	ghi_chu	Trạng thái
FIELD	*	gia	Đơn giá
FIELD	*	gia0	Đơn giá VND
FIELD	*	gia2	Giá VND
FIELD	*	gia_nt	Giá NT
FIELD	*	gia_nt0	Giá NT0
FIELD	*	gia_nt2	Ngày tạo
FIELD	*	gia_ton	Giá tồn
FIELD	*	gt_cl	Ngày BĐKH
FIELD	*	gt_da_kh	GT còn lại
FIELD	*	gt_dd_ck	GT DD CK
FIELD	*	httt	Tên HTTT
FIELD	*	id	Tên CCDC
FIELD	*	isadmin	Admin
FIELD	*	kc_bp	KC hợp
FIELD	*	kc_hd	KC
FIELD	*	kc_phi	KSD
FIELD	*	kc_spct	KC phí
FIELD	*	khachhang	Chọn khách hàng...
FIELD	*	kieu_sd	TK chi tiết
FIELD	*	ksd	Ngày tạo
FIELD	*	ky_pb	Kỳ PB
FIELD	*	label	Diễn giải
FIELD	*	ldate	Người sửa cuối
FIELD	*	loai	Số HĐ
FIELD	*	loai_kc	Tài khoản
FIELD	*	luser	Thao tác
FIELD	*	ma_bo	Mã bộ phận
FIELD	*	ma_bp	Bộ phận
FIELD	*	ma_bpsd	Sửa KH
FIELD	*	ma_cc	Tên CCDC
FIELD	*	ma_cptt	Mã CPTT
FIELD	*	ma_ct	Loại CT
FIELD	*	ma_gd	Mã GD
FIELD	*	ma_hd	Hợp đồng
FIELD	*	ma_kh	Mã KH
FIELD	*	ma_kho	Mã kho
FIELD	*	ma_khon	Kho nhập
FIELD	*	ma_khox	Kho xuất
FIELD	*	ma_ku	Mã KU
FIELD	*	ma_lo	Lô
FIELD	*	ma_nhhd	KSD
FIELD	*	ma_nhkh	Nhóm KH
FIELD	*	ma_nhspct	Mã nhóm
FIELD	*	ma_nhvat	Nhóm VAT
FIELD	*	ma_nhvt	Nhóm VT
FIELD	*	ma_nt	Mã NT
FIELD	*	ma_nvkd	NVKD
FIELD	*	ma_phi	Phí
FIELD	*	ma_plkh	Mã phân loại
FIELD	*	ma_spct	Mã SPCT
FIELD	*	ma_thue	Mã thuế
FIELD	*	ma_tt	ĐKTT
FIELD	*	ma_vitri	Vị trí
FIELD	*	ma_vt	Mã VT
FIELD	*	menuid	Menu
FIELD	*	message	Lỗi:
FIELD	*	nam	Năm
FIELD	*	name	Nguyễn Văn A
FIELD	*	ng_gia	Nguyên giá
FIELD	*	ngay	KSD
FIELD	*	ngay_ad	Tên vật tư
FIELD	*	ngay_bdkh	Ngày GTCL
FIELD	*	ngay_ct	Ngày CT
FIELD	*	ngay_dh	Ngày ĐH
FIELD	*	ngay_giam	GT đã KH
FIELD	*	ngay_gt_cl	TK CCDC
FIELD	*	ngay_hd	Ngày HĐ
FIELD	*	ngay_hh	Nội dung
FIELD	*	ngay_lct	Ngày lập
FIELD	*	ngay_pn	Ngày PN
FIELD	*	ngay_px	Ngày PX
FIELD	*	ngay_vay	Tiền
FIELD	*	nguoi_gd	Người giao dịch
FIELD	*	nguoi_lap	Người lập
FIELD	*	nguoi_nhan	Người nhận
FIELD	*	nh_dk	ĐK
FIELD	*	nha_pp	Nhà phân phối
FIELD	*	nha_sx	Nhà sản xuất
FIELD	*	nhacungcap	Chọn nhà cung cấp...
FIELD	*	nhanvien	Chọn nhân viên...
FIELD	*	noi_dung	Giá trị NT
FIELD	*	nuoc_sx	Nước sản xuất
FIELD	*	placeholder	Nhập mã tài khoản...
FIELD	*	post2gl	Đã post GL
FIELD	*	post2in	Đã post IN
FIELD	*	pp_tinh_tggs_co	KSD
FIELD	*	pp_tinh_tggs_no	PP tính TGGS có
FIELD	*	ps_co	Ps có VND
FIELD	*	ps_co_nt	PS nợ
FIELD	*	ps_no	Ps nợ VND
FIELD	*	ps_no_nt	PS có NT
FIELD	*	san_pham	SP
FIELD	*	sl_dd_ck	SL DD CK
FIELD	*	sl_xuat	SL xuất
FIELD	*	sl_xuat_qd	SL xuất QĐ
FIELD	*	so_ct	Số CT
FIELD	*	so_ct0	Số HĐ
FIELD	*	so_dh	Số ĐH
FIELD	*	so_hd	Số HĐ
FIELD	*	so_hieu	Số ngày
FIELD	*	so_ku	Ngày vay
FIELD	*	so_ky	Số kỳ
FIELD	*	so_luong	Số lượng
FIELD	*	so_luong_qd	SL quy đổi
FIELD	*	so_pn	Số PN
FIELD	*	so_px	Số PX
FIELD	*	so_seri	Số seri
FIELD	*	so_seri_mhd	Mẫu HĐ
FIELD	*	spname	SP tính toán
FIELD	*	stt	Tên bút toán
FIELD	*	stt_rec	Số CT
FIELD	*	t_ck	Chiết khấu
FIELD	*	t_ck_ds	Chiết khấu doanh số
FIELD	*	t_ck_ds_nt	Chiết khấu doanh số NT
FIELD	*	t_ck_nt	Chiết khấu NT
FIELD	*	t_cp	Chi phí
FIELD	*	t_cp_nt	Chi phí NT
FIELD	*	t_gg	Giảm giá
FIELD	*	t_gg_nt	Giảm giá NT
FIELD	*	t_so_luong	Số lượng
FIELD	*	t_thue	Thuế
FIELD	*	t_thue_hh	Thuế HH
FIELD	*	t_thue_hh_nt	Thuế HH NT
FIELD	*	t_thue_nt	Thuế NT
FIELD	*	t_thue_ra	Tổng TT
FIELD	*	t_thue_vao	Thuế vào
FIELD	*	t_tien	Tiền
FIELD	*	t_tien0	Tổng tiền
FIELD	*	t_tien_hh	Tiền hàng hóa
FIELD	*	t_tien_hh_nt	Tiền HH NT
FIELD	*	t_tien_nt	Tiền NT
FIELD	*	t_tien_nt2	Tiền NT
FIELD	*	t_tt	Tổng TT
FIELD	*	t_tt_cp	TT chi phí
FIELD	*	t_tt_cp_nt	TT chi phí NT
FIELD	*	table1	Bảng 1
FIELD	*	table2	Bảng 2
FIELD	*	table3	Bảng 3
FIELD	*	tel_nhan	ĐT nhận
FIELD	*	ten_bt	Tên bút toán
FIELD	*	ten_cc	Số CT
FIELD	*	ten_cptt	Tên CPTT
FIELD	*	ten_ctgs	Số hiệu
FIELD	*	ten_hd	Tên HĐ
FIELD	*	ten_kh	Tên khách hàng
FIELD	*	ten_kh_vat	Tên NCC
FIELD	*	ten_kho	Tên kho
FIELD	*	ten_ku	Số KU
FIELD	*	ten_loai	Tên loại
FIELD	*	ten_nhkh	Ghi chú
FIELD	*	ten_nhspct	Tên nhóm
FIELD	*	ten_nv	Tên NV
FIELD	*	ten_nvkd	Tên NVKD
FIELD	*	ten_plkh	Loại
FIELD	*	ten_spct	Tên sản phẩm
FIELD	*	ten_tk	Tên tài khoản
FIELD	*	ten_vt	Tên vật tư
FIELD	*	text	Thanh toán nhà cung cấp
FIELD	*	thang	TK
FIELD	*	theospct	KSD
FIELD	*	thue_gtgt	VAT VND
FIELD	*	thue_gtgt_nt	Thuế NT
FIELD	*	thue_suat	Tổng tiền
FIELD	*	tien	Thành tiền
FIELD	*	tien0	Thành tiền VND
FIELD	*	tien2	Tiền bán VND
FIELD	*	tien_ck	Tiền chiết khấu
FIELD	*	tien_ck_nt	Tiền chiết khấu NT
FIELD	*	tien_nt	Tiền NT
FIELD	*	tien_nt2	Tiền NT
FIELD	*	tk	Tỷ giá
FIELD	*	tk_cc	TK chi phí
FIELD	*	tk_ck	TK chiết khấu
FIELD	*	tk_ck_ds	TK chiết khấu doanh số
FIELD	*	tk_cn	TK công nợ
FIELD	*	tk_co	Tổng tiền
FIELD	*	tk_cp	Mã BPSD
FIELD	*	tk_dd	TK dở dang
FIELD	*	tk_dtnb	TK DT nội bộ
FIELD	*	tk_du	TK đối ứng
FIELD	*	tk_gv	TK giá vốn
FIELD	*	tk_km	TK khuyến mại
FIELD	*	tk_me	TK công nợ
FIELD	*	tk_no	Tổng tiền
FIELD	*	tk_pb	Số ctừ
FIELD	*	tk_pt	TK phải thu
FIELD	*	tk_sc	PP tính TGGS nợ
FIELD	*	tk_thue	TK thuế
FIELD	*	tk_tl	TK trả lại
FIELD	*	tk_vt	Tk có
FIELD	*	tl_ck	%CK
FIELD	*	ton_kho	Tồn
FIELD	*	trang_thai	Trạng thái
FIELD	*	ts_gtgt	Thuế suất
FIELD	*	ts_nk	Thuế NK
FIELD	*	ts_ttdb	Thuế TTĐB
FIELD	*	ts_xk	Thuế XK
FIELD	*	ty_gia	Tỷ giá
FIELD	*	type	Mã CT
FIELD	*	user	Thời điểm
FIELD	*	vt_chinh	VT chính
OPTION	*	ctu1	0	Chứng từ
OPTION	*	ctu1	1	Kho
OPTION	*	ctu1	2	Mua
OPTION	*	ctu1	3	Bán
OPTION	*	detail		(mặc định)
OPTION	*	detail	MA_BP	Bộ phận
OPTION	*	detail	MA_HD	Hợp đồng
OPTION	*	detail	MA_HD	MA_HD — Hợp đồng
OPTION	*	detail	MA_HTTT	HTTT
OPTION	*	detail	MA_HTTT	Hình thức thanh toán
OPTION	*	detail	MA_KH	Khách hàng
OPTION	*	detail	MA_KH	MA_KH — Khách hàng
OPTION	*	detail	MA_KH	Nhà cung cấp
OPTION	*	detail	MA_NVKD	NVKD
OPTION	*	detail	MA_NX	Dạng Nhập/Xuất
OPTION	*	detail	MA_NX	Dạng nhập xuất
OPTION	*	detail	MA_NX	MA_NX — Dạng nhập xuất
OPTION	*	detail	MA_SPCT	MA_SPCT — Sản phẩm/công trình
OPTION	*	detail	MA_SPCT	S/P công trình
OPTION	*	detail	MA_SPCT	Sản phẩm công trình
OPTION	*	detail	MA_VT	MA_VT — Vật tư
OPTION	*	detail	MA_VT	Mặt hàng
OPTION	*	detail	MA_VT	Vật tư
OPTION	*	detail	Ma_HD	Ma_HD — Hợp đồng
OPTION	*	detail	Ma_KH	Khách hàng
OPTION	*	detail	Ma_NX	Ma_NX — Dạng nhập xuất
OPTION	*	detail	Ma_SPCT	Ma_SPCT — Sản phẩm/công trình
OPTION	*	detail	Ma_VT	Vật tư
OPTION	*	detail	Ma_bp	Ma_bp — Bộ phận
OPTION	*	detail	Ma_kho	Ma_kho — Kho
OPTION	*	group		(mặc định)
OPTION	*	group	MA_HD	MA_HD — Hợp đồng
OPTION	*	group	MA_KH	MA_KH — Khách hàng
OPTION	*	group	MA_NX	MA_NX — Dạng nhập xuất
OPTION	*	group	MA_SPCT	MA_SPCT — Sản phẩm/công trình
OPTION	*	group	MA_VT	MA_VT — Vật tư
OPTION	*	groupname		— không có nhóm —
OPTION	*	grouptype		Tất cả
OPTION	*	grouptype	CC	Công cụ dụng cụ
OPTION	*	grouptype	HH	Hàng hoá
OPTION	*	grouptype	MA_BP	Bộ phận
OPTION	*	grouptype	MA_HD	Hợp đồng
OPTION	*	grouptype	MA_HTTT	Hình thức thanh toán
OPTION	*	grouptype	MA_KH	Nhà cung cấp
OPTION	*	grouptype	MA_KHO	Kho
OPTION	*	grouptype	MA_LO	Lô
OPTION	*	grouptype	MA_PHI	Phí
OPTION	*	grouptype	MA_SPCT	Sản phẩm công trình
OPTION	*	grouptype	MA_VT	Vật tư
OPTION	*	grouptype	STT_REC	Chứng từ
OPTION	*	grouptype	TP	Thành phẩm
OPTION	*	grouptype	VL	Vật liệu
OPTION	*	loai_ct		(Tất cả)
OPTION	*	loai_ct	SO1	Đơn đặt hàng
OPTION	*	loai_ct	SO3	Hoá đơn bán hàng
OPTION	*	loai_ct	SO4	Hàng bán bị trả lại
OPTION	*	loai_ct	SO5	Hoá đơn dịch vụ
OPTION	*	loai_gd		(Không nhóm)
OPTION	*	loai_gd		Tất cả
OPTION	*	loai_gd	%	% - Tất cả
OPTION	*	loai_gd	0	0 - Tất cả (SP đổi thành %)
OPTION	*	loai_gd	0	Chứng từ
OPTION	*	loai_gd	1	1
OPTION	*	loai_gd	1	Kho
OPTION	*	loai_gd	1	Nhập kho
OPTION	*	loai_gd	2	Mua
OPTION	*	loai_gd	2	Xuất kho
OPTION	*	loai_gd	3	Bán
OPTION	*	loai_gd	MA_BP	Bộ phận
OPTION	*	loai_gd	MA_NX	Dạng nhập xuất
OPTION	*	loai_gd	MA_VT	Vật tư
OPTION	*	loai_gd	Ma_HD	Hợp đồng
OPTION	*	loai_gd	Ma_KH	Nhà cung cấp
OPTION	*	loai_gd	Ma_SPCT	Sản phẩm, công trình
OPTION	*	loai_gd	STT_REC	Chứng từ
OPTION	*	loai_pn	0	Chứng từ
OPTION	*	loai_pn	1	Kho
OPTION	*	loai_pn	2	Mua
OPTION	*	loai_pn	3	Bán
OPTION	*	loai_px		Tất cả
OPTION	*	loai_px	IN2	Phiếu xuất kho
OPTION	*	loai_px	IN3	Phiếu xuất điều chuyển kho
OPTION	*	loai_px	IN5	Phiếu xuất công cụ dụng cụ
OPTION	*	loai_px	PO5	Phiếu xuất trả lại nhà cung cấp
OPTION	*	loai_px	SO3	Hoá đơn bán hàng
OPTION	*	ma_ct		(Tất cả)
OPTION	*	ma_ct	PO1	Đơn hàng mua
OPTION	*	ma_ct	PO3	Hoá đơn mua hàng trong nước
OPTION	*	ma_ct	PO4	Phiếu nhập chi phí mua hàng
OPTION	*	ma_ct	PO5	Phiếu xuất trả lại nhà cung cấp
OPTION	*	ma_ct	PO6	Hoá đơn mua dịch vụ
OPTION	*	ma_ct	PO7	Hoá đơn mua hàng nhập khẩu
OPTION	*	ma_hd	1	1 — Bán
OPTION	*	ma_hd	2	2 — Mua
OPTION	*	ma_kh		(mặc định)
OPTION	*	ma_kh		— Chọn —
OPTION	*	ma_kh	0	0 - Không tính PS điều chuyển
OPTION	*	ma_kh	1	1 - Có tính
OPTION	*	ma_ku	1	Tháng
OPTION	*	ma_ku	2	Năm
OPTION	*	ma_mau	I	I — Bảng cân đối kế toán
OPTION	*	ma_mau	IX	IX — Lưu chuyển tiền tệ
OPTION	*	ma_mau	VI01	VI.01
OPTION	*	ma_mau	VI02B	VI.02B
OPTION	*	ma_mau	VI02a	VI.02a
OPTION	*	ma_mau	VI02c	VI.02c
OPTION	*	ma_mau	VI03	VI.03
OPTION	*	ma_mau	VI04	VI.04
OPTION	*	ma_mau	VI05	VI.05
OPTION	*	ma_mau	VI06	VI.06
OPTION	*	ma_mau	VI0708	VI.07-08
OPTION	*	ma_mau	VI08b	VI.08b
OPTION	*	ma_mau	VI09	VI.09
OPTION	*	ma_mau	VI10	VI.10
OPTION	*	ma_mau	VI11	VI.11
OPTION	*	ma_mau	VI12	VI.12
OPTION	*	ma_mau	VI13	VI.13
OPTION	*	ma_mau	VI15A	VI.15a
OPTION	*	ma_mau	VI15D	VI.15d
OPTION	*	ma_mau	VI15c	VI.15c
OPTION	*	ma_mau	VI16	VI.16
OPTION	*	ma_mau	VI17	VI.17
OPTION	*	ma_mau	VI18	VI.18
OPTION	*	ma_mau	VI211	VI.211
OPTION	*	ma_mau	VI212	VI.212
OPTION	*	ma_mau	VI23	VI.23
OPTION	*	ma_mau	VI25a	VI.25a
OPTION	*	ma_mau	VI25b	VI.25b
OPTION	*	ma_mau	VI29B	VI.29B
OPTION	*	ma_mau	VII	VII — Thuyết minh BCTC
OPTION	*	ma_mau	VIII	VIII
OPTION	*	ma_mau	X	X
OPTION	*	ma_nhkh		— Chọn nhóm —
OPTION	*	ma_nt		(mặc định)
OPTION	*	ma_nt		— Chọn ngoại tệ —
OPTION	*	ma_nt	0	0 - Đồng tiền hạch toán
OPTION	*	ma_nt	1	1 - Ngoại tệ
OPTION	*	ma_plkh	1	PL1 - Phân loại chính
OPTION	*	ma_plkh	2	PL2 - Phân loại phụ
OPTION	*	ma_plkh	3	PL3 - Phân loại bổ sung
OPTION	*	ma_plkh2		— Chọn —
OPTION	*	ma_plkh3		— Chọn —
OPTION	*	mau		(Không nhóm)
OPTION	*	mau		(Tất cả)
OPTION	*	mau		Tất cả
OPTION	*	mau	0	Tất cả
OPTION	*	mau	0	Đơn vị kho
OPTION	*	mau	0	Đơn vị tính Kho
OPTION	*	mau	1	Theo tháng
OPTION	*	mau	1	Tài sản
OPTION	*	mau	1	Đơn vị mua
OPTION	*	mau	1	Đơn vị tính Mua
OPTION	*	mau	2	Công cụ
OPTION	*	mau	2	Theo quý
OPTION	*	mau	2	Đơn vị bán
OPTION	*	mau	2	Đơn vị tính Bán
OPTION	*	mau	3	Theo năm
OPTION	*	mau	IN1	Phiếu nhập kho
OPTION	*	mau	IN2	IN2 - Phiếu xuất kho
OPTION	*	mau	IN2	Phiếu xuất kho
OPTION	*	mau	IN3	IN3 - Xuất điều chuyển kho
OPTION	*	mau	IN3	Phiếu xuất điều chuyển kho
OPTION	*	mau	IN4	Phiếu nhập chuyển kho
OPTION	*	mau	IN5	IN5 - Xuất công cụ dụng cụ
OPTION	*	mau	IN5	Phiếu xuất công cụ dụng cụ
OPTION	*	mau	IN6	IN6 - Tháo dỡ lắp ráp
OPTION	*	mau	MA_BP	Bộ phận
OPTION	*	mau	MA_BP	Mã bộ phận
OPTION	*	mau	MA_HD	Hợp đồng
OPTION	*	mau	MA_HTTT	Hình thức thanh toán
OPTION	*	mau	MA_KH	Khách hàng
OPTION	*	mau	MA_KH	Nhà cung cấp
OPTION	*	mau	MA_KHO	Kho
OPTION	*	mau	MA_LO	Lô
OPTION	*	mau	MA_NVKD	Nhân viên kinh doanh
OPTION	*	mau	MA_NX	Dạng Nhập/Xuất
OPTION	*	mau	MA_NX	Dạng nhập xuất
OPTION	*	mau	MA_PHI	Mã phí
OPTION	*	mau	MA_PHI	Phí
OPTION	*	mau	MA_SPCT	Mã SPCT
OPTION	*	mau	MA_SPCT	S/P công trình
OPTION	*	mau	MA_SPCT	Sản phẩm
OPTION	*	mau	MA_SPCT	Sản phẩm công trình
OPTION	*	mau	MA_VT	Mặt hàng
OPTION	*	mau	MA_VT	Vật tư
OPTION	*	mau	Ma_HD	Hợp đồng
OPTION	*	mau	Ma_HTTT	Hình thức thanh toán
OPTION	*	mau	Ma_KH	Khách hàng
OPTION	*	mau	Ma_bpsd	Bộ phận sử dụng
OPTION	*	mau	NAM	Theo Năm
OPTION	*	mau	NAM	Theo năm
OPTION	*	mau	PO1	PO1 - Đơn mua hàng
OPTION	*	mau	PO1	Đơn hàng mua
OPTION	*	mau	PO2	PO2 - Hợp đồng mua hàng
OPTION	*	mau	PO3	Hoá đơn mua hàng trong nước
OPTION	*	mau	PO3	PO3 - Hóa đơn mua hàng
OPTION	*	mau	PO4	PO4 - Hóa đơn mua hàng dịch vụ
OPTION	*	mau	PO4	Phiếu nhập chi phí mua hàng
OPTION	*	mau	PO5	PO5 - Phiếu chi phí mua hàng
OPTION	*	mau	PO5	Phiếu xuất trả lại nhà cung cấp
OPTION	*	mau	PO6	Hoá đơn mua dịch vụ
OPTION	*	mau	PO6	PO6 - Phiếu xuất trả lại NCC
OPTION	*	mau	PO7	Hoá đơn mua hàng nhập khẩu
OPTION	*	mau	QUY	Theo Quý
OPTION	*	mau	QUY	Theo quý
OPTION	*	mau	SO3	Hoá đơn bán hàng
OPTION	*	mau	SO4	Phiếu nhập hàng bán bị trả lại
OPTION	*	mau	STT_REC	Chứng từ
OPTION	*	mau	THANG	Theo tháng
OPTION	*	mau	TK	Tài khoản
OPTION	*	mau	TK_DU	Tài khoản đối ứng
OPTION	*	mau	ma_bo	Mã bộ phận
OPTION	*	mau	ma_nhts1	Nhóm tài sản 1
OPTION	*	mau	ma_nhts2	Nhóm tài sản 2
OPTION	*	mau	ma_nhts3	Nhóm tài sản 3
OPTION	*	mau	ma_phi	Mã phí
OPTION	*	mau	ma_phi	Phí
OPTION	*	mau	ma_spct	Mã sản phẩm công trình
OPTION	*	mau	ma_spct	Sản phẩm công trình
OPTION	*	moduleid	1	1
OPTION	*	moduleid	2	2
OPTION	*	moduleid	3	3
OPTION	*	moduleid	4	4
OPTION	*	nam	C	Có
OPTION	*	nam	N	Nợ
OPTION	*	nam	NAM	NAM — Theo năm
OPTION	*	nam	QUY	QUY — Theo quý
OPTION	*	nam	THANG	THANG — Theo tháng
OPTION	*	ngay1	0	Đơn vị gốc
OPTION	*	ngay1	1	Đơn vị nhỏ nhất
OPTION	*	ngay1	2	Đơn vị lớn nhất
OPTION	*	ngay1	en-US	English
OPTION	*	ngay1	vi-VN	Tiếng Việt
OPTION	*	ngoai_te	0	Theo VND
OPTION	*	ngoai_te	1	Theo ngoại tệ
OPTION	*	phan_he	0	0
OPTION	*	phan_he	1	1
OPTION	*	phan_he	2	2
OPTION	*	phuong_phap	1	Dư nợ giảm dần
OPTION	*	phuong_phap	2	Lãi kép đều
OPTION	*	phuong_phap	3	Lãi đơn đều
OPTION	*	phuong_phap	4	Dư nợ giảm dần hàng tháng
OPTION	*	pso_ct1		0 - Tất cả
OPTION	*	pso_ct1	0	0 - Tất cả
OPTION	*	pso_ct1	1	1 - Nợ
OPTION	*	pso_ct1	1	1 - Phát sinh nợ
OPTION	*	pso_ct1	2	2 - Có
OPTION	*	pso_ct1	2	2 - Phát sinh có
OPTION	*	ptk	0	0 - PS Có
OPTION	*	ptk	1	1 - PS Nợ
OPTION	*	search		Tất cả loại
OPTION	*	search	1	1
OPTION	*	search	1	PL1 - Chính
OPTION	*	search	2	2
OPTION	*	search	2	PL2 - Phụ
OPTION	*	search	3	PL3 - Bổ sung
OPTION	*	search	G	G — Giảm
OPTION	*	search	T	T — Tăng
OPTION	*	soct1		Chứng từ
OPTION	*	soct1	0	Chứng từ
OPTION	*	soct1	1	Theo ĐVT
OPTION	*	soct1	1	Tồn Kho
OPTION	*	soct1	2	Mua
OPTION	*	soct1	3	Bán
OPTION	*	submenuid		— không có —
OPTION	*	tieu_de		(mặc định)
OPTION	*	tieu_de	0	0 - Kho
OPTION	*	tieu_de	0	0 - Tất cả
OPTION	*	tieu_de	1	1 - Lấy PS Nợ
OPTION	*	tieu_de	1	1 - Mua
OPTION	*	tieu_de	1	1 - Nhập
OPTION	*	tieu_de	2	2 - Bán
OPTION	*	tieu_de	2	2 - Xuất
OPTION	*	tieu_de	IN2	IN2
OPTION	*	tieu_de	IN3	IN3
OPTION	*	tieu_de	IN5	IN5
OPTION	*	tieu_de	MA_KH	MA_KH — Khách hàng
OPTION	*	tieu_de	MA_VT	MA_VT — Vật tư
OPTION	*	tieu_de	Ma_HD	Ma_HD — Hợp đồng
OPTION	*	tieu_de	Ma_NX	Ma_NX — Dạng nhập xuất
OPTION	*	tieu_de	Ma_SPCT	Ma_SPCT — Sản phẩm/công trình
OPTION	*	tieu_de	Ma_bp	Ma_bp — Bộ phận
OPTION	*	tieu_de	Ma_kho	Ma_kho — Kho
OPTION	*	tieu_de	NAM	NAM — Theo năm
OPTION	*	tieu_de	PO5	PO5
OPTION	*	tieu_de	QUY	QUY — Theo quý
OPTION	*	tieu_de	SO2	SO2
OPTION	*	tieu_de	SO3	SO3
OPTION	*	tieu_de	THANG	THANG — Theo tháng
OPTION	ca	ma_kh		— Chọn —
OPTION	ca	ma_ku	1	Tháng
OPTION	ca	ma_ku	2	Năm
OPTION	ca	ma_nhkh		— Chọn nhóm —
OPTION	ca	ma_nt		— Chọn ngoại tệ —
OPTION	ca	ma_plkh2		— Chọn —
OPTION	ca	ma_plkh3		— Chọn —
OPTION	ca	phuong_phap	1	Dư nợ giảm dần
OPTION	ca	phuong_phap	2	Lãi kép đều
OPTION	ca	phuong_phap	3	Lãi đơn đều
OPTION	ca	phuong_phap	4	Dư nợ giảm dần hàng tháng
OPTION	fa	mau		(Không nhóm)
OPTION	fa	mau	0	Tất cả
OPTION	fa	mau	1	Tài sản
OPTION	fa	mau	2	Công cụ
OPTION	fa	mau	Ma_bpsd	Bộ phận sử dụng
OPTION	fa	mau	ma_nhts1	Nhóm tài sản 1
OPTION	fa	mau	ma_nhts2	Nhóm tài sản 2
OPTION	fa	mau	ma_nhts3	Nhóm tài sản 3
OPTION	fa	mau	ma_phi	Phí
OPTION	fa	mau	ma_spct	Sản phẩm công trình
OPTION	fa	search	1	1
OPTION	fa	search	2	2
OPTION	fa	search	G	G — Giảm
OPTION	fa	search	T	T — Tăng
OPTION	gl	ma_mau	I	I — Bảng cân đối kế toán
OPTION	gl	ma_mau	IX	IX — Lưu chuyển tiền tệ
OPTION	gl	ma_mau	VI01	VI.01
OPTION	gl	ma_mau	VI02B	VI.02B
OPTION	gl	ma_mau	VI02a	VI.02a
OPTION	gl	ma_mau	VI02c	VI.02c
OPTION	gl	ma_mau	VI03	VI.03
OPTION	gl	ma_mau	VI04	VI.04
OPTION	gl	ma_mau	VI05	VI.05
OPTION	gl	ma_mau	VI06	VI.06
OPTION	gl	ma_mau	VI0708	VI.07-08
OPTION	gl	ma_mau	VI08b	VI.08b
OPTION	gl	ma_mau	VI09	VI.09
OPTION	gl	ma_mau	VI10	VI.10
OPTION	gl	ma_mau	VI11	VI.11
OPTION	gl	ma_mau	VI12	VI.12
OPTION	gl	ma_mau	VI13	VI.13
OPTION	gl	ma_mau	VI15A	VI.15a
OPTION	gl	ma_mau	VI15D	VI.15d
OPTION	gl	ma_mau	VI15c	VI.15c
OPTION	gl	ma_mau	VI16	VI.16
OPTION	gl	ma_mau	VI17	VI.17
OPTION	gl	ma_mau	VI18	VI.18
OPTION	gl	ma_mau	VI211	VI.211
OPTION	gl	ma_mau	VI212	VI.212
OPTION	gl	ma_mau	VI23	VI.23
OPTION	gl	ma_mau	VI25a	VI.25a
OPTION	gl	ma_mau	VI25b	VI.25b
OPTION	gl	ma_mau	VI29B	VI.29B
OPTION	gl	ma_mau	VII	VII — Thuyết minh BCTC
OPTION	gl	ma_mau	VIII	VIII
OPTION	gl	ma_mau	X	X
OPTION	gl	mau		(Không nhóm)
OPTION	gl	mau		Tất cả
OPTION	gl	mau	1	Theo tháng
OPTION	gl	mau	2	Theo quý
OPTION	gl	mau	3	Theo năm
OPTION	gl	mau	MA_BP	Bộ phận
OPTION	gl	mau	MA_BP	Mã bộ phận
OPTION	gl	mau	MA_HD	Hợp đồng
OPTION	gl	mau	MA_KH	Khách hàng
OPTION	gl	mau	MA_PHI	Mã phí
OPTION	gl	mau	MA_PHI	Phí
OPTION	gl	mau	MA_SPCT	Mã SPCT
OPTION	gl	mau	MA_SPCT	Sản phẩm
OPTION	gl	mau	TK	Tài khoản
OPTION	gl	mau	TK_DU	Tài khoản đối ứng
OPTION	gl	mau	ma_bo	Mã bộ phận
OPTION	gl	mau	ma_phi	Mã phí
OPTION	gl	mau	ma_spct	Mã sản phẩm công trình
OPTION	gl	moduleid	1	1
OPTION	gl	moduleid	2	2
OPTION	gl	moduleid	3	3
OPTION	gl	moduleid	4	4
OPTION	gl	nam	C	Có
OPTION	gl	nam	N	Nợ
OPTION	gl	pso_ct1		0 - Tất cả
OPTION	gl	pso_ct1	0	0 - Tất cả
OPTION	gl	pso_ct1	1	1 - Nợ
OPTION	gl	pso_ct1	1	1 - Phát sinh nợ
OPTION	gl	pso_ct1	2	2 - Có
OPTION	gl	pso_ct1	2	2 - Phát sinh có
OPTION	gl	ptk	0	0 - PS Có
OPTION	gl	ptk	1	1 - PS Nợ
OPTION	gl	tieu_de	0	0 - Tất cả
OPTION	gl	tieu_de	1	1 - Lấy PS Nợ
OPTION	in	ctu1	0	Chứng từ
OPTION	in	ctu1	1	Kho
OPTION	in	ctu1	2	Mua
OPTION	in	ctu1	3	Bán
OPTION	in	detail		(mặc định)
OPTION	in	detail	MA_HD	Hợp đồng
OPTION	in	detail	MA_HD	MA_HD — Hợp đồng
OPTION	in	detail	MA_KH	Khách hàng
OPTION	in	detail	MA_KH	MA_KH — Khách hàng
OPTION	in	detail	MA_KH	Nhà cung cấp
OPTION	in	detail	MA_NX	Dạng Nhập/Xuất
OPTION	in	detail	MA_NX	Dạng nhập xuất
OPTION	in	detail	MA_NX	MA_NX — Dạng nhập xuất
OPTION	in	detail	MA_SPCT	MA_SPCT — Sản phẩm/công trình
OPTION	in	detail	MA_SPCT	Sản phẩm công trình
OPTION	in	detail	MA_VT	MA_VT — Vật tư
OPTION	in	detail	MA_VT	Mặt hàng
OPTION	in	detail	Ma_HD	Ma_HD — Hợp đồng
OPTION	in	detail	Ma_NX	Ma_NX — Dạng nhập xuất
OPTION	in	detail	Ma_SPCT	Ma_SPCT — Sản phẩm/công trình
OPTION	in	detail	Ma_bp	Ma_bp — Bộ phận
OPTION	in	detail	Ma_kho	Ma_kho — Kho
OPTION	in	group		(mặc định)
OPTION	in	group	MA_HD	MA_HD — Hợp đồng
OPTION	in	group	MA_KH	MA_KH — Khách hàng
OPTION	in	group	MA_NX	MA_NX — Dạng nhập xuất
OPTION	in	group	MA_SPCT	MA_SPCT — Sản phẩm/công trình
OPTION	in	group	MA_VT	MA_VT — Vật tư
OPTION	in	grouptype		Tất cả
OPTION	in	grouptype	CC	Công cụ dụng cụ
OPTION	in	grouptype	HH	Hàng hoá
OPTION	in	grouptype	TP	Thành phẩm
OPTION	in	grouptype	VL	Vật liệu
OPTION	in	loai_gd		(Không nhóm)
OPTION	in	loai_gd		Tất cả
OPTION	in	loai_gd	%	% - Tất cả
OPTION	in	loai_gd	0	0 - Tất cả (SP đổi thành %)
OPTION	in	loai_gd	0	Chứng từ
OPTION	in	loai_gd	1	1
OPTION	in	loai_gd	1	Kho
OPTION	in	loai_gd	1	Nhập kho
OPTION	in	loai_gd	2	Mua
OPTION	in	loai_gd	2	Xuất kho
OPTION	in	loai_gd	3	Bán
OPTION	in	loai_gd	MA_BP	Bộ phận
OPTION	in	loai_gd	MA_NX	Dạng nhập xuất
OPTION	in	loai_gd	MA_VT	Vật tư
OPTION	in	loai_gd	Ma_HD	Hợp đồng
OPTION	in	loai_gd	Ma_KH	Nhà cung cấp
OPTION	in	loai_gd	Ma_SPCT	Sản phẩm, công trình
OPTION	in	loai_gd	STT_REC	Chứng từ
OPTION	in	loai_pn	0	Chứng từ
OPTION	in	loai_pn	1	Kho
OPTION	in	loai_pn	2	Mua
OPTION	in	loai_pn	3	Bán
OPTION	in	loai_px		Tất cả
OPTION	in	loai_px	IN2	Phiếu xuất kho
OPTION	in	loai_px	IN3	Phiếu xuất điều chuyển kho
OPTION	in	loai_px	IN5	Phiếu xuất công cụ dụng cụ
OPTION	in	loai_px	PO5	Phiếu xuất trả lại nhà cung cấp
OPTION	in	loai_px	SO3	Hoá đơn bán hàng
OPTION	in	ma_kh		(mặc định)
OPTION	in	ma_kh	0	0 - Không tính PS điều chuyển
OPTION	in	ma_kh	1	1 - Có tính
OPTION	in	ma_nt		(mặc định)
OPTION	in	ma_nt	0	0 - Đồng tiền hạch toán
OPTION	in	ma_nt	1	1 - Ngoại tệ
OPTION	in	mau		Tất cả
OPTION	in	mau	0	Đơn vị kho
OPTION	in	mau	0	Đơn vị tính Kho
OPTION	in	mau	1	Đơn vị mua
OPTION	in	mau	1	Đơn vị tính Mua
OPTION	in	mau	2	Đơn vị bán
OPTION	in	mau	2	Đơn vị tính Bán
OPTION	in	mau	IN1	Phiếu nhập kho
OPTION	in	mau	IN2	IN2 - Phiếu xuất kho
OPTION	in	mau	IN2	Phiếu xuất kho
OPTION	in	mau	IN3	IN3 - Xuất điều chuyển kho
OPTION	in	mau	IN3	Phiếu xuất điều chuyển kho
OPTION	in	mau	IN4	Phiếu nhập chuyển kho
OPTION	in	mau	IN5	IN5 - Xuất công cụ dụng cụ
OPTION	in	mau	IN5	Phiếu xuất công cụ dụng cụ
OPTION	in	mau	IN6	IN6 - Tháo dỡ lắp ráp
OPTION	in	mau	MA_HD	Hợp đồng
OPTION	in	mau	MA_KH	Khách hàng
OPTION	in	mau	MA_KH	Nhà cung cấp
OPTION	in	mau	MA_NX	Dạng Nhập/Xuất
OPTION	in	mau	MA_NX	Dạng nhập xuất
OPTION	in	mau	MA_SPCT	Sản phẩm công trình
OPTION	in	mau	MA_VT	Mặt hàng
OPTION	in	mau	PO3	Hoá đơn mua hàng trong nước
OPTION	in	mau	PO5	Phiếu xuất trả lại nhà cung cấp
OPTION	in	mau	PO7	Hoá đơn mua hàng nhập khẩu
OPTION	in	mau	SO3	Hoá đơn bán hàng
OPTION	in	mau	SO4	Phiếu nhập hàng bán bị trả lại
OPTION	in	ngay1	0	Đơn vị gốc
OPTION	in	ngay1	1	Đơn vị nhỏ nhất
OPTION	in	ngay1	2	Đơn vị lớn nhất
OPTION	in	ngoai_te	0	Theo VND
OPTION	in	ngoai_te	1	Theo ngoại tệ
OPTION	in	soct1		Chứng từ
OPTION	in	soct1	0	Chứng từ
OPTION	in	soct1	1	Theo ĐVT
OPTION	in	soct1	1	Tồn Kho
OPTION	in	soct1	2	Mua
OPTION	in	soct1	3	Bán
OPTION	in	tieu_de		(mặc định)
OPTION	in	tieu_de	0	0 - Kho
OPTION	in	tieu_de	1	1 - Mua
OPTION	in	tieu_de	1	1 - Nhập
OPTION	in	tieu_de	2	2 - Bán
OPTION	in	tieu_de	2	2 - Xuất
OPTION	in	tieu_de	IN2	IN2
OPTION	in	tieu_de	IN3	IN3
OPTION	in	tieu_de	IN5	IN5
OPTION	in	tieu_de	MA_KH	MA_KH — Khách hàng
OPTION	in	tieu_de	MA_VT	MA_VT — Vật tư
OPTION	in	tieu_de	Ma_HD	Ma_HD — Hợp đồng
OPTION	in	tieu_de	Ma_NX	Ma_NX — Dạng nhập xuất
OPTION	in	tieu_de	Ma_SPCT	Ma_SPCT — Sản phẩm/công trình
OPTION	in	tieu_de	Ma_bp	Ma_bp — Bộ phận
OPTION	in	tieu_de	Ma_kho	Ma_kho — Kho
OPTION	in	tieu_de	PO5	PO5
OPTION	in	tieu_de	SO2	SO2
OPTION	in	tieu_de	SO3	SO3
OPTION	po	detail	MA_BP	Bộ phận
OPTION	po	detail	MA_HD	Hợp đồng
OPTION	po	detail	MA_HTTT	Hình thức thanh toán
OPTION	po	detail	MA_KH	Nhà cung cấp
OPTION	po	detail	MA_VT	Vật tư
OPTION	po	grouptype	MA_BP	Bộ phận
OPTION	po	grouptype	MA_HD	Hợp đồng
OPTION	po	grouptype	MA_HTTT	Hình thức thanh toán
OPTION	po	grouptype	MA_KH	Nhà cung cấp
OPTION	po	grouptype	MA_KHO	Kho
OPTION	po	grouptype	MA_LO	Lô
OPTION	po	grouptype	MA_PHI	Phí
OPTION	po	grouptype	MA_SPCT	Sản phẩm công trình
OPTION	po	grouptype	MA_VT	Vật tư
OPTION	po	grouptype	STT_REC	Chứng từ
OPTION	po	ma_ct		(Tất cả)
OPTION	po	ma_ct	PO1	Đơn hàng mua
OPTION	po	ma_ct	PO3	Hoá đơn mua hàng trong nước
OPTION	po	ma_ct	PO4	Phiếu nhập chi phí mua hàng
OPTION	po	ma_ct	PO5	Phiếu xuất trả lại nhà cung cấp
OPTION	po	ma_ct	PO6	Hoá đơn mua dịch vụ
OPTION	po	ma_ct	PO7	Hoá đơn mua hàng nhập khẩu
OPTION	po	ma_kh		— Chọn —
OPTION	po	ma_nhkh		— Chọn nhóm —
OPTION	po	ma_plkh2		— Chọn —
OPTION	po	ma_plkh3		— Chọn —
OPTION	po	mau		(Tất cả)
OPTION	po	mau		Tất cả
OPTION	po	mau	MA_BP	Bộ phận
OPTION	po	mau	MA_HD	Hợp đồng
OPTION	po	mau	MA_HTTT	Hình thức thanh toán
OPTION	po	mau	MA_KH	Nhà cung cấp
OPTION	po	mau	MA_SPCT	Sản phẩm công trình
OPTION	po	mau	MA_VT	Vật tư
OPTION	po	mau	NAM	Theo năm
OPTION	po	mau	PO1	PO1 - Đơn mua hàng
OPTION	po	mau	PO1	Đơn hàng mua
OPTION	po	mau	PO2	PO2 - Hợp đồng mua hàng
OPTION	po	mau	PO3	Hoá đơn mua hàng trong nước
OPTION	po	mau	PO3	PO3 - Hóa đơn mua hàng
OPTION	po	mau	PO4	PO4 - Hóa đơn mua hàng dịch vụ
OPTION	po	mau	PO4	Phiếu nhập chi phí mua hàng
OPTION	po	mau	PO5	PO5 - Phiếu chi phí mua hàng
OPTION	po	mau	PO5	Phiếu xuất trả lại nhà cung cấp
OPTION	po	mau	PO6	Hoá đơn mua dịch vụ
OPTION	po	mau	PO6	PO6 - Phiếu xuất trả lại NCC
OPTION	po	mau	PO7	Hoá đơn mua hàng nhập khẩu
OPTION	po	mau	QUY	Theo quý
OPTION	po	mau	STT_REC	Chứng từ
OPTION	po	mau	THANG	Theo tháng
OPTION	po	tieu_de	NAM	NAM — Theo năm
OPTION	po	tieu_de	QUY	QUY — Theo quý
OPTION	po	tieu_de	THANG	THANG — Theo tháng
OPTION	si	groupname		— không có nhóm —
OPTION	si	ngay1	en-US	English
OPTION	si	ngay1	vi-VN	Tiếng Việt
OPTION	si	phan_he	0	0
OPTION	si	phan_he	1	1
OPTION	si	phan_he	2	2
OPTION	si	submenuid		— không có —
OPTION	so	detail	MA_BP	Bộ phận
OPTION	so	detail	MA_HD	Hợp đồng
OPTION	so	detail	MA_HTTT	HTTT
OPTION	so	detail	MA_NVKD	NVKD
OPTION	so	detail	MA_SPCT	S/P công trình
OPTION	so	detail	Ma_KH	Khách hàng
OPTION	so	detail	Ma_VT	Vật tư
OPTION	so	loai_ct		(Tất cả)
OPTION	so	loai_ct	SO1	Đơn đặt hàng
OPTION	so	loai_ct	SO3	Hoá đơn bán hàng
OPTION	so	loai_ct	SO4	Hàng bán bị trả lại
OPTION	so	loai_ct	SO5	Hoá đơn dịch vụ
OPTION	so	ma_hd	1	1 — Bán
OPTION	so	ma_hd	2	2 — Mua
OPTION	so	ma_kh		— Chọn —
OPTION	so	ma_nhkh		— Chọn nhóm —
OPTION	so	ma_plkh	1	PL1 - Phân loại chính
OPTION	so	ma_plkh	2	PL2 - Phân loại phụ
OPTION	so	ma_plkh	3	PL3 - Phân loại bổ sung
OPTION	so	ma_plkh2		— Chọn —
OPTION	so	ma_plkh3		— Chọn —
OPTION	so	mau		Tất cả
OPTION	so	mau	MA_BP	Bộ phận
OPTION	so	mau	MA_HD	Hợp đồng
OPTION	so	mau	MA_HTTT	Hình thức thanh toán
OPTION	so	mau	MA_KH	Khách hàng
OPTION	so	mau	MA_KHO	Kho
OPTION	so	mau	MA_LO	Lô
OPTION	so	mau	MA_NVKD	Nhân viên kinh doanh
OPTION	so	mau	MA_SPCT	S/P công trình
OPTION	so	mau	MA_SPCT	Sản phẩm công trình
OPTION	so	mau	MA_VT	Vật tư
OPTION	so	mau	Ma_HD	Hợp đồng
OPTION	so	mau	Ma_HTTT	Hình thức thanh toán
OPTION	so	mau	Ma_KH	Khách hàng
OPTION	so	mau	NAM	Theo Năm
OPTION	so	mau	QUY	Theo Quý
OPTION	so	mau	STT_REC	Chứng từ
OPTION	so	mau	THANG	Theo tháng
OPTION	so	nam	NAM	NAM — Theo năm
OPTION	so	nam	QUY	QUY — Theo quý
OPTION	so	nam	THANG	THANG — Theo tháng
OPTION	so	search		Tất cả loại
OPTION	so	search	1	PL1 - Chính
OPTION	so	search	2	PL2 - Phụ
OPTION	so	search	3	PL3 - Bổ sung
"""

/// Bảng metadata màn hình — parse một lần lúc khởi động.
enum PortalScreens {
    private static let parsed: Parsed = {
        var screens: [String: PortalScreenMeta] = [:]
        var filterLabels: [String: [String: String]] = [:]
        var fieldLabels: [String: [String: String]] = [:]
        var options: [String: [String: [PortalFilterOption]]] = [:]

        for rawLine in portalScreenTable.split(separator: "\n", omittingEmptySubsequences: true) {
            let cols = rawLine.split(separator: "\t", omittingEmptySubsequences: false).map(String.init)
            guard let tag = cols.first else { continue }
            switch tag {
            case "SCREEN":
                guard cols.count >= 10 else { continue }
                let meta = PortalScreenMeta(
                    route: cols[1],
                    endpoint: cols[2],
                    kind: cols[3],
                    idField: cols[4].isEmpty ? nil : cols[4],
                    hasShow: cols[5] == "1",
                    hasDetails: cols[6] == "1",
                    writable: cols[7] == "1",
                    fields: cols[8].isEmpty ? [] : cols[8].split(separator: ",").map(String.init),
                    filters: cols[9].isEmpty ? [] : cols[9].split(separator: ",").map(String.init)
                )
                screens[meta.route] = meta
            case "FILTER":
                guard cols.count >= 4 else { continue }
                filterLabels[cols[1], default: [:]][cols[2]] = cols[3]
            case "FIELD":
                guard cols.count >= 4 else { continue }
                fieldLabels[cols[1], default: [:]][cols[2]] = cols[3]
            case "OPTION":
                guard cols.count >= 5 else { continue }
                options[cols[1], default: [:]][cols[2], default: []].append(
                    PortalFilterOption(value: cols[3], label: cols[4])
                )
            default:
                break
            }
        }

        // Bỏ trùng option (giữ thứ tự)
        for scope in options.keys {
            guard var scopeOptions = options[scope] else { continue }
            for key in scopeOptions.keys {
                var seen = Set<String>()
                scopeOptions[key] = (scopeOptions[key] ?? []).filter {
                    seen.insert($0.value).inserted
                }
            }
            options[scope] = scopeOptions
        }

        return Parsed(screens: screens, filterLabels: filterLabels, fieldLabels: fieldLabels, options: options)
    }()

    private struct Parsed {
        let screens: [String: PortalScreenMeta]
        let filterLabels: [String: [String: String]]
        let fieldLabels: [String: [String: String]]
        let options: [String: [String: [PortalFilterOption]]]
    }

    static var all: [String: PortalScreenMeta] { parsed.screens }
    static var count: Int { parsed.screens.count }

    /// Metadata màn hình theo `portal.route` của menu (vd `in.dict.indmkho`).
    static func meta(route: String) -> PortalScreenMeta? { parsed.screens[route] }

    /// Nhãn tiếng Việt của một field/cột — lấy từ view Portal, fallback tên cột thô.
    static func fieldLabel(_ key: String, module: String? = nil) -> String {
        let k = key.lowercased()
        if let m = module, let label = parsed.fieldLabels[m]?[k] { return label }
        return parsed.fieldLabels["*"]?[k] ?? key
    }

    /// Nhãn tiếng Việt của tham số lọc — lấy từ form lọc Portal, fallback tên tham số.
    static func filterLabel(_ key: String, module: String? = nil) -> String {
        let k = key.lowercased()
        if let m = module, let label = parsed.filterLabels[m]?[k] { return label }
        return parsed.filterLabels["*"]?[k] ?? key
    }

    /// Lựa chọn cố định cho tham số lọc (checkbox/select trong Portal).
    static func filterOptions(_ key: String, module: String? = nil) -> [PortalFilterOption] {
        let k = key.lowercased()
        if let m = module, let opts = parsed.options[m]?[k], !opts.isEmpty { return opts }
        return parsed.options["*"]?[k] ?? []
    }
}

