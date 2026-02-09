
CREATE PROCEDURE [USP_SC_Get_RoleRequest]
-- =============================================
-- Author:		Sunil Patel
-- Create date: 6th Jan 2022
-- Description:	Get event details
-- Parameters : Exec [dbo].[USP_SC_Get_RoleRequest] 305
-- Revised to add senderID BY Aravindhan. R on 07-Feb-2022 
-- =============================================
-- Add the parameters for the stored procedure here
@ActionID			 INT = 0	 
AS
BEGIN
	BEGIN TRY		
		SET NOCOUNT ON
			SELECT CMRT.CreatedBy, CMRT.CreatedDate,CMRT.Description,CRM.CommunityRoleID,CRM.CommunityRoleText as RoleName,ISNULL(TZ_Sender.Identifier,'Eastern Standard Time') AS Timezone
			,ISNULL(CMP_Action.FirstName,'') + ' '+ ISNULL(CMP_Action.LastName,'') as ActionTakenBy,CMRT.ActionTakenDate,ISNULL(TZ_Action.Identifier,'Eastern Standard Time') AS ActionTakenTimezone,CASE WHEN CMRT.IsApproved IS NULL THEN 1 WHEN CMRT.IsApproved = 1 THEN 2 ELSE 3 END as ActionStatus									
			,ISNULL(CMP.FirstName,'') + ' '+ ISNULL(CMP.LastName,'') as SenderName,CC.CommunityClientName AS CompanyName,CMJT.CommunityJobTitleName AS JobTitle,CMP.Location,CDM.CommunityDepartmentName AS DepartmentName
			,ISNULL(CMP_CMID.FirstName,'') + ' '+ ISNULL(CMP_CMID.LastName,'') as CM_Name,CC_CMID.CommunityClientName AS CM_CompanyName,CMJT_CMID.CommunityJobTitleName AS CM_JobTitle,CMP_CMID.Location AS CM_Location,CDM_CMID.CommunityDepartmentName AS CM_DepartmentName
			,CMP.CommunityMemberID AS SenderID
			,CMP_CMID.CommunityMemberID AS CommunityMemberID
			FROM CommunityGroupMemberRoleTxn CMRT WITH(NOLOCK) 			
			INNER JOIN [dbo].[CommunityRoleMaster] CRM WITH(NOLOCK) ON CRM.CommunityRoleID = CMRT.CommunityRoleID
			INNER JOIN CommunityMemberProfile CMP  WITH(NOLOCK) ON  CMP.CommunityMemberID = CMRT.CreatedBy	
			LEFT JOIN CommunityMemberJobTitle CMJT WITH(NOLOCK)  ON CMJT.CommunityMemberID = CMP.CommunityMemberID
			LEFT JOIN CommunityMemberDepartment CMD WITH(NOLOCK)  ON CMD.CommunityMemberID = CMP.CommunityMemberID
			LEFT JOIN CommunityDepartmentMaster CDM WITH(NOLOCK)  ON CDM.CommunityDepartmentID = CMD.CommunityDepartmentID
			LEFT JOIN CommunityClientMemberTxn CCM WITH(NOLOCK)  ON CCM.CommunityMemberID = CMP.CommunityMemberID
			LEFT JOIN CommunityClient CC WITH(NOLOCK)  ON CC.CommunityClientID = CCM.CommunityClientID

			INNER JOIN CommunityMemberProfile CMP_CMID  WITH(NOLOCK) ON  CMP_CMID.CommunityMemberID = CMRT.CommunityMemberID
			LEFT JOIN CommunityMemberJobTitle CMJT_CMID WITH(NOLOCK)  ON CMJT_CMID.CommunityMemberID = CMP_CMID.CommunityMemberID
			LEFT JOIN CommunityMemberDepartment CMD_CMID WITH(NOLOCK)  ON CMD_CMID.CommunityMemberID = CMP_CMID.CommunityMemberID
			LEFT JOIN CommunityDepartmentMaster CDM_CMID WITH(NOLOCK)  ON CDM_CMID.CommunityDepartmentID = CMD_CMID.CommunityDepartmentID
			LEFT JOIN CommunityClientMemberTxn CCM_CMID WITH(NOLOCK)  ON CCM_CMID.CommunityMemberID = CMP_CMID.CommunityMemberID
			LEFT JOIN CommunityClient CC_CMID WITH(NOLOCK)  ON CC_CMID.CommunityClientID = CCM_CMID.CommunityClientID


			LEFT JOIN CommunityMemberProfile CMP_Action  WITH(NOLOCK) ON  CMP_Action.CommunityMemberID = CMRT.ActionTakenBy
			LEFT JOIN CommunityMemberSettingsTxn CMST  WITH(NOLOCK) ON CMST.CommunityMemberID = CMP.CommunityMemberID
			LEFT JOIN Timezone TZ_Sender  WITH(NOLOCK) ON TZ_Sender.ID = CMST.TimezoneID

			LEFT JOIN CommunityMemberSettingsTxn CMST_Action  WITH(NOLOCK) ON CMST_Action.CommunityMemberID = CMP_Action.CommunityMemberID
			LEFT JOIN Timezone TZ_Action  WITH(NOLOCK) ON TZ_Action.ID = CMST_Action.TimezoneID


			WHERE (CMRT.CommunityGroupMemberRoleTxnID = @ActionID)
			--AND CMRT.IsApproved is null 
			
			 SELECT CMR.RefName,CMR.RefEmail,CMR.RefPhone
			FROM CommunityMemberReference CMR WITH(NOLOCK)
			LEFT JOIN  CommunityMemberRoleTxn CMRT WITH(NOLOCK) ON CMRT.CommunityMemberRoleTxnID = CMR.CommunityMemberRoleTxnID					
			WHERE CMR.CommunityMemberRoleTxnID = @ActionID	AND CMR.IsActive = 1 
			--AND CMRT.IsApproved is null


			
				
			 
	END TRY	
	BEGIN CATCH
        EXEC dbo.Usperrorhandling;
    END CATCH;
END

GO

