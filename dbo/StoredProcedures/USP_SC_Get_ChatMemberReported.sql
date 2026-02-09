
CREATE PROCEDURE [USP_SC_Get_ChatMemberReported]
-- =============================================
-- Author:		Sunil Patel
-- Create date: 9th March 2023
-- Description:	Get member reported details
-- Parameters : Exec [dbo].[USP_SC_Get_ChatMemberReported] 12
-- =============================================
-- Add the parameters for the stored procedure here
	@ActionID			 INT = 0	
AS
BEGIN
	BEGIN TRY		
		SET NOCOUNT ON
			SELECT RMT.CreatedBy, RMT.CreatedDate,RMT.ReasonText AS Description,ISNULL(TZ_Sender.Identifier,'Eastern Standard Time') AS Timezone,CRPM.ReportPostName,RMT.ChatReportActionsID AS  ReportActionsID,RMT.NumberofDay
			,ISNULL(CMP_Action.FirstName,'') + ' '+ ISNULL(CMP_Action.LastName,'') as ActionTakenBy,RMT.ActionTakenDate,ISNULL(TZ_Action.Identifier,'Eastern Standard Time') AS ActionTakenTimezone
			,ISNULL(CMP.FirstName,'') + ' '+ ISNULL(CMP.LastName,'') as SenderName,CC.CommunityClientName AS CompanyName,CMJT.CommunityJobTitleName AS JobTitle,CMP.Location,CDM.CommunityDepartmentName AS DepartmentName																				
			,ISNULL(CMP_CMID.FirstName,'') + ' '+ ISNULL(CMP_CMID.LastName,'') as CM_Name,CC_CMID.CommunityClientName AS CM_CompanyName,CMJT_CMID.CommunityJobTitleName AS CM_JobTitle,CMP_CMID.Location AS CM_Location,CDM_CMID.CommunityDepartmentName AS CM_DepartmentName
			,CMP.CommunityMemberID AS SenderID
			,CMP_CMID.CommunityMemberID AS CommunityMemberID
			FROM ReportMemberTxn RMT WITH(NOLOCK) 			
			INNER JOIN CommunityMemberProfile CMP  WITH(NOLOCK) ON  CMP.CommunityMemberID = RMT.CreatedBy	
			LEFT JOIN CommunityMemberJobTitle CMJT WITH(NOLOCK)  ON CMJT.CommunityMemberID = CMP.CommunityMemberID
			LEFT JOIN CommunityMemberDepartment CMD WITH(NOLOCK)  ON CMD.CommunityMemberID = CMP.CommunityMemberID
			LEFT JOIN CommunityDepartmentMaster CDM WITH(NOLOCK)  ON CDM.CommunityDepartmentID = CMD.CommunityDepartmentID
			LEFT JOIN (SELECT TOP 1 CommunityMemberID,CommunityClientID FROM CommunityClientMemberTxn WITH(NOLOCK)) CCM  ON CCM.CommunityMemberID = CMP.CommunityMemberID
			LEFT JOIN CommunityClient CC WITH(NOLOCK)  ON CC.CommunityClientID = CCM.CommunityClientID
			LEFT JOIN CommunityReportPostMaster CRPM  WITH(NOLOCK) ON CRPM.CommunityReportPostID = RMT.CommunityReportPostID

			INNER JOIN CommunityMemberProfile CMP_CMID  WITH(NOLOCK) ON  CMP_CMID.CommunityMemberID = RMT.CommunityMemberID
			LEFT JOIN CommunityMemberJobTitle CMJT_CMID WITH(NOLOCK)  ON CMJT_CMID.CommunityMemberID = CMP_CMID.CommunityMemberID
			LEFT JOIN CommunityMemberDepartment CMD_CMID WITH(NOLOCK)  ON CMD_CMID.CommunityMemberID = CMP_CMID.CommunityMemberID
			LEFT JOIN CommunityDepartmentMaster CDM_CMID WITH(NOLOCK)  ON CDM_CMID.CommunityDepartmentID = CMD_CMID.CommunityDepartmentID			
			LEFT JOIN (SELECT TOP 1 CommunityMemberID,CommunityClientID FROM CommunityClientMemberTxn WITH(NOLOCK)) CCM_CMID  ON CCM_CMID.CommunityMemberID = CMP_CMID.CommunityMemberID
			LEFT JOIN CommunityClient CC_CMID WITH(NOLOCK)  ON CC_CMID.CommunityClientID = CCM_CMID.CommunityClientID


			LEFT JOIN CommunityMemberProfile CMP_Action  WITH(NOLOCK) ON  CMP_Action.CommunityMemberID = RMT.ActionTakenBy
			LEFT JOIN CommunityMemberSettingsTxn CMST  WITH(NOLOCK) ON CMST.CommunityMemberID = CMP.CommunityMemberID
			LEFT JOIN Timezone TZ_Sender  WITH(NOLOCK) ON TZ_Sender.ID = CMST.TimezoneID

			LEFT JOIN CommunityMemberSettingsTxn CMST_Action  WITH(NOLOCK) ON CMST_Action.CommunityMemberID = CMP_Action.CommunityMemberID
			LEFT JOIN Timezone TZ_Action  WITH(NOLOCK) ON TZ_Action.ID = CMST_Action.TimezoneID
						
			WHERE ( RMT.ReportMemberTxnID = @ActionID)
			--AND ISNULL(MemberActionID,1)=1 
			--AND CEM.IsApproved is null

			select ChatReportActionsID AS  ReportActionsID,ChatReportText AS ReportText from ChatReportActionsMaster where ChatReportActionsID<>1

			select CommunityReportPostID,ReportPostName from CommunityReportPostMaster 
	END TRY	
	BEGIN CATCH
        EXEC dbo.USP_SC_ErrorHandling;
    END CATCH;
END

GO

