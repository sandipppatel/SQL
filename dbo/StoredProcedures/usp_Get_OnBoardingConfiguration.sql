CREATE PROCEDURE [usp_Get_OnBoardingConfiguration]
-- =====================================================================
-- Author:		Deepali
-- Create date: 09-07-2019
-- Description:	Obtain Docusign information for OnBoarding Configuration
-- =====================================================================
	-- Add the parameters for the stored procedure here
	@IsSandbox BIT=1
AS
BEGIN	
	BEGIN TRY
	  SET NOCOUNT ON;  
	    
	  SELECT ConfigurationId, Email AS Email
	  ,dbo.AESDecrypt(AccountId) AS AccountId
      ,dbo.AESDecrypt(APIAccountId) AS APIAccountId
      ,dbo.AESDecrypt(ClientId) AS ClientId
      ,dbo.AESDecrypt(APIUsername) AS APIUsername
      ,dbo.AESDecrypt(Privatekey) AS Privatekey
      ,dbo.AESDecrypt(Publickey) AS Publickey
      ,IsSandbox AS IsSandbox
	  ,ReturnURL, OuthBasePath, HostName, HostURL
	  FROM OnBoardingConfiguration WITH (NOLOCK) WHERE IsSandbox =@IsSandbox

    END TRY
	BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
     END CATCH;
END

GO

