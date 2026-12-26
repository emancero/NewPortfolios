create view [BVQ_BACKOFFICE].[ComprobanteIsspolRubros] as
	select monto=
		case rubro
			when 'amount' then amountCosto
			when 'amountcxc' then amountCosto
			when 'prov' then prov
				+case when hist_fecha_compra>tfl_fecha_inicio_orig
				and htp_tpo_id not in (2268,2269) --Excepción para fondos de inversión
				and not exists(
					select * from BVQ_BACKOFFICE.SIN_INT_TRANS
					where TPO_NUMERACION=SIT_NUMERACION and convert(varchar,fecha,20)=SIT_FECHA
				)

				--EMN
				and (
					fecha<'20261002'
					or
					fecha>='20261002' and
					not exists(
						select *
						from bvq_backoffice.sin_int_trans sit
						where tpo_numeracion=sit_numeracion
					)
				)
				--fin EMN

				--and htp_tpo_id not in (2408,2409 ,2410,2411,2412 ,2413,2414,2415 ,2417,2418,2419)
				--and not (isnull(evp_abono,0)=1 and htp_tpo_id in (2409,2410,2411,2412) and pr=0)
				then isnull(itrans,0) else 0 end
				+case when oper=0 then itrans else 0 end
			when 'intAcc' then intAcc
				--el uso de fondos se incluye cuando es portafolio de cxc,
				--o en portafolios vigentes cuando no son abonos como se puede ver en liqintprov		
				+case when ipr_es_cxc=1
				--o en casos excepcionales
				--or x.xTpoId is not null
				--a partir del 20250730 se incluye todos los abonos
				or
				fecha>='20250730' and
				isnull(e.evp_abono,0)=1
				then isnull(ufo_uso_fondos,0) else 0 end --Obtener excepciones de subconsulta "x"
			when 'valnom' then coalesce(case when htp_tiene_valnom=0 then -specialValnom end,case when e.evp_abono=1 and e.es_vencimiento_interes=0 then e.vep_valor_efectivo end,capMonto,-montooper)
			when 'costas' then case when es_vencimiento_interes=1 then EVP_COSTAS_JUDICIALES else 0 end
			--when 'intnom' then valor_pago_cupon
		end
		,forced_por_id=case when p.prefijo='2.1.02.'
			--títulos reclasificados
			and ITRFON.RECLASIFICADO_A=p.p_por_id
		then
			p.p_por_id
		end
		,*
		,montoSinPerfil=case when rubro='intnom' then valor_pago_cupon end
	from bvq_backoffice.LiqIntProv e
	left join (select 215 xTpoId,convert(datetime,'20250730') xFecha union all select 222,'20250730' union all select 1516,'2025-10-16T10:19:00') x on x.xTpoid=htp_tpo_id and convert(varchar,e.fecha,20)=convert(varchar,x.xFecha,20) --Obtener excepciones de subconsulta "x"
	left join bvq_backoffice.isspol_cuenta_requerida icr on 1=0
		--e.tvl_codigo not in ('FAC','PCO') and (es_vencimiento_interes=0 and icr_codigo in ('VALNOM','MONTO') or es_vencimiento_interes=1 and icr_codigo in ('INT','PROV'))
		--or e.tvl_codigo in ('FAC','PCO')
	left join (select tiporen=153,rIdent=1,rAmount=1,rIntacc=1,rProv=1) prePerf on e.tiv_tipo_renta=prePerf.tiporen

	--títulos reclasificados
	left join
	(
		select FON_NUMERACION, ITR.RECLASIFICADO_A from
		BVQ_BACKOFFICE.ISSPOL_TITULOS_RECLASIFICADOS ITR
		join BVQ_BACKOFFICE.FONDO ITRFON on ITR.FON_ID=ITRFON.FON_ID
	) ITRFON
	on ITRFON.FON_NUMERACION=e.tpo_numeracion
	
	left--xx
	join bvq_backoffice.perfiles_isspol p
	on
		tvl_codigo=tippap
		--EMN: 25-dic-2026
		and (
			not (p.publico_financiero=1 and e.ems_sector<>211)
			and not (p.publico_financiero=0 and e.ems_sector=211)
		--	--or (e.ems_sector=211 and p.sector=211)--p.sector--211=e.ems_sector--p.sector=e.ems_sector
		)

		and (
			e.por_id=p.p_por_id or p.prefijo='2.1.02.'
			--títulos reclasificados
			and ITRFON.RECLASIFICADO_A=p.p_por_id--tpo_numeracion like 'FEC-%'
		)
	cross join (select tipo='D' union select tipo='C') t
	left--xx
	join (
		select vint=0, rpref='7.1.3.','amount' rubro,0 ord ,0 deterioro, 0 rcxc union --único exclusivo para vigentes
		select vint=0, rpref='7.1.2.','amount' rubro,0 ord ,0 deterioro, null rcxc union
		select vint=0, rpref='A7.1.5.','amountcxc' rubro,0 ord ,0 deterioro, 1 rcxc union --uno de dos exclusivos para cxc
		select vint=1, rpref='7.5.','intAcc',1 ,0 deterioro, null rcxc union
		select vint=1, rpref='7.1.5.','prov' rubro,2 ,0 deterioro, null rcxc union
		select vint=0, rpref='7.6.','valnom',3 ,0 deterioro, null rcxc union
		select vint=0, rpref='2.1.02.','amount' rubro,4 ord ,0 deterioro, null rcxc union
		select vint=1, rpref='2.1.02.','intAcc' rubro,4 ord ,0 deterioro, null rcxc union
		select vint=1, rpref='2.1.02.','prov' rubro,4 ord ,0 deterioro, null rcxc union
		select vint=1, rpref='7.1.3.','montooper' rubro,0 ord ,0 deterioro, 0 rcxc union
		select vint=1, rpref='7.1.2.','montooper' rubro,0 ord ,0 deterioro, 0 rcxc union
		--select vint=1, rpref='A7.1.5.','amountcxc' rubro,0 ord ,0 deterioro, 1 rcxc union --dos de dos exclusivos para cxc

		--select vint=1, rpref='7.6.','valnom' rubro,3 ord ,0 deterioro, null rcxc union
		select vint=0, rpref='D.7.5.2.','amountcxc' rubro,0 ord ,1 deterioro, null rcxc union
		select vint=1, rpref='R.7.5.2.','prov' rubro,2 ord ,1 deterioro, null rcxc union
		select vint=0, rpref='1.2.90.','costas' rubro,0 ord ,0 deterioro, null rcxc union
		select vint=1, rpref='1.2.90.','costas' rubro,0 ord ,0 deterioro, null rcxc union
		select vint=1, rpref='7.5.','intnom' rubro,0 ord ,0 deterioro, null rcxc
	) rub on
	(
		es_vencimiento_interes=vint
		or tiv_subtipo=3 and tasa_cupon=0 and isnull(ipr_es_cxc,0)=0
		or oper=0 and rubro='prov'
		or oper=1 and tiv_tipo_renta=154 and rubro='intAcc'
		and tiv_tipo_valor<>10000006 --Excepción para fondos de inversión
	)
	and p.prefijo=rub.rpref
	--empatar con vigente (0 o null) o cxc (1)
	and (rub.rcxc is null or rub.rcxc=isnull(ipr_es_cxc,0) and rub.rcxc=p.cxc)
	and not (rubro='montooper' and montooper<>0 and isnull(evp_abono,0)=0)
	and (
		not (rubro='prov' and e.tiv_subtipo=3 and isnull(ipr_es_cxc,0)=1)
		or fecha>='20260529' /*featureflag*/
	)
	--and not (isnull(evp_abono,0)=1 and rubro='prov')