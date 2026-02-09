

CREATE PROCEDURE  [Usp_SC_GetAll_DD_ReferralJobBoardMaster]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 22-10-2022
-- Description:	Get all ReferralJobBoardMaster Data
-- =============================================
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY 
		SELECT 
		  CAST(ReferralJobBoardMasterID AS NVARCHAR(MAX)) AS value
		 ,Name AS text
		FROM ReferralJobBoardMaster WITH(NOLOCK)
		WHERE IsActive = 1
	END TRY
	BEGIN CATCH 
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

