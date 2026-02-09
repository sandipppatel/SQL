
CREATE PROCEDURE[Usp_SC_GetAll_PostLikeUsers]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 31-05-2023
-- Description:	Get all post like by users
-- EXEC Usp_SC_GetAll_PostLikeUsers 2431, 4916
-- =============================================
@PostID AS INT = 0,
@CommunityMemberID AS INT = 0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
	  SELECT 
	  	  PL.PostLikedByID,
	  	  PL.PostID,
	  	  PL.CommunityMemberID,
	  	  CMP.FirstName,
	  	  CMP.LastName
	  FROM 
	  PostLikedBy PL WITH(NOLOCK)
	  INNER JOIN CommunityMemberProfile CMP WITH(NOLOCK)
	  	ON CMP.CommunityMemberID = PL.CommunityMemberID
	  WHERE PL.PostID = @PostID AND PL.CommunityMemberID != @CommunityMemberID AND PL.IsActive = 1;
	END TRY
	BEGIN CATCH 
		EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

