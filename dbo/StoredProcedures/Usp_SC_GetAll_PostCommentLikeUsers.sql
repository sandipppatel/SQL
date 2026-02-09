
CREATE PROCEDURE[Usp_SC_GetAll_PostCommentLikeUsers]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 31-05-2023
-- Description:	Get all post like by users
-- EXEC Usp_SC_GetAll_PostCommentLikeUsers 3558, 4916
-- =============================================
@PostCommentByID AS INT = 0,
@CommunityMemberID AS INT = 0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
	  SELECT 
			PLB.PostCommentLikedByID,
			PLB.PostCommentByID,
			PLB.CommunityMemberID,
			CMP.FirstName,
			CMP.LastName
		FROM 
		PostCommentLikedBy PLB WITH(NOLOCK)
		INNER JOIN CommunityMemberProfile CMP WITH(NOLOCK)
			ON CMP.CommunityMemberID = PLB.CommunityMemberID
		WHERE PLB.PostCommentByID = @PostCommentByID AND PLB.CommunityMemberID != @CommunityMemberID AND PLB.IsActive = 1;
	END TRY
	BEGIN CATCH 
		EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

