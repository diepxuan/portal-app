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
SCREEN	ca.dict.ardmkh	/ca/dict/ardmkh	dict	ma_kh	1	0	1	ma_kh,ten_kh,dia_chi,tel,fax,email,home_page,ma_so_thue,nguoi_gd,ma_ngh,ten_nh,cn_nh,so_tk_nh,tinh_tp_nh,tk,ma_tt,ma_httt,ma_httt_po,gh_no,han_ck,tl_ck,han_tt,ls_qh,ma_plkh1,ma_plkh2,ma_plkh3,ma_nhkh,ghi_chu,is_kh,is_ncc,is_nv,tinh_dt_nb,ksd	search,ten_kh,ma_so_thue,dia_chi,tel,fax,email,home_page,nguoi_gd,ma_ngh,ten_nh,cn_nh,so_tk_nh,tinh_tp_nh,tk,ma_tt,ma_httt,ma_httt_po,ma_plkh1,ma_plkh2,ma_plkh3,ma_nhkh,ghi_chu,gh_no,han_ck,tl_ck,han_tt,ls_qh,tinh_dt_nb,iskh,isncc,isnv,ksd
SCREEN	ca.dict.cadmku	/ca/dict/cadmku	dict	ma_ku	1	0	1	ma_ku,ten_ku,so_ku,ngay_vay,ngay_ky,ngay_dh,ngay_ngung,thoi_han,ma_hd,tai_san,ma_tscd,ten_tscd,ma_nh,ma_loai,nguyen_gia,ty_le_kh,so_kh_thang,gia_tri_ha,ngay_mua,ngay_sd,tai_khoan,khau_hao,chi_phi,chi_phi_pt,vay,tien,ma_nt,tien_nt,lai_suat,ls_qh,tra,tinh_theo,phuong_phap,ky_tt_goc,ky_tt_lai,dien_giai,ghi_chu,ksd	search,ten_ku,so_ku,ngay_vay,ngay_ky,ngay_dh,ngay_ngung,thoi_han,ma_hd,ma_tscd,ten_tscd,ma_nh,ma_loai,nguyen_gia,ty_le_kh,so_kh_thang,gia_tri_ha,ngay_mua,ngay_sd,tk_nguyen_gia,tk_kh,tk_cp,tk_cp_pt,tk_vay,ma_nt,tien_nt,tien,lai_suat,ls_qh,tinh_theo,phuong_phap,ky_tt_goc,ky_tt_lai,dien_giai,ghi_chu,ksd
SCREEN	ca.dict.sidmngh	/ca/dict/sidmngh	dict	ma_ngh	1	0	0	ma_ngh,ten_ngh,ghi_chu,ksd	search
SCREEN	ca.dict.sidmnt	/ca/dict/sidmnt	dict	ma_nt	1	0	0	ma_nt,ten_nt,ksd	search
SCREEN	ca.dict.sidmtgnt	/ca/dict/sidmtgnt	dict	key	1	0	0	ma_nt,ngay_tg,ty_gia,key	search
SCREEN	ca.rpt.carpttmnh01	/ca/rpt/carpttmnh01	rpt		0	0	0		tk,ngay_ct1,ngay_ct2,ma_nt
SCREEN	ca.rpt.carpttmnh02	/ca/rpt/carpttmnh02	rpt		0	0	0		tk,ngay1,ngay2,ma_nt
SCREEN	ca.rpt.glrptbk01	/ca/rpt/glrptbk01	rpt		0	0	0		ngay_ct1,ngay_ct2,so_ct1,so_ct2,tk,no_co,tk_du,ma_kh,ma_nhkh,ma_bp,ma_phi,ma_hd,ma_ku,ma_spct,ma_lo,ma_ct,dien_giai,ma_nt
SCREEN	ca.vch.cavchca1	/ca/vch/cavchca1	vch		0	0	0		ngay_ct1,ngay_ct2,tk_list,tkdu_list,ma_bp,ma_nt
SCREEN	ca.vch.cavchca2	/ca/vch/cavchca2	vch		0	0	0		ngay_ct1,ngay_ct2,tk_list,tkdu_list,ma_bp,ma_nt
SCREEN	ca.vch.cavchca4	/ca/vch/cavchca4	vch		0	0	0		ngay_ct1,ngay_ct2,tk_list,tkdu_list,ma_bp,ma_nt
SCREEN	co.dict.codmbom	/co/dict/codmbom	dict	ma_spct	1	1	1	ma_spct,ma_vt,ten_vt,dvt,vt_chinh,so_luong,ten_spct,ngay1,ngay2,don_gia_luong,ghi_chu	search,ten_spct,ngay1,ngay2,don_gia_luong,ghi_chu,details
SCREEN	co.dict.codmpb	/co/dict/codmpb	dict	id	1	0	0	id,moduleid,stt,ten_bt,loai_pb,tk_pb,so_ct,tien_pb,tien_pb_nt,theo,spct,bp,tkdu,lo,hd,ksd	module_id
SCREEN	co.dict.codmspct189002	/co/dict/codmspct189002	dict	ma_spct	1	0	0	ma_spct,ten_spct,dvt,ma_nhspct,ten_nhspct,san_pham,ngay_kc,ngay_kt,du_toan,du_toan_nt,dv_tc,ghi_chu,ksd	search,san_pham
SCREEN	co.dict.codmspct189005	/co/dict/codmspct189005	dict	ma_spct	1	0	0	ma_spct,ten_spct,dvt,ma_nhspct,ten_nhspct,san_pham,ngay_kc,ngay_kt,du_toan,du_toan_nt,dv_tc,ghi_chu,ksd	search,san_pham
SCREEN	co.dict.codmspct	/co/dict/codmspct	dict	ma_spct	1	0	0	ma_spct,ten_spct,dvt,ma_nhspct,ten_nhspct,san_pham,ngay_kc,ngay_kt,du_toan,du_toan_nt,dv_tc,ghi_chu,ksd	search,san_pham
SCREEN	co.dict.gldmkc	/co/dict/gldmkc	dict	id	1	0	0	id,moduleid,stt,ten_bt,tag,tk,tk_du,loai_kc,ten_loai,kc,bp,hd,spct,phi,lo,dt_ps,so_ct,stt_seq,ksd	moduleid
SCREEN	co.proc.codd1181011	/co/proc/codd1181011	proc		0	0	0		nam,thang,ma_spct,tk
SCREEN	co.rpt.arrptbccn04	/co/rpt/arrptbccn04	rpt		0	0	0		ngay1,ngay2,tk,group,detail,ma_hd,ma_kh,ma_plkh1,ma_plkh2,ma_plkh3,ma_bp,ma_nvkd,ma_spct,ma_nt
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
SCREEN	co.vch.copb	/co/vch/copb	vch	id	1	0	0	id,thang,nam,tk_nhan_pb,ten_tk,ma_spct,ten_spct,ma_bp,ten_bp,he_so,tien_nhan	nam,module_id
SCREEN	co.vch.copostcptt2gl171505	/co/vch/copostcptt2gl171505	vch		0	0	0		
SCREEN	co.vch.glpost2glkc	/co/vch/glpost2glkc	vch		0	0	0		
SCREEN	fa.dict.fadmbpsd	/fa/dict/fadmbpsd	dict	ma_bpsd	1	0	0	ma_cty,ma_bpsd,ten_bpsd,ksd,cdate,cuser,ldate,luser	search
SCREEN	fa.dict.fadmldts	/fa/dict/fadmldts	dict	ma_ldtg	1	0	0	ma_ldtg,ten_ldtg,tg,ksd	search
SCREEN	fa.dict.fadmnhts	/fa/dict/fadmnhts	dict	ma_nhts	1	0	0	ma_cty,ma_nhts,loai_nh,ten_nhts,ksd,cdate,cuser,ldate,luser	search,loai_nh
SCREEN	fa.dict.fadmnv	/fa/dict/fadmnv	dict	ma_nv	1	0	0	ma_nv,ten_nv,ksd	search
SCREEN	fa.rpt.farptbcts06	/fa/rpt/farptbcts06	rpt		0	0	0		ngay_dk,ngay_ck,ma_bpsd,ma_phi,ma_spct
SCREEN	fa.rpt.inrptbkn04	/fa/rpt/inrptbkn04	rpt		0	0	0		ngay1,ngay2,soct1,soct2,loai_pn,ma_hd,ma_kh,ma_vt,ma_kho,ma_vitri,ma_bp,ma_nx,tk_vt,tk_du,ma_nhvt,ma_lo,ma_phi,ma_spct,ma_nt,dvt,grouptype,loai_gd
SCREEN	fa.rpt.inrptbkx04	/fa/rpt/inrptbkx04	rpt		0	0	0		ngay1,ngay2,grouptype,soct1,soct2,ma_kh,ma_hd,ma_kho,ma_spct,ma_bp,loai_px,loai_gd,ma_nt,ma_vt,ma_nhvt,tk_vt,tk_du,ma_lo,ma_phi,dvt
SCREEN	fa.rpt.inrptthn01	/fa/rpt/inrptthn01	rpt		0	0	0		ngay1,ngay2,ctu1,ctu2,ma_kh,ma_nhkh,ma_plkh1,ma_plkh2,ma_plkh3,loai_pn,loai_gd,ma_hd,ma_vt,ma_kho,ma_vitri,ma_bp,ma_spct,tk_vt,tk_du,nhom_vt,psdc,ma_nx,ma_lo,ma_phi,ma_nt,dvt
SCREEN	fa.rpt.inrptthx01	/fa/rpt/inrptthx01	rpt		0	0	0		ngay1,ngay2,ctu1,ctu2,loai_px,ma_kh,ma_hd,ma_nx,ma_kho_xuat,ma_kho_nhap,ma_lo,ma_vt,nhom_vt,tk_vt,ma_bp,psdc,ma_nt,tk_du,ma_phi,ngoai_te,ma_spct,dvt
SCREEN	fa.vch.facalcgia	/fa/vch/facalcgia	vch		0	0	0		
SCREEN	fa.vch.facalkhts	/fa/vch/facalkhts	vch		0	0	0		
SCREEN	fa.vch.fadelcc2gl	/fa/vch/fadelcc2gl	vch		0	0	0		
SCREEN	fa.vch.fadelkhts	/fa/vch/fadelkhts	vch		0	0	0		
SCREEN	fa.vch.fadelts2gl	/fa/vch/fadelts2gl	vch		0	0	0		
SCREEN	fa.vch.fadmts	/fa/vch/fadmts	vch	ma_ts	1	0	0	ma_ts,ten_ts,dvt,so_luong,nha_cc,nuoc_sx,nam_sx,ngay_dvsd,ma_bpsd,ma_spct,ma_phi,cong_suat,tai_khoan,ts,kh,cp,ksd	search
SCREEN	fa.vch.fapostcc2gl	/fa/vch/fapostcc2gl	vch		0	0	0		
SCREEN	fa.vch.fapostts2gl	/fa/vch/fapostts2gl	vch		0	0	0		
SCREEN	gl.dict.gldmkc	/gl/dict/gldmkc	dict	id	1	0	0	id,moduleid,stt,ten_bt,tag,tk,tk_du,loai_kc,ten_loai,kc,bp,hd,spct,phi,lo,dt_ps,so_ct,stt_seq,ksd	moduleid
SCREEN	gl.dict.gldmtk	/gl/dict/gldmtk	dict	tk	1	0	1	tk,ten_tk,ma_nt,tk_me,bac_tk,chi_tiet,tk_sc,tk_cn,ksd,pp_tinh_tggs_no,pp_tinh_tggs_co,kieu_sd,so_tk,ma_ngh,ten_ngh,tinh_tp	search,ten_tk,ma_nt,tk_me,bac_tk,chi_tiet,tk_sc,tk_cn,ksd,pp_tinh_tggs_no,pp_tinh_tggs_co,kieu_sd,so_tk,ma_ngh,ten_ngh,tinh_tp
SCREEN	gl.dict.sidmbp	/gl/dict/sidmbp	dict	ma_bp	1	0	0	ma_bp,ten_bp,ksd	search
SCREEN	gl.dict.sidmphi179004	/gl/dict/sidmphi179004	dict	ma_phi	1	0	0	ma_phi,ten_phi,ksd	search
SCREEN	gl.dict.sidmphi901020	/gl/dict/sidmphi901020	dict	ma_phi	1	0	0	ma_phi,ten_phi,ksd	search
SCREEN	gl.dict.sidmphi	/gl/dict/sidmphi	dict	ma_phi	1	0	0	ma_phi,ten_phi,ksd	search
SCREEN	gl.proc.glcdtk	/gl/proc/glcdtk	proc	tk	1	0	0	tk,ten_tk,ma_nt,du_no,du_co,du_no_nt,du_co_nt	nam
SCREEN	gl.proc.gltransferglcdtk	/gl/proc/gltransferglcdtk	proc	current_year	0	0	1	current_year,new_year,transfer_date,min_year,max_year,ma_cty	current_year
SCREEN	gl.rpt.gldmctgs	/gl/rpt/gldmctgs	rpt	tag	1	0	0	tag,ma_cty,ma_ct,tk,ten_tk,ten_ctgs,so_hieu,ngay,stt,ksd	ma_ct
SCREEN	gl.rpt.glrptbk01	/gl/rpt/glrptbk01	rpt		0	0	0		ngay_ct1,ngay_ct2,so_ct1,so_ct2,tk,no_co,tk_du,ma_kh,ma_nhkh,ma_bp,ma_phi,ma_hd,ma_ku,ma_spct,ma_lo,ma_ct,dien_giai,ma_nt
SCREEN	gl.rpt.glrptf5nkc07	/gl/rpt/glrptf5nkc07	rpt		0	0	0		tk,ngay_ct1,ngay_ct2,ma_nt
SCREEN	gl.rpt.glrptf5th01	/gl/rpt/glrptf5th01	rpt		0	0	0		ngay_ct1,ngay_ct2,ma_ct,tk,tk_du,ma_kh,ma_plkh1,ma_plkh2,ma_plkh3,so_ct1,so_ct2,ma_nt,ma_hd,ma_phi,dien_giai,ma_bp,ma_spct,ma_lo,no_co
SCREEN	gl.rpt.glrptnkc04	/gl/rpt/glrptnkc04	rpt		0	0	0		ngay_ct1,ngay_ct2,ds_tk_pt,ds_tk_dt_hh,ds_tk_dt_tp,ds_tk_dt_dv,ma_nt
SCREEN	gl.rpt.glrptnkc05	/gl/rpt/glrptnkc05	rpt		0	0	0		ngay_ct1,ngay_ct2,ds_tk_pt,ds_tk_hh,ds_tk_nvl,ds_tk_khac,ma_nt
SCREEN	gl.rpt.glrptth01	/gl/rpt/glrptth01	rpt		0	0	0		ngay_ct1,ngay_ct2,ma_ct,tk,tk_du,ma_plkh1,ma_plkh2,ma_plkh3,ma_kh,so_ct1,so_ct2,ma_nt,ma_hd,ma_phi,dien_giai,ma_bp,ma_spct,ma_lo
SCREEN	gl.rpt.glrpttmbctc	/gl/rpt/glrpttmbctc	rpt		0	0	0		pMau
SCREEN	gl.vch.glpost2glkc	/gl/vch/glpost2glkc	vch		0	0	0		
SCREEN	gl.vch.glvchgl1	/gl/vch/glvchgl1	vch	stt_rec	1	1	0	stt_rec,stt_rec0,tk,tk_cn,dien_giai,ps_no,ps_co,ma_nt,ma_ct,so_ct,ngay_ct,t_tien,t_thue_vao,t_thue_ra,t_tt	search
SCREEN	in.dict.codmspct	/in/dict/codmspct	dict	ma_spct	1	0	0	ma_spct,ten_spct,dvt,ma_nhspct,ten_nhspct,san_pham,ngay_kc,ngay_kt,du_toan,du_toan_nt,dv_tc,ghi_chu,ksd	search,san_pham
SCREEN	in.dict.indmkho	/in/dict/indmkho	dict	ma_kho	1	0	0	ma_kho,ten_kho,dia_chi,dien_thoai,ksd	ma_kho
SCREEN	in.dict.indmlo	/in/dict/indmlo	dict	ma_lo	1	0	0	ma_lo,ten_lo,han_dung,trang_thai,ksd	search
SCREEN	in.dict.indmnhvt	/in/dict/indmnhvt	dict	ma_nhvt	1	0	1	ma_nhvt,ten_nhvt,cap,stt_nhom,nhom_me,cong_sl,tai_khoan,vt,dt,dtnb,gv,tl,ck,ksd	search,ten_nhvt,cap,stt_nhom,nhom_me,cong_sl,tk_vt,tk_dt,tk_dtnb,tk_gv,tk_tl,tk_ck,ksd
SCREEN	in.dict.indmvt	/in/dict/indmvt	dict	ma_vt	1	0	1	ma_vt,ten_vt,loai,part_no,dvt,quy_doi,dvt_ban,hs_dvtban,dvt_mua,hs_dvtmua,dvdg,ton_kho,gia_ton,sl_min,sl_max,tai_khoan,vt,dt,dtnb,gv,tl,ck,thue,ma_thue,tinh_gt,ts_nk,ts_gtgt,ts_xk,ts_ttdb,phan_nhom,ma_nhvt,ma_nhvat,kho,ma_kho,ma_vitri,co_ct,nha_sx,nha_pp,nuoc_sx,ghi_chu,ksd	search,ten_vt,loai,part_no,dvt,dvt_ban,hs_dvtban,dvt_mua,hs_dvtmua,dvdg,ton_kho,gia_ton,sl_min,sl_max,tk_vt,tk_dt,tk_dtnb,tk_gv,tk_tl,tk_ck,ma_thue,tinh_gt,ts_nk,ts_gtgt,ts_xk,ts_ttdb,ma_nhvt,ma_nhvat,ma_kho,ma_vitri,ma_lo,co_ct,nha_sx,nha_pp,nuoc_sx,ghi_chu,ksd
SCREEN	in.dict.sidmct	/in/dict/sidmct	dict	ma_ct	1	0	0	ma_ct,phan_he,ten_ct,ma_ct_me,tai_khoan,no,co,ma_nt,so_lien,stt_nkc,stt_ntxt,vn_prefix,vn_sequence,ct_dc,loc_nsd,menuid,vv,spct,phi,bp,lo,ph,ct,sd,nxt,ksd	search,phan_he
SCREEN	in.dict.sidmnhhd	/in/dict/sidmnhhd	dict	ma_nhhd	1	0	0	ma_nhhd,ten_nhhd,ksd	search
SCREEN	in.proc.incdvt	/in/proc/incdvt	proc		0	0	0		nam,ma_vt,ma_kho,ma_vitri,tk_vt
SCREEN	in.proc.intransferincdvt	/in/proc/intransferincdvt	proc	year	0	0	1	year,new_year,transfer_date,kho,ma_cty	year,ma_kho
SCREEN	in.rpt.dynamicreport	/in/rpt/dynamicreport	rpt	ma_kho	0	0	0	ma_kho,ma_vt,ten_vt,gia,gia_nt	ngay1,ngay2,ma_kho,ma_vt
SCREEN	in.rpt.inrptbkn04	/in/rpt/inrptbkn04	rpt		0	0	0		ngay1,ngay2,soct1,soct2,loai_pn,ma_hd,ma_kh,ma_vt,ma_kho,ma_vitri,ma_bp,ma_nx,tk_vt,tk_du,ma_nhvt,ma_lo,ma_phi,ma_spct,ma_nt,dvt,grouptype,loai_gd
SCREEN	in.rpt.inrptbkx04	/in/rpt/inrptbkx04	rpt		0	0	0		ngay1,ngay2,grouptype,soct1,soct2,ma_kh,ma_hd,ma_kho,ma_spct,ma_bp,loai_px,loai_gd,ma_nt,ma_vt,ma_nhvt,tk_vt,tk_du,ma_lo,ma_phi,dvt
SCREEN	in.rpt.inrptctvt01142002	/in/rpt/inrptctvt01142002	rpt		0	0	0		ngay1,ngay2,ma_vt,ma_kho,ma_vitri,mau_bc,dvt,tk_vt,ma_nt
SCREEN	in.rpt.inrptctvt01142029	/in/rpt/inrptctvt01142029	rpt		0	0	0		ngay1,ngay2,ma_vt,ma_kho,ma_vitri,mau_bc,dvt,tk_vt,ma_nt
SCREEN	in.rpt.inrptctvt01	/in/rpt/inrptctvt01	rpt		0	0	0		ngay1,ngay2,ma_vt,ma_kho,ma_vitri,mau_bc,dvt,tk_vt,ma_nt
SCREEN	in.rpt.inrptctvt02142005	/in/rpt/inrptctvt02142005	rpt		0	0	0		ngay1,ngay2,ma_vt,tk_vt,ma_nhvt,ma_kho,ma_vitri,dvt,psdc,ngoai_te,mau_bc,ma_nt
SCREEN	in.rpt.inrptctvt02142032	/in/rpt/inrptctvt02142032	rpt		0	0	0		ngay1,ngay2,ma_vt,tk_vt,ma_nhvt,ma_kho,ma_vitri,dvt,psdc,ngoai_te,mau_bc,ma_nt
SCREEN	in.rpt.inrptthn01	/in/rpt/inrptthn01	rpt		0	0	0		ngay1,ngay2,ctu1,ctu2,ma_kh,ma_nhkh,ma_plkh1,ma_plkh2,ma_plkh3,loai_pn,loai_gd,ma_hd,ma_vt,ma_kho,ma_vitri,ma_bp,ma_spct,tk_vt,tk_du,nhom_vt,psdc,ma_nx,ma_lo,ma_phi,ma_nt,dvt
SCREEN	in.rpt.inrptthn02	/in/rpt/inrptthn02	rpt		0	0	0		ngay1,ngay2,ctu1,ctu2,group,detail,ma_kh,ma_nhkh,ma_plkh1,ma_plkh2,ma_plkh3,loai_pn,loai_gd,ma_hd,ma_vt,ma_kho,ma_vitri,ma_bp,ma_spct,tk_vt,tk_du,nhom_vt,psdc,ma_nx,ma_lo,ma_phi,ma_nt,dvt
SCREEN	in.rpt.inrptthx01	/in/rpt/inrptthx01	rpt		0	0	0		ngay1,ngay2,ctu1,ctu2,loai_px,ma_kh,ma_hd,ma_nx,ma_kho_xuat,ma_kho_nhap,ma_lo,ma_vt,nhom_vt,tk_vt,ma_bp,psdc,ma_nt,tk_du,ma_phi,ngoai_te,ma_spct,dvt
SCREEN	in.rpt.inrptthx02	/in/rpt/inrptthx02	rpt		0	0	0		ngay1,ngay2,ctu1,ctu2,loai_px,loai_gd,group,detail,ma_kh,ma_nhkh,ma_hd,ma_dangnx,ma_kho,ma_khon,ma_vitri,ma_vt,nhom_vt,tk_vt,ma_bp,psdc,ma_nt,tk_du,ma_lo,ma_phi,ngoai_te,ma_spct,dvt
SCREEN	in.vch.incalcgias	/in/vch/incalcgias	vch		0	0	0		
SCREEN	in.vch.incalgiabqdd	/in/vch/incalgiabqdd	vch		0	0	0		
SCREEN	in.vch.incalgiantxt	/in/vch/incalgiantxt	vch		0	0	0		
SCREEN	in.vch.incalgiatb	/in/vch/incalgiatb	vch		0	0	0		
SCREEN	in.vch.invchin3	/in/vch/invchin3	vch	stt_rec	1	1	0	stt_rec0,ma_vt,ten_vt,dvt,so_luong,gia,tien,stt_rec,ma_ct,so_ct,ngay_ct,ma_kh,ten_kh,dien_giai,t_so_luong,t_tien	search,ma_kh
SCREEN	po.dict.ardmkh	/po/dict/ardmkh	dict	ma_kh	1	0	1	ma_kh,ten_kh,dia_chi,tel,fax,email,home_page,ma_so_thue,nguoi_gd,ma_ngh,ten_nh,cn_nh,so_tk_nh,tinh_tp_nh,tk,ma_tt,ma_httt,ma_httt_po,gh_no,han_ck,tl_ck,han_tt,ls_qh,ma_plkh1,ma_plkh2,ma_plkh3,ma_nhkh,ghi_chu,is_kh,is_ncc,is_nv,tinh_dt_nb,ksd	search,ten_kh,ma_so_thue,dia_chi,tel,fax,email,home_page,nguoi_gd,ma_ngh,ten_nh,cn_nh,so_tk_nh,tinh_tp_nh,tk,ma_tt,ma_httt,ma_httt_po,ma_plkh1,ma_plkh2,ma_plkh3,ma_nhkh,ghi_chu,gh_no,han_ck,tl_ck,han_tt,ls_qh,tinh_dt_nb,iskh,isncc,isnv,ksd
SCREEN	po.dict.ardmplkh	/po/dict/ardmplkh	dict	key	1	0	1	ma_plkh,ten_plkh,loai,key,ksd	search,loai,ten_plkh,ksd
SCREEN	po.dict.podmcp	/po/dict/podmcp	dict	ma_cp	1	0	1	ma_cp,ten_cp,tt_pb,ksd	search,ten_cp,tt_pb,ksd
SCREEN	po.dict.podmgiamua	/po/dict/podmgiamua	dict	key	1	0	1	ma_vt,ten_vt,dvt,ngay_ad,ma_nt,gia_nt0,key	search,ma_nt,gia_nt0
SCREEN	po.dict.podmhttt	/po/dict/podmhttt	dict	ma_httt	1	0	0	ma_httt,ten_httt,tk,tk_thue_gtgt_ban,tk_thue_gtgt_mua,ksd	search
SCREEN	po.dict.sidmbp	/po/dict/sidmbp	dict	ma_bp	1	0	0	ma_bp,ten_bp,ksd	search
SCREEN	po.dict.sidmct	/po/dict/sidmct	dict	ma_ct	1	0	0	ma_ct,phan_he,ten_ct,ma_ct_me,tai_khoan,no,co,ma_nt,so_lien,stt_nkc,stt_ntxt,vn_prefix,vn_sequence,ct_dc,loc_nsd,menuid,vv,spct,phi,bp,lo,ph,ct,sd,nxt,ksd	search,phan_he
SCREEN	po.dict.sidmnhhd	/po/dict/sidmnhhd	dict	ma_nhhd	1	0	0	ma_nhhd,ten_nhhd,ksd	search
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
SCREEN	po.vch.potain	/po/vch/potain	vch		0	0	0		search
SCREEN	po.vch.povchpo1	/po/vch/povchpo1	vch	stt_rec	1	1	0		search
SCREEN	po.vch.povchpo4	/po/vch/povchpo4	vch	stt_rec	1	1	0	stt_rec0,ma_vt,ten_vt,dvt,so_luong,tien0,cp,stt_rec,ma_ct,so_ct,so_hd,ngay_ct,ma_kh,ten_kh,dien_giai,t_tien,t_thue,t_tt	search,ma_kh
SCREEN	po.vch.povchpo5	/po/vch/povchpo5	vch	stt_rec	1	1	0	stt_rec0,ma_vt,ten_vt,dvt,so_luong,gia,tien,thue_gtgt,stt_rec,ma_ct,so_ct,so_hd,ngay_ct,ma_kh,ten_kh_vat,dien_giai,t_tien,t_thue,t_tt	search,ma_kh
SCREEN	po.vch.povchpo7	/po/vch/povchpo7	vch	stt_rec	1	1	0		search,ma_kh
SCREEN	si.vch.sibackupdata	/si/vch/sibackupdata	vch		0	0	0		
SCREEN	si.vch.sidmct	/si/vch/sidmct	vch	ma_ct	1	0	0	ma_ct,phan_he,ten_ct,ma_ct_me,tai_khoan,no,co,ma_nt,so_lien,stt_nkc,stt_ntxt,vn_prefix,vn_sequence,ct_dc,loc_nsd,menuid,vv,spct,phi,bp,lo,ph,ct,sd,nxt,ksd	search,phan_he
SCREEN	si.vch.siimexdata	/si/vch/siimexdata	vch		0	0	0		search,code_name
SCREEN	si.vch.siinfomationproduct	/si/vch/siinfomationproduct	vch		0	0	0		
SCREEN	si.vch.sireordervouchernumber	/si/vch/sireordervouchernumber	vch		0	0	0		ngay1,ngay2,language
SCREEN	si.vch.sirptlogct	/si/vch/sirptlogct	vch		0	0	0		search,ma_ct,action,date_from,date_to
SCREEN	si.vch.smffy	/si/vch/smffy	vch		0	0	0		
SCREEN	si.vch.smuserinfo902002	/si/vch/smuserinfo902002	vch		0	0	0		search
SCREEN	si.vch.smuserinfo902008	/si/vch/smuserinfo902008	vch		0	0	0		search
SCREEN	si.vch.smuserinfo	/si/vch/smuserinfo	vch		0	0	0		search
SCREEN	si.vch.website	/si/vch/website	vch	code	1	0	0	id,name,code,store_views	
SCREEN	so.dict.ardmkh	/so/dict/ardmkh	dict	ma_kh	1	0	1	ma_kh,ten_kh,dia_chi,tel,fax,email,home_page,ma_so_thue,nguoi_gd,ma_ngh,ten_nh,cn_nh,so_tk_nh,tinh_tp_nh,tk,ma_tt,ma_httt,ma_httt_po,gh_no,han_ck,tl_ck,han_tt,ls_qh,ma_plkh1,ma_plkh2,ma_plkh3,ma_nhkh,ghi_chu,is_kh,is_ncc,is_nv,tinh_dt_nb,ksd	search,ten_kh,ma_so_thue,dia_chi,tel,fax,email,home_page,nguoi_gd,ma_ngh,ten_nh,cn_nh,so_tk_nh,tinh_tp_nh,tk,ma_tt,ma_httt,ma_httt_po,ma_plkh1,ma_plkh2,ma_plkh3,ma_nhkh,ghi_chu,gh_no,han_ck,tl_ck,han_tt,ls_qh,tinh_dt_nb,iskh,isncc,isnv,ksd
SCREEN	so.dict.ardmnhkh	/so/dict/ardmnhkh	dict	ma_nhkh	1	0	1	ma_nhkh,ten_nhkh,ksd	search,ten_nhkh,ksd
SCREEN	so.dict.ardmplkh	/so/dict/ardmplkh	dict	key	1	0	1	ma_plkh,ten_plkh,loai,key,ksd	search,loai,ten_plkh,ksd
SCREEN	so.dict.sidmbp	/so/dict/sidmbp	dict	ma_bp	1	0	0	ma_bp,ten_bp,ksd	search
SCREEN	so.dict.sidmnhhd	/so/dict/sidmnhhd	dict	ma_nhhd	1	0	0	ma_nhhd,ten_nhhd,ksd	search
SCREEN	so.dict.sodmhttt	/so/dict/sodmhttt	dict	ma_httt	1	0	0	ma_httt,ten_httt,tk,tk_thue_gtgt_ban,tk_thue_gtgt_mua,ksd	search
SCREEN	so.dict.sodmnvkd	/so/dict/sodmnvkd	dict	ma_nvkd	1	0	0	ma_nvkd,ten_nvkd,ksd	search
SCREEN	so.dict.sodmts	/so/dict/sodmts	dict	ma_thue	1	0	0	ma_thue,ten_thue,ts_gtgt,tk_thue_co,kct,ksd	search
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
SCREEN	so.rpt.glrptnkc04	/so/rpt/glrptnkc04	rpt		0	0	0		ngay_ct1,ngay_ct2,ds_tk_pt,ds_tk_dt_hh,ds_tk_dt_tp,ds_tk_dt_dv,ma_nt
SCREEN	so.rpt.sorptbcpt03062020	/so/rpt/sorptbcpt03062020	rpt		0	0	0		ngay1,ngay2,ma_kh,ma_nhkh,ma_vt,ma_nhvt,ma_kho,ma_bp,ma_nvkd,ma_hd,ma_nhhd,ma_plkh1,ma_plkh2,ma_plkh3,ma_plvt1,ma_plvt2,ma_plvt3,khuyen_mai,tra_ck,hang_ban,tra_lai,ma_nt,tkcp_bh
SCREEN	so.rpt.sorptbcpt03062083	/so/rpt/sorptbcpt03062083	rpt		0	0	0		ngay1,ngay2,ma_kh,ma_nhkh,ma_vt,ma_nhvt,ma_kho,ma_bp,ma_nvkd,ma_hd,ma_nhhd,ma_plkh1,ma_plkh2,ma_plkh3,ma_plvt1,ma_plvt2,ma_plvt3,khuyen_mai,tra_ck,hang_ban,tra_lai,ma_nt,tkcp_bh
SCREEN	so.rpt.sorptbcpt04062023	/so/rpt/sorptbcpt04062023	rpt		0	0	0		ngay1,ngay2,ma_kh,ma_nhkh,ma_vt,ma_nhvt,ma_kho,ma_bp,ma_nvkd,ma_hd,ma_nhhd,ma_plvt1,ma_plvt2,ma_plvt3,khuyen_mai,tra_ck,hang_ban,tra_lai,ma_nt,ma_plkh1,ma_plkh2,ma_plkh3,ma_htt,ma_tt,ma_vitri,ma_lo,type
SCREEN	so.rpt.sorptbcpt04062086	/so/rpt/sorptbcpt04062086	rpt		0	0	0		ngay1,ngay2,ma_kh,ma_nhkh,ma_vt,ma_nhvt,ma_kho,ma_bp,ma_nvkd,ma_hd,ma_nhhd,ma_plvt1,ma_plvt2,ma_plvt3,khuyen_mai,tra_ck,hang_ban,tra_lai,ma_nt,ma_plkh1,ma_plkh2,ma_plkh3,ma_htt,ma_tt,ma_vitri,ma_lo,type
SCREEN	so.rpt.sorptbcpt06	/so/rpt/sorptbcpt06	rpt		0	0	0		ngay1,ngay2,ma_kh,ma_nhkh,ma_plkh1,ma_plkh2,ma_plkh3,ma_bp,ma_nvkd,ma_hd,ma_nhhd,ma_plvt1,ma_plvt2,ma_plvt3,ma_htt,ma_kho,ma_vt,ma_nhvt,hang_ban,khuyen_mai,tra_ck,tra_lai,ma_nt,group,detail
SCREEN	so.rpt.sorptlailo062047	/so/rpt/sorptlailo062047	rpt		0	0	0		ngay1,ngay2,ma_hd,ma_kh
SCREEN	so.rpt.sorptlailo062089	/so/rpt/sorptlailo062089	rpt		0	0	0		ngay1,ngay2,ma_hd,ma_kh
SCREEN	so.rpt.sorptlailo	/so/rpt/sorptlailo	rpt		0	0	0		ngay1,ngay2,ma_hd,ma_kh
SCREEN	so.vch.sotaout	/so/vch/sotaout	vch		0	0	0		search
SCREEN	so.vch.sovchso4	/so/vch/sovchso4	vch	stt_rec	1	1	0	stt_rec0,ma_vt,ten_vt,dvt,so_luong,gia,tien,stt_rec,ma_ct,so_ct,so_hd,ngay_ct,ma_kh,ten_kh,dien_giai,t_tien,t_thue,t_tt	search,ma_kh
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
FILTER	ca	ls_qh	Lãi quá hạn
FILTER	ca	ma_bp	Mã bộ phận
FILTER	ca	ma_hd	Mã HĐ
FILTER	ca	ma_httt	Website
FILTER	ca	ma_kh	Mã KH
FILTER	ca	ma_ku	Mã khế ước
FILTER	ca	ma_nt	Mã ngoại tệ
FILTER	ca	ma_plkh1	Tỉnh/TP ngân hàng
FILTER	ca	ma_so_thue	Địa chỉ
FILTER	ca	ngay1	Từ ngày
FILTER	ca	ngay2	Đến ngày
FILTER	ca	ngay_ct	Ngày CT
FILTER	ca	ngay_dh	Ngày đáo hạn
FILTER	ca	ngay_ky	Ngày ký
FILTER	ca	ngay_lap	Ngày lập
FILTER	ca	ngay_vay	Ngày vay *
FILTER	ca	nguoi_gd	Người GD
FILTER	ca	phuong_phap	Phương pháp
FILTER	ca	so_ct	Số CT
FILTER	ca	so_ku	Số KU *
FILTER	ca	ten_kh	Mã NV *
FILTER	ca	ten_ku	Tên KU *
FILTER	ca	ten_nh	Mã ngân hàng
FILTER	ca	thoi_han	Thời hạn
FILTER	ca	tien	Tiền
FILTER	ca	tien_nt	Tiền NT
FILTER	ca	tinh_theo	Tính theo
FILTER	ca	tk	Kỳ báo cáo
FILTER	ca	tk_cn	HTTT mua
FILTER	ca	tk_co	TK có
FILTER	ca	tk_cp	TK chi phí
FILTER	ca	tk_cp_pt	TK CP phân bổ
FILTER	ca	tk_list	Kỳ báo cáo
FILTER	ca	tk_no	TK nợ
FILTER	ca	tk_vay	TK vay
FILTER	ca	tkdu_list	Danh sách tài khoản có
FILTER	co	ma_spct	Mã SPCT
FILTER	co	moduleid	Module
FILTER	co	nam	Năm
FILTER	co	search	Tìm kiếm
FILTER	fa	ma_bpsd	Kỳ báo cáo
FILTER	fa	ma_phi	Mã khoản mục phí
FILTER	fa	ma_spct	Mã sản phẩm CT
FILTER	fa	ma_ts	Mã tài sản
FILTER	gl	ctu1	Số chứng từ
FILTER	gl	ma_bp	Mã bộ phận
FILTER	gl	ma_ct	Mã chứng từ
FILTER	gl	ma_mau	Mẫu báo cáo
FILTER	gl	ma_nt	Mã ngoại tệ
FILTER	gl	ma_phi	Mã phí
FILTER	gl	ma_spct	Mã SPCT
FILTER	gl	mau	Mẫu báo cáo
FILTER	gl	moduleid	Module
FILTER	gl	nam	Năm
FILTER	gl	ngay1	Từ ngày
FILTER	gl	ngay2	Đến ngày
FILTER	gl	ngay_ct1	Từ ngày
FILTER	gl	ngay_ct2	Đến ngày
FILTER	gl	pma_ct	Mã chứng từ
FILTER	gl	pma_kh	Mã khách hàng
FILTER	gl	pma_nt	Mã ngoại tệ
FILTER	gl	pngay_ct1	Từ ngày
FILTER	gl	pngay_ct2	Đến ngày
FILTER	gl	pso_ct1	Số chứng từ
FILTER	gl	ptk	Tài khoản
FILTER	gl	ptk_du	TK đối ứng
FILTER	gl	quythang	Kỳ báo cáo
FILTER	gl	search	Tìm kiếm
FILTER	gl	thang1	Từ tháng
FILTER	gl	thang2	Đến tháng
FILTER	gl	thue_suat	Thuế suất
FILTER	gl	tk	Tài khoản
FILTER	gl	tk_du	Tài khoản đ/ư
FILTER	gl	tk_list	Danh sách TK
FILTER	gl	tk_thue	Tài khoản thuế
FILTER	gl	tkdu_list	DS TK đối ứng
FILTER	in	ctu1	Chứng từ số
FILTER	in	detail	Chỉ tiêu 2
FILTER	in	dk_ck	Kiểu tồn
FILTER	in	dvt	Đơn vị tính
FILTER	in	group	Nhóm chỉ tiêu 1
FILTER	in	ma_hd	Mã hợp đồng
FILTER	in	ma_kh	Mã khách hàng
FILTER	in	ma_kho	Mã kho
FILTER	in	ma_kho_nhap	Kho nhập
FILTER	in	ma_kho_xuat	Kho xuất
FILTER	in	ma_lo	Mã lô
FILTER	in	ma_nhvt	Nhóm vật tư
FILTER	in	ma_nt	Mã ngoại tệ
FILTER	in	ma_vitri	Mã vị trí
FILTER	in	ma_vt	Mã vật tư
FILTER	in	mau_bc	Mẫu báo cáo
FILTER	in	nam	Năm
FILTER	in	ngay	Ngày
FILTER	in	ngay1	Từ ngày
FILTER	in	ngay2	Đến ngày
FILTER	in	ngoai_te	Ngoại tệ
FILTER	in	quatoida	Tồn nhỏ hơn mức tối thiểu
FILTER	in	search	Tìm kiếm
FILTER	in	soct1	Số chứng từ
FILTER	in	thang	Tháng
FILTER	in	tk_du	TK đối ứng
FILTER	in	tk_vt	TK vật tư
FILTER	po	dia_chi	Địa chỉ
FILTER	po	dien_giai	Diễn giải
FILTER	po	dien_thoai	Người giao dịch
FILTER	po	email	Fax
FILTER	po	isncc	Là khách hàng
FILTER	po	ksd	Là nhân viên
FILTER	po	loai	Loại
FILTER	po	ma_bp	Mã bộ phận
FILTER	po	ma_ct	Loại phiếu
FILTER	po	ma_hd	Mã hợp đồng
FILTER	po	ma_httt	Hình thức TT
FILTER	po	ma_kh	Mã nhà cung cấp
FILTER	po	ma_kho	Mã kho
FILTER	po	ma_lo	Mã lô
FILTER	po	ma_nhhd	Nhóm hợp đồng
FILTER	po	ma_nhvt	Mã nhóm vật tư
FILTER	po	ma_nt	Mã ngoại tệ
FILTER	po	ma_phi	Mã phí
FILTER	po	ma_plkh1	P loại NCC1
FILTER	po	ma_plkh2	P loại NCC2
FILTER	po	ma_plkh3	P loại NCC3
FILTER	po	ma_so_thue	Mã số thuế
FILTER	po	ma_spct	Mã SPCT
FILTER	po	ma_vt	Mã vật tư
FILTER	po	mant	Ngoại tệ
FILTER	po	nam	Năm
FILTER	po	ngay_ct	Ngày chứng từ *
FILTER	po	ngay_hd	Ngày hóa đơn *
FILTER	po	ngay_lct	Ngày lập CT
FILTER	po	nguoi_gd	Người giao dịch
FILTER	po	search	Tìm kiếm
FILTER	po	so_ct	Số chứng từ
FILTER	po	so_hd	Số hóa đơn
FILTER	po	so_ky	Số kỳ
FILTER	po	so_pn	Số phiếu nhập
FILTER	po	soct1	Kỳ báo cáo
FILTER	po	soct2	Đến số
FILTER	po	ten_kh	Tên NCC
FILTER	po	thang	Tháng
FILTER	po	tk	Tiêu đề Thời gian
FILTER	po	tk_cn	HTTT mua
FILTER	po	tk_pt	TK phải trả
FILTER	po	tk_thue	TK thuế
FILTER	po	ty_gia	Tỷ giá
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
FILTER	so	dia_chi_vat	Địa chỉ xuất hóa đơn
FILTER	so	dien_giai	Diễn giải
FILTER	so	dien_thoai	Mã số thuế
FILTER	so	du13	Dư hiện thời
FILTER	so	email	Fax
FILTER	so	gh_no	Giới hạn công nợ
FILTER	so	ghi_chu	Ghi chú
FILTER	so	group	Nhóm / Chi tiết
FILTER	so	iskh	Nhóm KH — Chọn nhóm — ma_nhkh }}"> -
FILTER	so	isnv	Là nhà cung cấp
FILTER	so	loai	Loại *
FILTER	so	ma_bp	Bộ phận
FILTER	so	ma_ct	Tiêu đề Thời gian ) Chứng từ Loại phiếu
FILTER	so	ma_dktt	Điều khoản thanh toán
FILTER	so	ma_hd	Mã hợp đồng
FILTER	so	ma_httt	Hình thức thanh toán
FILTER	so	ma_kh	Mã khách hàng
FILTER	so	ma_kho	Mã kho
FILTER	so	ma_lo	Lô
FILTER	so	ma_nhhd	Nhóm hợp đồng
FILTER	so	ma_nhkh	Nhóm khách hàng
FILTER	so	ma_nhvt	Nhóm vật tư
FILTER	so	ma_nt	Mã ngoại tệ
FILTER	so	ma_nvkd	Nhân viên kinh doanh
FILTER	so	ma_plkh	Mã phân loại *
FILTER	so	ma_plkh1	Phân loại KH 1
FILTER	so	ma_plkh2	Phân loại KH 2
FILTER	so	ma_plkh3	Phân loại KH 3
FILTER	so	ma_plvt1	Phân loại VT 1
FILTER	so	ma_plvt2	Phân loại VT 2
FILTER	so	ma_plvt3	Phân loại VT 3
FILTER	so	ma_so_thue	Mã số thuế
FILTER	so	ma_spct	Sản phẩm chi tiết
FILTER	so	ma_vitri	Vị trí
FILTER	so	ma_vt	Mã vật tư
FILTER	so	nam	Năm
FILTER	so	ngay1	Từ ngày
FILTER	so	ngay2	Đến ngày
FILTER	so	ngay_ct	Ngày hóa đơn *
FILTER	so	ngay_lct	Ngày lập CT *
FILTER	so	nguoi_gd	Người mua
FILTER	so	search	Tìm kiếm
FILTER	so	so_ct	Số hóa đơn *
FILTER	so	so_px	Số phiếu xuất
FILTER	so	so_seri	Số seri
FILTER	so	soct1	Số chứng từ từ
FILTER	so	soct2	Số chứng từ đến
FILTER	so	stt_rec	Số chứng từ (stt_rec)
FILTER	so	ten_kh	Tên khách hàng
FILTER	so	ten_kh_vat	Tên trên hóa đơn
FILTER	so	ten_nhkh	Tên nhóm *
FILTER	so	ten_plkh	Tên phân loại *
FILTER	so	tk	Tài khoản
FILTER	so	tk_ck_ds	TK chiết khấu doanh số
FILTER	so	tk_cp	TK chi phí
FILTER	so	tk_dt	TK doanh thu
FILTER	so	tk_pt	TK phải thu
FILTER	so	tk_thue	TK thuế GTGT
FILTER	so	tkdu_cp	TK đối ứng chi phí
FILTER	so	tkdu_dt	TK đối ứng doanh thu
FILTER	so	tl_ck_ds	Tỷ lệ CK doanh số
FILTER	so	trang_thai	Trạng thái
FILTER	so	ty_gia	Tỷ giá *
FILTER	*	action	Hành động
FILTER	*	cn_nh	Số TK ngân hàng
FILTER	*	ctu1	Chứng từ số
FILTER	*	detail	Chỉ tiêu 2
FILTER	*	dia_chi	Địa chỉ
FILTER	*	dien_giai	Diễn giải
FILTER	*	dvt	Đơn vị tính
FILTER	*	email	Fax
FILTER	*	gh_no	Giới hạn công nợ
FILTER	*	ghi_chu	Ghi chú
FILTER	*	group	Nhóm chỉ tiêu 1
FILTER	*	han_ck	Điều khoản TT
FILTER	*	han_tt	Giới hạn nợ
FILTER	*	iskh	Nhóm KH — Chọn nhóm — ma_nhkh }}"> -
FILTER	*	isncc	Là khách hàng
FILTER	*	isnv	Là nhà cung cấp
FILTER	*	ksd	Tính DT nội bộ
FILTER	*	lai_suat	Lãi suất
FILTER	*	language	Ngôn ngữ
FILTER	*	loai	Loại *
FILTER	*	ls_qh	Lãi quá hạn
FILTER	*	ma_bp	Mã bộ phận
FILTER	*	ma_bpsd	Kỳ báo cáo
FILTER	*	ma_ct	Loại phiếu
FILTER	*	ma_hd	Mã hợp đồng
FILTER	*	ma_httt	Hình thức TT
FILTER	*	ma_kh	Mã khách hàng
FILTER	*	ma_kho	Mã kho
FILTER	*	ma_kho_nhap	Kho nhập
FILTER	*	ma_kho_xuat	Kho xuất
FILTER	*	ma_ku	Mã khế ước
FILTER	*	ma_lo	Mã lô
FILTER	*	ma_nhhd	Nhóm hợp đồng
FILTER	*	ma_nhkh	Nhóm khách hàng
FILTER	*	ma_nhvt	Nhóm vật tư
FILTER	*	ma_nt	Mã ngoại tệ
FILTER	*	ma_nvkd	Nhân viên kinh doanh
FILTER	*	ma_phi	Mã phí
FILTER	*	ma_plkh1	P loại NCC1
FILTER	*	ma_plkh2	P loại NCC2
FILTER	*	ma_plkh3	P loại NCC3
FILTER	*	ma_plvt1	Phân loại VT 1
FILTER	*	ma_plvt2	Phân loại VT 2
FILTER	*	ma_plvt3	Phân loại VT 3
FILTER	*	ma_so_thue	Địa chỉ
FILTER	*	ma_spct	Mã SPCT
FILTER	*	ma_vitri	Mã vị trí
FILTER	*	ma_vt	Mã vật tư
FILTER	*	mau_bc	Mẫu báo cáo
FILTER	*	moduleid	Module
FILTER	*	nam	Năm
FILTER	*	ngay1	Từ ngày
FILTER	*	ngay2	Đến ngày
FILTER	*	ngay_ct1	Từ ngày
FILTER	*	ngay_ct2	Đến ngày
FILTER	*	ngay_dh	Ngày đáo hạn
FILTER	*	ngay_ky	Ngày ký
FILTER	*	ngay_vay	Ngày vay *
FILTER	*	ngoai_te	Ngoại tệ
FILTER	*	nguoi_gd	Người GD
FILTER	*	phan_he	Phân hệ
FILTER	*	phuong_phap	Phương pháp
FILTER	*	search	Tìm kiếm
FILTER	*	so_ku	Số KU *
FILTER	*	soct1	Kỳ báo cáo
FILTER	*	soct2	Đến số
FILTER	*	ten_kh	Mã NV *
FILTER	*	ten_ku	Tên KU *
FILTER	*	ten_nh	Mã ngân hàng
FILTER	*	ten_nhkh	Tên nhóm *
FILTER	*	ten_plkh	Tên phân loại *
FILTER	*	thang	Tháng
FILTER	*	thoi_han	Thời hạn
FILTER	*	tien	Tiền
FILTER	*	tien_nt	Tiền NT
FILTER	*	tinh_theo	Tính theo
FILTER	*	tk	Tài khoản
FILTER	*	tk_cn	HTTT mua
FILTER	*	tk_cp	TK chi phí
FILTER	*	tk_cp_pt	TK CP phân bổ
FILTER	*	tk_dt	TK doanh thu
FILTER	*	tk_du	Tài khoản đ/ư
FILTER	*	tk_list	Kỳ báo cáo
FILTER	*	tk_vay	TK vay
FILTER	*	tk_vt	TK vật tư
FILTER	*	tkdu_list	Danh sách tài khoản có
FIELD	ca	dien_giai	Diễn giải
FIELD	ca	firstitem	Tên khế ước
FIELD	ca	ghi_chu	Ghi chú
FIELD	ca	ma_ct	Mã CT
FIELD	ca	ma_ku	Mã KU
FIELD	ca	ma_ngh	Mã NH
FIELD	ca	ma_nt	Mã NT
FIELD	ca	message	Lỗi:
FIELD	ca	ngay_ct	Ngày CT
FIELD	ca	ngay_tg	Ngày tỷ giá
FIELD	ca	ngay_vay	Tiền
FIELD	ca	ps_no	Phát sinh
FIELD	ca	so_ct	Số CT
FIELD	ca	so_ku	Ngày vay
FIELD	ca	stt_rec	Thao tác
FIELD	ca	ten_kh	Khách hàng
FIELD	ca	ten_ku	Số KU
FIELD	ca	ten_ngh	Tên ngân hàng
FIELD	ca	ten_nt	Tên ngoại tệ
FIELD	ca	tien	Thao tác
FIELD	ca	tk_co	TK có
FIELD	ca	tk_no	TK nợ
FIELD	ca	ty_gia	Tỷ giá
FIELD	co	don_gia_luong	ĐG lương
FIELD	co	dvt	ĐVT
FIELD	co	gt_dd_ck	GT DD CK
FIELD	co	ma_nhspct	Mã nhóm
FIELD	co	ma_spct	Mã SPCT
FIELD	co	ma_vt	Mã VT
FIELD	co	san_pham	SP
FIELD	co	sl_dd_ck	SL DD CK
FIELD	co	so_ct	Số CT
FIELD	co	so_luong	SL
FIELD	co	ten_bt	Tên bút toán
FIELD	co	ten_nhspct	Tên nhóm
FIELD	co	ten_spct	Tên
FIELD	co	ten_vt	Tên VT
FIELD	co	theobp	Theo BP
FIELD	co	theospct	Theo SPCT
FIELD	co	theotkdu	Theo TK đu
FIELD	co	tien_pb	Tiền phân bổ
FIELD	co	tk_pb	TK phân bổ
FIELD	co	vt_chinh	Chính
FIELD	fa	description	Mô tả
FIELD	fa	dvt	ĐVT
FIELD	fa	loai_nh	Tên nhóm tài sản
FIELD	fa	ma_bpsd	Bộ phận SD
FIELD	fa	ma_ldtg	Mã lý do
FIELD	fa	ma_nhts	Mã nhóm TS
FIELD	fa	ma_nv	Mã nguồn vốn
FIELD	fa	ma_ts	Mã TS
FIELD	fa	menuid	Menu
FIELD	fa	nam_sx	Năm SX
FIELD	fa	ngay_dvsd	Ngày SD
FIELD	fa	nuoc_sx	Nước SX
FIELD	fa	so_luong	Số lượng
FIELD	fa	spname	SP tính toán
FIELD	fa	ten_bpsd	Tên bộ phận
FIELD	fa	ten_ldtg	Tên lý do
FIELD	fa	ten_nhts	Loại nhóm
FIELD	fa	ten_nv	Tên nguồn vốn
FIELD	fa	ten_ts	Tên tài sản
FIELD	fa	tg	T/G
FIELD	fa	tk_ts	TK TS
FIELD	gl	dien_giai	Diễn giải
FIELD	gl	du_co	Dư có
FIELD	gl	du_co_nt	Dư có NT
FIELD	gl	du_no	Dư nợ
FIELD	gl	du_no_nt	Dư nợ NT
FIELD	gl	loai_kc	Loại KC
FIELD	gl	ma_bo	Mã bộ phận
FIELD	gl	ma_nt	Tên tài khoản
FIELD	gl	ma_phi	Mã khoản mục
FIELD	gl	ma_spct	Mã sản phẩm công trình
FIELD	gl	moduleid	Mã module
FIELD	gl	ngay_ct	Ngày CT
FIELD	gl	ps_co	PS có
FIELD	gl	ps_no	PS nợ
FIELD	gl	so_ct	Số CT
FIELD	gl	t_thue_ra	Thuế ra
FIELD	gl	t_thue_vao	Thuế vào
FIELD	gl	t_tien	Tổng tiền
FIELD	gl	t_tt	Tổng TT
FIELD	gl	ten_bt	Tên bút toán
FIELD	gl	ten_phi	Tên khoản mục phí
FIELD	gl	ten_tk	Loại tiền
FIELD	gl	tk_cn	TK công nợ
FIELD	gl	tk_du	TK đối ứng
FIELD	in	cdate	Ngày tạo
FIELD	in	cong_sl	Cộng số lượng
FIELD	in	cuser	Người tạo
FIELD	in	description	Mô tả
FIELD	in	dia_chi	Địa chỉ
FIELD	in	dien_giai	Diễn giải
FIELD	in	dvt	ĐVT
FIELD	in	fax	Số fax
FIELD	in	gia	Đơn giá
FIELD	in	gia_nt0	Giá NT0
FIELD	in	gia_nt2	Giá NT2
FIELD	in	gia_ton	Giá tồn
FIELD	in	han_dung	Hạn dùng
FIELD	in	kho_dl	Kho đại lý
FIELD	in	ldate	Ngày sửa
FIELD	in	loai	Loại
FIELD	in	luser	Người sửa
FIELD	in	ma_kh	Mã KH
FIELD	in	ma_kho	Mã kho
FIELD	in	ma_lo	Mã lô
FIELD	in	ma_nhvat	Nhóm VAT
FIELD	in	ma_nhvt	Mã nhóm vật tư
FIELD	in	ma_thue	Mã thuế
FIELD	in	ma_vitri	Vị trí
FIELD	in	ma_vt	Mã VT
FIELD	in	menuid	Menu
FIELD	in	nam	Năm
FIELD	in	ngay_ct	Ngày CT
FIELD	in	nguoi_lh	Người liên hệ
FIELD	in	nha_pp	Nhà phân phối
FIELD	in	nha_sx	Nhà sản xuất
FIELD	in	nhom_me	Nhóm mẹ
FIELD	in	nuoc_sx	Nước sản xuất
FIELD	in	so_ct	Số CT
FIELD	in	so_luong	Số lượng
FIELD	in	spname	SP tính giá
FIELD	in	stt_ntxt	Số thứ tự NTXT
FIELD	in	t_so_luong	Số lượng
FIELD	in	t_tien	Tổng tiền
FIELD	in	tel	Số điện thoại
FIELD	in	ten_kh	Tên
FIELD	in	ten_kho	Tên kho
FIELD	in	ten_lo	Tên lô
FIELD	in	ten_nhvt_view	Tên nhóm vật tư
FIELD	in	ten_vt	Tên vật tư
FIELD	in	tien	Tiền
FIELD	in	tk_ck	TK chiết khấu
FIELD	in	tk_dd	TK dở dang
FIELD	in	tk_dl	TK đại lý
FIELD	in	tk_dt	TK doanh thu
FIELD	in	tk_dtnb	TK doanh thu nội bộ
FIELD	in	tk_gv	TK giá vốn
FIELD	in	tk_km	TK khuyến mại
FIELD	in	tk_tl	TK trả lại
FIELD	in	tk_vt	TK vật tư
FIELD	in	ton_kho	Tồn
FIELD	in	trang_thai	Trạng thái
FIELD	in	ts_gtgt	Thuế GTGT
FIELD	in	ts_nk	Thuế NK
FIELD	in	ts_ttdb	Thuế TTĐB
FIELD	in	ts_xk	Thuế XK
FIELD	po	cp	Chi phí
FIELD	po	dien_giai	Diễn giải
FIELD	po	dvt	ĐVT
FIELD	po	firstitem	ĐVT
FIELD	po	gia	Đơn giá
FIELD	po	gia_nt0	Giá NT
FIELD	po	label	Diễn giải
FIELD	po	ma_kh	Mã NCC
FIELD	po	ma_kho	Kho
FIELD	po	ma_nt	Tên vật tư
FIELD	po	ma_vt	Mã VT
FIELD	po	ngay_ad	Mã VT
FIELD	po	ngay_ct	Ngày CT
FIELD	po	ngay_hd	Ngày HĐ
FIELD	po	nguoi_gd	Người GD
FIELD	po	so_ct	Số CT
FIELD	po	so_ct0	Số CT
FIELD	po	so_hd	Số HĐ
FIELD	po	so_luong	Số lượng
FIELD	po	t_thue	Tổng thuế
FIELD	po	t_tien	Tiền
FIELD	po	t_tien0	Tổng tiền
FIELD	po	t_tt	Tổng tiền
FIELD	po	ten_cp	Tên chi phí
FIELD	po	ten_kh	Tên khách hàng
FIELD	po	ten_kh_vat	Tên NCC
FIELD	po	ten_vt	Tên vật tư
FIELD	po	thue_gtgt_nt	Thuế NT
FIELD	po	thue_suat	Thuế suất
FIELD	po	tien	Thành tiền
FIELD	po	tien0	Thành tiền
FIELD	po	tien_nt0	Thành tiền NT
FIELD	po	tt_nt	Tổng NT
FIELD	po	tt_pb	Phân bổ
FIELD	si	action	Người dùng
FIELD	si	code_name	Loại
FIELD	si	content	Nội dung
FIELD	si	date	Mã CT
FIELD	si	description	Mô tả
FIELD	si	disabled	Bị khoá
FIELD	si	fullname	Họ tên
FIELD	si	isadmin	Admin
FIELD	si	ma_ct	Mã CT
FIELD	si	ma_ct_me	CT mẫu
FIELD	si	ma_nt	Mã NT
FIELD	si	menuid	Menu
FIELD	si	phan_he	Phân hệ
FIELD	si	stt_rec	Số CT (stt_rec)
FIELD	si	table1	Bảng 1
FIELD	si	table2	Bảng 2
FIELD	si	table3	Bảng 3
FIELD	si	ten_ct	Tên chứng từ
FIELD	si	tk_co	TK có
FIELD	si	tk_no	TK nợ
FIELD	si	type	Mã CT
FIELD	si	user	Thời điểm
FIELD	so	ck_ds	Chiết khấu doanh số
FIELD	so	ck_ds_nt	Chiết khấu doanh số NT
FIELD	so	cty_nhan	Cty nhận
FIELD	so	dc_nhan	Địa chỉ nhận
FIELD	so	dia_chi_vat	Địa chỉ (HĐ)
FIELD	so	dien_giai	Diễn giải
FIELD	so	du_co	Dư có
FIELD	so	du_no	Dư nợ
FIELD	so	dvt	ĐVT
FIELD	so	firstitem	Mã HTTT
FIELD	so	ghi_chu	Thao tác
FIELD	so	gia	Đơn giá
FIELD	so	gia_nt	Giá NT
FIELD	so	gia_nt2	Giá NT
FIELD	so	httt	Tên HTTT
FIELD	so	ksd	Thao tác
FIELD	so	label	Diễn giải
FIELD	so	loai	Ghi chú
FIELD	so	ma_bp	Bộ phận
FIELD	so	ma_ct	Số chứng từ
FIELD	so	ma_gd	Mã GD
FIELD	so	ma_hd	Mã HĐ
FIELD	so	ma_kh	Mã KH
FIELD	so	ma_kho	Mã kho
FIELD	so	ma_lo	Mã lô
FIELD	so	ma_nhhd	Mã nhóm
FIELD	so	ma_nhkh	Mã nhóm
FIELD	so	ma_nhvt	Nhóm VT
FIELD	so	ma_nt	Mã NT
FIELD	so	ma_nvkd	Mã NVKD
FIELD	so	ma_phi	Mã phí
FIELD	so	ma_plkh	Mã PL
FIELD	so	ma_thue	Mã thuế
FIELD	so	ma_tt	ĐKTT
FIELD	so	ma_vitri	Vị trí
FIELD	so	ma_vt	Mã VT
FIELD	so	ngay_ct	Ngày CT
FIELD	so	ngay_dh	Ngày ĐH
FIELD	so	ngay_hd	Ngày HĐ
FIELD	so	ngay_lct	Ngày lập
FIELD	so	ngay_pn	Ngày PN
FIELD	so	ngay_px	Ngày PX
FIELD	so	nguoi_gd	Người giao dịch
FIELD	so	nguoi_lap	Người lập
FIELD	so	nguoi_nhan	Người nhận
FIELD	so	post2gl	Đã post GL
FIELD	so	post2in	Đã post IN
FIELD	so	sl_xuat	SL xuất
FIELD	so	sl_xuat_qd	SL xuất QĐ
FIELD	so	so_ct	Số CT
FIELD	so	so_dh	Số ĐH
FIELD	so	so_hd	Số HĐ
FIELD	so	so_luong	Số lượng
FIELD	so	so_luong_qd	SL quy đổi
FIELD	so	so_pn	Số PN
FIELD	so	so_px	Số PX
FIELD	so	so_seri	Số seri
FIELD	so	so_seri_mhd	Mẫu HĐ
FIELD	so	t_ck	Chiết khấu
FIELD	so	t_ck_ds	Chiết khấu doanh số
FIELD	so	t_ck_ds_nt	Chiết khấu doanh số NT
FIELD	so	t_ck_nt	Chiết khấu NT
FIELD	so	t_cp	Chi phí
FIELD	so	t_cp_nt	Chi phí NT
FIELD	so	t_gg	Giảm giá
FIELD	so	t_gg_nt	Giảm giá NT
FIELD	so	t_so_luong	Tổng SL
FIELD	so	t_thue	Tổng thuế
FIELD	so	t_thue_hh	Thuế HH
FIELD	so	t_thue_hh_nt	Thuế HH NT
FIELD	so	t_thue_nt	Thuế NT
FIELD	so	t_tien	Tổng tiền
FIELD	so	t_tien2	Tiền hàng
FIELD	so	t_tien_hh	Tiền hàng hóa
FIELD	so	t_tien_hh_nt	Tiền HH NT
FIELD	so	t_tien_nt	Tiền NT
FIELD	so	t_tien_nt2	Tiền NT
FIELD	so	t_tt	Thanh toán
FIELD	so	t_tt_cp	TT chi phí
FIELD	so	t_tt_cp_nt	TT chi phí NT
FIELD	so	tel_nhan	ĐT nhận
FIELD	so	ten_bp	Tên bộ phận
FIELD	so	ten_hd	Tên HĐ
FIELD	so	ten_httt	Tên hình thức
FIELD	so	ten_kh	Tên khách hàng
FIELD	so	ten_kh_vat	Tên KH (HĐ)
FIELD	so	ten_kho	Tên kho
FIELD	so	ten_nhhd	Tên nhóm hợp đồng
FIELD	so	ten_nhkh	Ghi chú
FIELD	so	ten_nv	Tên NV
FIELD	so	ten_nvkd	Tên nhân viên KD
FIELD	so	ten_plkh	Loại
FIELD	so	ten_thue	Tên thuế
FIELD	so	ten_tk	Mã KH
FIELD	so	ten_vt	Tên vật tư
FIELD	so	thue_gtgt_nt	Thuế NT
FIELD	so	tien	Thành tiền
FIELD	so	tien_ck	Tiền chiết khấu
FIELD	so	tien_ck_nt	Tiền chiết khấu NT
FIELD	so	tien_nt	Tiền NT
FIELD	so	tien_nt2	Thành tiền NT
FIELD	so	tk_ck_ds	TK chiết khấu doanh số
FIELD	so	tk_pt	TK phải thu
FIELD	so	tk_thue	TK thuế
FIELD	so	tk_thue_co	TK thuế có
FIELD	so	tk_thue_gtgt_ban	TK thuế GTGT bán
FIELD	so	tk_thue_gtgt_mua	TK thuế GTGT mua
FIELD	so	trang_thai	Trạng thái
FIELD	so	ts_gtgt	Thuế suất
FIELD	so	tt_nt	Tổng NT
FIELD	so	ty_gia	Tỷ giá
FIELD	*	action	Người dùng
FIELD	*	address	Số 123, đường Lê Lợi, phường Bến Nghé, quận 1, TP.HCM
FIELD	*	cdate	Ngày tạo
FIELD	*	ck_ds	Chiết khấu doanh số
FIELD	*	ck_ds_nt	Chiết khấu doanh số NT
FIELD	*	code_name	Loại
FIELD	*	cong_sl	Cộng số lượng
FIELD	*	content	Nội dung
FIELD	*	cp	Chi phí
FIELD	*	cty_nhan	Cty nhận
FIELD	*	cuser	Người tạo
FIELD	*	date	Mã CT
FIELD	*	dc_nhan	Địa chỉ nhận
FIELD	*	description	Mô tả
FIELD	*	dia_chi	Địa chỉ
FIELD	*	dia_chi_vat	Địa chỉ (HĐ)
FIELD	*	dien_giai	Diễn giải
FIELD	*	disabled	Bị khoá
FIELD	*	don_gia_luong	ĐG lương
FIELD	*	du_co	Dư có
FIELD	*	du_co_nt	Dư có NT
FIELD	*	du_no	Dư nợ
FIELD	*	du_no_nt	Dư nợ NT
FIELD	*	dvt	ĐVT
FIELD	*	fax	Số fax
FIELD	*	firstitem	Tên khế ước
FIELD	*	fullname	Họ tên
FIELD	*	ghi_chu	Ghi chú
FIELD	*	gia	Đơn giá
FIELD	*	gia_nt	Giá NT
FIELD	*	gia_nt0	Giá NT0
FIELD	*	gia_nt2	Giá NT
FIELD	*	gia_ton	Giá tồn
FIELD	*	gt_dd_ck	GT DD CK
FIELD	*	han_dung	Hạn dùng
FIELD	*	httt	Tên HTTT
FIELD	*	isadmin	Admin
FIELD	*	khachhang	Chọn khách hàng...
FIELD	*	kho_dl	Kho đại lý
FIELD	*	ksd	Thao tác
FIELD	*	label	Diễn giải
FIELD	*	ldate	Ngày sửa
FIELD	*	loai	Loại
FIELD	*	loai_kc	Loại KC
FIELD	*	loai_nh	Tên nhóm tài sản
FIELD	*	luser	Người sửa
FIELD	*	ma_bo	Mã bộ phận
FIELD	*	ma_bp	Bộ phận
FIELD	*	ma_bpsd	Bộ phận SD
FIELD	*	ma_ct	Mã CT
FIELD	*	ma_ct_me	CT mẫu
FIELD	*	ma_gd	Mã GD
FIELD	*	ma_hd	Mã HĐ
FIELD	*	ma_kh	Mã KH
FIELD	*	ma_kho	Mã kho
FIELD	*	ma_ku	Mã KU
FIELD	*	ma_ldtg	Mã lý do
FIELD	*	ma_lo	Mã lô
FIELD	*	ma_ngh	Mã NH
FIELD	*	ma_nhhd	Mã nhóm
FIELD	*	ma_nhkh	Mã nhóm
FIELD	*	ma_nhspct	Mã nhóm
FIELD	*	ma_nhts	Mã nhóm TS
FIELD	*	ma_nhvat	Nhóm VAT
FIELD	*	ma_nhvt	Mã nhóm vật tư
FIELD	*	ma_nt	Mã NT
FIELD	*	ma_nv	Mã nguồn vốn
FIELD	*	ma_nvkd	Mã NVKD
FIELD	*	ma_phi	Mã phí
FIELD	*	ma_plkh	Mã PL
FIELD	*	ma_spct	Mã SPCT
FIELD	*	ma_thue	Mã thuế
FIELD	*	ma_ts	Mã TS
FIELD	*	ma_tt	ĐKTT
FIELD	*	ma_vitri	Vị trí
FIELD	*	ma_vt	Mã VT
FIELD	*	menuid	Menu
FIELD	*	message	Lỗi:
FIELD	*	moduleid	Mã module
FIELD	*	nam	Năm
FIELD	*	nam_sx	Năm SX
FIELD	*	name	Nguyễn Văn A
FIELD	*	ngay_ad	Mã VT
FIELD	*	ngay_ct	Ngày CT
FIELD	*	ngay_dh	Ngày ĐH
FIELD	*	ngay_dvsd	Ngày SD
FIELD	*	ngay_hd	Ngày HĐ
FIELD	*	ngay_lct	Ngày lập
FIELD	*	ngay_pn	Ngày PN
FIELD	*	ngay_px	Ngày PX
FIELD	*	ngay_tg	Ngày tỷ giá
FIELD	*	ngay_vay	Tiền
FIELD	*	nguoi_gd	Người GD
FIELD	*	nguoi_lap	Người lập
FIELD	*	nguoi_lh	Người liên hệ
FIELD	*	nguoi_nhan	Người nhận
FIELD	*	nha_pp	Nhà phân phối
FIELD	*	nha_sx	Nhà sản xuất
FIELD	*	nhacungcap	Chọn nhà cung cấp...
FIELD	*	nhanvien	Chọn nhân viên...
FIELD	*	nhom_me	Nhóm mẹ
FIELD	*	nuoc_sx	Nước SX
FIELD	*	phan_he	Phân hệ
FIELD	*	placeholder	Nhập mã tài khoản...
FIELD	*	post2gl	Đã post GL
FIELD	*	post2in	Đã post IN
FIELD	*	ps_co	PS có
FIELD	*	ps_no	Phát sinh
FIELD	*	san_pham	SP
FIELD	*	sl_dd_ck	SL DD CK
FIELD	*	sl_xuat	SL xuất
FIELD	*	sl_xuat_qd	SL xuất QĐ
FIELD	*	so_ct	Số CT
FIELD	*	so_ct0	Số CT
FIELD	*	so_dh	Số ĐH
FIELD	*	so_hd	Số HĐ
FIELD	*	so_ku	Ngày vay
FIELD	*	so_luong	Số lượng
FIELD	*	so_luong_qd	SL quy đổi
FIELD	*	so_pn	Số PN
FIELD	*	so_px	Số PX
FIELD	*	so_seri	Số seri
FIELD	*	so_seri_mhd	Mẫu HĐ
FIELD	*	spname	SP tính giá
FIELD	*	stt_ntxt	Số thứ tự NTXT
FIELD	*	stt_rec	Thao tác
FIELD	*	t_ck	Chiết khấu
FIELD	*	t_ck_ds	Chiết khấu doanh số
FIELD	*	t_ck_ds_nt	Chiết khấu doanh số NT
FIELD	*	t_ck_nt	Chiết khấu NT
FIELD	*	t_cp	Chi phí
FIELD	*	t_cp_nt	Chi phí NT
FIELD	*	t_gg	Giảm giá
FIELD	*	t_gg_nt	Giảm giá NT
FIELD	*	t_so_luong	Số lượng
FIELD	*	t_thue	Tổng thuế
FIELD	*	t_thue_hh	Thuế HH
FIELD	*	t_thue_hh_nt	Thuế HH NT
FIELD	*	t_thue_nt	Thuế NT
FIELD	*	t_thue_ra	Thuế ra
FIELD	*	t_thue_vao	Thuế vào
FIELD	*	t_tien	Tổng tiền
FIELD	*	t_tien0	Tổng tiền
FIELD	*	t_tien2	Tiền hàng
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
FIELD	*	tel	Số điện thoại
FIELD	*	tel_nhan	ĐT nhận
FIELD	*	ten_bp	Tên bộ phận
FIELD	*	ten_bpsd	Tên bộ phận
FIELD	*	ten_bt	Tên bút toán
FIELD	*	ten_cp	Tên chi phí
FIELD	*	ten_ct	Tên chứng từ
FIELD	*	ten_hd	Tên HĐ
FIELD	*	ten_httt	Tên hình thức
FIELD	*	ten_kh	Tên khách hàng
FIELD	*	ten_kh_vat	Tên NCC
FIELD	*	ten_kho	Tên kho
FIELD	*	ten_ku	Số KU
FIELD	*	ten_ldtg	Tên lý do
FIELD	*	ten_lo	Tên lô
FIELD	*	ten_ngh	Tên ngân hàng
FIELD	*	ten_nhhd	Tên nhóm hợp đồng
FIELD	*	ten_nhkh	Ghi chú
FIELD	*	ten_nhspct	Tên nhóm
FIELD	*	ten_nhts	Loại nhóm
FIELD	*	ten_nhvt_view	Tên nhóm vật tư
FIELD	*	ten_nt	Tên ngoại tệ
FIELD	*	ten_nv	Tên nguồn vốn
FIELD	*	ten_nvkd	Tên nhân viên KD
FIELD	*	ten_phi	Tên khoản mục phí
FIELD	*	ten_plkh	Loại
FIELD	*	ten_spct	Tên
FIELD	*	ten_thue	Tên thuế
FIELD	*	ten_tk	Mã KH
FIELD	*	ten_ts	Tên tài sản
FIELD	*	ten_vt	Tên vật tư
FIELD	*	text	Thanh toán nhà cung cấp
FIELD	*	tg	T/G
FIELD	*	theobp	Theo BP
FIELD	*	theospct	Theo SPCT
FIELD	*	theotkdu	Theo TK đu
FIELD	*	thue_gtgt_nt	Thuế NT
FIELD	*	thue_suat	Thuế suất
FIELD	*	tien	Thành tiền
FIELD	*	tien0	Thành tiền
FIELD	*	tien_ck	Tiền chiết khấu
FIELD	*	tien_ck_nt	Tiền chiết khấu NT
FIELD	*	tien_nt	Tiền NT
FIELD	*	tien_nt0	Thành tiền NT
FIELD	*	tien_nt2	Thành tiền NT
FIELD	*	tien_pb	Tiền phân bổ
FIELD	*	tk_ck	TK chiết khấu
FIELD	*	tk_ck_ds	TK chiết khấu doanh số
FIELD	*	tk_cn	TK công nợ
FIELD	*	tk_co	TK có
FIELD	*	tk_dd	TK dở dang
FIELD	*	tk_dl	TK đại lý
FIELD	*	tk_dt	TK doanh thu
FIELD	*	tk_dtnb	TK doanh thu nội bộ
FIELD	*	tk_du	TK đối ứng
FIELD	*	tk_gv	TK giá vốn
FIELD	*	tk_km	TK khuyến mại
FIELD	*	tk_no	TK nợ
FIELD	*	tk_pb	TK phân bổ
FIELD	*	tk_pt	TK phải thu
FIELD	*	tk_thue	TK thuế
FIELD	*	tk_thue_co	TK thuế có
FIELD	*	tk_thue_gtgt_ban	TK thuế GTGT bán
FIELD	*	tk_thue_gtgt_mua	TK thuế GTGT mua
FIELD	*	tk_tl	TK trả lại
FIELD	*	tk_ts	TK TS
FIELD	*	tk_vt	TK vật tư
FIELD	*	ton_kho	Tồn
FIELD	*	trang_thai	Trạng thái
FIELD	*	ts_gtgt	Thuế suất
FIELD	*	ts_nk	Thuế NK
FIELD	*	ts_ttdb	Thuế TTĐB
FIELD	*	ts_xk	Thuế XK
FIELD	*	tt_nt	Tổng NT
FIELD	*	tt_pb	Phân bổ
FIELD	*	ty_gia	Tỷ giá
FIELD	*	type	Mã CT
FIELD	*	user	Thời điểm
FIELD	*	vt_chinh	Chính
OPTION	*	detail		-- không --
OPTION	*	detail	TK	Theo tài khoản
OPTION	*	detail	ma_kh	Theo khách hàng
OPTION	*	detail	ma_vt	Theo vật tư
OPTION	*	groupname		— không có nhóm —
OPTION	*	ma_ct		Tất cả
OPTION	*	ma_kh		— Chọn —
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
OPTION	*	ma_plkh	1	PL1 - Phân loại chính
OPTION	*	ma_plkh	2	PL2 - Phân loại phụ
OPTION	*	ma_plkh	3	PL3 - Phân loại bổ sung
OPTION	*	ma_plkh2		— Chọn —
OPTION	*	ma_plkh3		— Chọn —
OPTION	*	ma_vt	01	Sổ chi tiết vật tư
OPTION	*	ma_vt	02	Thẻ kho
OPTION	*	ngay1		-- không nhóm --
OPTION	*	ngay1	0	Đơn vị gốc
OPTION	*	ngay1	1	Đơn vị nhỏ nhất
OPTION	*	ngay1	2	Đơn vị lớn nhất
OPTION	*	ngay1	TK	Theo tài khoản
OPTION	*	ngay1	en-US	English
OPTION	*	ngay1	ma_kh	Theo khách hàng
OPTION	*	ngay1	ma_kho	Theo kho
OPTION	*	ngay1	ma_vt	Theo vật tư
OPTION	*	ngay1	vi-VN	Tiếng Việt
OPTION	*	ngoai_te	0	Theo VND
OPTION	*	ngoai_te	1	Theo ngoại tệ
OPTION	*	phuong_phap	1	Dư nợ giảm dần
OPTION	*	phuong_phap	2	Lãi kép đều
OPTION	*	phuong_phap	3	Lãi đơn đều
OPTION	*	phuong_phap	4	Dư nợ giảm dần hàng tháng
OPTION	*	search		Tất cả loại
OPTION	*	search	1	PL1 - Chính
OPTION	*	search	2	PL2 - Phụ
OPTION	*	search	3	PL3 - Bổ sung
OPTION	*	submenuid		— không có —
OPTION	ca	ma_kh		— Chọn —
OPTION	ca	ma_ku	1	Tháng
OPTION	ca	ma_ku	2	Năm
OPTION	ca	ma_nhkh		— Chọn nhóm —
OPTION	ca	ma_plkh2		— Chọn —
OPTION	ca	ma_plkh3		— Chọn —
OPTION	ca	phuong_phap	1	Dư nợ giảm dần
OPTION	ca	phuong_phap	2	Lãi kép đều
OPTION	ca	phuong_phap	3	Lãi đơn đều
OPTION	ca	phuong_phap	4	Dư nợ giảm dần hàng tháng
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
OPTION	in	detail		-- không --
OPTION	in	detail	TK	Theo tài khoản
OPTION	in	detail	ma_kh	Theo khách hàng
OPTION	in	detail	ma_vt	Theo vật tư
OPTION	in	ma_vt	01	Sổ chi tiết vật tư
OPTION	in	ma_vt	02	Thẻ kho
OPTION	in	ngay1		-- không nhóm --
OPTION	in	ngay1	0	Đơn vị gốc
OPTION	in	ngay1	1	Đơn vị nhỏ nhất
OPTION	in	ngay1	2	Đơn vị lớn nhất
OPTION	in	ngay1	TK	Theo tài khoản
OPTION	in	ngay1	ma_kh	Theo khách hàng
OPTION	in	ngay1	ma_kho	Theo kho
OPTION	in	ngay1	ma_vt	Theo vật tư
OPTION	in	ngoai_te	0	Theo VND
OPTION	in	ngoai_te	1	Theo ngoại tệ
OPTION	po	ma_kh		— Chọn —
OPTION	po	ma_nhkh		— Chọn nhóm —
OPTION	po	ma_plkh2		— Chọn —
OPTION	po	ma_plkh3		— Chọn —
OPTION	si	groupname		— không có nhóm —
OPTION	si	ngay1	en-US	English
OPTION	si	ngay1	vi-VN	Tiếng Việt
OPTION	si	submenuid		— không có —
OPTION	so	ma_ct		Tất cả
OPTION	so	ma_kh		— Chọn —
OPTION	so	ma_nhkh		— Chọn nhóm —
OPTION	so	ma_plkh	1	PL1 - Phân loại chính
OPTION	so	ma_plkh	2	PL2 - Phân loại phụ
OPTION	so	ma_plkh	3	PL3 - Phân loại bổ sung
OPTION	so	ma_plkh2		— Chọn —
OPTION	so	ma_plkh3		— Chọn —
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

