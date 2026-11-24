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
from _temp.slcDesdeAgo2025 v
left join _temp.liqQG qg on v.numope=qg.liqbvq
left join bvq_administracion.emisor ems on asi_emi_codemi=codemi and ems_estado=21
left join bvq_administracion.emisor ems2 on ems.ems_id is null and ems2.ems_codigo=abremi and ems2.ems_estado=21
right join (
	select tpo.fon_id,tpo_numeracion
	--,tpo_estado,tpo_id_anterior
	,fon_procedencia,maxtpoid=max(tpo_id),tiv_emisor,tpo_fecha_ingreso,sum(tpo_cantidad) tpo_cantidad from bvq_administracion.titulo_valor tiv
	join bvq_backoffice.titulos_portafolio tpo on tpo.tiv_id=tiv.tiv_id
	left join bvq_backoffice.isspol_progs ipr on ipr.IPR_NOMBRE_PROG=tpo.tpo_prog
	join bvq_backoffice.fondo fon on tpo.fon_id=fon.fon_id
	where tpo_fecha_ingreso>='20250801' and (fon_procedencia<>'Q' or fon_procedencia is null)
	and isnull(ipr_es_cxc,0)=0
	and tpo.tpo_estado=352--xx
	and (
		isnull(fon.fon_numero_liquidacion,'')=''
		or isnull(fon_procedencia,'')=''
		or fon_cva_id is null
		or fon.fon_id in (select fon_id from _temp.bak2026nov04cvapronum)
	)
	group by tpo_numeracion
	--,tpo_id_anterior
	,tiv_emisor,tpo_fecha_ingreso,tpo.fon_id,fon_procedencia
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
update fon set fon_numero_liquidacion='368852', fon_procedencia='G',fon_cva_id=(select cva_id from BVQ_ADMINISTRACION.casa_valores cva where cva_siglas='smc')
from bvq_backoffice.fondo fon
where fon_numeracion='FPM-2026-06-10'--URB-2025-11-18'

select fon_id,fon_procedencia from sicavest.bvq_backoffice.fondo where isnull(fon_procedencia,'') not in ('g','q','') order by fon_id
use sicavest
select *


update fon set fon_procedencia=bolsa
--use sicavprod
--select *
from
(
	values (854,'G'),(1049,'N'),(1109,'G')
) v(fonid,bolsa)
join bvq_backoffice.fondo fon on fon.fon_id=fonid

update fon set fon_procedencia=fon2.fon_procedencia
from bvq_backoffice.fondo fon
join (select tpo_fecha_ingreso,fon_id,tpo_cantidad=sum(tpo_cantidad) from bvq_backoffice.titulos_portafolio group by fon_id,tpo_fecha_ingreso) tpo on fon.fon_id=tpo.fon_id
join sicavest.bvq_backoffice.fondo fon2 on fon2.fon_id=fon.fon_id
where isnull(fon.fon_procedencia,'')<>isnull(fon2.fon_procedencia,'')
and fon.fon_id not in (876,877,878)
and datediff(m,tpo_fecha_ingreso,'20241201')=0
and fon2.fon_procedencia='Q' and fon.fon_numero_liquidacion<1e5

update fon set fon_procedencia=fon2.fon_procedencia
from bvq_backoffice.fondo fon
join (select tpo_fecha_ingreso,fon_id,tpo_cantidad=sum(tpo_cantidad) from bvq_backoffice.titulos_portafolio group by fon_id,tpo_fecha_ingreso) tpo on fon.fon_id=tpo.fon_id
join sicavest.bvq_backoffice.inversion fon2 on fon2.fon_id=fon.fon_id
where isnull(fon.fon_procedencia,'')<>isnull(fon2.fon_procedencia,'')
and fon.fon_id not in (876,877,878)
and not (
	datediff(m,tpo_fecha_ingreso,'20241201')=0
	and isnull(fon2.fon_procedencia,'')='Q'
)-- and fon.fon_numero_liquidacion<1e5
	and tpo_fecha_ingreso<='20260630'
and fon.FON_NUMLIQ_TEMP is not null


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