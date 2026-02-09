
CREATE PROCEDURE [USP_SC_Get_MessageReported]
-- =============================================
-- Author:		Sunil Patel
-- Create date: 9th Jan 2023
-- Description:	Get message reported details
-- Parameters : Exec [dbo].[USP_SC_Get_MessageReported] 12
-- Revised to add senderID and PostID as EventAttachmentID BY Aravindhan. R on 07-Feb-2022 
-- =============================================
-- Add the parameters for the stored procedure here
	 @ActionID			 INT = 0	 
AS
BEGIN
	BEGIN TRY		
		SET NOCOUNT ON
			SELECT RPT.CreatedBy, RPT.CreatedDate,RPT.ReasonText AS Description,ISNULL(TZ_Sender.Identifier,'Eastern Standard Time') AS Timezone,CRPM.ReportPostName,PT.Text AS PostText,PTM.PostType,RMT.ReportActionsID,RMT.NumberofDay
			,ISNULL(CMP_Action.FirstName,'') + ' '+ ISNULL(CMP_Action.LastName,'') as ActionTakenBy,RPT.ActionTakenDate,ISNULL(TZ_Action.Identifier,'Eastern Standard Time') AS ActionTakenTimezone		
			,ISNULL(CMP.FirstName,'') + ' '+ ISNULL(CMP.LastName,'') as SenderName,CC.CommunityClientName AS CompanyName,CMJT.CommunityJobTitleName AS JobTitle,CMP.Location,CDM.CommunityDepartmentName AS DepartmentName																				
			,ISNULL(CMP_CMID.FirstName,'') + ' '+ ISNULL(CMP_CMID.LastName,'') as CM_Name,CC_CMID.CommunityClientName AS CM_CompanyName,CMJT_CMID.CommunityJobTitleName AS CM_JobTitle,CMP_CMID.Location AS CM_Location,CDM_CMID.CommunityDepartmentName AS CM_DepartmentName
		    ,CMP.CommunityMemberID AS SenderID
			,CMP_CMID.CommunityMemberID AS CommunityMemberID
			FROM ReportPostTxn RPT WITH(NOLOCK) 			
			INNER JOIN CommunityMemberProfile CMP  WITH(NOLOCK) ON  CMP.CommunityMemberID = RPT.CreatedBy
			LEFT JOIN CommunityMemberJobTitle CMJT WITH(NOLOCK)  ON CMJT.CommunityMemberID = CMP.CommunityMemberID
			LEFT JOIN CommunityMemberDepartment CMD WITH(NOLOCK)  ON CMD.CommunityMemberID = CMP.CommunityMemberID
			LEFT JOIN CommunityDepartmentMaster CDM WITH(NOLOCK)  ON CDM.CommunityDepartmentID = CMD.CommunityDepartmentID
			LEFT JOIN (SELECT TOP 1 CommunityMemberID,CommunityClientID FROM CommunityClientMemberTxn WITH(NOLOCK)) CCM  ON CCM.CommunityMemberID = CMP.CommunityMemberID
			LEFT JOIN CommunityClient CC WITH(NOLOCK)  ON CC.CommunityClientID = CCM.CommunityClientID
			LEFT JOIN CommunityReportPostMaster CRPM  WITH(NOLOCK) ON CRPM.CommunityReportPostID = RPT.CommunityReportPostID
			LEFT JOIN ReportMemberTxn RMT WITH(NOLOCK)  ON RMT.ReportMemberTxnID = RPT.ReportMemberTxnID		

			INNER JOIN Post PT  WITH(NOLOCK) ON   PT.POSTID = RPT.POSTID
			INNER JOIN CommunityMemberProfile CMP_CMID  WITH(NOLOCK) ON  CMP_CMID.CommunityMemberID = PT.PostedMemberID			
			LEFT JOIN CommunityMemberJobTitle CMJT_CMID WITH(NOLOCK)  ON CMJT_CMID.CommunityMemberID = CMP_CMID.CommunityMemberID
			LEFT JOIN CommunityMemberDepartment CMD_CMID WITH(NOLOCK)  ON CMD_CMID.CommunityMemberID = CMP_CMID.CommunityMemberID
			LEFT JOIN CommunityDepartmentMaster CDM_CMID WITH(NOLOCK)  ON CDM_CMID.CommunityDepartmentID = CMD_CMID.CommunityDepartmentID			
			LEFT JOIN (SELECT TOP 1 CommunityMemberID,CommunityClientID FROM CommunityClientMemberTxn WITH(NOLOCK)) CCM_CMID  ON CCM_CMID.CommunityMemberID = CMP_CMID.CommunityMemberID
			LEFT JOIN CommunityClient CC_CMID WITH(NOLOCK)  ON CC_CMID.CommunityClientID = CCM_CMID.CommunityClientID
			LEFT JOIN PostTypeMaster PTM  WITH(NOLOCK) ON PTM.PostTypeMasterID = PT.PostType

			LEFT JOIN CommunityMemberProfile CMP_Action  WITH(NOLOCK) ON  CMP_Action.CommunityMemberID = RPT.ActionTakenBy
			
			LEFT JOIN CommunityMemberSettingsTxn CMST  WITH(NOLOCK) ON CMST.CommunityMemberID = CMP.CommunityMemberID
			LEFT JOIN Timezone TZ_Sender  WITH(NOLOCK) ON TZ_Sender.ID = CMST.TimezoneID

			LEFT JOIN CommunityMemberSettingsTxn CMST_Action  WITH(NOLOCK) ON CMST_Action.CommunityMemberID = CMP_Action.CommunityMemberID
			LEFT JOIN Timezone TZ_Action  WITH(NOLOCK) ON TZ_Action.ID = CMST_Action.TimezoneID

			WHERE (RPT.ReportPostTxnID = @ActionID)
			--AND ISNULL(RPT.PostActionID,0)=1 
			--AND CEM.IsApproved is null

			select  ReportActionsID,ReportText from ReportActionsMaster 

			select MediaName as FileName,P.PostMediaID as EventAttachmentID from [PostMedia] P WITH (NOLOCK) where PostID=(SELECT POSTID FROM ReportPostTxn WHERE ReportPostTxnID = @ActionID)

			select CommunityReportPostID,ReportPostName from CommunityReportPostMaster

	END TRY	
	BEGIN CATCH
        EXEC dbo.USP_SC_ErrorHandling;
    END CATCH;
END

GO

