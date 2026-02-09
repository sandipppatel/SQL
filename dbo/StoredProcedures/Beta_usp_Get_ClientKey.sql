CREATE PROCEDURE [Beta_usp_Get_ClientKey]
	-- =============================================
	-- Author: HARESH KYADA
	-- Create date	: 08/02/2020	
	-- exec Beta_usp_Get_ClientKey 3,5
	-- =============================================
@ClientKey VARCHAR(100)=NULL
,@ClientSecret  VARCHAR(100)=NULL
	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;		
		SELECT   
			ClientKeyID
			,CompanyID
			,ClientKey
			,ClientSecret	
			,CompanyID					
		 FROM ClientApiKey CK WITH (NOLOCK) 
		 WHERE ClientKey=@ClientKey
		 AND ClientSecret=@ClientSecret
	END TRY

	BEGIN CATCH
		 EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

