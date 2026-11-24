delete from corteslist
insert into corteslist(c,cortenum)
values('20231231',1)

insert into bvq_administracion.variables_balance(
    ems_id,VBA_FECHA_DESDE,vba_fecha_hasta,vba_patrimonio_tecnico
)
select ems.ems_id,vba2.vba_fecha_desde,vba2.vba_fecha_hasta,vba2.vba_patrimonio_tecnico
from (select distinct ems_nombre,ems_abr,patrimonio from bvq_backoffice.isspolrentafijaviewnew) i
left join bvq_administracion.emisor ems on ems.ems_codigo=i.ems_abr
cross join corteslist c
join sicavfirst.bvq_administracion.variables_balance vba2 on (vba2.ems_id=ems.ems_id or vba2.ems_id=85 and ems.ems_id=913)
and c>=vba2.vba_fecha_desde and c<vba2.vba_fecha_hasta--vba.vba_fecha_hasta>vba2.vba_fecha_desde
where i.patrimonio is null --sin patrimonio
--and ems.ems_codigo is null
and ems.ems_id not in (132,59,6)
order by 1--4 desc

delete vba
--select *
from bvq_administracion.variables_balance vba
where ems_id in (6)
and vba_fecha_desde='20231120' and vba_fecha_hasta='20231220'--order by ems_id,vba_fecha_desde
--select * from sicavfirst.bvq_administracion.variables_balance vba
--where ems_id in (6) order by ems_id,vba_fecha_desde
insert into bvq_administracion.variables_balance(
    ems_id,VBA_FECHA_DESDE,vba_fecha_hasta,vba_patrimonio_tecnico
)
select ems_id,VBA_FECHA_DESDE,vba_fecha_hasta,vba_patrimonio_tecnico
from sicavest.bvq_administracion.variables_balance vba
where ems_id in (6) and vba_fecha_desde>='20231108' and vba_fecha_hasta<='20240430'
order by ems_id,vba_fecha_desde

delete vba
from bvq_administracion.variables_balance vba
where ems_id in (59)
and vba_fecha_desde='20231101' and vba_fecha_hasta='20231231'--order by ems_id,vba_fecha_desde

--select * from sicavfirst.bvq_administracion.variables_balance vba
--where ems_id in (59) order by ems_id,vba_fecha_desde
--select *
insert into bvq_administracion.variables_balance(
    ems_id,VBA_FECHA_DESDE,vba_fecha_hasta,vba_patrimonio_tecnico
)
select ems_id,VBA_FECHA_DESDE,vba_fecha_hasta,vba_patrimonio_tecnico
from sicavest.bvq_administracion.variables_balance vba
where ems_id in (59) and vba_fecha_desde>='20231101' and vba_fecha_hasta<='20240601'
order by ems_id,vba_fecha_desde
