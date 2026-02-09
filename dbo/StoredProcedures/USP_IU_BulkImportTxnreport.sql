

CREATE PROCEDURE [USP_IU_BulkImportTxnreport]
-- =============================================
--		Author : Sunil Jadhav
-- Create date : 24-04-2023
-- Description : Insert/update BulkImportTxnreport for AI team 
--==============================================
--Change History
--Sr,No         Name               Date              CAB ID/Reason                       Changes 
-- =============================================
--DECLARE
@TotalParsedFiles      int             =0,     
@TotalErrors           int             =0,              
@SourcePortal          Nvarchar (100)  =NULL,  
@ReportJSON            Nvarchar(MAX)   =Null, 
@Userid                int             =0,            
@StartDate             Datetime        = NULL,     
@EndDate               Datetime        =NULL


AS
BEGIN
	BEGIN TRY
		-- SET NOCOUNT ON added to prevent extra result sets from
		SET NOCOUNT ON;
		
		INSERT INTO BulkImportTxnreport (        
										 TotalParsedFiles ,   
										 TotalErrors ,        
										 SourcePortal,        
										 ReportJSON  ,        
										 Userid    ,          
										 StartDate ,          
										 EndDate  
										 )  
								VALUES(		          
								        @TotalParsedFiles , 
										@TotalErrors  ,     
										@SourcePortal ,     
										@ReportJSON  ,      
										@Userid   ,         
										@StartDate,         
										@EndDate           
										)


		SET NOCOUNT OFF;
	END TRY
	  BEGIN CATCH
		EXEC dbo.uspErrorHandling
	  END CATCH;
END

GO

