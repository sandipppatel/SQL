
CREATE PROCEDURE [Usp_SC_GetAll_PostComment_ByPostIds]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 08-03-2023
-- Description:	Get all post comments by postid and last postcommentbyid
-- EXEC Usp_SC_GetAll_PostComment_ByPostIds 2395, 3547, 4916
-- =============================================
@PostID AS INT = NULL,
@PostCommentByID AS INT = 0,
@CommunityMemberID AS INT = 0
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		 SELECT
				PCB.PostCommentByID
			   ,PCB.ParentPostCommentByID
			   ,PCB.PostID
			   ,PCB.CommunityMemberID
			   ,PCB.Comment
			   ,PCB.CreatedDate
			   ,PCB.ModifiedDate
			   ,CMM.Email
			   ,ISNULL(CMM.JSEmail, CMM.Email) AS JSEmail
			   ,CMP.FirstName
			   ,CMP.LastName
			   ,CMP.PhoneNo
			   ,CMM.RegisteredDate AS MemberCreatedDate
			   ,CFOM.ObjectFileContent AS ProfileFileContent
			   ,CFOM.ObjectFileExtension AS ProfileFileExtension
			   ,CFOM.ObjectFileType AS ProfileFileType
			   ,CFOM.ObjectFileName AS ProfileFileName
			   ,CMJT.CommunityJobTitleName AS JobTitleName
			   ,(SELECT
						COUNT(PostCommentByID)
					FROM PostCommentBy  WITH (NOLOCK)
					WHERE ParentPostCommentByID = PCB.PostCommentByID
					AND IsActive = 1)
				AS TotalReplies
			   ,(SELECT
						COUNT(0)
					FROM PostCommentLikedBy AS PCLB WITH (NOLOCK)
					WHERE PCLB.PostCommentByID = PCB.PostCommentByID
					AND PCLB.IsActive = 1)
				AS TotalLike
			   ,(SELECT
						COUNT(0)
					FROM PostCommentLikedBy AS PCLB WITH (NOLOCK)
					WHERE PCLB.PostCommentByID = PCB.PostCommentByID
					AND PCLB.CommunityMemberID = @CommunityMemberID
					AND PCLB.IsActive = 1)
				AS IsLiked		    
			   	
			FROM PostCommentBy AS PCB WITH (NOLOCK)
			INNER JOIN CommunityMemberMaster AS CMM
				ON CMM.CommunityMemberID = PCB.CommunityMemberID
			INNER JOIN CommunityMemberProfile AS CMP
				ON CMP.CommunityMemberID = CMM.CommunityMemberID
			LEFT JOIN CommunityMemberProfilePic AS CMPP WITH (NOLOCK)
				ON CMPP.CommunityMemberProfileID = CMP.CommunityMemberProfileID
			LEFT JOIN CommunityFileObjectMaster CFOM WITH (NOLOCK)
				ON CMPP.CommunityFileObjectID = CFOM.CommunityFileObjectID
			LEFT JOIN CommunityMemberJobTitle CMJT WITH (NOLOCK)
				ON CMM.CommunityMemberID = CMJT.CommunityMemberID
			WHERE PCB.IsActive = 1 AND PCB.PostID = @PostID AND PCB.PostCommentByID < @PostCommentByID
			ORDER BY PCB.PostCommentByID DESC;		 

	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

