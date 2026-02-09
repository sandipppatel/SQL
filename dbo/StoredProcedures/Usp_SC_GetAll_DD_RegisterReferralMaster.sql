

CREATE PROCEDURE  [Usp_SC_GetAll_DD_RegisterReferralMaster]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 22-10-2022
-- Description:	Get all Register Referrak Data
-- =============================================
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY 
		SELECT 
		 CAST(RegisterReferralMasterID AS NVARCHAR(MAX)) AS value
		 ,Name AS text
		FROM RegisterReferralMaster WITH(NOLOCK)
		WHERE IsActive = 1
	END TRY
	BEGIN CATCH 
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

