CREATE PROCEDURE BVQ_BACKOFFICE.ActualizarIsspolPeriodoFrase @i_ipf_id int, @i_estado varchar(20), @i_lga_id int as
BEGIN
	UPDATE BVQ_BACKOFFICE.ISSPOL_PERIODOS_FRASES
	SET IPF_ESTADO=@i_estado
	WHERE IPF_ID=@i_ipf_id
END