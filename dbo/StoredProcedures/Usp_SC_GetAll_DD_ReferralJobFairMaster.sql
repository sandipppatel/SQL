

CREATE PROCEDURE  [Usp_SC_GetAll_DD_ReferralJobFairMaster]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 22-10-2022
-- Description:	Get all ReferralJobFairMaster Data
-- =============================================
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY 
		SELECT 
		 CAST(ReferralJobFairMasterID AS NVARCHAR(MAX)) AS value
		 ,Name AS text
		FROM ReferralJobFairMaster WITH(NOLOCK)
		WHERE IsActive = 1
	END TRY
	BEGIN CATCH 
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

