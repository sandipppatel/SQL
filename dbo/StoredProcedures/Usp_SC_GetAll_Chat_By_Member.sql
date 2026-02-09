
CREATE PROCEDURE [Usp_SC_GetAll_Chat_By_Member]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 22-12-2022
-- Description:	Get All Community Members by Client
-- EXEC Usp_SC_GetAll_Chat_By_Member 4916, 4917   
/*
Date		Name			Description
10-05-23	Suchit Khunt	ReplyChatID Added	
*/
-- =============================================
@SenderID AS INT = 0,
@ReceiverID AS INT = 0
AS
BEGIN
 
	SET NOCOUNT ON;
	BEGIN TRY 

		SELECT
		DISTINCT
			CM.CommunityMemberID
		   ,CM.Email
		   ,CM.RegisteredDate
		   ,CMP.FirstName
		   ,CMP.LastName

		   ,ISNULL((SELECT TOP 1 IsTurnOff FROM TurnOffNotificationTxn WITH (NOLOCK) WHERE NotificationKeyID = CM.CommunityMemberID AND NotificationType = 1), 0) 
		   AS IsTurnOff

		   ,CFOM.ObjectFileName AS FileName
		   ,CFOM.ObjectFileType AS FileType
		   ,CFOM.ObjectFileExtension AS FileExtension
		   ,CFOM.ObjectFileContent AS FileContent
		   ,CMJT.CommunityJobTitleName AS JobTitleName
		   ,CDM.CommunityDepartmentName AS DepartmentName
		   ,Client.CommunityClientName AS CompanyName -- Community Client
		   ,City.CityName + ', ' + SM.StateName AS Location
		   ,ISNULL((SELECT TOP 1 CommunityMemberBlockedMemberTxnID FROM CommunityMemberBlockedMemberTxn WITH (NOLOCK)
					WHERE CommunityMemberID = @SenderID AND BlockCommunityMemberID = @ReceiverID), 0) CommunityMemberBlockedMemberTxnID 

		,ISNULL((SELECT TOP 1 CommunityMemberBlockedMemberTxnID FROM CommunityMemberBlockedMemberTxn WITH (NOLOCK)
					WHERE CommunityMemberID = @ReceiverID AND BlockCommunityMemberID = @SenderID), 0) CommunityMemberBlockedMemberTxnIDForReceiver

		FROM CommunityMemberMaster CM WITH (NOLOCK)
		INNER JOIN CommunityClientMemberTxn CMT WITH (NOLOCK)
			ON CM.CommunityMemberID = CMT.CommunityMemberID
		INNER JOIN CommunityClient Client WITH (NOLOCK)
			ON CMT.CommunityClientID = Client.CommunityClientID
		LEFT JOIN CommunityMemberProfile CMP WITH (NOLOCK)
			ON CM.CommunityMemberID = CMP.CommunityMemberID
		LEFT JOIN CommunityMemberProfilePic CMPP WITH (NOLOCK)
			ON CMPP.CommunityMemberProfileID = CMP.CommunityMemberProfileID
		LEFT JOIN CommunityFileObjectMaster CFOM WITH (NOLOCK)
			ON CMPP.CommunityFileObjectID = CFOM.CommunityFileObjectID
		LEFT JOIN CommunityMemberJobTitle CMJT WITH (NOLOCK)
			ON CM.CommunityMemberID = CMJT.CommunityMemberID
		LEFT JOIN CommunityMemberDepartment CMD WITH (NOLOCK)
			ON CM.CommunityMemberID = CMD.CommunityMemberID
		LEFT JOIN CommunityDepartmentMaster CDM WITH (NOLOCK)
			ON CMD.CommunityDepartmentID = CDM.CommunityDepartmentID
		LEFT JOIN CommunityMemberLocation CML WITH (NOLOCK)
			ON CML.CommunityMemberID = CM.CommunityMemberID		 
		LEFT JOIN StateMaster SM WITH (NOLOCK)
			ON CML.StateID = SM.StateID
		LEFT JOIN CityMaster City WITH (NOLOCK)
			ON CML.CityID = City.CityID	 
		WHERE CM.CommunityMemberID = @ReceiverID;

		 
		SELECT
			CC.CommunityChatID
		   ,CC.CommunityMemberIDTo
		   ,CC.CommunityMemberIDFrom
		   ,CC.ChatMessage
		   ,CC.TIMESTAMP AS TimeStamp
		   ,CC.Status
		   ,CC.ChatType
		   ,CC.CommunityGroupID
		   ,CC.ChatOriginMasterID
		   ,CC.ReplyChatID		  
		   ,RCC.ChatMessage AS ReplyMessage
		   , CAST( (CASE WHEN CCFT.CommunityChatFlagTxnID > 0 THEN 1 ELSE 0 END) AS BIT) AS IsSaved
		FROM CommunityChat CC WITH (NOLOCK)
		LEFT JOIN CommunityChat RCC WITH (NOLOCK) ON CC.ReplyChatID = RCC.CommunityChatID
		LEFT JOIN CommunityChatFlagTxn CCFT  WITH (NOLOCK) ON CC.CommunityChatID = CCFT.CommunityChatID 
			AND CCFT.ChatFlagType = 1 AND CCFT.CommunityMemberID = @SenderID
		WHERE ((CC.CommunityMemberIDTo = @ReceiverID
		AND CC.CommunityMemberIDFrom = @SenderID) OR (CC.CommunityMemberIDTo = @SenderID
		AND CC.CommunityMemberIDFrom = @ReceiverID))
		AND CC.ChatOriginMasterID = 0; 
	END TRY
	BEGIN CATCH
		IF @@trancount > 0
			ROLLBACK TRANSACTION;
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

