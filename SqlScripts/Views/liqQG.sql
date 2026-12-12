Text
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
create view _temp.liqQG as
	with a as(
		select emisor,valnom=try_parse(replace([v. nominal],',','') as float),xfval=coalesce(fixFecha,xfval)
		,liq--,*
		from _temp.xoperaciones x
		left join (values('20251229',2000,convert(datetime,'20251230'))) v (exFecha,exValnom,fixFecha)
			on try_parse(replace([v. nominal],',','') as float)=exValnom and exfecha=xfval
		where xfval>='20250701'
	), b as(
		select emisor,valnom=sum(valnom),xfval,liq,liqbvq=null
		,r=row_number() over (partition by xfval,sum(valnom) order by liq)
		from a
		group by emisor,xfval,liq
		union all
		select emsnom=coalesce(ems.ems_nombre,ems2.ems_nombre),try_parse(valnom as float),v.fchval,liq=null--*
		,liqbvq=numope,r=row_number() over (partition by v.fchval,valnom order by numope)
		from _temp.slcDesdeAgo2025 v
		left join bvq_administracion.emisor ems on asi_emi_codemi=codemi and ems_estado=21
		left join bvq_administracion.emisor ems2 on ems.ems_id is null and ems2.ems_codigo=abremi and ems2.ems_estado=21
		--order by v.fchval,try_parse(v.valnom as float)-- desc
		--order by valnom,xfval,r,liq
	) select cnt=count(*),emisor=max(emisor),valnom,xfval,r,liq=max(liq),liqbvq=max(liqbvq)
	from b group by valnom,xfval,r
	having max(liq) is not null
	--order by 1,xfval,valnom