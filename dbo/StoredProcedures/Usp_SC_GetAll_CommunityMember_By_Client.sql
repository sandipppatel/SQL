
CREATE PROCEDURE [Usp_SC_GetAll_CommunityMember_By_Client]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 20-12-2022
-- Description:	Get All Community Members by Client
-- EXEC Usp_SC_GetAll_CommunityMember_By_Client 3317, 4916
-- =============================================
@CommunityClientID AS INT = 0,
@CommunityMemberID AS INT = 0
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY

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
		   ,(SELECT COUNT(CommunityChatID) FROM CommunityChat WITH(NOLOCK) WHERE Status != 1 AND CommunityMemberIDTo = @CommunityMemberID AND CommunityMemberIDFrom = CM.CommunityMemberID AND ChatOriginMasterID = 0 ) AS TotalUnreadMessage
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
			WHERE  ((CommunityMemberIDTo = @CommunityMemberID AND CommunityMemberIDFrom = CM.CommunityMemberID) OR (CommunityMemberIDTo = CM.CommunityMemberID AND CommunityMemberIDFrom = @CommunityMemberID))
			AND ChatOriginMasterID = 0 ORDER BY TimeStamp DESC) CC
		WHERE CMT.CommunityClientID = @CommunityClientID 


		 

	END TRY
	BEGIN CATCH
		IF @@trancount > 0
			ROLLBACK TRANSACTION;
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

