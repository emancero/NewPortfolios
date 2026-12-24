using Microsoft.Data.SqlClient;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using static System.Formats.Asn1.AsnWriter;

internal class EstructurasAProduccion
{
    public void PasarAProduccion(SqlCommand comm)
    {
        /************************************************************/
        //Paso a producción de estructuras
        comm.CommandText = "dropifexists '_temp.slcDesdeAgo2025'";
        comm.ExecuteNonQuery();
        comm.CommandText = (new GetObjectCode()).GetCode("slcDesdeAgo2025", "View", suffix: false);
        comm.ExecuteNonQuery();

        comm.CommandText = "dropifexists '_temp.xoperaciones'";
        comm.ExecuteNonQuery();
        comm.CommandText = (new GetObjectCode()).GetCode("xoperaciones", "View", suffix: false);
        comm.ExecuteNonQuery();

        comm.CommandText = "dropifexists '_temp.liqQG'";
        comm.ExecuteNonQuery();
        comm.CommandText = (new GetObjectCode()).GetCode("liqQG", "View", suffix: false);
        comm.ExecuteNonQuery();

        /*comm.CommandText = "dropifexists 'bvq_backoffice.IsspolRentaVariableView'";
        comm.ExecuteNonQuery();
        comm.CommandText = (new GetObjectCode()).GetCode("IsspolRentaVariableView", "View", suffix: false);
        comm.ExecuteNonQuery();*/


        comm.CommandText = "dropifexists 'dbo.GenerarCortesListPorRangoMes'";
        comm.ExecuteNonQuery();
        comm.CommandText = (new GetObjectCode()).GetCode("GenerarCortesListPorRangoMes", "Stored Procedure", suffix: false);
        comm.CommandText = (new GetObjectCode()).ChangeAlterToCreate(comm.CommandText);
        comm.ExecuteNonQuery();

        comm.CommandText = "dropifexists 'BVQ_BACKOFFICE.ESTRUCTURA_ISSPOL_G04'";
        comm.ExecuteNonQuery();
        comm.CommandText = (new GetObjectCode()).GetCode("ESTRUCTURA_ISSPOL_G04", "Change Script", suffix: false);
        comm.ExecuteNonQuery();
        comm.CommandText = "dropifexists 'BVQ_BACKOFFICE.ESTRUCTURA_ISSPOL_G05'";
        comm.ExecuteNonQuery();
        comm.CommandText = (new GetObjectCode()).GetCode("ESTRUCTURA_ISSPOL_G05", "Change Script", suffix: false);
        comm.ExecuteNonQuery();
        comm.CommandText = "dropifexists 'BVQ_BACKOFFICE.IsspolRentaFijaViewNew'";
        comm.ExecuteNonQuery();
        comm.CommandText = (new GetObjectCode()).GetCode("IsspolRentaFijaViewNew", "View", suffix: false);
        comm.ExecuteNonQuery();
        comm.CommandText = "dropifexists 'BVQ_ADMINISTRACION.SB_CALIFICACIONES'";
        comm.ExecuteNonQuery();
        comm.CommandText = (new GetObjectCode()).GetCode("SB_CALIFICACIONES", "View", suffix: false);
        comm.ExecuteNonQuery();
        comm.CommandText = "dropifexists 'BVQ_ADMINISTRACION.TipoValorSBMap'";
        comm.ExecuteNonQuery();
        comm.CommandText = (new GetObjectCode()).GetCode("TipoValorSBMap", "View", suffix: false);
        comm.ExecuteNonQuery();
        comm.CommandText = "dropifexists 'BVQ_ADMINISTRACION.TIPO_VALOR_SB'";
        comm.ExecuteNonQuery();
        comm.CommandText = (new GetObjectCode()).GetCode("TIPO_VALOR_SB", "Change Script", suffix: false);
        comm.ExecuteNonQuery();

        comm.CommandText = "dropifexists 'BVQ_ADMINISTRACION.CalificadoraSbMap'";
        comm.ExecuteNonQuery();
        comm.CommandText = (new GetObjectCode()).GetCode("CalificadoraSbMap", "View", suffix: false);
        comm.ExecuteNonQuery();
        comm.CommandText = "dropifexists 'BVQ_ADMINISTRACION.CALIFICADORA_SB_MAP'";
        comm.ExecuteNonQuery();
        comm.CommandText = (new GetObjectCode()).GetCode("CALIFICADORA_SB_MAP", "Change Script", suffix: false);
        comm.ExecuteNonQuery();

        //comm.CommandText = "dropifexists 'BVQ_ADMINISTRACION.TituloFlujoCapital'";
        //comm.ExecuteNonQuery();
        //comm.CommandText = (new GetObjectCode()).GetCode("TituloFlujoCapital", "View", suffix: false);
        //comm.ExecuteNonQuery();

        comm.CommandText = "dropifexists 'BVQ_ADMINISTRACION.GetIdentifierCode'";
        comm.ExecuteNonQuery();
        comm.CommandText = (new GetObjectCode()).GetCode("GetIdentifierCode", "Function", suffix: false);
        comm.ExecuteNonQuery();

        //tiv_codigo_isin y tiv_fecha_inscripcion_sic
        comm.CommandText = (new GetObjectCode()).GetCode("TITULO_VALOR", "Change Script", suffix: false);
        comm.ExecuteNonQuery();

        //comm.CommandText = "dropifexists 'BVQ_BACKOFFICE.LiqIntProv'";
        //comm.ExecuteNonQuery();
        //comm.CommandText = (new GetObjectCode()).GetCode("LiqIntProv", "View", suffix: false);
        //comm.ExecuteNonQuery();

        comm.CommandText = "dropifexists 'BVQ_BACKOFFICE.VALORACION_SB'";
        comm.ExecuteNonQuery();
        comm.CommandText = (new GetObjectCode()).GetCode("VALORACION_SB", "Change Script", suffix: false);
        comm.ExecuteNonQuery();
        comm.CommandText = "dropifexists 'BVQ_BACKOFFICE.erroresInversion'";
        comm.ExecuteNonQuery();
        comm.CommandText = (new GetObjectCode()).GetCode("erroresInversion", "View", suffix: false);
        comm.CommandText = (new GetObjectCode()).ChangeAlterToCreate(comm.CommandText);
        comm.ExecuteNonQuery();
        comm.CommandText = "dropifexists 'BVQ_BACKOFFICE.inversion'";
        comm.ExecuteNonQuery();
        comm.CommandText = (new GetObjectCode()).GetCode("inversion", "View", suffix: false);
        comm.CommandText = (new GetObjectCode()).ChangeAlterToCreate(comm.CommandText);
        comm.ExecuteNonQuery();

        comm.CommandText = "dropifexists 'BVQ_BACKOFFICE.LiquidacionAReportar'";
        comm.ExecuteNonQuery();
        comm.CommandText = (new GetObjectCode()).GetCode("LiquidacionAReportar", "View", suffix: false);
        comm.CommandText = (new GetObjectCode()).ChangeAlterToCreate(comm.CommandText);
        comm.ExecuteNonQuery();

        comm.CommandText = (new GetObjectCode()).GetCode("HISTORICO_TITULOS_PORTAFOLIO", "Change Script", suffix: false);
        comm.ExecuteNonQuery();

        comm.CommandText = "dropifexists 'BVQ_ADMINISTRACION.TituloFlujoCapital'";
        comm.ExecuteNonQuery();
        comm.CommandText = (new GetObjectCode()).GetCode("TituloFlujoCapital", "View", suffix: false);
        comm.ExecuteNonQuery();

        comm.CommandText = (new GetObjectCode()).GetCode("TituloFlujoCapitalCache", "Change Script", suffix: false);
        comm.ExecuteNonQuery();

        comm.CommandText = (new GetObjectCode()).GetCode("EXCEPCION_ABONO_INTERES_SB", "Change Script", suffix: false);
        comm.ExecuteNonQuery();

        comm.CommandText = "dropifexists 'BVQ_BACKOFFICE.PagoSB'";
        comm.ExecuteNonQuery();
        comm.CommandText = (new GetObjectCode()).GetCode("PagoSB", "View", suffix: false);
        comm.CommandText = (new GetObjectCode()).ChangeAlterToCreate(comm.CommandText);
        comm.ExecuteNonQuery();

        comm.CommandText = "dropifexists 'BVQ_BACKOFFICE.EstructuraIsspolView'";
        comm.ExecuteNonQuery();
        comm.CommandText = (new GetObjectCode()).GetCode("EstructuraIsspolView", "View", suffix: false);
        comm.CommandText = (new GetObjectCode()).ChangeAlterToCreate(comm.CommandText);
        comm.ExecuteNonQuery();
        comm.CommandText = "dropifexists 'dbo.GenerarCortesListPorRango'";
        comm.ExecuteNonQuery();
        comm.CommandText = (new GetObjectCode()).GetCode("GenerarCortesListPorRango", "Stored Procedure", suffix: false);
        comm.ExecuteNonQuery();

        comm.CommandText = "dropifexists 'BVQ_BACKOFFICE.EmisorEstructuraIsspolView'";
        comm.ExecuteNonQuery();
        comm.CommandText = (new GetObjectCode()).GetCode("EmisorEstructuraIsspolView", "View", suffix: false);
        comm.CommandText = (new GetObjectCode()).ChangeAlterToCreate(comm.CommandText);
        comm.ExecuteNonQuery();

        comm.CommandText = (new GetObjectCode()).GetCode("EMISOR_G01_DESDE_PORTAFOLIO_CORTE en tiempos_portafolio", "Change Script", suffix: false);
        comm.ExecuteNonQuery();

        comm.CommandText = "dropifexists 'BVQ_BACKOFFICE.ObtenerEstructuraIsspolG01'";
        comm.ExecuteNonQuery();
        comm.CommandText = (new GetObjectCode()).GetCode("ObtenerEstructuraIsspolG01", "Stored Procedure", suffix: false);
        comm.CommandText = (new GetObjectCode()).ChangeAlterToCreate(comm.CommandText);
        comm.ExecuteNonQuery();
        comm.CommandText = "dropifexists 'BVQ_BACKOFFICE.ObtenerEstructuraIsspolG02'";
        comm.ExecuteNonQuery();
        comm.CommandText = (new GetObjectCode()).GetCode("ObtenerEstructuraIsspolG02", "Stored Procedure", suffix: false);
        comm.CommandText = (new GetObjectCode()).ChangeAlterToCreate(comm.CommandText);
        comm.ExecuteNonQuery();
        comm.CommandText = "dropifexists 'BVQ_BACKOFFICE.ObtenerEstructuraIsspolG04'";
        comm.ExecuteNonQuery();
        comm.CommandText = (new GetObjectCode()).GetCode("ObtenerEstructuraIsspolG04", "Stored Procedure", suffix: false);
        comm.CommandText = (new GetObjectCode()).ChangeAlterToCreate(comm.CommandText);
        comm.ExecuteNonQuery();
        comm.CommandText = "dropifexists 'BVQ_BACKOFFICE.ObtenerEstructuraIsspolG05'";
        comm.ExecuteNonQuery();
        comm.CommandText = (new GetObjectCode()).GetCode("ObtenerEstructuraIsspolG05", "Stored Procedure", suffix: false);
        comm.CommandText = (new GetObjectCode()).ChangeAlterToCreate(comm.CommandText);
        comm.ExecuteNonQuery();
        comm.CommandText = (new GetObjectCode()).GetCode("LIQUIDEZ_CACHE", "Change Script", suffix: false);
        comm.ExecuteNonQuery();
        //comm.CommandText = "dropifexists 'BVQ_BACKOFFICE.ComprobanteIsspolRubros'";
        //comm.ExecuteNonQuery();
        //comm.CommandText = (new GetObjectCode()).GetCode("ComprobanteIsspolRubros", "View", suffix: false);
        //comm.ExecuteNonQuery();
        //30-dic-2025

        //comm.CommandText = "dropifexists 'BVQ_BACKOFFICE.TotalRecuperacionesView'";
        //comm.ExecuteNonQuery();
        //comm.CommandText = (new GetObjectCode()).GetCode("TotalRecuperacionesView", "View", suffix: false);
        //comm.ExecuteNonQuery();
        //comm.CommandText = "dropifexists 'BVQ_BACKOFFICE.ObtenerTotalRecuperacionesPivot'";
        //comm.ExecuteNonQuery();
        //comm.CommandText = (new GetObjectCode()).GetCode("ObtenerTotalRecuperacionesPivot", "Stored Procedure", suffix: false);
        //comm.CommandText = (new GetObjectCode()).ChangeAlterToCreate(comm.CommandText);
        //comm.ExecuteNonQuery();
        //fin 30-dic-2025

        //G03
        comm.CommandText = "dropifexists 'BVQ_BACKOFFICE.GenerarValoracionSB'";
        comm.ExecuteNonQuery();
        comm.CommandText = (new GetObjectCode()).GetCode("GenerarValoracionSB", "Stored Procedure", suffix: false);
        comm.CommandText = (new GetObjectCode()).ChangeAlterToCreate(comm.CommandText);
        comm.ExecuteNonQuery();
        comm.CommandText = "dropifexists 'BVQ_BACKOFFICE.ObtenerEstructuraIsspolG03'";
        comm.ExecuteNonQuery();
        comm.CommandText = (new GetObjectCode()).GetCode("ObtenerEstructuraIsspolG03", "Stored Procedure", suffix: false);
        comm.CommandText = (new GetObjectCode()).ChangeAlterToCreate(comm.CommandText);
        comm.ExecuteNonQuery();
        comm.CommandText = (new GetObjectCode()).GetCode("cambio_de_patrimonio_retrasado", "Change Script", suffix: false);
        comm.ExecuteNonQuery();


        //14-feb-2026
        //comm.CommandText = "dropifexists 'bvq_backoffce.SecuenciaCompra'";
        //comm.ExecuteNonQuery();
        //comm.CommandText = (new GetObjectCode()).GetCode("SecuenciaCompra", "View", suffix: false);
        //comm.ExecuteNonQuery();
        comm.CommandText = "dropifexists '_temp.TivCodigoTituloSicErr'";
        comm.ExecuteNonQuery();
        comm.CommandText = (new GetObjectCode()).GetCode("TivCodigoTituloSicErr", "View", suffix: false);
        comm.CommandText = (new GetObjectCode()).ChangeAlterToCreate(comm.CommandText);
        comm.ExecuteNonQuery();

        comm.CommandText = (new GetObjectCode()).GetCode("Fixes estructuras", "Change Script", suffix: false);
        comm.ExecuteNonQuery();

        comm.CommandText = "dropifexists 'bvq_administracion.periodicidadSB'";
        comm.ExecuteNonQuery();
        comm.CommandText = (new GetObjectCode()).GetCode("PeriodicidadSB", "View", suffix: false);
        comm.ExecuteNonQuery();

        //4-abr-2026
        comm.CommandText = (new GetObjectCode()).GetCode("Menu Estructuras SB", "Change Script", suffix: false);
        comm.ExecuteNonQuery();

        //29-jul-2026
        comm.CommandText = "dropifexists 'BVQ_BACKOFFICE.EmisorEstructuraIsspolView'";
        comm.ExecuteNonQuery();
        comm.CommandText = (new GetObjectCode()).GetCode("EmisorEstructuraIsspolView", "View", suffix: false);
        comm.CommandText = (new GetObjectCode()).ChangeAlterToCreate(comm.CommandText);
        comm.ExecuteNonQuery();

        comm.CommandText = "dropifexists 'BVQ_BACKOFFICE.EstructuraIsspolErrors'";
        comm.ExecuteNonQuery();
        comm.CommandText = (new GetObjectCode()).GetCode("EstructuraIsspolErrors", "View", suffix: false);
        comm.CommandText = (new GetObjectCode()).ChangeAlterToCreate(comm.CommandText);
        comm.ExecuteNonQuery();

        //3-oct-2026
        comm.CommandText = (new GetObjectCode()).GetCode("Parametro CALC_STRUCT", "Change Script", suffix: false);
        comm.ExecuteNonQuery();

        comm.CommandText = "dropifexists 'BVQ_ADMINISTRACION.ObtenerEmisoresPorId'";
        comm.ExecuteNonQuery();
        comm.CommandText = (new GetObjectCode()).GetCode("ObtenerEmisoresPorId", "Stored Procedure", suffix: false);
        comm.CommandText = (new GetObjectCode()).ChangeAlterToCreate(comm.CommandText);
        comm.ExecuteNonQuery();

        comm.CommandText = "dropifexists 'BVQ_ADMINISTRACION.ObtenerCapitalSuscritoEmisor'";
        comm.ExecuteNonQuery();
        comm.CommandText = (new GetObjectCode()).GetCode("ObtenerCapitalSuscritoEmisor", "Stored Procedure", suffix: false);
        comm.CommandText = (new GetObjectCode()).ChangeAlterToCreate(comm.CommandText);
        comm.ExecuteNonQuery();

        comm.CommandText = "dropifexists 'BVQ_ADMINISTRACION.ActualizarCapitalSuscritoEmisor'";
        comm.ExecuteNonQuery();
        comm.CommandText = (new GetObjectCode()).GetCode("ActualizarCapitalSuscritoEmisor", "Stored Procedure", suffix: false);
        comm.CommandText = (new GetObjectCode()).ChangeAlterToCreate(comm.CommandText);
        comm.ExecuteNonQuery();

        comm.CommandText = "dropifexists 'BVQ_ADMINISTRACION.InsertarCapitalSuscritoEmisor'";
        comm.ExecuteNonQuery();
        comm.CommandText = (new GetObjectCode()).GetCode("InsertarCapitalSuscritoEmisor", "Stored Procedure", suffix: false);
        comm.CommandText = (new GetObjectCode()).ChangeAlterToCreate(comm.CommandText);
        comm.ExecuteNonQuery();

        //comm.CommandText = "dropifexists 'BVQ_BACKOFFICE.InsertarLiquidezTitulo'";
        //comm.ExecuteNonQuery();
        //comm.CommandText = (new GetObjectCode()).GetCode("InsertarLiquidezTitulo", "Stored Procedure", suffix: false);
        //comm.ExecuteNonQuery();

        //22-nov-2026
        comm.CommandText = (new GetObjectCode()).GetCode("Varios clean 2024", "Change Script", suffix: false);
        comm.ExecuteNonQuery();

        comm.CommandText = (new GetObjectCode()).GetCode("Casas de valores ago 2025", "Change Script", suffix: false);
        comm.ExecuteNonQuery();

        //comm.CommandText = (new GetObjectCode()).GetCode("Patrimonios faltantes 2", "Change Script", suffix: false);
        //comm.ExecuteNonQuery();

        //Fin paso a producción estructuras
        /**********************************************************/
    }
}
