
CREATE PROCEDURE [Usp_SC_Get_Comm_MemberActivity]

-- =============================================
-- Author		: Aravindhan
-- Create date	:18-JAN-2022
-- Description	: Get all basic details of Community Member
-- EXEC command : EXEC [Usp_SC_Get_Comm_MemberActivity] 5551,1,2
-- =============================================	
@CommunityMemberID INT = 0,
	 @PageNo INT=1,
	 @PageSize INT=10

AS
BEGIN
	BEGIN TRY
	 SET NOCOUNT ON;             


	  DECLARE @FirstRec INT;
                       

			 IF @PageSize IS NULL 
                 BEGIN
                     SET @PageSize = 10;
                 END;

			 DECLARE @firstRecord INT;
             SET @firstRecord = (@pageNo - 1) * @pageSize;
	  SELECT  
               PLB.CommunityMemberID AS CommunityMemberID,
			   PLB.PostLikedByID As PostLikedByID,
			   PLB.CreatedDate AS PostLikedDate,			   
               P.Text As Post,			   
               ParentPostCommentByID=NULL,  
			   CommentedDate = Null,           
               CMP.FirstName AS PosterName,
               P.CreatedDate AS PostedDate,
               CMG.JoinedDate AS MemberJoinedDate,
               CGM.GroupName,
              CGM.Createddate AS GroupCreatedDate     
              ,OriginalPoster=NULL
              ,PosterName=NULL     
              ,Comment=NULL
             from PostLikedBy PLB WITH (NOLOCK)
             INNER JOIN Post P on P.PostID = PLB.PostID
             LEFT JOIN CommunityGroupMaster CGM WITH (NOLOCK)
                ON CGM.CommunityGroupID = P.CommunityGroupID
             LEFT JOIN CommunityMemberProfile CMP WITH (NOLOCK)
                ON CMP.CommunityMemberID = P.PostedMemberID
             LEFT JOIN CommunityMemberGroup CMG  WITH (NOLOCK)
                ON CMG.CommunityGroupID = P.CommunityGroupID AND CMG.CommunityMemberID = PLB.CommunityMemberID
             WHERE PLB.CommunityMemberID = @CommunityMemberID
    UNION 

        SELECT  
               PCB.CommunityMemberID AS CommunityMemberID,
				PostLikedByID=Null,
			   PostLikedDate =Null,
                P.Text As Post,
				--P.PostedMemberID AS	PosterName,
               PCB.ParentPostCommentByID as ParentPostCommentByID,
			   PCB.CreatedDate CommentedDate,
               PosterName = (select  FirstName from  CommunityMemberProfile where        
                         CommunityMemberID = (Select  top 1 CommunityMemberID from PostCommentBy where
                                 ParentPostCommentByID = PCB.ParentPostCommentByID)),
              P.CreatedDate AS PostedDate,
              CMG.JoinedDate AS MemberJoinedDate,
               CGM.GroupName,
               CGM.Createddate AS GroupCreatedDate       
               ,P.PostedMemberID As OriginalPoster,
               CMP.FirstName AS PosterName,
               PCB.Comment as Comment
               FROM PostCommentBy PCB
             INNER JOIN Post P WITH (NOLOCK)
                ON P.PostID = PCB.PostID
             LEFT JOIN CommunityGroupMaster CGM 
                ON CGM.CommunityGroupID = P.CommunityGroupID
             LEFT JOIN CommunityMemberProfile CMP WITH (NOLOCK)
                ON CMP.CommunityMemberID = P.PostedMemberID
             LEFT JOIN CommunityMemberGroup CMG WITH (NOLOCK) 
                ON CMG.CommunityGroupID = P.CommunityGroupID AND CMG.CommunityMemberID = PCB.CommunityMemberID


             WHERE PCB.CommunityMemberID = @CommunityMemberID
			
			ORDER BY PostedDate DESC
		 OFFSET @FIRSTRECORD ROWS
             FETCH NEXT @PAGESIZE ROWS ONLY 			
	 SET NOCOUNT OFF;
	 END TRY
	 BEGIN CATCH
		EXEC dbo.uspErrorHandling;
	 END CATCH;
END;

GO

