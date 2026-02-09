
CREATE PROCEDURE [Usp_SC_GetAll_Post_ByGroup]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 29-12-2022
-- Description:	Get all post by group
-- EXEC Usp_SC_GetAll_Post_ByGroup @CommunityGroupID = 1166, @CommunityMemberID = 4916, @PostByType = 0

-- version history 
-- Updated By : Haresh Kyada
-- DESC : Post Comment count add not null check

/* History
Date		Author			Description
05-06-23	Suchit Khunt	Block Member Data Removed
*/
-- =============================================
@CommunityGroupID INT = 0,
@CommunityMemberID INT = 0,
@SearchString VARCHAR(100) = NULL,
@PageNo INT = 1,
@PageSize INT = 50,
@OrderBy VARCHAR(50) = 'CreatedDate',
@SortBy BIT = 1,
@PostByType AS INT = NULL

AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY

		DECLARE @FirstRec INT


		IF @PageNo = 0
		BEGIN
			SET @PageNo = 1
			SELECT
				@PageSize = COUNT(0)
			FROM [dbo].[Post];
		END
		SELECT
			@FirstRec = (@PageNo - 1) * @PageSize

		SELECT
			P.PostID
		   ,P.text AS PostText
		   ,P.CreatedDate
		   ,P.ModifiedDate
		   ,P.IsPublic
		   ,P.PostedMemberID
		   ,p.CommunityGroupID
		   ,ISNULL((SELECT TOP 1
					IsTurnOff
				FROM TurnOffNotificationTxn
				WHERE NotificationKeyID = P.PostID
				AND NotificationType = 0)
			, 0)
			AS IsTurnOff

		   ,CMM.CommunityMemberID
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
					COUNT(0)
				FROM PostCommentBy AS PCB WITH (NOLOCK)
				WHERE PCB.PostID = P.PostID
				AND PCB.IsActive = 1 ) --AND PCB.ParentPostCommentByID IS NOT NULL
			AS TotalComment
			,(SELECT
					COUNT(0)
				FROM PostCommentBy AS PCB WITH (NOLOCK)
				WHERE PCB.PostID = P.PostID
				AND PCB.IsActive = 1 AND PCB.ParentPostCommentByID IS NULL)
			AS TotalRootComment
		   ,(SELECT
					COUNT(0)
				FROM PostLikedBy AS PLB WITH (NOLOCK)
				WHERE PLB.PostID = P.PostID
				AND PLB.IsActive = 1)
			AS TotalLike
		   ,(SELECT
					COUNT(0)
				FROM PostLikedBy AS PLB WITH (NOLOCK)
				WHERE PLB.PostID = P.PostID
				AND PLB.CommunityMemberID = @CommunityMemberID
				AND PLB.IsActive = 1)
			AS IsLiked
		   ,(SELECT
					COUNT(0)
				FROM PostParticipant PP1 WITH (NOLOCK)
				WHERE PP1.PostID = P.PostID
				AND PP1.IsActive = 1)
			AS TotalParticipants

			,(SELECT CAST(CASE WHEN (SELECT TOP 1 CommunityGroupMemberRoleTxnID FROM CommunityGroupMemberRoleTxn WITH(NOLOCK)
			WHERE CommunityGroupID = @CommunityGroupID AND CommunityRoleID = 1 AND CommunityMemberID = CMM.CommunityMemberID) IS NULL THEN 0 ELSE 1 END AS BIT)) AS IsGroupAdmin
			
			 
		   ,COUNT(0) OVER () AS TotalCount
		FROM Post AS P WITH (NOLOCK)
		INNER JOIN CommunityMemberMaster CMM WITH (NOLOCK)
			ON CMM.CommunityMemberID = P.PostedMemberID
		INNER JOIN CommunityMemberProfile CMP WITH (NOLOCK)
			ON CMP.CommunityMemberID = CMM.CommunityMemberID
		LEFT JOIN CommunityMemberProfilePic CMPP WITH (NOLOCK)
			ON CMPP.CommunityMemberProfileID = CMP.CommunityMemberProfileID
		LEFT JOIN CommunityFileObjectMaster CFOM WITH (NOLOCK)
			ON CMPP.CommunityFileObjectID = CFOM.CommunityFileObjectID
		LEFT JOIN CommunityMemberJobTitle CMJT WITH (NOLOCK)
			ON CMM.CommunityMemberID = CMJT.CommunityMemberID
		LEFT JOIN PostMedia PM WITH (NOLOCK)
			ON P.PostID = PM.PostID
		OUTER APPLY
			(
				SELECT  TOP 1 *
				FROM    CommunityMemberBlockedMemberTxn WITH(NOLOCK)
				 WHERE CommunityMemberID = @CommunityMemberID AND BlockCommunityMemberID = P.PostedMemberID		
			) CMBlock		 
		WHERE P.CommunityGroupID = @CommunityGroupID
		AND CMBlock.CommunityMemberBlockedMemberTxnID IS NULL
		AND P.IsActive = 1
		AND P.PostType = 1
		AND ((@SearchString <> ''
		AND @SearchString IS NOT NULL
		AND (P.text LIKE '%' + @SearchString + '%')) OR (@SearchString = '' OR @SearchString IS NULL AND (1 = 1)))
	 
		AND ((@PostByType != 1 AND (1=1)) OR CMM.CommunityMemberID = @CommunityMemberID)

		ORDER BY CASE
			WHEN @OrderBy = 'IsPublic' AND
				@SortBy = 0 THEN IsPublic
		END ASC,
		CASE
			WHEN @OrderBy = 'IsPublic' AND
				@SortBy = 1 THEN IsPublic
		END DESC,
		CASE
			WHEN (@OrderBy = 'CreatedDate' OR
				(@OrderBy = 'ModifiedDate' AND
				P.ModifiedDate = NULL)) AND
				@SortBy = 0 THEN P.CreatedDate
		END ASC,
		CASE
			WHEN (@OrderBy = 'CreatedDate' OR
				(@OrderBy = 'ModifiedDate' AND
				P.ModifiedDate = NULL)) AND
				@SortBy = 1 THEN P.CreatedDate
		END DESC,
		CASE
			WHEN @OrderBy = 'ModifiedDate' AND
				@SortBy = 0 THEN P.ModifiedDate
		END ASC,
		CASE
			WHEN @OrderBy = 'ModifiedDate' AND
				@SortBy = 1 THEN P.ModifiedDate
		END DESC
		OFFSET @FirstRec ROWS
		FETCH NEXT @PageSize ROWS ONLY
		OPTION (RECOMPILE);
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

