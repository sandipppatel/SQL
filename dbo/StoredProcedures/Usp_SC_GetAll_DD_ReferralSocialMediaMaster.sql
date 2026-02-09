

CREATE PROCEDURE  [Usp_SC_GetAll_DD_ReferralSocialMediaMaster]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 22-10-2022
-- Description:	Get all ReferralSocialMediaMaster Data
-- =============================================
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY 
		SELECT 
		 CAST(ReferralSocialMediaMasterID AS NVARCHAR(MAX)) AS value
		 ,Name AS text
		FROM ReferralSocialMediaMaster WITH(NOLOCK)
		WHERE IsActive = 1
	END TRY
	BEGIN CATCH 
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

