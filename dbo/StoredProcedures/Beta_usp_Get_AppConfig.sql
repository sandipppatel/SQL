

CREATE PROCEDURE [Beta_usp_Get_AppConfig]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 16-01-2018
	-- Description	: Get the AppConfig file for company
	--Parameters	: Exec [usp_Get_AppConfig] 1
	-- =============================================
	@CompanyID TINYINT=0	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
			select isnull((SELECT  
				KeyText as '@Key'
				,KeyValue as '@Value'
				FROM AppConfig PT
				WHERE CompanyID=1
				
				FOR XML PATH('ConfingSettings'), TYPE
				),'')
		FOR XML PATH('AppSettings')	
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling		
	END CATCH;
END

GO

