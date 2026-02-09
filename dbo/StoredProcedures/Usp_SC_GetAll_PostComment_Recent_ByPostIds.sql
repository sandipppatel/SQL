
CREATE PROCEDURE[Usp_SC_GetAll_PostComment_Recent_ByPostIds]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 30-12-2022
-- Description:	Get all post comments by post ids
-- EXEC Usp_SC_GetAll_PostComment_Recent_ByPostIds 2394, 4916

/* History
Date		Author			Description
06-06-23	Suchit Khunt	Block Member Data Removed
*/
-- =============================================
@PostIDs AS NVARCHAR(MAX) = NULL,
@CommunityMemberID AS INT = NULL
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY


		IF OBJECT_ID('tempdb..#TempPostCommentBy_Root1') IS NOT NULL
		BEGIN
			DROP TABLE #TempPostCommentBy_Root1;
		END;

		IF OBJECT_ID('tempdb..#TempPostCommentBy_Root2') IS NOT NULL
		BEGIN
			DROP TABLE #TempPostCommentBy_Root2;
		END;

		IF OBJECT_ID('tempdb..#TempPostCommentBy_Root3') IS NOT NULL
		BEGIN
			DROP TABLE #TempPostCommentBy_Root3;
		END;

		IF OBJECT_ID('tempdb..#TempPostCommentBy') IS NOT NULL
		BEGIN
			DROP TABLE #TempPostCommentBy;
		END;

		CREATE TABLE #TempPostCommentBy_Root1 (
			PostCommentByID INT NOT NULL
		   ,ParentPostCommentByID INT NULL
		   ,PostID INT NULL
		   ,CommunityMemberID INT NULL
		   ,Comment VARCHAR(2000) NULL
		   ,IsActive BIT NOT NULL
		   ,CreatedDate DATETIME NOT NULL
		   ,ModifiedDate DATETIME NULL
		);


		CREATE TABLE #TempPostCommentBy_Root2 (
			PostCommentByID INT NOT NULL
		   ,ParentPostCommentByID INT NULL
		   ,PostID INT NULL
		   ,CommunityMemberID INT NULL
		   ,Comment VARCHAR(2000) NULL
		   ,IsActive BIT NOT NULL
		   ,CreatedDate DATETIME NOT NULL
		   ,ModifiedDate DATETIME NULL
		);

		CREATE TABLE #TempPostCommentBy_Root3 (
			PostCommentByID INT NOT NULL
		   ,ParentPostCommentByID INT NULL
		   ,PostID INT NULL
		   ,CommunityMemberID INT NULL
		   ,Comment VARCHAR(2000) NULL
		   ,IsActive BIT NOT NULL
		   ,CreatedDate DATETIME NOT NULL
		   ,ModifiedDate DATETIME NULL
		);

		CREATE TABLE #TempPostCommentBy (
			PostCommentByID INT NOT NULL
		   ,ParentPostCommentByID INT NULL
		   ,PostID INT NULL
		   ,CommunityMemberID INT NULL
		   ,Comment VARCHAR(2000) NULL
		   ,IsActive BIT NOT NULL
		   ,CreatedDate DATETIME NOT NULL
		   ,ModifiedDate DATETIME NULL
		);

		WITH data
		AS
		(SELECT
				*
			   ,ROW_NUMBER() OVER (PARTITION BY PCB.PostID ORDER BY PCB.PostCommentByID DESC) AS row_number
			FROM PostCommentBy PCB
			WHERE PCB.ParentPostCommentByID IS NULL
			AND PCB.IsActive = 1
			AND PCB.PostID IN (SELECT
					*
				FROM dbo.STRING_SPLIT(@PostIDs, ',')))

		INSERT INTO #TempPostCommentBy_Root1
			SELECT
				PostCommentByID
			   ,ParentPostCommentByID
			   ,PostID
			   ,CommunityMemberID
			   ,Comment
			   ,IsActive
			   ,CreatedDate
			   ,ModifiedDate
			FROM data
			WHERE row_number <= 2;



		INSERT INTO #TempPostCommentBy_Root2
			SELECT
				PCB.PostCommentByID
			   ,PCB.ParentPostCommentByID
			   ,PCB.PostID
			   ,PCB.CommunityMemberID
			   ,PCB.Comment
			   ,PCB.IsActive
			   ,PCB.CreatedDate
			   ,PCB.ModifiedDate
			FROM PostCommentBy PCB
			INNER JOIN #TempPostCommentBy_Root1 AS Temp
			ON PCB.ParentPostCommentByID = Temp.PostCommentByID
			WHERE PCB.IsActive = 1;		
			 

		 INSERT INTO #TempPostCommentBy_Root3
			SELECT
				PCB.PostCommentByID
			   ,PCB.ParentPostCommentByID
			   ,PCB.PostID
			   ,PCB.CommunityMemberID
			   ,PCB.Comment
			   ,PCB.IsActive
			   ,PCB.CreatedDate
			   ,PCB.ModifiedDate
			FROM PostCommentBy PCB
			INNER JOIN #TempPostCommentBy_Root2 AS Temp
			ON PCB.ParentPostCommentByID = Temp.PostCommentByID
			WHERE PCB.IsActive = 1;	;


		INSERT INTO #TempPostCommentBy SELECT * FROM #TempPostCommentBy_Root1;
		INSERT INTO #TempPostCommentBy SELECT * FROM #TempPostCommentBy_Root2;
		INSERT INTO #TempPostCommentBy SELECT * FROM #TempPostCommentBy_Root3;

		SELECT
		DISTINCT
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
				FROM PostCommentBy WITH (NOLOCK)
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
		FROM #TempPostCommentBy PCB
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
		OUTER APPLY
			(
				SELECT  TOP 1 *
				FROM    CommunityMemberBlockedMemberTxn WITH(NOLOCK)
				 WHERE CommunityMemberID = @CommunityMemberID AND BlockCommunityMemberID = PCB.CommunityMemberID		
			) CMBlock		 
		WHERE CMBlock.CommunityMemberBlockedMemberTxnID  IS NULL;

		IF OBJECT_ID('tempdb..#TempPostCommentBy_Root1') IS NOT NULL
		BEGIN
			DROP TABLE #TempPostCommentBy_Root1;
		END;

		IF OBJECT_ID('tempdb..#TempPostCommentBy_Root2') IS NOT NULL
		BEGIN
			DROP TABLE #TempPostCommentBy_Root2;
		END;

		IF OBJECT_ID('tempdb..#TempPostCommentBy_Root3') IS NOT NULL
		BEGIN
			DROP TABLE #TempPostCommentBy_Root3;
		END;

		IF OBJECT_ID('tempdb..#TempPostCommentBy') IS NOT NULL
		BEGIN
			DROP TABLE #TempPostCommentBy;
		END; 

	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

