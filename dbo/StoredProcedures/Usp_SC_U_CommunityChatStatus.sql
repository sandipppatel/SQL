
CREATE PROCEDURE[Usp_SC_U_CommunityChatStatus]

-- =============================================
-- Author:		Suchit Khunt
-- Create date: 30-12-2022
-- Description:	Community chat status update
-- =============================================
@CommunityMemberIDTo AS INT = NULL,
@CommunityMemberIDFrom AS INT = NULL
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		 
		UPDATE CommunityChat SET Status = 1 
			WHERE CommunityMemberIDTo = @CommunityMemberIDTo AND CommunityMemberIDFrom = @CommunityMemberIDFrom 
			AND Status = 0
	 

		SELECT 1;
	END TRY
	BEGIN CATCH 
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

