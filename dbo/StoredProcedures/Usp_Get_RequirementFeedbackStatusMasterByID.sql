
CREATE PROCEDURE [Usp_Get_RequirementFeedbackStatusMasterByID]
-- =============================================
-- Author:		Vaibhavi Raval
-- Create date:	19/June/2020
-- Description:	to get all data of RequirementFeedbackStatusMaster
-- EXEC [Usp_Get_RequirementFeedbackStatusMasterByID] 2342
-- added by Vaibhavi Raval on 19 jun 2020 - CAB 2982
-- =============================================
-- Add the parameters for the stored procedure here
@RequirementID INT = 0
AS
     BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
         SET NOCOUNT ON;

         -- Insert statements for procedure here
         BEGIN TRY
             SELECT RFST.Comment AS Comment,
                    RFSM.RequirementFeedbackStatusMasterId,
                    RFST.RequirementFeedbackStatusTxnId,
                    RFST.CreatedDate,
                    RFST.CreatedBy,
                    CASE
                        WHEN RFST.IsMemberOrUser = 1
                        THEN UM.DisplayUserName
                        ELSE CMP.FirstName+' '+CMP.LastName
                    END AS CreatedByUser,
                    RFSM.RequirementFeedbackStatusText,
                    CASE
                        WHEN RFST.IsMemberOrUser = 1
                        THEN
             (
                 SELECT RoleName
                 FROM UserMaster U WITH (NOLOCK)
                      JOIN RoleMaster RM WITH (NOLOCK) ON UM.RoleID = RM.RoleID
                 WHERE U.UserID = (CASE
                                       WHEN RFST.ModifiedBy IS NULL
                                       THEN RFST.CreatedBy
                                       ELSE RFST.ModifiedBy
                                   END)
             )
                        ELSE
             (
                 SELECT TOP 1 CRM.CommunityRoleText
                 FROM CommunityMemberRoleTxn CMRT WITH (NOLOCK)
                      JOIN CommunityRoleMaster CRM WITH (NOLOCK) ON CMRT.CommunityRoleID = CRM.CommunityRoleID
                 WHERE CommunityMemberID = CMM.CommunityMemberID
                 ORDER BY CMRT.CommunityRoleID ASC
             )
                    END AS CreatedOrModifiedByUserRole
             FROM RequirementFeedbackStatusTxn RFST WITH (NOLOCK)
                  JOIN RequirementFeedbackStatusMaster RFSM WITH (NOLOCK) ON RFST.RequirementFeedbackStatusMasterId = RFSM.RequirementFeedbackStatusMasterId
                  LEFT JOIN UserMaster UM WITH (NOLOCK) ON RFST.CreatedBy = UM.UserID
                  LEFT JOIN CommunityMemberMaster CMM WITH (NOLOCK) ON RFST.CreatedBy = CMM.CommunityMemberID
                  LEFT JOIN CommunityMemberProfile CMP WITH (NOLOCK) ON CMP.CommunityMemberID = CMM.CommunityMemberID
             WHERE RequirementID = @RequirementID
		   ORDER BY RFST.RequirementFeedbackStatusTxnId DESC;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
         SET NOCOUNT OFF;
     END;

GO

