
CREATE PROCEDURE [Usp_SC_GetAll_CommunityAdmin]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 09-03-2023
-- Description:	Get all community admin
-- EXEC Usp_SC_GetAll_CommunityAdmin 3317
-- =============================================
@CommunityClientID AS INT
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		SELECT CMR.CommunityMemberID FROM CommunityMemberRoleTxn CMR WITH(NOLOCK)
			WHERE CMR.CommunityRoleID = 1 AND CommunityClientID = @CommunityClientID
  
	END TRY
	BEGIN CATCH 
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

