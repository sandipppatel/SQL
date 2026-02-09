
CREATE PROCEDURE [Usp_SC_Get_ClientAPICredential]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 31-05-2022
-- Description:	Get Client Credentials
-- EXEC Usp_SC_Get_ClientAPICredential '27-60-9D-09-F5-25-B3-87','9C151C0D73CD7F75ADD90AE924711EA4D119ACD36B8EF93C4E902334336EF21F'
-- =============================================
@ClientKey AS NVARCHAR(250) = NULL,
@ClientSecret AS NVARCHAR(250) = NULL
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		 SELECT TOP 1 
		 	CAC.ClientAPICredentialID,
		 	CAC.ClientID,
		 	CAC.ClientKey,
		 	CAC.ClientSecret ,
			CAC.EnableLearnMoreEdit
		 FROM
		 ClientAPICredential CAC WITH(NOLOCK)
		 WHERE CAC.ClientKey = @ClientKey AND CAC.ClientSecret = @ClientSecret AND CAC.IsActive = 1
	END TRY
	BEGIN CATCH 
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

