
CREATE PROCEDURE [USP_SC_Get_EventRequest]
-- =============================================
-- Author:		Sunil Patel
-- Create date: 6th Jan 2022
-- Description:	Get event details
-- Parameters : Exec [dbo].[USP_SC_Get_EventRequest] 349
-- Revised to add senderID and EventAttachmentID BY Aravindhan. R on 07-Feb-2022 
-- =============================================
-- Add the parameters for the stored procedure here
	 @ActionID			 INT = 0
AS
BEGIN
	BEGIN TRY		
		SET NOCOUNT ON
			SELECT CEM.CreatedBy, CEM.CommunityEventID,CEM.EventTitle,CEM.CreatedDate,CEM.EventStartTime,CEM.EventEndTime,CEM.Location AS EventLocation,CETM.Name as EventType,ISNULL(TZ_Sender.Identifier,'Eastern Standard Time') AS Timezone
			,ISNULL(CMP_Action.FirstName,'') + ' '+ ISNULL(CMP_Action.LastName,'') as ActionTakenBy,CEM.ActionTakenDate,ISNULL(TZ_Action.Identifier,'Eastern Standard Time') AS ActionTakenTimezone,CASE WHEN CEM.IsApproved IS NULL THEN 1 WHEN CEM.IsApproved = 1 THEN 2 ELSE 3 END as ActionStatus
			,ISNULL(CMP.FirstName,'') + ' '+ ISNULL(CMP.LastName,'') as SenderName,CC.CommunityClientName AS CompanyName,CMJT.CommunityJobTitleName AS JobTitle,CMP.Location,CDM.CommunityDepartmentName AS DepartmentName,ISNULL(TZ.Identifier,'Eastern Standard Time') AS UserTimezone															
			,CMP.CommunityMemberID AS SenderID
			,CEM.LinkUrl,CEM.EventTypeMasterId
			FROM CommunityEventMaster CEM WITH(NOLOCK) 			
			--LEFT JOIN CommunityEventParticipant CEP  WITH(NOLOCK) ON  CEP.CommunityEventID = CEM.CommunityEventID AND CEP.CommunityMemberID = CEM.CreatedBy
			INNER JOIN CommunityMemberProfile CMP  WITH(NOLOCK) ON  CMP.CommunityMemberID = CEM.CreatedBy	
			LEFT JOIN CommunityEventTypeMaster CETM WITH(NOLOCK) ON CETM.ID = CEM.EventTypeMasterID
			LEFT JOIN CommunityMemberProfile CMP_Action  WITH(NOLOCK) ON  CMP_Action.CommunityMemberID = CEM.ActionTakenBy

			--FETCH Department,Location,Company & Job Title
			LEFT JOIN CommunityMemberJobTitle CMJT WITH(NOLOCK)  ON CMJT.CommunityMemberID = CMP.CommunityMemberID
			LEFT JOIN CommunityMemberDepartment CMD WITH(NOLOCK)  ON CMD.CommunityMemberID = CMP.CommunityMemberID
			LEFT JOIN CommunityDepartmentMaster CDM WITH(NOLOCK)  ON CDM.CommunityDepartmentID = CMD.CommunityDepartmentID
			LEFT JOIN CommunityClientMemberTxn CCM WITH(NOLOCK)  ON CCM.CommunityMemberID = CMP.CommunityMemberID
			LEFT JOIN CommunityClient CC WITH(NOLOCK)  ON CC.CommunityClientID = CCM.CommunityClientID

			LEFT JOIN Timezone TZ  WITH(NOLOCK) ON TZ.ID = CEM.TimezoneID

			LEFT JOIN CommunityMemberSettingsTxn CMST  WITH(NOLOCK) ON CMST.CommunityMemberID = CMP.CommunityMemberID
			LEFT JOIN Timezone TZ_Sender  WITH(NOLOCK) ON TZ_Sender.ID = CMST.TimezoneID

			LEFT JOIN CommunityMemberSettingsTxn CMST_Action  WITH(NOLOCK) ON CMST_Action.CommunityMemberID = CMP_Action.CommunityMemberID
			LEFT JOIN Timezone TZ_Action  WITH(NOLOCK) ON TZ_Action.ID = CMST_Action.TimezoneID

			WHERE ( CEM.CommunityEventID =@ActionID)
			--AND CEM.IsApproved is null
			
			 SELECT CEP.CommunityMemberID,Concat(CMP.FirstName,'',CMP.LastName) AS Attendee
			FROM CommunityEventParticipant CEP WITH(NOLOCK)
			LEFT JOIN CommunityMemberProfile CMP WITH(NOLOCK) ON CMP.CommunityMemberID = CEP.CommunityMemberID		
			LEFT JOIN CommunityMemberActivation CMA WITH (NOLOCK) ON CMA.CommunityMemberID = CMP.CommunityMemberID
			WHERE CEP.CommunityEventID =  @ActionID	AND CMA.IsActive = 1


			select FileName,EventAttachmentID from [CommunityEventAttachment] WITH (NOLOCK) where EventID=@ActionID
				
			 
	END TRY	
	BEGIN CATCH
        EXEC dbo.Usperrorhandling;
    END CATCH;
END

GO

