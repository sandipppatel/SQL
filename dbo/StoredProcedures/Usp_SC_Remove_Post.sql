
CREATE PROCEDURE[Usp_SC_Remove_Post]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 22-01-2023
-- Description:	Remove Post
-- EXEC Usp_SC_Remove_Post 160, 3708, 0 
-- =============================================
@PostID AS INT = 0,
@CommunityMemberID AS INT = 0,
@IsAdmin AS BIT = 0
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY 
		 
		Update Post SET IsActive = 0
		WHERE PostID = @PostID
			AND ((PostedMemberID = @CommunityMemberID) OR (@IsAdmin = 1 AND 1=1))
			 
		SELECT
			@PostID;
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

