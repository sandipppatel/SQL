
CREATE PROCEDURE [Usp_SC_GetAll_DD_CertificationsMaster]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 21-08-2023
-- Description:	Get certificate for dropdown
-- =============================================
AS   
BEGIN
SET NOCOUNT ON;
	BEGIN TRY  
		SELECT 
		  CAST(CertificationsID AS NVARCHAR(MAX)) AS value
		 ,CertificationsText AS text
		FROM CertificationsMaster WITH(NOLOCK)
		WHERE IsActive = 1
			ORDER BY CertificationsID;
	END TRY
	BEGIN CATCH 
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

