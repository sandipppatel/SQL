
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 14-05-2023
-- Description: Search message and user
-- EXEC Usp_SC_Filter_CommunityChatMembers 'tes', 3317, 4916
-- =============================================
CREATE PROCEDURE [Usp_SC_Filter_CommunityChatMembers] @SearchTerm AS NVARCHAR(500) = NULL,
@CommunityClientID AS INT = 0,
@CommunityMemberID AS INT = 0
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
	
		IF OBJECT_ID(N'tempdb..#TmpChatMember') IS NOT NULL
		BEGIN
			DROP TABLE #TmpChatMember;
		END

		CREATE TABLE #TmpChatMember (
			CommunityMemberID INT
		   ,TimeStamp DATETIME
		   ,ChatMessage VARCHAR(MAX)
		);

		INSERT INTO #TmpChatMember
			SELECT
				CC.CommunityMemberIDTo
			   ,CC.TimeStamp
			   ,CC.ChatMessage
			FROM CommunityChat CC WITH (NOLOCK)
			LEFT JOIN CommunityMemberMaster CMTo WITH (NOLOCK)
				ON CC.CommunityMemberIDTo = CMTo.CommunityMemberID
			WHERE (CommunityMemberIDTo = @CommunityMemberID
			OR CommunityMemberIDFrom = @CommunityMemberID)
			AND CC.ChatMessage LIKE '%' + @SearchTerm + '%';

		INSERT INTO #TmpChatMember
			SELECT
				CC.CommunityMemberIDTo
			   ,CC.TimeStamp
			   ,CC.ChatMessage
			FROM CommunityChat CC WITH (NOLOCK)
			LEFT JOIN CommunityMemberMaster CMFrom WITH (NOLOCK)
				ON CC.CommunityMemberIDFrom = CMFrom.CommunityMemberID
			WHERE (CommunityMemberIDTo = @CommunityMemberID
			OR CommunityMemberIDFrom = @CommunityMemberID)
			AND CC.ChatMessage LIKE '%' + @SearchTerm + '%';

		--SELECT
		--DISTINCT
		--	CommunityMemberID
		--   ,TimeStamp
		--   ,ChatMessage
		--FROM #TmpChatMember
		--ORDER BY TimeStamp DESC;
		
		SELECT
			Row_Number()over(partition by CM.CommunityMemberID order by Tmp.TimeStamp desc) as RowNum
			,CM.CommunityMemberID
		   ,CM.Email
		   ,CM.RegisteredDate
		   ,CMP.FirstName
		   ,CMP.LastName
		   ,CFOM.ObjectFileName AS FileName
		   ,CFOM.ObjectFileType AS FileType
		   ,CFOM.ObjectFileExtension AS FileExtension
		   ,CFOM.ObjectFileContent AS FileContent
		   ,Tmp.ChatMessage AS SearchMessage
		   ,Tmp.TimeStamp AS SearchMessageDate
		   ,(SELECT
					COUNT(CommunityChatID)
				FROM CommunityChat WITH (NOLOCK)
				WHERE Status != 1
				AND CommunityMemberIDTo = @CommunityMemberID
				AND CommunityMemberIDFrom = CM.CommunityMemberID
				AND ChatOriginMasterID = 0)
			AS TotalUnreadMessage
		into #tmpResult FROM CommunityMemberMaster CM WITH (NOLOCK)
		INNER JOIN #TmpChatMember Tmp
			ON Tmp.CommunityMemberID = CM.CommunityMemberID
		INNER JOIN CommunityClientMemberTxn CMT WITH (NOLOCK)
			ON CM.CommunityMemberID = CMT.CommunityMemberID
		LEFT JOIN CommunityMemberProfile CMP WITH (NOLOCK)
			ON CM.CommunityMemberID = CMP.CommunityMemberID
		LEFT JOIN CommunityMemberProfilePic CMPP WITH (NOLOCK)
			ON CMPP.CommunityMemberProfileID = CMP.CommunityMemberProfileID
		LEFT JOIN CommunityFileObjectMaster CFOM WITH (NOLOCK)
			ON CMPP.CommunityFileObjectID = CFOM.CommunityFileObjectID;
		
		select * from #tmpResult where rownum=1
						
		SELECT
			CM.CommunityMemberID
		   ,CM.Email
		   ,CM.RegisteredDate
		   ,CMP.FirstName
		   ,CMP.LastName
		   ,CFOM.ObjectFileName AS FileName
		   ,CFOM.ObjectFileType AS FileType
		   ,CFOM.ObjectFileExtension AS FileExtension
		   ,CFOM.ObjectFileContent AS FileContent
		   ,CC.ChatMessage AS LastMessage
		   ,CC.TimeStamp AS LastMessageDate
		   ,(SELECT
					COUNT(CommunityChatID)
				FROM CommunityChat WITH (NOLOCK)
				WHERE Status != 1
				AND CommunityMemberIDTo = @CommunityMemberID
				AND CommunityMemberIDFrom = CM.CommunityMemberID
				AND ChatOriginMasterID = 0)
			AS TotalUnreadMessage
		FROM CommunityMemberMaster CM WITH (NOLOCK)
		INNER JOIN CommunityClientMemberTxn CMT WITH (NOLOCK)
			ON CM.CommunityMemberID = CMT.CommunityMemberID
		LEFT JOIN CommunityMemberProfile CMP WITH (NOLOCK)
			ON CM.CommunityMemberID = CMP.CommunityMemberID
		LEFT JOIN CommunityMemberProfilePic CMPP WITH (NOLOCK)
			ON CMPP.CommunityMemberProfileID = CMP.CommunityMemberProfileID
		LEFT JOIN CommunityFileObjectMaster CFOM WITH (NOLOCK)
			ON CMPP.CommunityFileObjectID = CFOM.CommunityFileObjectID
		OUTER APPLY (SELECT TOP 1
				*
			FROM CommunityChat WITH (NOLOCK)
			WHERE ((CommunityMemberIDTo = @CommunityMemberID
			AND CommunityMemberIDFrom = CM.CommunityMemberID)
			OR (CommunityMemberIDTo = CM.CommunityMemberID
			AND CommunityMemberIDFrom = @CommunityMemberID))
			AND ChatOriginMasterID = 0
			ORDER BY TimeStamp DESC) CC
		WHERE CMT.CommunityClientID = @CommunityClientID
		AND (CMP.FirstName LIKE '%' + @SearchTerm + '%'
		OR CMP.LastName LIKE '%' + @SearchTerm + '%');
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

