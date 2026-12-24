begin tran
if object_id('_temp.bak2026nov04cvapronum') is null
	create table _temp.bak2026nov04cvapronum(fon_id int, fon_cva_id int, fon_procedencia varchar(1), fon_numero_liquidacion varchar(20))
--Casas de valores que no tenían bolsa, casa o número de liquidación desde agosto 2025 en adelante (47)
--select count(*) over (partition by fon.fon_id),fon.fon_id,qg.liq,tpo.tiv_emisor,nomemi,e.ems_nombre,fon.fon_numero_liquidacion,qg.liq,fon_cva_id,cva.cva_id,fon.fon_procedencia,cva.cva_siglas,cva.CVA_CODIGO_SB,pju_razon_social,tpo.tpo_fecha_ingreso,coalesce(ems.ems_nombre,ems2.ems_nombre)
--,valnom=format(tpo_cantidad,'n2'),cvVenta,count(*) over (partition by procedencia,anoope,numope),fon.*,*

update fon set fon_numero_liquidacion=case when isnull(fon.fon_numero_liquidacion,'')='' then qg.liq else fon.fon_numero_liquidacion end
,fon_cva_id=cva.cva_id
,fon_procedencia=case when isnull(fon.fon_procedencia,'')='' then 'G' else fon.fon_procedencia end
output deleted.fon_id,deleted.fon_cva_id,deleted.fon_procedencia,deleted.fon_numero_liquidacion into _temp.bak2026nov04cvapronum
--select *
from _temp.slcDesdeAgo2025 v
left join _temp.liqQG qg on v.numope=qg.liqbvq
left join bvq_administracion.emisor ems on asi_emi_codemi=codemi and ems_estado=21
left join bvq_administracion.emisor ems2 on ems.ems_id is null and ems2.ems_codigo=abremi and ems2.ems_estado=21
right join (
	select tpo.fon_id,tpo_numeracion
	--,tpo_estado,tpo_id_anterior
	,fon_procedencia,maxtpoid=max(tpo_id),tiv_emisor,tpo_fecha_ingreso,sum(tpo_cantidad) tpo_cantidad
	,old_cva_id=min(fon_cva_id)
	from bvq_administracion.titulo_valor tiv
	join bvq_backoffice.titulos_portafolio tpo on tpo.tiv_id=tiv.tiv_id
	left join bvq_backoffice.isspol_progs ipr on ipr.IPR_NOMBRE_PROG=tpo.tpo_prog
	join bvq_backoffice.fondo fon on tpo.fon_id=fon.fon_id
	where tpo_fecha_ingreso>='20250801' and (fon_procedencia<>'Q' or fon_procedencia is null)
	and isnull(ipr_es_cxc,0)=0
	and tpo.tpo_estado=352--xx
	and (
	--1=1 or
		isnull(fon.fon_numero_liquidacion,'')=''
		or isnull(fon_procedencia,'')=''
		or fon_cva_id is null
		--or fon.fon_id in (select fon_id from _temp.bak2026nov04cvapronum)
	)
	group by tpo_numeracion
	--,tpo_id_anterior
	,tiv_emisor,tpo_fecha_ingreso,tpo.fon_id,fon_procedencia
	having tpo_numeracion like 'urb-2025-11%'
	--,tpo_estado
	--order by tpo_fecha_ingreso
) tpo
	left join (values('20251229',2000,convert(datetime,'20251230'))) ex (exFecha,exValnom,fixFecha)
	on tpo_cantidad=exValnom and tpo_fecha_ingreso=exFecha
on tpo.tiv_emisor=coalesce(ems.ems_id,ems2.ems_id) 
and tpo_cantidad=v.valnom
--and abs(tpo_cantidad-valnom)<5e-0
and abs(datediff(d,coalesce(fixFecha,tpo_fecha_ingreso),fchval))=0
left join bvq_administracion.emisor e on e.ems_id=tpo.tiv_emisor
left join bvq_backoffice.fondo fon on fon.fon_id=tpo.fon_id
left join bvq_administracion.casa_valores cva on cva.cva_siglas=cvVenta
left join bvq_administracion.PERSONA_JURIDICA pju on cva.pju_id=pju.pju_id
left join (values(1056,'362238,362239')) mergedLiq(fon_id,liqs) on mergedLiq.fon_id=fon.fon_id --Liquidación combinada
where codemi is not null
and mergedLiq.fon_id is null--no cambiar liquidación combinada
--order by 1 desc,fon.fon_id

--Y? ? MDF-2025-09-12-[3,4] 25e6, 25e6
--G ANC URB-2025-11-18

--Fondo Legacy Prime
update fon set
	 fon_numero_liquidacion='368852'
	,fon_procedencia='G'
	,fon_cva_id=(select cva_id from BVQ_ADMINISTRACION.casa_valores cva where cva_siglas='smc')
from bvq_backoffice.fondo fon
where fon_numeracion='FPM-2026-06-10'--URB-2025-11-18'

--select fon_id,fon_procedencia from sicavest.bvq_backoffice.fondo where isnull(fon_procedencia,'') not in ('g','q','') order by fon_id


update fon set
	 fon_procedencia=bolsa
--use sicavprod
--select *
from
(
	values (854,'G'),(1049,'N'),(1109,'G')
) v(fonid,bolsa)
join bvq_backoffice.fondo fon on fon.fon_id=fonid

update fon set
	 fon_procedencia=fon2.fon_procedencia
from bvq_backoffice.fondo fon
join (select tpo_fecha_ingreso,fon_id,tpo_cantidad=sum(tpo_cantidad) from bvq_backoffice.titulos_portafolio group by fon_id,tpo_fecha_ingreso) tpo on fon.fon_id=tpo.fon_id
join [192.168.2.114].sicavest.bvq_backoffice.fondo fon2 on fon2.fon_id=fon.fon_id
where isnull(fon.fon_procedencia,'')<>isnull(fon2.fon_procedencia,'')
and fon.fon_id not in (876,877,878)
and datediff(m,tpo_fecha_ingreso,'20241201')=0
and fon2.fon_procedencia in ('Q','G') and fon.fon_numero_liquidacion<1e5

update fon set fon_procedencia=fon2.fon_procedencia
from bvq_backoffice.fondo fon
join (select tpo_fecha_ingreso,fon_id,tpo_cantidad=sum(tpo_cantidad) from bvq_backoffice.titulos_portafolio group by fon_id,tpo_fecha_ingreso) tpo on fon.fon_id=tpo.fon_id
join [192.168.2.114].sicavest.bvq_backoffice.inversion fon2 on fon2.fon_id=fon.fon_id
where isnull(fon.fon_procedencia,'')<>isnull(fon2.fon_procedencia,'')
and fon.fon_id not in (876,877,878)
and not (
	datediff(m,tpo_fecha_ingreso,'20241201')=0
	and isnull(fon2.fon_procedencia,'')='Q'
)-- and fon.fon_numero_liquidacion<1e5
	and tpo_fecha_ingreso<='20260630'
and fon.FON_NUMLIQ_TEMP is not null

--Cambios 24-nov-2026
--(me había equivocado la primera vez porque hay dos operaciones del 12-sep una extrabursátil otra por GYE)
update fon set fon_procedencia='N' from bvq_backoffice.fondo fon where fon_numeracion in
('MDF-2025-09-12-3','MDF-2025-09-12-4')

update fon set fon_procedencia='G',fon_cva_id=65 
from bvq_backoffice.fondo fon where fon_numeracion in
('MDF-2025-09-12','MDF-2025-09-12-2')

update fon set fon_procedencia='N' from bvq_backoffice.fondo fon where fon_numeracion in
('MDF-2025-09-30-3')

update fon set fon_procedencia='G'
from bvq_backoffice.fondo fon
join _temp.xoperaciones x on fon.fon_numero_liquidacion=liq
where fon_id>=940 and fon_procedencia='Q'

update fon set fon_procedencia='G', fon_numero_liquidacion='356836'
from bvq_backoffice.fondo fon
where fon_numeracion like 'fns-2025-11-18'

if not exists(select * from bvq_backoffice.EXCEPCION_ABONO_INTERES_SB where EAI_EVP_ID=7002)
	insert into bvq_backoffice.EXCEPCION_ABONO_INTERES_SB(eai_evp_id)
	values(7002)
if not exists(select * from bvq_backoffice.EXCEPCION_ABONO_INTERES_SB where EAI_EVP_ID=7005)
	insert into bvq_backoffice.EXCEPCION_ABONO_INTERES_SB(eai_evp_id)
	values(7005)

update fon set fon_procedencia='G'
from bvq_backoffice.fondo fon
join _temp.xoperaciones x on fon.fon_numero_liquidacion=liq
where --fon_id>=540 and 
(
	fon_procedencia='Q'
	and not (fon_cva_id is null and fon_numeracion like 'ast%')
	and fon_numeracion not like 'fes-%'
	or fon_numeracion like 'tel-2024-12%'
)
and fon_numeracion in ('TEL-2024-12-03','PCH-2025-03-28','CER-2025-04-14','SGE-2025-04-16-2','PCF-2025-05-19')

update fon set fon_procedencia='N'
from bvq_backoffice.fondo fon
where fon_numeracion='MDF-2025-10-01'

update cva set cva_codigo_sb='CV47'
from bvq_administracion.casa_valores cva
join bvq_administracion.persona_juridica pju on cva.pju_id=pju.pju_id
where cva_siglas='vct'

--25-nov
--zzz
update enc set enc_valor='AA-'
from bvq_administracion.emision_calificacion enc
where enc_numero_emision='2022.G.02.003580' and enc_valor like 'A%-'

--Patrimonio técnico Banco Internacional y fondo LegacyPrime para nov 2025
if 1=0 and not exists (select * from bvq_administracion.variables_balance where vba_fecha_desde='20251101' and ems_id in (61,1105))
begin
	if not exists(
		select * from bvq_administracion.variables_balance where ems_id in (61,1105) and
		('20251101' between vba_fecha_desde and dateadd(s,-1,vba_fecha_hasta) or '20251130' between vba_fecha_desde and dateadd(s,-1,vba_fecha_hasta))
	)
		insert into bvq_administracion.variables_balance
		select ems,'20251101','20251130',pat
		from (
		values (483286357,61),
		(11280504,1105)
		) v(pat,ems)
		--select * from bvq_administracion.emisor where ems_Nombre like '%etf%'
end

if not exists(select * from bvq_administracion.composicion_capital where emi_id=1105 and cca_fecha_actualizacion='20251101')
	insert into bvq_administracion.composicion_capital (
	emi_id,cca_tipo,cca_autorizado,cca_suscrito,cca_estado,cca_fecha_actualizacion
	)
	select 1105,'O',11280504,11280504,21,'20251101'-- from bvq_administracion.composicion_capital order by cca_id descwhere emi_id=1099--61order by cca_id desc-- where emi_id=611105


--26-nov
--Colocar el código de Activa en Andes Capital, pues cambió de nombre en sept. 2025
--y la SBS no tiene un código para Andes Capital
update cva set cva_codigo_sb='CV02'
from bvq_administracion.casa_valores cva
join bvq_administracion.persona_juridica pju on cva.pju_id=pju.pju_id
where (--pju_razon_social like '%activa%' or 
pju_razon_social like 'andes capital%')

--Fecha de inscripción del fondo Legacyprime
update tiv set tiv_fecha_inscripcion_sic='20250317'
from bvq_administracion.titulo_valor tiv
join bvq_administracion.emisor ems on tiv_emisor=ems_id
where (tiv_id=8923 and ems_nombre like '%legacy%prime%')--fiducia%etf%'--andes cap%'

--27 nov
--Bono del estado comprado el 2025-12-31 por 29MM aprox, faltaba el documento de aprobación
update fon set fon_numero_resolucion='I-RES-2025-72-CINV-ISSPOL'
--select fon_numero_resolucion,*
from bvq_backoffice.fondo fon where fon_id=1049

--Fecha de emisión de HSC-2025-12-29, tiv_id 9722
update tiv set tiv_fecha_inscripcion_sic='20251023'
from bvq_administracion.titulo_valor tiv where tiv_id=9722

--1-dic
update fon set fon_procedencia='G'
from bvq_backoffice.fondo FON where fon_id in (1054,1056) and fon_numeracion like 'EMG-2026-02-25%'

update fon set fon_numero_liquidacion=liq
from bvq_backoffice.fondo fon
join bvq_backoffice.titulos_portafolio tpo on tpo.fon_id=fon.fon_id
join bvq_administracion.titulo_valor tiv on tpo.tiv_id=tiv.tiv_id
join bvq_administracion.emisor ems on tiv_emisor=ems_id
join (values(9.5,362238),(9.75,362239)) v(i,liq) on tiv_tasa_interes=i
where ems_nombre like '%emising%' and fon_numeracion like 'EMG-2026-02-25%'

--2-dic
update tiv set tiv_fecha_inscripcion_sic='20250116'
from bvq_administracion.titulo_valor tiv
join bvq_administracion.emisor ems on tiv_emisor=ems_id where ems_nombre like '%etf%'
and tiv_tipo_valor=17

--3-dic
--Dede febrero 2026 ya no están los números de resolución (Documento de aprobación según Sicav)
update fon set fon_numero_resolucion=numero_resolucion
--select *
from siisspolweb.siisspolweb.inversion.inversion i
--join siisspolweb.siisspolweb.inversion.int_inversion ii on ii.id_inversion=i.id_inversion
left join bvq_backoffice.fondo fon on fon.fon_numeracion=i.nombre
where datediff(m,'20260201',i.fecha) between 0 and 3-- or i.id_inversion is null
and fon_numero_resolucion is null

--Fecha de emisión del fondo ETF Fiducia
update tiv set tiv_fecha_inscripcion_sic='20250116'
from bvq_administracion.titulo_valor tiv
join bvq_administracion.emisor ems on tiv_emisor=ems_id where tiv_codigo='ETFCDP000000008832'

--Casa de valores de primer renglón de Emising
update fon set fon_cva_id=76
from bvq_backoffice.fondo fon where fon_numeracion='EMG-2026-02-25'-- in (1054,1056)

--7-dic
update tiv set tiv_camara='DCV-BCE'
from bvq_backoffice.titulos_portafolio tpo
join bvq_administracion.titulo_valor tiv on tpo.tiv_id=tiv.tiv_id
where tpo_numeracion in ('BLV-2026-02-26','OCT-2026-04-17','PCF-2026-02-26')

--errores de tipeo en liquidaciones de GYE
update fon set fon_numero_liquidacion='336357' from bvq_backoffice.fondo fon where fon_id=873 and FON_NUMERO_LIQUIDACION='33657'
update fon set fon_numero_liquidacion='336678' from bvq_backoffice.fondo fon where fon_id=873 and FON_NUMERO_LIQUIDACION='33678'


--8-dic
--Casas que no se asignaron en la primera pasada
update fon set fon_cva_id=cvaid from
bvq_backoffice.fondo fon
join (
	values (1,'FES-2025-07-18-2'),
	(27,'HVQ-2025-10-07'),
	(28,'CEA-2025-08-20'),
	(35,'ETF-2025-08-15'),
	(56,'ERC-2025-08-25'),
	(56,'LFB-2025-10-15'),
	(56,'PCF-2025-05-19'),
	(56,'PCF-2025-07-31'),
	(59,'FNS-2025-11-18'),
	(73,'SPD-2025-10-07'),
	(73,'SPD-2025-10-07-2'),
	(73,'SPD-2025-10-07-3'),
	(73,'SPD-2025-10-07-4'),
	(73,'SPD-2025-10-07-5'),
	(73,'SPD-2025-10-07-6'),
	(76,'EMG-2026-02-25-2')
) v(cvaid,num)
on fon.fon_numeracion=num

--11-dic

--OCT-2026-03-31	1076	OCT-2026-03-31
--PCH-2026-04-02-2	1077	PCH-2026-04-02-2
--GYQ-2026-04-02-2	1078	GYQ-2026-04-02-2
update fon set fon_numero_resolucion='I-RES-2026-12-CINV-ISSPOL' from bvq_backoffice.fondo fon where fon_id between 1076 and 1078
--Hospicapital
update fon set fon_procedencia='N'
from bvq_backoffice.fondo fon where fon_numeracion like 'HSC-2026-04-10-3' and fon_id=1081
--MDF
update fon set fon_procedencia='N'
from bvq_backoffice.fondo fon where fon_numeracion like 'MDF-2026-05-07%'--fon_id between 1076 and 1078--1077

--13-dic
update fon set fon_numero_liquidacion=liq,fon_procedencia='G',fon_cva_id=76
from bvq_backoffice.fondo fon join
(values
	(1021,358508),(1036,358568),(1031,358519),(1033,358523),(1035,358521),(1032,358518),(1034,358522),(1037,358520),(1038,358524),(1020,358509),(1039,358517),(1040,358567),(1022,358510),(1026,358511),(1025,358512),(1024,358513),(1027,358515),(1028,358516)
) v(fonid,liq) on fon.fon_id=v.fonid


update fon set fon_cva_id=cvaid
from bvq_backoffice.fondo fon join
(values
	(1001,23),(1002,56),(1003,61),(1004,65),(1007,56),(1009,65),(1048,56),(1055,17),(1057,29),(1058,59),(1058,59),(1059,65),(1059,65),(1062,61),(1063,56),(1064,28),(1066,56),(1067,56),(1070,59),(1070,59),(1071,59),(1083,28),(1084,56),(1085,69),(1086,62),(1109,38),(944,35),(964,28)
) v(fonid,cvaid) on fon.fon_id=v.fonid


update fon set FON_NUMERO_LIQUIDACION=liq
from bvq_backoffice.fondo fon join
(values
	(1058,362117),(1059,362148),(1070,363755)
) v(fonid,liq) on fon.fon_id=v.fonid

update cva set cva_codigo_sb='CV27'
from bvq_administracion.casa_valores cva
where cva_id=35
commit tran

--select tpo_estado,fon_id,* from bvq_backoffice.titulos_portafolio tpo where tpo_numeracion='HSC-2026-04-10-3'
--select htp_estado,* from bvq_backoffice.historico_titulos_portafolio where htp_tpo_id=2533
--select sal,* from bvq_backoffice.portafoliocorte where httpo_id=2533
--select * from bvq_backoffice.fondo fon where fon_id=1081

--select * from _temp.operacionesAgo2025 v where nomemi like '%hospic%'
--and tpo.tpo_id_anterior is null
	--and tpo_fecha_ingreso>='20251229'
--order by tpo.tpo_fecha_ingreso
--order by coalesce(abremi,e.ems_codigo),tpo.tpo_fecha_ingreso
--where ems.ems_id is null and ems2.ems_id is null
--select * from bvq_backoffice.titulos_portafolio tpo where tpo_numeracion like 'ptr%'
--select * from bvq_backoffice.fondo where fon_id=1049




--Sin número de liquidación al reportar
/*
select escxc,numero_liquidacion,tipo_transaccion,id_instrumento,ems_nombre,fecha_transaccion,bolsa_valores,casa_valores,*
from bvq_backoffice.EstructuraIsspolView e where fecha_transaccion >= '20240501' and oper=0
and isnull(numero_liquidacion,'')='' and escxc=0 order by e.fecha_transaccion
*/
--HSC y FPM
--select tpo.tiv_id,tiv_valor_nominal,*
--from bvq_backoffice.titulos_portafolio tpo join bvq_administracion.titulo_valor tiv on tpo.tiv_id=tiv.tiv_id
--where --tpo.tpo_numeracion like 'hsc-%'
--tpo.tpo_id in (2547,2428)

--Revisar que no haya duplicados
/*
select tpo.fon_id,tpo_numeracion,tpo.fon_id
--,tpo_estado,tpo_id_anterior
,fon_procedencia,maxtpoid=max(tpo_id),tiv_emisor,tpo_fecha_ingreso,sum(tpo_cantidad) tpo_cantidad from bvq_administracion.titulo_valor tiv
join bvq_backoffice.titulos_portafolio tpo on tpo.tiv_id=tiv.tiv_id
join bvq_backoffice.fondo fon on tpo.fon_id=fon.fon_id
where tpo_fecha_ingreso>='20250801' and tpo.tpo_estado=352--and (fon_procedencia<>'Q' or fon_procedencia is null)
--and (isnull(fon_procedencia,'')='' or fon_cva_id is null)
--and tpo.tpo_estado=352--xx
group by tpo_numeracion
--,tpo_id_anterior
,tiv_emisor,tpo_fecha_ingreso,tpo.fon_id,fon_procedencia
having tpo_numeracion like 'hsc-%' and 
abs(sum(tpo_cantidad)-48981)<10
*/
--Fin revisar que no haya duplicados

--select tpo_cantidad,* from bvq_backoffice.titulos_portafolio tpo where tpo_numeracion like 'FPM-2025-11-07%'
--select htp_numeracion,htp_estado,htp_tpo_id,*
--from bvq_backoffice.historico_titulos_portafolio htp where htp_numeracion like 'fpm%'--tpo_id=2428

/*
select top 10000 * from bvq_seguridad.log_auditoria lga
where lga_usuario not in ('1','admin')
order by lga_id desc
*/
/*
select * from bvq_backoffice.portafoliocorte pc where htp_numeracion like 'mdf-2025-09-12%'
select htp_numeracion,htp_tpo_id,* from bvq_backoffice.historico_titulos_portafolio where htp_tpo_id in (2329,2330,2334,2335,2336)
select tpo_numeracion,* from bvq_backoffice.titulos_portafolio tpo where tpo_fecha_tpo_numeracion like 'mdf-2025-09-12-%'
*/


--
--select * from bvq_administracion.emisor ems where ems_nombre like '%juventud%'
/*
select * from bvq_backoffice.historico_titulos_portafolio where tiv_id=10000089
select * from bvq_backoffice.titulos_portafolio tpo
left join bvq_backoffice.isspol_progs ipr on IPR_NOMBRE_PROG=tpo_prog
where isnull(ipr_es_cxc,0)=0 and por_id=2 order by TPO_FECHA_INGRESO
select * from bvq_backoffice.historico_titulos_portafolio tpo
join bvq_administracion.titulo_valor tiv on tpo.tiv_id=tiv.tiv_id
where tiv_tipo_valor=3 and htp_fecha_operacion='20230120'
order by htp_fecha_operacion
join bvq_administracion.emisor ems on tiv_emisor=ems_id
where htp_tpo_id in (124,131,97)
*/