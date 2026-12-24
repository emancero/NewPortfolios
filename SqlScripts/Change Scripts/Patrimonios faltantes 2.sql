delete from corteslist;insert into corteslist(c,cortenum) values('20231231',1)

--4 Estos patrimonios no existían tuvimos que ingresarlos para poder subir la estructura G01 (Emisores) de diciembre 2023
select ems.ems_id,Emisor=ems.ems_nombre,[Fecha ini patrimonio]=vba2.vba_fecha_desde,[Fecha fin patrimonio]=vba2.vba_fecha_hasta,[Patrimonio]=vba2.vba_patrimonio_tecnico
from (select distinct ems_nombre,ems_abr,patrimonio from bvq_backoffice.isspolrentafijaviewnew) i
left join bvq_administracion.emisor ems on ems.ems_codigo=i.ems_abr
cross join corteslist c
join
[192.168.2.114].
sicavfirst.bvq_administracion.variables_balance vba2 on (vba2.ems_id=ems.ems_id or vba2.ems_id=85 and ems.ems_id=913)
and c>=vba2.vba_fecha_desde and c<vba2.vba_fecha_hasta--vba.vba_fecha_hasta>vba2.vba_fecha_desde
where i.patrimonio is null --sin patrimonio
--and ems.ems_codigo is null
and ems.ems_id not in (132,59,6)
union
select ems.ems_id,Emisor=ems_nombre,[Fecha ini patrimonio]=vba.VBA_FECHA_DESDE,[Fecha fin patrimonio]=vba.vba_fecha_hasta,Patrimonio=vba.vba_patrimonio_tecnico
from
[192.168.2.114].
sicavest.bvq_administracion.variables_balance vba
join bvq_administracion.emisor ems on vba.ems_id=ems.ems_id
left join (
    select * from bvq_administracion.variables_balance vbax
    where not (ems_id in (6)
    and vba_fecha_desde='20231120' and vba_fecha_hasta='20231220'--order by ems_id,vba_fecha_desde
    )
) vbax
on
        vba.ems_id=vbax.ems_id
        and (
            vba.vba_fecha_desde
            between vbax.vba_fecha_desde
            and dateadd(s,-1,vbax.vba_fecha_hasta)
            or
            dateadd(s,-1,vba.vba_fecha_hasta)
            between vbax.vba_fecha_desde
            and dateadd(s,-1,vbax.vba_fecha_hasta)
       )
where vba.ems_id in (6) and vba.vba_fecha_desde>='20231108' and vba.vba_fecha_hasta<='20240430'
and vbax.vba_id is null
--order by vba.ems_id,vba.vba_fecha_desde
union
select ems.ems_id,Emisor=ems_nombre,[Fecha ini patrimonio]=vba.VBA_FECHA_DESDE,[Fecha fin patrimonio]=vba.vba_fecha_hasta,Patrimonio=vba.vba_patrimonio_tecnico
from
[192.168.2.114].
sicavest.bvq_administracion.variables_balance vba
join bvq_administracion.emisor ems on vba.ems_id=ems.ems_id
left join (
    select * from bvq_administracion.variables_balance vbax
    where not(ems_id in (59)
    and vba_fecha_desde='20231101' and vba_fecha_hasta='20231231')--order by ems_id,vba_fecha_desde

) vbax
on
        vba.ems_id=vbax.ems_id
        and (
            vba.vba_fecha_desde
            between vbax.vba_fecha_desde
            and dateadd(s,-1,vbax.vba_fecha_hasta)
            or
            dateadd(s,-1,vba.vba_fecha_hasta)
            between vbax.vba_fecha_desde
            and dateadd(s,-1,vbax.vba_fecha_hasta)
       )
where vba.ems_id in (59) and vba.vba_fecha_desde>='20231101' and vba.vba_fecha_hasta<='20240601'
--and vbax.vba_id is null
--order by vba.ems_id,vba.vba_fecha_desde
--
union
select ems.ems_id,ems_nombre,'20251101','20251130',pat
from (
    values (483286357,61),
    (11280504,1105)
) v(pat,ems)
join bvq_administracion.emisor ems on ems=ems_id
order by 1,2

insert into bvq_administracion.variables_balance(
    ems_id,VBA_FECHA_DESDE,vba_fecha_hasta,vba_patrimonio_tecnico
)
select --vbax.*,
ems.ems_id,vba2.vba_fecha_desde,vba2.vba_fecha_hasta,vba2.vba_patrimonio_tecnico
from (select distinct ems_nombre,ems_abr,patrimonio from bvq_backoffice.isspolrentafijaviewnew) i
left join bvq_administracion.emisor ems on ems.ems_codigo=i.ems_abr
cross join corteslist c
join sicavfirst.bvq_administracion.variables_balance vba2 on (vba2.ems_id=ems.ems_id or vba2.ems_id=85 and ems.ems_id=913)
and c>=vba2.vba_fecha_desde and c<vba2.vba_fecha_hasta--vba.vba_fecha_hasta>vba2.vba_fecha_desde
left join (
    select * from bvq_administracion.variables_balance vbax
) vbax
on
        vba2.ems_id=vbax.ems_id
        and (
            vba2.vba_fecha_desde
            between vbax.vba_fecha_desde
            and dateadd(s,-1,vbax.vba_fecha_hasta)
            or
            dateadd(s,-1,vba2.vba_fecha_hasta)
            between vbax.vba_fecha_desde
            and dateadd(s,-1,vbax.vba_fecha_hasta)
       )

where i.patrimonio is null --sin patrimonio
--and ems.ems_codigo is null
and ems.ems_id not in (132,59,6)
and vbax.vba_id is null
--and vba2.vba_fecha_desde=vbax.vba_fecha_desde
--and vba2.vba_fecha_hasta=vbax.vba_fecha_hasta
order by 1--4 desc



--No se debe reportar, es 0
select Emisor=ems_nombre,[Fecha ini patrimonio]=vba_fecha_desde,[Fecha fin patrimonio]=vba_fecha_hasta,Patrimonio=vba_patrimonio_tecnico
from bvq_administracion.variables_balance vba
join bvq_administracion.emisor ems on vba.ems_id=ems.ems_id
where vba.ems_id in (6)
and vba_fecha_desde='20231120' and vba_fecha_hasta='20231220'--order by ems_id,vba_fecha_desde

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
select vba.ems_id,vba.VBA_FECHA_DESDE,vba.vba_fecha_hasta,vba.vba_patrimonio_tecnico
from
[192.168.2.114].
sicavest.bvq_administracion.variables_balance vba
left join (
    select * from bvq_administracion.variables_balance vbax
    where not (ems_id in (6)
    and vba_fecha_desde='20231120' and vba_fecha_hasta='20231220'--order by ems_id,vba_fecha_desde
    )
) vbax
on
        vba.ems_id=vbax.ems_id
        and (
            vba.vba_fecha_desde
            between vbax.vba_fecha_desde
            and dateadd(s,-1,vbax.vba_fecha_hasta)
            or
            dateadd(s,-1,vba.vba_fecha_hasta)
            between vbax.vba_fecha_desde
            and dateadd(s,-1,vbax.vba_fecha_hasta)
       )
where vba.ems_id in (6) and vba.vba_fecha_desde>='20231108' and vba.vba_fecha_hasta<='20240430'
and vbax.vba_id is null
order by vba.ems_id,vba.vba_fecha_desde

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
select vba.ems_id,vba.VBA_FECHA_DESDE,vba.vba_fecha_hasta,vba.vba_patrimonio_tecnico
from
[192.168.2.114].
sicavest.bvq_administracion.variables_balance vba
left join (
    select * from bvq_administracion.variables_balance vbax
    where not(ems_id in (59)
    and vba_fecha_desde='20231101' and vba_fecha_hasta='20231231')--order by ems_id,vba_fecha_desde

) vbax
on
        vba.ems_id=vbax.ems_id
        and (
            vba.vba_fecha_desde
            between vbax.vba_fecha_desde
            and dateadd(s,-1,vbax.vba_fecha_hasta)
            or
            dateadd(s,-1,vba.vba_fecha_hasta)
            between vbax.vba_fecha_desde
            and dateadd(s,-1,vbax.vba_fecha_hasta)
       )
where vba.ems_id in (59) and vba.vba_fecha_desde>='20231101' and vba.vba_fecha_hasta<='20240601'
--and vbax.vba_id is null
order by vba.ems_id,vba.vba_fecha_desde
