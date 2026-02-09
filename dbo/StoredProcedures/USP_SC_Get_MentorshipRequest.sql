
CREATE PROCEDURE [USP_SC_Get_MentorshipRequest]
-- =============================================
-- Author:		Sunil Patel
-- Create date: 10th Jan 2023
-- Description:	Get mentor request details
-- Parameters : Exec [dbo].[USP_SC_Get_MentorshipRequest] 1122
-- Revised to add senderID BY Aravindhan. R on 07-Feb-2022 
-- =============================================
--UPDATED BY : Haresh Kyada
--UPDATED DATE : 05/09/2023
--DESC : rename column name for createddate
--
-- Add the parameters for the stored procedure here
	@ActionID			 INT = 0	 
AS
BEGIN
	BEGIN TRY		
		SET NOCOUNT ON
			SELECT CR.RequestedBy as CreatedBy
				, CR.RequestedDate as CreatedDate
				,CR.Description,ISNULL(TZ_Sender.Identifier,'Eastern Standard Time') AS Timezone
				,CR.ActionTakenBy
				,ISNULL(CMP_Action.FirstName,'') + ' '+ ISNULL(CMP_Action.LastName,'') as ActionTakenBy
				,CR.ActionTakenDate
				,ISNULL(TZ_Action.Identifier,'Eastern Standard Time') AS ActionTakenTimezone
				,CASE WHEN CR.IsApprove IS NULL THEN 1 WHEN CR.IsApprove = 1 THEN 2 ELSE 3 END as ActionStatus
				,ISNULL(CMP.FirstName,'') + ' '+ ISNULL(CMP.LastName,'') as SenderName
				,CC.CommunityClientName AS CompanyName,CMJT.CommunityJobTitleName AS JobTitle
				,CMP.Location,CDM.CommunityDepartmentName AS DepartmentName																				
				,ISNULL(CMP_CMID.FirstName,'') + ' '+ ISNULL(CMP_CMID.LastName,'') as CM_Name
				,CC_CMID.CommunityClientName AS CM_CompanyName
				,CMJT_CMID.CommunityJobTitleName AS CM_JobTitle
				,CMP_CMID.Location AS CM_Location
				,CDM_CMID.CommunityDepartmentName AS CM_DepartmentName
				,CMP.CommunityMemberID AS SenderID
				,CMP_CMID.CommunityMemberID AS CommunityMemberID
			FROM CommunityRequest CR WITH(NOLOCK) 			
			INNER JOIN CommunityMemberProfile CMP  WITH(NOLOCK) ON  CMP.CommunityMemberID = CR.RequestedBy
			LEFT JOIN CommunityMemberJobTitle CMJT WITH(NOLOCK)  ON CMJT.CommunityMemberID = CMP.CommunityMemberID
			LEFT JOIN CommunityMemberDepartment CMD WITH(NOLOCK)  ON CMD.CommunityMemberID = CMP.CommunityMemberID
			LEFT JOIN CommunityDepartmentMaster CDM WITH(NOLOCK)  ON CDM.CommunityDepartmentID = CMD.CommunityDepartmentID
			LEFT JOIN (SELECT TOP 1 CommunityMemberID,CommunityClientID FROM CommunityClientMemberTxn WITH(NOLOCK)) CCM  ON CCM.CommunityMemberID = CMP.CommunityMemberID
			LEFT JOIN CommunityClient CC WITH(NOLOCK)  ON CC.CommunityClientID = CCM.CommunityClientID

			INNER JOIN CommunityRequestDetail CRD  WITH(NOLOCK) ON   CRD.CommunityRequestID = CR.CommunityRequestID
			LEFT JOIN CommunityMemberProfile CMP_CMID  WITH(NOLOCK) ON  CMP_CMID.CommunityMemberID = CRD.MentorID		
			LEFT JOIN CommunityMemberJobTitle CMJT_CMID WITH(NOLOCK)  ON CMJT_CMID.CommunityMemberID = CMP_CMID.CommunityMemberID
			LEFT JOIN CommunityMemberDepartment CMD_CMID WITH(NOLOCK)  ON CMD_CMID.CommunityMemberID = CMP_CMID.CommunityMemberID
			LEFT JOIN CommunityDepartmentMaster CDM_CMID WITH(NOLOCK)  ON CDM_CMID.CommunityDepartmentID = CMD_CMID.CommunityDepartmentID			
			LEFT JOIN (SELECT TOP 1 CommunityMemberID,CommunityClientID FROM CommunityClientMemberTxn WITH(NOLOCK)) CCM_CMID  ON CCM_CMID.CommunityMemberID = CMP_CMID.CommunityMemberID
			LEFT JOIN CommunityClient CC_CMID WITH(NOLOCK)  ON CC_CMID.CommunityClientID = CCM_CMID.CommunityClientID

			LEFT JOIN CommunityMemberProfile CMP_Action  WITH(NOLOCK) ON  CMP_Action.CommunityMemberID = CR.ActionTakenBy

			--LEFT JOIN (
			--	SELECT LS.UserID,TZ.Identifier FROM Localsettings LS WITH(NOLOCK) 
			--		INNER JOIN Timezone TZ  WITH(NOLOCK)  on LS.TimeZone =TZ.Id 
			--		)TZLS ON  TZLS.UserID = UM.UserId	

			--LEFT JOIN (
			--	SELECT LS2.UserID,TZ2.Identifier FROM Localsettings LS2 WITH(NOLOCK) 
			--		INNER JOIN Timezone TZ2  WITH(NOLOCK)  on LS2.TimeZone =TZ2.Id 
			--		)TZLS_Action ON TZLS_Action.UserID = CR.ActionTakenBy

			LEFT JOIN CommunityMemberSettingsTxn CMST  WITH(NOLOCK) ON CMST.CommunityMemberID = CMP.CommunityMemberID
			LEFT JOIN Timezone TZ_Sender  WITH(NOLOCK) ON TZ_Sender.ID = CMST.TimezoneID

			LEFT JOIN CommunityMemberSettingsTxn CMST_Action  WITH(NOLOCK) ON CMST_Action.CommunityMemberID = CMP_Action.CommunityMemberID
			LEFT JOIN Timezone TZ_Action  WITH(NOLOCK) ON TZ_Action.ID = CMST_Action.TimezoneID


			WHERE CR.CommunityRequestID = @ActionID
			--AND  CR.CommunityRequestTypeID = 2-- and CR.IsApprove is null
						 
	END TRY	
	BEGIN CATCH
        EXEC dbo.USP_SC_ErrorHandling;
    END CATCH;
END

GO

