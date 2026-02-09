CREATE PROCEDURE [Beta_usp_Get_ClientKey_Verify]
	-- =============================================
	-- Author: HARESH KYADA
	-- Create date	: 08/02/2020	
	-- exec eta_usp_Get_ClientKey_Verify 3,5
	-- =============================================
@ClientKey VARCHAR(100)=NULL
,@CompanyID INT=0
	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;		
		SELECT   
			ClientKeyID
			,CK.CompanyID
			,ClientKey
			,ClientSecret
			,IsExpiresOn=CASE WHEN GETDATE()>ExpiresOn THEN 1 ELSE 0 END 
		 FROM ClientApiKey CK WITH (NOLOCK) 
		 inner join TokenManagerTxn TM WITH (NOLOCK) 
			ON CK.CompanyID=TM.CompanyID
		 WHERE ClientKey=@ClientKey
		 AND CK.CompanyID=@CompanyID
	END TRY

	BEGIN CATCH
		 EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

