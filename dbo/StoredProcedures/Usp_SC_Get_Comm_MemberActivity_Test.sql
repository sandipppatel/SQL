
CREATE PROCEDURE [Usp_SC_Get_Comm_MemberActivity_Test]

-- =============================================
-- Author		: Aravindhan
-- Create date	:18-JAN-2022
-- Description	: Get all basic details of Community Member
-- EXEC command : EXEC [Usp_SC_Get_Comm_MemberActivity] 5551
-- =============================================	
@CommunityMemberID INT = 0

AS
BEGIN
	BEGIN TRY
	 SET NOCOUNT ON;             

	  IF(@CommunityMemberID IS NOT NULL)
		BEGIN
			SELECT  
			   PLB.CommunityMemberID AS YouLiked,
			   P.Text As Post,
			   P.PostedMemberID As OriginalPoster,			  
			   CMP.FirstName AS PosterName,
			   P.CreatedDate AS PostedDate,
			   CMG.JoinedDate AS MemberJoinedDate,
			   CGM.GroupName,
			  CGM.Createddate AS GroupCreatedDate	   
			 from PostLikedBy PLB WITH (NOLOCK)
			 INNER JOIN Post P on P.PostID = PLB.PostID
			 LEFT JOIN CommunityGroupMaster CGM WITH (NOLOCK)
				ON CGM.CommunityGroupID = P.CommunityGroupID
			 LEFT JOIN CommunityMemberProfile CMP WITH (NOLOCK)
				ON CMP.CommunityMemberID = P.PostedMemberID
			 LEFT JOIN CommunityMemberGroup CMG  WITH (NOLOCK)
				ON CMG.CommunityGroupID = P.CommunityGroupID
			 WHERE PLB.CommunityMemberID = @CommunityMemberID
	
		
		SELECT  
			   PCB.CommunityMemberID AS YouCommented,
			   PCB.Comment,
			   PCB.ParentPostCommentByID,
			   RepliedForCommentBy = (select  FirstName from  CommunityMemberProfile where		
						 CommunityMemberID = (Select  top 1 CommunityMemberID from PostCommentBy where
								 ParentPostCommentByID = PCB.ParentPostCommentByID)),
			   P.Text As Post,
			   P.PostedMemberID As OriginalPoster,
			   CMP.FirstName AS PosterName,
			   P.CreatedDate AS PostedDate,
			   CGM.GroupName,
			   CMG.JoinedDate AS MemberJoinedDate,
			   CGM.Createddate AS GroupCreatedDate	   
			   FROM PostCommentBy PCB
			 INNER JOIN Post P WITH (NOLOCK)
				ON P.PostID = PCB.PostID
			 LEFT JOIN CommunityGroupMaster CGM 
				ON CGM.CommunityGroupID = P.CommunityGroupID
			 LEFT JOIN CommunityMemberProfile CMP WITH (NOLOCK)
				ON CMP.CommunityMemberID = P.PostedMemberID
			 LEFT JOIN CommunityMemberGroup CMG WITH (NOLOCK)
				ON CMG.CommunityGroupID = P.CommunityGroupID
			 WHERE PCB.CommunityMemberID = @CommunityMemberID
	 	END

	 SET NOCOUNT OFF;
	 END TRY
	 BEGIN CATCH
		EXEC dbo.uspErrorHandling;
	 END CATCH;
END;

GO

