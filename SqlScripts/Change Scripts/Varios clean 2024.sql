--No existe fon_numeracion MDF-2014-02-06 pero sí hay registros con esta numeración en TITULOS_PORTAFOLIO
--cuyo campo fon_id (319) apunta al fondo con la numeración MDF-2014-02-06-2
if exists(select fon_id, * from bvq_backoffice.fondo fon where fon_numeracion='MDF-2014-02-06')
and not exists(select fon_id,tpo_numeracion from bvq_backoffice.titulos_portafolio tpo where tpo_numeracion='MDF-2014-02-06')
begin
	--select dbo.colstr('bvq_backoffice.fondo')
	insert into bvq_backoffice.fondo
	select
	FON_NUMERACION='MDF-2014-02-06',FON_TIV_ID,FON_ID_INT_INVERSION,FON_NUMERO_LIQUIDACION=840,FON_PROCEDENCIA='Q',FON_NUMLIQ_TEMP=null,FON_ACCIONES_REALIZADAS,FON_NUMERO_RESOLUCION,FON_ID_INVERSION,FON_VECTOR_REPORTADO,FON_FECHA_RESOLUCION
	,FON_CVA_ID,FON_CODICIONES=null
	--select fon_id,fon_condiciones
	from bvq_backoffice.fondo
	where fon_numeracion in ('MDF-2014-02-06-2') and fon_id=319

	update tpo set fon_id=fon.fon_id
	from bvq_backoffice.titulos_portafolio tpo
	join bvq_backoffice.fondo fon on tpo_numeracion=fon_numeracion
	where fon_numeracion='MDF-2014-02-06'
end

--El capital suscrito para el Banco Pichincha tenía dos ceros de más
update cca set cca_suscrito=1368043800,cca_pagado=1368043800,cca_autorizado=1368043800,cca_valor_nominal=1368043800
--select lead(cca_fecha_actualizacion) over (order by cca_fecha_actualizacion),*
from bvq_administracion.composicion_capital cca where emi_id=7 --and cca_id=3099--order by cca_fecha_actualizacion desc
and datediff(m,'20241231',cca_fecha_actualizacion)=0
and cca_suscrito=136804380000

--Cambiar tiv_emisor a 913.
--Cacpeco: EMS_ID=85 tiene EMS_ESTADO=22, EMS_ID=913 tiene EMS_ESTADO=21
--El nombre es idéntico, solo que el nuevo tiene un espacio más
--Decisión:Publicar
--No prob, porque el nombre es idéntico, no debe haber cambios
update tiv set tiv_emisor=913
--select *
from bvq_administracion.titulo_valor tiv where tiv_id=1e7+85
and tiv_emisor=85

--En inversión de Confuturo cambiar calificación de "D-CW" a "D" porque la SBS no tiene una calificación "D-"
--Desactivado pues se hizo el cambio en la vista de mapeo SB_CALIFICACIONES
--update enc set enc_valor='D'
--from bvq_administracion.emision_calificacion enc where enc_numero_emision='2022.Q.02.003601'
--and enc_fecha_desde='20240627' and enc_valor='D-CW'

--select * from bvq_administracion.emision_calificacion enc where enc_valor like '%d-%' or enc_valor like '%cw'--numero_emision='2022.Q.02.003601'

--En inversión de Induauto de junio 2024 colocar el número de resolución
--select fon_cva_id,fon_numero_resolucion,* from bvq_backoffice.fondo fon where fon_id=762
--select tiv_numero_supercias,*
update tiv set tiv_numero_supercias='SCVS-INMV-DNAR-2023-00093844'
from bvq_administracion.titulo_valor tiv where tiv_id=8137
and tiv_numero_supercias is null
--select * from bvq_administracion.casa_valores cvc where 
--SCVS-INMV-DNAR-2023-00093844

--En inversión de Agrogruled de junio 2024 colocar casa de valores faltante (CVC - Centralcapital)
--select * from _temp.TempEstructuraIsspolViewG3 t where ems_nombre like '%agrogr%'
update fon set fon_cva_id=70
--select fon_cva_id
from bvq_backoffice.fondo fon where fon_id=768
and fon_cva_id is null
--select * from bvq_administracion.casa_valores cva where cva_id=70--order by cva_id--here cva_id=70

--drop table bvq_backoffice.EXCEPCION_ABONO_INTERES_SB
if object_id('bvq_backoffice.EXCEPCION_ABONO_INTERES_SB') is null
	create table bvq_backoffice.EXCEPCION_ABONO_INTERES_SB
	(
		EAI_ID int primary key not null identity,
		EAI_EVP_ID int unique not null references bvq_backoffice.evento_portafolio(evp_id)
	)

--Excepción a bono de Starcargo. No reportar diferencia de 198.89 pagada después de que salió el título
--select * from bvq_administracion.casa_valores where cva_nombre like 'adv'
if not exists(select * from bvq_backoffice.EXCEPCION_ABONO_INTERES_SB where EAI_EVP_ID=3852)
	insert into bvq_backoffice.EXCEPCION_ABONO_INTERES_SB(EAI_EVP_ID)
	values (3852)

--Poner N en bolsa de valores en negociación extrabursátil de Bono del estado de diciembre 2024
update fon set fon_procedencia='N'
--select fon_numeracion,fon_procedencia,*
from bvq_backoffice.fondo fon
where fon_id in (876,877,878) and fon_numeracion like 'MDF-2024-12-20%'
and fon_procedencia<>'N'

--select * from _temp.xoperaciones x where xfval in ('20241220','20241224','20241226','20241203')
--Compras de diciembre 2024 sin casas de valores o sin bolsa
update fon set fon_cva_id=cva.cva_id,fon_procedencia='G'
--select fon.fon_id,fon_cva_id,fon_procedencia,fon_numero_liquidacion,*
from bvq_backoffice.historico_titulos_portafolio htp
join bvq_backoffice.titulos_portafolio tpo on htp_tpo_id=tpo_id
join bvq_backoffice.fondo fon on fon.fon_id=tpo.fon_id
join bvq_administracion.titulo_valor tiv on tiv.tiv_id=htp.tiv_id
join bvq_administracion.emisor ems on tiv_emisor=ems_id
join bvq_administracion.item_catalogo itc on ems.ems_sector=itc.itc_id
join (values (854,'ADV')
,(872,'SCR'),(873,'SCR'),(874,'SCR')
,(879,'PCV'),(881,'PCV'),(882,'PCV')
) v(fonid,codcas)
on fon.fon_id=v.fonid
left join bvq_administracion.casa_valores cva on cva.cva_siglas=v.codcas
where htp_fecha_operacion in ('20241220','20241224','20241226','20241203')
and htp_estado=352 and tpo_estado=352
and fon_cva_id is null
--group by itc.itc_codigo,htp_fecha_operacion,fon_numeracion,fon_procedencia,tpo.fon_id
--having itc_codigo='sec_pri_fin'

--Casa de valores faltante (Advfinsa) en negociación de Telconet de diciembre
--select * from bvq_administracion.casa_valores where cva_nombre like 'adv'
/*
update fon set fon_cva_id=1
--select fon_cva_id,*
from bvq_backoffice.fondo fon where fon_id=854
and fon_cva_id is null
*/

--Cambios realizados el 27-oct-2026-------------------
--Custodio en inversión de Banco Pichincha
update fon set fon_cva_id=28
--select fon_cva_id,*
from bvq_backoffice.fondo fon
join bvq_administracion.titulo_valor tiv on tiv.tiv_id=fon_tiv_id
where FON_NUMERO_LIQUIDACION='341730'
and fon_cva_id is null

update tiv set tiv_camara='DCV-BCE'
--select tiv_camara,*
from bvq_backoffice.fondo fon
join bvq_administracion.titulo_valor tiv on tiv.tiv_id=fon_tiv_id
where FON_NUMERO_LIQUIDACION='341730'
and tiv_camara is null-- and fon_cva_id is null

--Cambios realizados el 28-oct-2026-------------------
--Casa de valores (PCV) para inversión en El Rosado realizada por BvG liquidación 342499
update fon set fon_cva_id=28
--select fon_cva_id,*
from bvq_backoffice.fondo fon where fon_id=901
and fon_cva_id is null
--Casa de valores (KAO) para inversión de Surgalare realizada por BvG liquidación 342853
update fon set fon_cva_id=41 from bvq_backoffice.fondo fon
where fon_id=904
and fon_cva_id is null

--Bolsa de Valores (no aplica) faltante en inversión extrabursátil del 2 de abril de 2025 en bonos del estado
update fon set fon_procedencia='N'
--select fon_procedencia,*
from bvq_backoffice.fondo fon where fon_id=899
and fon_procedencia=''

--Inversiones de Autofenix reestructuradas
--Copiar datos de la inversión anterior
update fon set fon_procedencia='Q', fon_cva_id=62, fon_numero_resolucion='I-RES-2023-053-CINV-ISSPOL'
--select fon_procedencia,fon_cva_id,fon_numero_resolucion,*
from bvq_backoffice.fondo fon where fon_id in (906,907) and fon_procedencia='' and fon_cva_id is null and fon_numero_resolucion is null

--select * from bvq_administracion.casa_valores cva where cva_siglas='ebs'
--select tpo_prog,tpo_id_anterior,tpo_id,fon_id,* from bvq_backoffice.titulos_portafolio tpo where tpo_numeracion in ('ATX-2025-04-25','ATX-2025-04-24')
--select tpo_prog,tpo_id_anterior,tpo_id,fon_id,* from bvq_backoffice.titulos_portafolio tpo where tpo_id in (1532,1533)
--select fon_procedencia,fon_cva_id,fon_numero_resolucion,* from bvq_backoffice.fondo fon where fon_id in (35,36)


--Cambios realizados el 29-oct-2026-------------------
--Bolsa de valores (G) , y casa (SMC) en obligaciones de SalcedoMotores fecha valor 4-jun-2025
update fon set fon_procedencia='G',fon_cva_id=65
--select fon_procedencia,fon_cva_id,*
from bvq_backoffice.fondo fon
join bvq_administracion.titulo_valor tiv on tiv.tiv_id=fon_tiv_id
where fon_id=917
and fon_procedencia='' and fon_cva_id is null

--select tpo_estado,* from bvq_backoffice.titulos_portafolio tpo where fon_id=922
--Casas de valores, bolsa de valores y custodio para inversiones de junio
--de Banco Bolivariano, Banco del Pacífico, Banco del Austro, y Banco de Guayaquil
--realizadas mediante la BVG, estaban como Q erróneamente, pero evidentemente son números de liquidación de BVG
update fon set fon_procedencia='G', fon_cva_id=cva_id
--select fon_cva_id,fon_procedencia,cva_id,tiv_camara,*
from (values(347230,'scr'),(347232,'msv'),(347296,'kao'),(347513,'scr'))
v (num,cv)
--on numero_liquidacion=num
join bvq_backoffice.fondo fon on
	fon_numero_liquidacion=num
	--fon.fon_id=t.fon_id
join bvq_administracion.casa_valores cva on cva.cva_siglas=cv
join (select distinct fon_id from bvq_backoffice.titulos_portafolio tpo where tpo_estado=352) tpo on tpo.fon_id=fon.fon_id
join bvq_administracion.titulo_valor tiv on tiv.tiv_id=fon_tiv_id
where fon_cva_id is null and fon_procedencia='Q'

update tiv set tiv_camara='DCV-BCE'--fon set fon_procedencia='Y', fon_cva_id=cva_id
--select tiv_camara,*
from (values(347230,'scr'),(347232,'msv'),(347296,'kao'),(347513,'scr'))
v (num,cv)
--on numero_liquidacion=num
join bvq_backoffice.fondo fon on
	fon_numero_liquidacion=num
	--fon.fon_id=t.fon_id
join bvq_administracion.casa_valores cva on cva.cva_siglas=cv
join (select distinct fon_id from bvq_backoffice.titulos_portafolio tpo where tpo_estado=352) tpo on tpo.fon_id=fon.fon_id
join bvq_administracion.titulo_valor tiv on tiv.tiv_id=fon_tiv_id
where tiv_camara is null

--Código de la SBS faltante (ORI)
update cva set cva_codigo_sb='CV49'
from bvq_administracion.casa_valores cva where cva_siglas like 'ori'
and cva_codigo_sb is null

--Cambios 30 de julio ---------------------------
--Bolsa N en inversión del MDF del 4 de julio
update fon set fon_procedencia='N' 
--select fon_procedencia,fon_cva_id,*
from bvq_backoffice.fondo fon where fon_id=938
and fon_procedencia=''

